// agent/internal/sync/bundle.go
package sync

import (
	"archive/tar"
	"compress/gzip"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/queue"
)

// FromBundle downloads and extracts a workspace-scoped .tar.gz bundle from GET /cli/sync/bundle.
func FromBundle(cfg *config.Config, challengesDir, targetModule, targetLab string) error {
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

	client := api.NewClient(cfg, 60*time.Second)
	req, err := client.NewRequest(http.MethodGet, u.String(), nil)
	if err != nil {
		return err
	}

	orgSlug := cfg.ActiveOrgSlug()
	if isFullSync {
		if rawETag, err := os.ReadFile(etagPath); err == nil {
			if etag := strings.TrimSpace(string(rawETag)); etag != "" {
				if _, statErr := os.Stat(challengesDir); statErr == nil {
					req.Header.Set("If-None-Match", etag)
				}
			}
		}
	}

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

	destDir, err := prepareDestDir(cfg.WorkspaceDir(), challengesDir, isFullSync)
	if err != nil {
		return err
	}

	syncedMods, err := extractTar(gz, destDir)
	if err != nil {
		if isFullSync {
			_ = os.RemoveAll(destDir)
		}
		return err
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

func prepareDestDir(workspaceDir, challengesDir string, isFullSync bool) (string, error) {
	if isFullSync {
		if err := os.MkdirAll(workspaceDir, 0755); err != nil {
			return "", err
		}
		return os.MkdirTemp(workspaceDir, "challenges-tmp-*")
	}
	if err := os.MkdirAll(challengesDir, 0755); err != nil {
		return "", err
	}
	return challengesDir, nil
}

func extractTar(r io.Reader, destDir string) (map[string]struct{}, error) {
	syncedMods := make(map[string]struct{})
	tr := tar.NewReader(r)
	for {
		hdr, err := tr.Next()
		if err == io.EOF {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("read tar bundle: %w", err)
		}
		cleanName := filepath.Clean(hdr.Name)
		if cleanName == "." || strings.HasPrefix(cleanName, "..") || filepath.IsAbs(cleanName) {
			continue
		}
		targetPath := filepath.Join(destDir, cleanName)
		if hdr.Typeflag == tar.TypeDir {
			if err := os.MkdirAll(targetPath, 0755); err != nil {
				return nil, err
			}
			continue
		}
		if err := os.MkdirAll(filepath.Dir(targetPath), 0755); err != nil {
			return nil, err
		}
		mode := os.FileMode(0644)
		if hdr.Mode&0111 != 0 || strings.HasSuffix(cleanName, ".sh") {
			mode = 0755
		}
		f, err := os.OpenFile(targetPath, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, mode)
		if err != nil {
			return nil, err
		}
		if _, err := io.Copy(f, tr); err != nil {
			f.Close()
			return nil, err
		}
		f.Close()

		parts := strings.Split(cleanName, string(filepath.Separator))
		if len(parts) > 0 && parts[0] != "" {
			syncedMods[parts[0]] = struct{}{}
		}
	}
	return syncedMods, nil
}

// DrainQueue flushes any offline queued lab results to the backend API.
func DrainQueue(cfg *config.Config, tldDir string) bool {
	entries, err := queue.LoadAll(tldDir)
	client := api.NewClient(cfg, 10*time.Second)
	if err != nil || len(entries) == 0 {
		code, _, err := api.NewClient(cfg, 3*time.Second).GetJSON("/health", nil)
		return err == nil && code < 500
	}

	fmt.Printf("Flushing %d queued result(s) to API...\n", len(entries))
	reachable := false
	for _, entry := range entries {
		err, retry, _ := client.PostJSON("/results", entry)
		if err != nil {
			fmt.Fprintf(os.Stderr, "  ✗ %s (queued %s ago): %v\n",
				entry.LabID,
				time.Since(entry.QueuedAt).Round(time.Second),
				err,
			)
			if !retry {
				fmt.Fprintf(os.Stderr, "  (Deleting permanently due to server rejection)\n")
				_ = queue.Delete(tldDir, entry.LabID, entry.QueuedAt)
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

