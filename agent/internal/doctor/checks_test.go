package doctor

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"runtime"
	"testing"

	"github.com/thelastdeploy/agent/internal/config"
)

func TestCheckDocker(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("fake Docker CLI uses a POSIX shell script")
	}
	tests := []struct {
		name   string
		script string
		status checkStatus
		detail string
	}{
		{name: "missing", status: statusError, detail: "not installed"},
		{name: "daemon stopped", script: "exit 1", status: statusWarning},
		{
			name: "daemon running with version",
			script: `case "$*" in
  info) exit 0 ;;
  'version --format {{.Client.Version}}') printf '  27.5.1\n' ;;
  *) exit 1 ;;
esac`,
			status: statusOK, detail: "running (v27.5.1)",
		},
		{
			name: "daemon running without version", script: `[ "$*" = "info" ]`,
			status: statusOK, detail: "running",
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			binDir := t.TempDir()
			t.Setenv("PATH", binDir)
			detail := tt.detail
			if tt.script != "" {
				dockerPath := writeFakeTool(t, binDir, "docker", tt.script)
				if tt.status == statusWarning {
					detail = "installed (" + dockerPath + ") but daemon is not running"
				}
			}
			assertCheck(t, checkDocker(), "Docker", tt.status, detail)
		})
	}
}

func TestCheckTools(t *testing.T) {
	if runtime.GOOS == "windows" {
		t.Skip("fake tools use POSIX shell scripts")
	}
	tests := []struct {
		name          string
		check         func() checkResult
		missingStatus checkStatus
		missingDetail string
		script        string
		versionSuffix string
	}{
		{"bash", checkBash, statusError, "not found in PATH", "exit 0", ""},
		{"python3", checkPython3, statusWarning, "not installed",
			`[ "$*" = "--version" ] || exit 1; printf 'Python 3.12.1\n'`, " (3.12.1)"},
		{"kind", checkKind, statusWarning, "not installed", "exit 0", ""},
		{"kubectl", checkKubectl, statusWarning, "not installed", "exit 0", ""},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			binDir := t.TempDir()
			t.Setenv("PATH", binDir)
			assertCheck(t, tt.check(), tt.name, tt.missingStatus, tt.missingDetail)

			path := writeFakeTool(t, binDir, tt.name, tt.script)
			assertCheck(t, tt.check(), tt.name, statusOK, path+tt.versionSuffix)
		})
	}
}

func TestCheckConfig(t *testing.T) {
	dir := t.TempDir()
	t.Setenv("TLD_DIR", dir)
	assertCheck(t, checkConfig(), "Config file", statusWarning, "not found (will be created on next run)")

	if _, err := config.Load(); err != nil {
		t.Fatal(err)
	}
	assertCheck(t, checkConfig(), "Config file", statusOK, filepath.Join(dir, "config.yaml"))
}

func TestCheckLabsSynced(t *testing.T) {
	t.Setenv("TLD_DIR", t.TempDir())
	cfg, err := config.Load()
	if err != nil {
		t.Fatal(err)
	}
	assertCheck(t, checkLabsSynced(cfg), "Labs synced", statusWarning, "no content downloaded yet")

	labDir := filepath.Join(cfg.EffectiveChallengesDir(), "module-1", "sections", "section-1", "labs", "lab-1")
	if err := os.MkdirAll(labDir, 0700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(labDir, "lab.json"), []byte(`{"id":"lab-1"}`), 0600); err != nil {
		t.Fatal(err)
	}
	assertCheck(t, checkLabsSynced(cfg), "Labs synced", statusOK, "1 modules, 1 labs")
}

func TestCheckAuth(t *testing.T) {
	cfg := &config.Config{}
	assertCheck(t, checkAuth(cfg), "Auth", statusWarning, "not logged in — completed labs won't earn XP")

	cfg.AuthToken = "test-token"
	assertCheck(t, checkAuth(cfg), "Auth", statusOK, "logged in")
}

func TestCheckAPI(t *testing.T) {
	tests := []struct {
		name       string
		statusCode int
		status     checkStatus
		detail     string
	}{
		{name: "healthy", statusCode: http.StatusOK, status: statusOK},
		{name: "server error", statusCode: http.StatusServiceUnavailable, status: statusWarning, detail: "returned HTTP 503"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if r.Method != http.MethodGet || r.URL.RequestURI() != "/health" {
					t.Errorf("request = %s %s, want GET /health", r.Method, r.URL.RequestURI())
					w.WriteHeader(http.StatusNotFound)
					return
				}
				w.WriteHeader(tt.statusCode)
			}))
			t.Cleanup(server.Close)
			detail := tt.detail
			if tt.status == statusOK {
				detail = "reachable (" + server.URL + ")"
			}
			assertCheck(t, checkAPI(server.URL), "TLD API", tt.status, detail)
		})
	}
	t.Run("invalid URL is unreachable", func(t *testing.T) {
		const url = "://invalid"
		assertCheck(t, checkAPI(url), "TLD API", statusWarning, "unreachable ("+url+")")
	})
}

func assertCheck(t *testing.T, got checkResult, label string, status checkStatus, detail string) {
	t.Helper()
	if got.label != label || got.status != status || got.detail != detail {
		t.Errorf("check = %+v, want label %q, status %v, detail %q", got, label, status, detail)
	}
	if status != statusOK && got.hint == "" {
		t.Error("expected a remediation hint")
	}
}

func writeFakeTool(t *testing.T, dir, name, script string) string {
	t.Helper()
	path := filepath.Join(dir, name)
	if err := os.WriteFile(path, []byte("#!/bin/sh\n"+script+"\n"), 0700); err != nil {
		t.Fatal(err)
	}
	return path
}
