package validator

import (
	"context"
	"crypto/sha256"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	goruntime "runtime"
	"strings"
	"testing"

	"github.com/thelastdeploy/agent/internal/runtime"
)

type fakeEngine struct {
	runtime.Engine
	calls   [][]string
	result  runtime.ExecResult
	execErr error
	copyErr error
}

func (e *fakeEngine) Exec(_ context.Context, id string, cmd []string) (runtime.ExecResult, error) {
	e.calls = append(e.calls, append([]string{"exec", id}, cmd...))
	if cmd[0] == "/bin/bash" {
		return e.result, e.execErr
	}
	return runtime.ExecResult{}, nil
}

func (e *fakeEngine) CopyFileToInstance(_ context.Context, id, src, dst string) error {
	e.calls = append(e.calls, []string{"copy", id, src, dst})
	return e.copyErr
}

func TestRunContainerized(t *testing.T) {
	copyErr := errors.New("copy failed")
	execErr := errors.New("exec failed")
	tests := []struct {
		name        string
		extension   string
		interpreter string
		result      runtime.ExecResult
		copyErr     error
		execErr     error
		missing     bool
		wantError   string
		wantPassed  bool
		wantOutput  string
	}{
		{
			name: "success prefers stdout", extension: ".sh", interpreter: "/bin/bash",
			result:     runtime.ExecResult{Stdout: "  passed\n", Stderr: "warning\n"},
			wantPassed: true, wantOutput: "  passed\n",
		},
		{
			name: "nonzero falls back to stderr", extension: ".py", interpreter: "python3",
			result:     runtime.ExecResult{ExitCode: 7, Stderr: "failed\n"},
			wantOutput: "failed\n",
		},
		{
			name: "copy error stops setup", extension: ".sh",
			copyErr: copyErr, wantError: "copy validator to container",
		},
		{
			name: "exec error propagates", extension: ".sh", interpreter: "/bin/bash",
			execErr: execErr, wantError: "container validation execution error",
		},
		{
			name: "missing script skips runtime", extension: ".sh", missing: true,
			wantError: "validator script not found",
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			const script = "# validator fixture"
			dir := t.TempDir()
			scriptPath := filepath.Join(dir, "validator"+tt.extension)
			keyPath := writeTestKey(t, dir)
			var wantCalls [][]string
			if !tt.missing {
				writeTestFile(t, scriptPath, script)
				target := "/tld/validator" + tt.extension
				wantCalls = [][]string{
					{"exec", "instance-1", "mkdir", "-p", "/tld"},
					{"copy", "instance-1", scriptPath, target},
				}
				if tt.copyErr == nil {
					wantCalls = append(wantCalls,
						[]string{"exec", "instance-1", "chmod", "+x", target},
						[]string{"exec", "instance-1", "/bin/bash", "-c", "export XDG_RUNTIME_DIR=/run/user/0; " + tt.interpreter + " " + target},
					)
				}
			}
			engine := &fakeEngine{result: tt.result, execErr: tt.execErr, copyErr: tt.copyErr}
			got, err := RunContainerized(t.Context(), engine, "instance-1", "lab-1", "section-1", scriptPath, keyPath)
			if !reflect.DeepEqual(engine.calls, wantCalls) {
				t.Errorf("runtime calls = %q, want %q", engine.calls, wantCalls)
			}
			if tt.wantError != "" {
				if got != nil || err == nil || !strings.Contains(err.Error(), tt.wantError) {
					t.Fatalf("RunContainerized() = (%+v, %v), want nil result and error containing %q", got, err, tt.wantError)
				}
				if tt.copyErr != nil && !errors.Is(err, tt.copyErr) {
					t.Errorf("error = %v, want wrapped copy error", err)
				}
				if tt.execErr != nil && !errors.Is(err, tt.execErr) {
					t.Errorf("error = %v, want wrapped exec error", err)
				}
				return
			}
			if err != nil {
				t.Fatal(err)
			}
			assertSignedResult(t, got, keyPath, tt.wantPassed, tt.wantOutput, script)
		})
	}
}

func TestRun(t *testing.T) {
	tests := []struct {
		name       string
		extension  string
		script     string
		wantPassed bool
		wantOutput string
	}{
		{
			name: "success uses script directory and default runtime dir", extension: ".sh",
			script:     "[[ -f validator.sh ]] || exit 99\nprintf '  %s\\n' \"$XDG_RUNTIME_DIR\"",
			wantPassed: true, wantOutput: "/run/user/0",
		},
		{
			name: "nonzero combines and trims output", extension: ".sh",
			script:     "printf '  checking\\n'\nprintf 'failed  \\n' >&2\nexit 7",
			wantOutput: "checking\nfailed",
		},
		{
			name: "missing interpreter returns signed failure", extension: ".py",
			script: "print('never runs')",
		},
		{name: "missing script returns error", extension: ".sh"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if goruntime.GOOS == "windows" && tt.extension == ".sh" && tt.script != "" {
				t.Skip("local shell validators require /bin/bash")
			}
			dir := t.TempDir()
			t.Setenv("PATH", dir)
			t.Setenv("BASH_ENV", "")
			t.Setenv("XDG_RUNTIME_DIR", "")
			scriptPath := filepath.Join(dir, "validator"+tt.extension)
			keyPath := writeTestKey(t, dir)
			if tt.script != "" {
				writeTestFile(t, scriptPath, tt.script)
			}
			got, err := Run("lab-1", "section-1", scriptPath, keyPath)
			if tt.script == "" {
				if got != nil || err == nil || !strings.Contains(err.Error(), "validator script not found") {
					t.Fatalf("Run() = (%+v, %v), want nil result and missing-script error", got, err)
				}
				return
			}
			if err != nil {
				t.Fatal(err)
			}
			assertSignedResult(t, got, keyPath, tt.wantPassed, tt.wantOutput, tt.script)
		})
	}
}

func TestSha256SumNormalizesScript(t *testing.T) {
	const normalized = "#!/bin/bash\nexit 0"
	want := fmt.Sprintf("%x", sha256.Sum256([]byte(normalized)))
	path := filepath.Join(t.TempDir(), "validator.sh")
	writeTestFile(t, path, "#!/bin/bash\r\nexit 0\r\n \t\r\n")
	got, err := Sha256Sum(path)
	if err != nil || got != want {
		t.Fatalf("Sha256Sum() = (%q, %v), want (%q, nil)", got, err, want)
	}
}

func assertSignedResult(t *testing.T, got *Result, keyPath string, passed bool, output, script string) {
	t.Helper()
	if got == nil {
		t.Fatal("expected a result")
	}
	wantHash := fmt.Sprintf("%x", sha256.Sum256([]byte(script)))
	if got.LabID != "lab-1" || got.SectionID != "section-1" || got.Passed != passed ||
		got.Output != output || got.ValidatorHash != wantHash || got.RanAt.IsZero() {
		t.Errorf("result = %+v, want lab-1/section-1, passed=%t, output=%q, hash=%s and a timestamp", got, passed, output, wantHash)
	}
	if valid, err := Verify(got, keyPath); err != nil || !valid {
		t.Fatalf("Verify(result) = (%t, %v), want (true, nil)", valid, err)
	}
	changed := *got
	changed.Passed = !got.Passed
	if valid, err := Verify(&changed, keyPath); err != nil || valid {
		t.Errorf("Verify(changed result) = (%t, %v), want (false, nil)", valid, err)
	}
}

func writeTestKey(t *testing.T, dir string) string {
	t.Helper()
	path := filepath.Join(dir, "device.key")
	writeTestFile(t, path, strings.Repeat("ab", 32))
	return path
}

func writeTestFile(t *testing.T, path, content string) {
	t.Helper()
	if err := os.WriteFile(path, []byte(content), 0600); err != nil {
		t.Fatal(err)
	}
}
