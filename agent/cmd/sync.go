// agent/cmd/sync.go
package cmd

import (
	"archive/tar"
	"archive/zip"
	"bytes"
	"compress/gzip"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/environment"
	"github.com/thelastdeploy/agent/internal/queue"
	"github.com/thelastdeploy/agent/internal/runtime/docker"
)

// modulesResponse matches GET /modules
type modulesResponse struct {
	Modules []moduleJSON `json:"modules"`
}

// moduleJSON matches the structured object the backend returns per module.
type moduleJSON struct {
	ID                 string   `json:"id"`
	Title              string   `json:"title"`
	Description        string   `json:"description"`
	Topic              string   `json:"topic"`
	Difficulty         string   `json:"difficulty"`
	EstimatedMinutes   int      `json:"estimated_minutes"`
	SharedSeed         []string `json:"shared_seed"`
	TotalXP            int      `json:"total_xp"`
	TotalSections      int      `json:"total_sections"`
	IsOfficialVerified bool     `json:"is_official_verified"`
}

func runSync(args []string) error {
	if os.Getenv("TLD_IN_CONTAINER") == "1" {
		fmt.Println("ℹ️  Challenge syncing is managed from your host machine.")
		fmt.Println("   Please run 'tld sync' from your host terminal.")
		return nil
	}

	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}

	var syncAll bool
	var targetModule string
	var targetLab string

	for i := 0; i < len(args); i++ {
		switch args[i] {
		case "-a", "--all", "-all":
			syncAll = true
		case "-m":
			if i+1 < len(args) {
				targetModule = args[i+1]
				i++
			}
		case "-l":
			if i+1 < len(args) {
				targetLab = args[i+1]
				i++
			}
		}
	}

	if !syncAll && targetModule == "" && targetLab == "" {
		syncAll = true
	}

	tldDir := filepath.Dir(cfg.DeviceKeyPath)

	drainQueue(cfg.APIBaseURL, cfg.AuthToken, tldDir)

	// Uniform API bundle sync (per-workspace isolated directory)
	challengesDir := cfg.EffectiveChallengesDir()
	fmt.Printf("Syncing workspace '%s' from %s...\n", cfg.ActiveOrgSlug(), cfg.APIBaseURL)
	err = syncFromBundle(cfg, challengesDir, targetModule, targetLab)
	if err == nil {
		modules, _ := cache.ListModules(challengesDir)
		prePullModuleImages(modules)
	}
	return err
}

func syncFromBundle(cfg *config.Config, challengesDir, targetModule, targetLab string) error {
	isFullSync := targetModule == "" && targetLab == ""
	etagPath := filepath.Join(cfg.WorkspaceDir(), ".sync-etag")

	u, err := url.Parse(strings.TrimRight(cfg.APIBaseURL, "/") + "/cli/sync/bundle")
	if err != nil {
		return fmt.Errorf("invalid API URL: %w", err)
	}
	q := u.Query()
	if targetModule != "" {
		q.Set("module", targetModule)
	}
	if targetLab != "" {
		q.Set("lab", targetLab)
	}
	u.RawQuery = q.Encode()

	req, err := http.NewRequest(http.MethodGet, u.String(), nil)
	if err != nil {
		return err
	}
	if cfg.AuthToken != "" {
		req.Header.Set("Authorization", "Bearer "+cfg.AuthToken)
	}
	orgSlug := cfg.ActiveOrgSlug()
	req.Header.Set("X-Organization-Slug", orgSlug)
	req.Header.Set("X-Organization", orgSlug)

	if isFullSync {
		if rawETag, err := os.ReadFile(etagPath); err == nil {
			if etag := strings.TrimSpace(string(rawETag)); etag != "" {
				if _, statErr := os.Stat(challengesDir); statErr == nil {
					req.Header.Set("If-None-Match", etag)
				}
			}
		}
	}

	client := &http.Client{Timeout: 60 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		return fmt.Errorf("request sync bundle: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode == http.StatusNotModified {
		fmt.Printf("Workspace '%s' is already up to date.\n", orgSlug)
		return nil
	}
	if resp.StatusCode != http.StatusOK {
		body, _ := io.ReadAll(resp.Body)
		return fmt.Errorf("sync failed (HTTP %d): %s", resp.StatusCode, strings.TrimSpace(string(body)))
	}

	gz, err := gzip.NewReader(resp.Body)
	if err != nil {
		return fmt.Errorf("open gzip stream: %w", err)
	}
	defer gz.Close()

	var destDir string
	if isFullSync {
		if err := os.MkdirAll(cfg.WorkspaceDir(), 0755); err != nil {
			return err
		}
		tmpDir, err := os.MkdirTemp(cfg.WorkspaceDir(), "challenges-tmp-*")
		if err != nil {
			return err
		}
		destDir = tmpDir
	} else {
		if err := os.MkdirAll(challengesDir, 0755); err != nil {
			return err
		}
		destDir = challengesDir
	}

	syncedMods := make(map[string]struct{})
	tr := tar.NewReader(gz)
	for {
		hdr, err := tr.Next()
		if err == io.EOF {
			break
		}
		if err != nil {
			if isFullSync {
				_ = os.RemoveAll(destDir)
			}
			return fmt.Errorf("read tar bundle: %w", err)
		}
		cleanName := filepath.Clean(hdr.Name)
		if cleanName == "." || strings.HasPrefix(cleanName, "..") || filepath.IsAbs(cleanName) {
			continue
		}
		targetPath := filepath.Join(destDir, cleanName)
		if hdr.Typeflag == tar.TypeDir {
			if err := os.MkdirAll(targetPath, 0755); err != nil {
				return err
			}
			continue
		}
		if err := os.MkdirAll(filepath.Dir(targetPath), 0755); err != nil {
			return err
		}
		mode := os.FileMode(0644)
		if hdr.Mode&0111 != 0 || strings.HasSuffix(cleanName, ".sh") {
			mode = 0755
		}
		f, err := os.OpenFile(targetPath, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, mode)
		if err != nil {
			return err
		}
		if _, err := io.Copy(f, tr); err != nil {
			f.Close()
			return err
		}
		f.Close()

		parts := strings.Split(cleanName, string(filepath.Separator))
		if len(parts) > 0 && parts[0] != "" {
			syncedMods[parts[0]] = struct{}{}
		}
	}

	if isFullSync {
		_ = os.RemoveAll(challengesDir)
		if err := os.Rename(destDir, challengesDir); err != nil {
			return fmt.Errorf("activate synced workspace cache: %w", err)
		}
		if etag := strings.TrimSpace(resp.Header.Get("ETag")); etag != "" {
			_ = os.WriteFile(etagPath, []byte(etag), 0644)
		}
	}

	modList, _ := cache.ListModules(challengesDir)
	for _, m := range modList {
		if _, ok := syncedMods[m]; ok || isFullSync {
			fmt.Printf("  ✓ %s\n", m)
		}
	}
	_, labCount := cache.CountAll(challengesDir)
	fmt.Printf("\nSynced %d module(s) (%d lab(s)) for workspace '%s' to %s\n", len(syncedMods), labCount, orgSlug, challengesDir)
	return nil
}

func prePullModuleImages(moduleIDs []string) {
	if len(moduleIDs) == 0 {
		return
	}
	go func() {
		eng := docker.New()
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Minute)
		defer cancel()
		if err := eng.IsAvailable(ctx); err != nil {
			return
		}
		images := environment.GetProfilesForModules(moduleIDs)
		for _, img := range images {
			_ = eng.Pull(ctx, img)
		}
	}()
}

// drainQueue attempts to POST any queued results to the API.
func drainQueue(apiBaseURL, authToken, tldDir string) bool {
	entries, err := queue.LoadAll(tldDir)
	if err != nil || len(entries) == 0 {
		client := &http.Client{Timeout: 3 * time.Second}
		resp, err := client.Get(apiBaseURL + "/health")
		if err != nil {
			return false
		}
		resp.Body.Close()
		return resp.StatusCode < 500
	}

	fmt.Printf("Flushing %d queued result(s) to API...\n", len(entries))
	reachable := false
	for _, entry := range entries {
		err, retry := postQueuedEntry(apiBaseURL, authToken, entry)
		if err != nil {
			fmt.Fprintf(os.Stderr, "  ✗ %s (queued %s ago): %v\n",
				entry.LabID,
				time.Since(entry.QueuedAt).Round(time.Second),
				err,
			)
			if !retry {
				fmt.Fprintf(os.Stderr, "  (Deleting permanently due to server rejection)\n")
				queue.Delete(tldDir, entry.LabID, entry.QueuedAt)
			}
			continue
		}
		reachable = true
		if err := queue.Delete(tldDir, entry.LabID, entry.QueuedAt); err != nil {
			fmt.Fprintf(os.Stderr, "  warn: could not remove queue entry: %v\n", err)
		} else {
			fmt.Printf("  ✓ %s (queued %s ago) — synced\n",
				entry.LabID,
				time.Since(entry.QueuedAt).Round(time.Second),
			)
		}
	}
	return reachable
}

func postQueuedEntry(apiBaseURL, authToken string, entry *queue.Entry) (error, bool) {
	err, retry, _ := postJSONRequest(apiBaseURL, "/results", authToken, entry, 10*time.Second)
	return err, retry
}

func syncFromGitHub(repo string, challengesDir string, targetModule string, targetLab string) error {
	url := fmt.Sprintf("https://github.com/%s/archive/refs/heads/main.zip", repo)
	client := &http.Client{Timeout: 30 * time.Second}
	resp, err := client.Get(url)
	if err != nil {
		return fmt.Errorf("failed to download ZIP from GitHub: %w", err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("GitHub returned HTTP status %d", resp.StatusCode)
	}

	bodyBytes, err := io.ReadAll(resp.Body)
	if err != nil {
		return fmt.Errorf("failed to read ZIP response: %w", err)
	}

	zipReader, err := zip.NewReader(bytes.NewReader(bodyBytes), int64(len(bodyBytes)))
	if err != nil {
		return fmt.Errorf("failed to parse ZIP file: %w", err)
	}

	var parentModule string
	var parentSection string

	if targetLab != "" {
		for _, file := range zipReader.File {
			parts := strings.Split(filepath.ToSlash(file.Name), "/")
			challengesIdx := -1
			for idx, part := range parts {
				if part == "challenges" && idx == 1 {
					challengesIdx = idx
					break
				}
			}
			if challengesIdx == -1 {
				continue
			}
			relParts := parts[challengesIdx+1:]
			if len(relParts) >= 6 && relParts[1] == "sections" && relParts[3] == "labs" && relParts[4] == targetLab {
				parentModule = relParts[0]
				parentSection = relParts[2]
				break
			}
		}
		if parentModule == "" {
			return fmt.Errorf("lab %q not found in repository", targetLab)
		}
	}

	syncedModules := make(map[string]bool)

	for _, file := range zipReader.File {
		parts := strings.Split(filepath.ToSlash(file.Name), "/")
		challengesIdx := -1
		for idx, part := range parts {
			if part == "challenges" && idx == 1 {
				challengesIdx = idx
				break
			}
		}
		if challengesIdx == -1 {
			continue
		}

		relParts := parts[challengesIdx+1:]
		if len(relParts) == 0 {
			continue
		}

		subpath := strings.Join(relParts, "/")
		moduleID := relParts[0]

		if targetModule != "" && moduleID != targetModule {
			continue
		}
		if targetLab != "" {
			if moduleID != parentModule {
				continue
			}
			if len(relParts) == 2 && relParts[1] == "module.yaml" {
				// extract
			} else if len(relParts) >= 4 && relParts[1] == "sections" && relParts[2] == parentSection {
				if len(relParts) == 4 && (relParts[3] == "section.yaml" || relParts[3] == "content.md") {
					// extract
				} else if len(relParts) >= 6 && relParts[3] == "labs" && relParts[4] == targetLab {
					// extract
				} else {
					continue
				}
			} else {
				continue
			}
		}

		destPath := filepath.Clean(filepath.Join(challengesDir, subpath))
		if !strings.HasPrefix(destPath, filepath.Clean(challengesDir)+string(os.PathSeparator)) && destPath != filepath.Clean(challengesDir) {
			continue
		}

		if file.FileInfo().IsDir() {
			os.MkdirAll(destPath, 0755)
			continue
		}

		if err := os.MkdirAll(filepath.Dir(destPath), 0755); err != nil {
			return fmt.Errorf("failed to create directory: %w", err)
		}

		srcFile, err := file.Open()
		if err != nil {
			return fmt.Errorf("failed to open zip file entry: %w", err)
		}

		destFile, err := os.OpenFile(destPath, os.O_WRONLY|os.O_CREATE|os.O_TRUNC, file.Mode())
		if err != nil {
			srcFile.Close()
			return fmt.Errorf("failed to open destination file: %w", err)
		}

		if _, err := io.Copy(destFile, srcFile); err != nil {
			destFile.Close()
			srcFile.Close()
			return fmt.Errorf("failed to copy file contents: %w", err)
		}
		destFile.Close()
		srcFile.Close()

		syncedModules[moduleID] = true
	}

	if len(syncedModules) == 0 {
		return fmt.Errorf("no valid modules synced")
	}

	fmt.Printf("\nSynced %d module(s) to %s\n", len(syncedModules), challengesDir)
	for m := range syncedModules {
		fmt.Printf("  ✓ %s\n", m)
	}
	return nil
}

func syncFromLocal(challengesDir, targetModule, targetLab string) error {
	entries, err := os.ReadDir("challenges")
	if err != nil {
		return fmt.Errorf("no local ./challenges/ directory found: %w", err)
	}

	var parentModule string
	var parentSection string
	if targetLab != "" {
		found := false
		for _, e := range entries {
			if !e.IsDir() {
				continue
			}
			modID := e.Name()
			secDir := filepath.Join("challenges", modID, "sections")
			sections, err := os.ReadDir(secDir)
			if err != nil {
				continue
			}
			for _, sec := range sections {
				if !sec.IsDir() {
					continue
				}
				labsDir := filepath.Join(secDir, sec.Name(), "labs")
				labs, err := os.ReadDir(labsDir)
				if err != nil {
					continue
				}
				for _, l := range labs {
					if l.IsDir() && l.Name() == targetLab {
						parentModule = modID
						parentSection = sec.Name()
						found = true
						break
					}
				}
				if found {
					break
				}
			}
			if found {
				break
			}
		}
		if parentModule == "" {
			return fmt.Errorf("lab %q not found in local challenges", targetLab)
		}
	}

	count := 0
	for _, e := range entries {
		if !e.IsDir() {
			continue
		}
		moduleID := e.Name()

		if targetModule != "" && moduleID != targetModule {
			continue
		}
		if targetLab != "" && moduleID != parentModule {
			continue
		}

		yamlPath := filepath.Join("challenges", moduleID, "module.yaml")
		data, err := os.ReadFile(yamlPath)
		if err != nil {
			fmt.Fprintf(os.Stderr, "warn: skipping %s (no module.yaml): %v\n", moduleID, err)
			continue
		}

		if err := cache.SaveRaw(challengesDir, moduleID, data); err != nil {
			fmt.Fprintf(os.Stderr, "warn: failed to save %s: %v\n", moduleID, err)
			continue
		}

		syncLocalSections(moduleID, challengesDir, parentSection, targetLab)
		fmt.Printf("  ✓ %s\n", moduleID)
		count++
	}

	if count == 0 {
		return fmt.Errorf("no valid modules synced")
	}
	fmt.Printf("\nSynced %d local module(s) to %s\n", count, challengesDir)
	return nil
}

func syncLocalSections(moduleID, challengesDir, parentSection, targetLab string) {
	srcSectionsDir := filepath.Join("challenges", moduleID, "sections")
	dstSectionsDir := filepath.Join(challengesDir, moduleID, "sections")

	sections, err := os.ReadDir(srcSectionsDir)
	if err != nil {
		return
	}

	for _, sec := range sections {
		if !sec.IsDir() {
			continue
		}

		if targetLab != "" && sec.Name() != parentSection {
			continue
		}

		srcSecDir := filepath.Join(srcSectionsDir, sec.Name())
		dstSecDir := filepath.Join(dstSectionsDir, sec.Name())

		os.MkdirAll(dstSecDir, 0755)
		for _, fname := range []string{"section.yaml", "content.md"} {
			if data, err := os.ReadFile(filepath.Join(srcSecDir, fname)); err == nil {
				os.WriteFile(filepath.Join(dstSecDir, fname), data, 0644)
			}
		}

		// Sync labs inside this section.
		srcLabsDir := filepath.Join(srcSecDir, "labs")
		labs, err := os.ReadDir(srcLabsDir)
		if err != nil {
			continue
		}
		for _, l := range labs {
			if !l.IsDir() {
				continue
			}
			if targetLab != "" && l.Name() != targetLab {
				continue
			}

			syncLabFiles(moduleID, sec.Name(), l.Name(), challengesDir)
		}
	}
}

func syncLabFiles(moduleID, sectionID, labID, challengesDir string) {
	srcDir := filepath.Join("challenges", moduleID, "sections", sectionID, "labs", labID)
	dstDir := filepath.Join(challengesDir, moduleID, "sections", sectionID, "labs", labID)
	os.MkdirAll(dstDir, 0755)

	entries, err := os.ReadDir(srcDir)
	if err != nil {
		return
	}
	for _, e := range entries {
		if e.IsDir() {
			continue
		}
		fname := e.Name()
		if data, err := os.ReadFile(filepath.Join(srcDir, fname)); err == nil {
			info, _ := e.Info()
			os.WriteFile(filepath.Join(dstDir, fname), data, info.Mode())
		}
	}
}

func syncFromAPI(apiBaseURL, challengesDir, targetModule string) error {
	client := &http.Client{Timeout: 5 * time.Second}
	resp, err := client.Get(apiBaseURL + "/modules")
	if err != nil {
		return fmt.Errorf("API unreachable: %w", err)
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return fmt.Errorf("read response: %w", err)
	}

	if len(body) > 0 && body[0] == '<' {
		return fmt.Errorf("port %s is taken by another service (got HTML, not our API)", apiBaseURL)
	}

	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("API returned %d: %s", resp.StatusCode, strings.TrimSpace(string(body)))
	}

	var mr modulesResponse
	if err := json.Unmarshal(body, &mr); err != nil {
		return fmt.Errorf("API response not recognised: %w", err)
	}

	if len(mr.Modules) == 0 {
		fmt.Println("No modules returned from API.")
		return nil
	}

	count := 0
	for _, m := range mr.Modules {
		if targetModule != "" && m.ID != targetModule {
			continue
		}
		data, err := json.MarshalIndent(m, "", "  ")
		if err != nil {
			fmt.Fprintf(os.Stderr, "warn: failed to marshal %s: %v\n", m.ID, err)
			continue
		}
		if err := cache.SaveModuleJSON(challengesDir, m.ID, data); err != nil {
			fmt.Fprintf(os.Stderr, "warn: failed to save %s: %v\n", m.ID, err)
			continue
		}
		syncLocalSections(m.ID, challengesDir, "", "")
		fmt.Printf("  ✓ %s\n", m.ID)
		count++
	}

	fmt.Printf("\nSynced %d module(s) to %s\n", count, challengesDir)
	return nil
}
