package sync

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"

	"github.com/thelastdeploy/agent/internal/config"
)

func buildTestTarGz(t *testing.T, files map[string]string) []byte {
	t.Helper()
	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	tw := tar.NewWriter(gz)
	for name, body := range files {
		hdr := &tar.Header{
			Name: name,
			Mode: 0644,
			Size: int64(len(body)),
		}
		if err := tw.WriteHeader(hdr); err != nil {
			t.Fatalf("write tar header: %v", err)
		}
		if _, err := tw.Write([]byte(body)); err != nil {
			t.Fatalf("write tar body: %v", err)
		}
	}
	if err := tw.Close(); err != nil {
		t.Fatalf("close tar: %v", err)
	}
	if err := gz.Close(); err != nil {
		t.Fatalf("close gzip: %v", err)
	}
	return buf.Bytes()
}

func TestFromBundleAndETag(t *testing.T) {
	bundle := buildTestTarGz(t, map[string]string{
		"demo-mod/module.json": `{"id":"demo-mod","title":"Demo","topic":"docker","difficulty":"beginner"}`,
	})
	const testETag = `"etag-demo-1"`

	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("X-Organization-Slug") != "apex-univ" {
			t.Fatalf("expected X-Organization-Slug=apex-univ, got %q", r.Header.Get("X-Organization-Slug"))
		}
		if r.Header.Get("If-None-Match") == testETag {
			w.WriteHeader(http.StatusNotModified)
			return
		}
		w.Header().Set("ETag", testETag)
		_, _ = w.Write(bundle)
	}))
	defer srv.Close()

	tmpHome := t.TempDir()
	t.Setenv("HOME", tmpHome)

	cfg := &config.Config{
		APIBaseURL:    srv.URL,
		AuthToken:     "tok",
		ActiveOrg:     "apex-univ",
		DeviceKeyPath: filepath.Join(tmpHome, ".tld", "device.key"),
	}
	challengesDir := cfg.EffectiveChallengesDir()

	if err := FromBundle(cfg, challengesDir, "", ""); err != nil {
		t.Fatalf("first FromBundle failed: %v", err)
	}
	if _, err := os.Stat(filepath.Join(challengesDir, "demo-mod", "module.json")); err != nil {
		t.Fatalf("expected extracted module.json: %v", err)
	}

	// Second call should hit 304 Not Modified cleanly.
	if err := FromBundle(cfg, challengesDir, "", ""); err != nil {
		t.Fatalf("second FromBundle (304) failed: %v", err)
	}
}
