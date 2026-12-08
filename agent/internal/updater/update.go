package updater

import (
	"bufio"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"time"
)

const (
	githubRepoOwner = "thelastdeploy"
	githubRepoName  = "thelastdeploy"
	githubAPIBase   = "https://api.github.com"
)

// ReleaseAsset describes a single downloadable asset attached to a GitHub release.
type ReleaseAsset struct {
	Name               string `json:"name"`
	BrowserDownloadURL string `json:"browser_download_url"`
	Size               int64  `json:"size"`
}

// GithubRelease describes the subset of GitHub Release API fields used by the updater.
type GithubRelease struct {
	TagName    string         `json:"tag_name"`
	Name       string         `json:"name"`
	Body       string         `json:"body"`
	Prerelease bool           `json:"prerelease"`
	Assets     []ReleaseAsset `json:"assets"`
}

// Options configures a CLI self-update run.
type Options struct {
	CurrentVersion string
	Check          bool
	Edge           bool
	Force          bool
	Version        string
}

// Run checks for and optionally installs a CLI binary update from GitHub Releases.
func Run(opts Options) error {
	targetTag := "stable"
	channelName := "stable"
	if opts.Version != "" {
		targetTag = opts.Version
		channelName = opts.Version
	} else if opts.Edge {
		targetTag = "latest"
		channelName = "edge (bleeding)"
	}

	goos := runtime.GOOS
	goarch := runtime.GOARCH
	if (goos != "linux" && goos != "darwin") || (goarch != "amd64" && goarch != "arm64") {
		return fmt.Errorf("unsupported platform: %s/%s (only linux/darwin amd64/arm64 are officially supported)", goos, goarch)
	}
	binaryName := fmt.Sprintf("tld-%s-%s", goos, goarch)

	execPath, err := os.Executable()
	if err != nil {
		return fmt.Errorf("failed to locate running executable: %w", err)
	}
	realExecPath, err := filepath.EvalSymlinks(execPath)
	if err != nil {
		realExecPath = execPath
	}
	targetDir := filepath.Dir(realExecPath)

	fmt.Printf("\x1b[1;36m==> Checking for TLD CLI updates...\x1b[0m\n")
	fmt.Printf("    Current Version : \x1b[1m%s\x1b[0m\n", opts.CurrentVersion)
	fmt.Printf("    Target Channel  : \x1b[1m%s\x1b[0m\n", channelName)
	fmt.Printf("    Platform        : %s/%s\n", goos, goarch)
	fmt.Printf("    Binary Location : %s\n\n", realExecPath)

	client := &http.Client{Timeout: 30 * time.Second}
	release, err := fetchRelease(client, opts.CurrentVersion, targetTag)
	if err != nil {
		return fmt.Errorf("failed to fetch release information: %w", err)
	}

	remoteVersion := release.TagName
	if remoteVersion == "" {
		remoteVersion = targetTag
	}

	isSameVersion := strings.TrimPrefix(opts.CurrentVersion, "v") == strings.TrimPrefix(remoteVersion, "v")
	if (opts.CurrentVersion == remoteVersion || isSameVersion) && !opts.Edge && !opts.Force {
		fmt.Printf("✓ You are already on the requested version (\x1b[1;32m%s\x1b[0m).\n", opts.CurrentVersion)
		if opts.Check {
			return nil
		}
		fmt.Println("Use \x1b[1mtld update --force\x1b[0m to reinstall or \x1b[1mtld update --edge\x1b[0m for bleeding-edge.")
		return nil
	}

	if opts.Check {
		fmt.Printf("🚀 Update available: \x1b[1;32m%s\x1b[0m → \x1b[1;32m%s\x1b[0m\n", opts.CurrentVersion, remoteVersion)
		if release.Name != "" && release.Name != release.TagName {
			fmt.Printf("   Release: %s\n", release.Name)
		}
		fmt.Println("\nRun \x1b[1mtld update\x1b[0m to install the update.")
		return nil
	}

	if err := CheckWritePermission(targetDir); err != nil {
		var flagStr string
		if opts.Edge {
			flagStr = " --edge"
		} else if opts.Version != "" {
			flagStr = " --version " + opts.Version
		}
		return fmt.Errorf("🔒 Permission denied writing to %s\nPlease run with elevated privileges:\n  sudo tld update%s", targetDir, flagStr)
	}

	binaryURL, err := FindAssetURL(release, binaryName)
	if err != nil {
		binaryURL = fmt.Sprintf("https://github.com/%s/%s/releases/download/%s/%s",
			githubRepoOwner, githubRepoName, targetTag, binaryName)
	}

	checksumURL, err := FindAssetURL(release, "checksums.txt")
	if err != nil {
		checksumURL = fmt.Sprintf("https://github.com/%s/%s/releases/download/%s/checksums.txt",
			githubRepoOwner, githubRepoName, targetTag)
	}

	fmt.Printf("==> Fetching checksums from %s...\n", checksumURL)
	expectedHash, err := fetchExpectedChecksum(client, opts.CurrentVersion, checksumURL, binaryName)
	if err != nil {
		fmt.Printf("⚠️  Warning: Could not verify checksum (%v). Proceeding with caution...\n", err)
	}

	fmt.Printf("==> Downloading \x1b[1m%s\x1b[0m (%s)...\n", binaryName, targetTag)
	if err := downloadAndReplace(opts.CurrentVersion, binaryURL, expectedHash, targetDir, realExecPath); err != nil {
		return err
	}

	fmt.Printf("\n\x1b[1;32m✓ Successfully updated TLD CLI!\x1b[0m\n")
	fmt.Printf("  New version: \x1b[1m%s\x1b[0m\n", remoteVersion)
	fmt.Printf("  Binary path: %s\n", realExecPath)
	return nil
}

func downloadAndReplace(currentVersion, binaryURL, expectedHash, targetDir, realExecPath string) error {
	tempFile, err := os.CreateTemp(targetDir, ".tld-update-*")
	if err != nil {
		return fmt.Errorf("failed to create temporary update file in %s: %w", targetDir, err)
	}
	tempPath := tempFile.Name()
	defer func() {
		if _, err := os.Stat(tempPath); err == nil {
			_ = os.Remove(tempPath)
		}
	}()

	hasher := sha256.New()
	mw := io.MultiWriter(tempFile, hasher)

	downloadClient := &http.Client{Timeout: 5 * time.Minute}
	req, err := http.NewRequest("GET", binaryURL, nil)
	if err != nil {
		_ = tempFile.Close()
		return fmt.Errorf("failed to create download request: %w", err)
	}
	req.Header.Set("User-Agent", "tld-cli/"+currentVersion)

	resp, err := downloadClient.Do(req)
	if err != nil {
		_ = tempFile.Close()
		return fmt.Errorf("download failed: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		_ = tempFile.Close()
		return fmt.Errorf("download failed with HTTP %d from %s", resp.StatusCode, binaryURL)
	}

	written, err := io.Copy(mw, resp.Body)
	if err != nil {
		_ = tempFile.Close()
		return fmt.Errorf("failed to save downloaded binary: %w", err)
	}
	_ = tempFile.Close()

	fmt.Printf("    Downloaded %.2f MB\n", float64(written)/(1024*1024))

	if expectedHash != "" {
		actualHash := hex.EncodeToString(hasher.Sum(nil))
		if !strings.EqualFold(expectedHash, actualHash) {
			return fmt.Errorf("checksum verification failed!\n  Expected: %s\n  Actual:   %s", expectedHash, actualHash)
		}
		fmt.Printf("✓ Checksum verified (SHA-256)\n")
	}

	if err := os.Chmod(tempPath, 0755); err != nil {
		return fmt.Errorf("failed to make binary executable: %w", err)
	}

	fmt.Printf("==> Applying update to %s...\n", realExecPath)
	if err := os.Rename(tempPath, realExecPath); err != nil {
		return fmt.Errorf("failed to replace binary %s: %w", realExecPath, err)
	}
	return nil
}

func fetchRelease(client *http.Client, currentVersion, tag string) (*GithubRelease, error) {
	url := fmt.Sprintf("%s/repos/%s/%s/releases/tags/%s", githubAPIBase, githubRepoOwner, githubRepoName, tag)

	req, err := http.NewRequest("GET", url, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("User-Agent", "tld-cli/"+currentVersion)
	req.Header.Set("Accept", "application/vnd.github.v3+json")

	resp, err := client.Do(req)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("GitHub API returned status %d for %s", resp.StatusCode, url)
	}

	var rel GithubRelease
	if err := json.NewDecoder(resp.Body).Decode(&rel); err != nil {
		return nil, err
	}
	return &rel, nil
}

// FindAssetURL returns the download URL for assetName in a GitHub release.
func FindAssetURL(release *GithubRelease, assetName string) (string, error) {
	for _, a := range release.Assets {
		if a.Name == assetName {
			return a.BrowserDownloadURL, nil
		}
	}
	return "", fmt.Errorf("asset %s not found in release %s", assetName, release.TagName)
}

func fetchExpectedChecksum(client *http.Client, currentVersion, checksumURL, targetBinary string) (string, error) {
	req, err := http.NewRequest("GET", checksumURL, nil)
	if err != nil {
		return "", err
	}
	req.Header.Set("User-Agent", "tld-cli/"+currentVersion)

	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("checksum file returned HTTP %d", resp.StatusCode)
	}

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}

	return ParseChecksum(string(body), targetBinary)
}

// ParseChecksum extracts the SHA-256 hash for targetBinary from a checksums.txt body.
func ParseChecksum(content, targetBinary string) (string, error) {
	scanner := bufio.NewScanner(strings.NewReader(content))
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		fields := strings.Fields(line)
		if len(fields) >= 2 {
			hash := fields[0]
			name := filepath.Base(fields[1])
			if name == targetBinary {
				return hash, nil
			}
		}
	}
	return "", errors.New("binary checksum not found in checksums.txt")
}

// CheckWritePermission verifies that the current process can create files in dir.
func CheckWritePermission(dir string) error {
	testFile := filepath.Join(dir, fmt.Sprintf(".tld-perm-test-%d", os.Getpid()))
	f, err := os.OpenFile(testFile, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0644)
	if err != nil {
		return err
	}
	_ = f.Close()
	_ = os.Remove(testFile)
	return nil
}

