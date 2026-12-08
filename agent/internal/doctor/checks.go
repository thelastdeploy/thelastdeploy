package doctor

import (
	"fmt"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
)

const (
	colorReset  = "\x1b[0m"
	colorGreen  = "\x1b[32m"
	colorYellow = "\x1b[33m"
	colorRed    = "\x1b[31m"
	colorBold   = "\x1b[1m"
	colorDim    = "\x1b[2m"
	colorCyan   = "\x1b[36m"
)

type checkStatus int

const (
	statusOK checkStatus = iota
	statusWarning
	statusError
)

type checkResult struct {
	label  string
	status checkStatus
	detail string
	hint   string
}

func ok(label, detail string) checkResult {
	return checkResult{label: label, status: statusOK, detail: detail}
}

func warn(label, detail, hint string) checkResult {
	return checkResult{label: label, status: statusWarning, detail: detail, hint: hint}
}

func fail(label, detail, hint string) checkResult {
	return checkResult{label: label, status: statusError, detail: detail, hint: hint}
}

// RunAll executes all system, TLD setup, and connectivity checks and prints the report.
func RunAll() error {
	fmt.Println()
	fmt.Printf("%s%s tld doctor%s\n", colorBold, colorCyan, colorReset)
	fmt.Printf("%sChecking if your system is ready to run TLD labs...%s\n\n", colorDim, colorReset)

	cfg, cfgErr := config.Load()

	var warnings, errs int

	printSection("System Requirements")
	w, e := printResults([]checkResult{
		checkDocker(),
		checkBash(),
		checkPython3(),
		checkKind(),
		checkKubectl(),
	})
	warnings += w
	errs += e

	fmt.Println()
	printSection("TLD Setup")
	var setupResults []checkResult
	if cfgErr != nil {
		setupResults = []checkResult{
			fail("Config file", "could not load ~/.tld/config.yaml",
				"Try reinstalling tld or run any tld command to regenerate it."),
		}
	} else {
		setupResults = []checkResult{
			checkConfig(),
			checkLabsSynced(cfg),
			checkAuth(cfg),
		}
	}
	w, e = printResults(setupResults)
	warnings += w
	errs += e

	fmt.Println()
	printSection("Connectivity")
	var connResults []checkResult
	if cfg != nil {
		connResults = []checkResult{
			checkAPI(cfg.APIBaseURL),
			checkGitHub(),
		}
	} else {
		connResults = []checkResult{
			warn("TLD API", "skipped (config unavailable)", ""),
			warn("GitHub", "skipped (config unavailable)", ""),
		}
	}
	w, e = printResults(connResults)
	warnings += w
	errs += e

	fmt.Println()
	printSummary(warnings, errs)
	return nil
}

func checkDocker() checkResult {
	path, err := exec.LookPath("docker")
	if err != nil {
		return fail("Docker", "not installed",
			"Install Docker Desktop: https://docs.docker.com/get-docker/")
	}
	if err := exec.Command("docker", "info").Run(); err != nil {
		return warn("Docker", fmt.Sprintf("installed (%s) but daemon is not running", path),
			"Start Docker Desktop before running docker-type labs.")
	}
	return ok("Docker", fmt.Sprintf("running%s", dockerVersion()))
}

func dockerVersion() string {
	out, err := exec.Command("docker", "version", "--format", "{{.Client.Version}}").Output()
	if err != nil || len(out) == 0 {
		return ""
	}
	v := strings.TrimSpace(string(out))
	if v == "" {
		return ""
	}
	return fmt.Sprintf(" (v%s)", v)
}

func checkBash() checkResult {
	path, err := exec.LookPath("bash")
	if err != nil {
		return fail("bash", "not found in PATH",
			"bash is required to run shell validators. Install it via your package manager.")
	}
	return ok("bash", path)
}

func checkPython3() checkResult {
	path, err := exec.LookPath("python3")
	if err != nil {
		return warn("python3", "not installed",
			"Python labs won't work. Install Python 3: https://www.python.org/downloads/")
	}
	return ok("python3", fmt.Sprintf("%s%s", path, pythonVersion()))
}

func pythonVersion() string {
	out, err := exec.Command("python3", "--version").Output()
	if err != nil {
		return ""
	}
	v := strings.TrimSpace(string(out))
	if strings.HasPrefix(v, "Python ") {
		return fmt.Sprintf(" (%s)", strings.TrimPrefix(v, "Python "))
	}
	return ""
}

func checkKind() checkResult {
	path, err := exec.LookPath("kind")
	if err != nil {
		return warn("kind", "not installed",
			"Kubernetes labs won't work. Install: brew install kind  or  https://kind.sigs.k8s.io")
	}
	return ok("kind", path)
}

func checkKubectl() checkResult {
	path, err := exec.LookPath("kubectl")
	if err != nil {
		return warn("kubectl", "not installed",
			"Needed to interact with Kubernetes labs. Install: https://kubernetes.io/docs/tasks/tools/")
	}
	return ok("kubectl", path)
}

func checkConfig() checkResult {
	tldDir, err := config.TLDDir()
	if err != nil {
		return fail("Config file", "could not resolve ~/.tld directory", "")
	}
	cfgPath := filepath.Join(tldDir, "config.yaml")
	if _, err := os.Stat(cfgPath); os.IsNotExist(err) {
		return warn("Config file", "not found (will be created on next run)",
			"Run any tld command to generate it.")
	}
	return ok("Config file", cfgPath)
}

func checkLabsSynced(cfg *config.Config) checkResult {
	moduleCount, labCount := cache.CountAll(cfg.EffectiveChallengesDir())
	if moduleCount == 0 {
		return warn("Labs synced", "no content downloaded yet",
			"Run: tld sync --all")
	}
	return ok("Labs synced", fmt.Sprintf("%d module(s), %d lab(s)", moduleCount, labCount))
}

func checkAuth(cfg *config.Config) checkResult {
	if cfg.AuthToken == "" {
		return warn("Auth", "not logged in — completed labs won't earn XP",
			"Run: tld login")
	}
	return ok("Auth", "logged in")
}

func checkAPI(apiBaseURL string) checkResult {
	client := &http.Client{Timeout: 5 * time.Second}
	resp, err := client.Get(apiBaseURL + "/health")
	if err != nil {
		return warn("TLD API", fmt.Sprintf("unreachable (%s)", apiBaseURL),
			"Results will be queued offline and submitted next time you sync.")
	}
	defer resp.Body.Close()
	if resp.StatusCode >= 500 {
		return warn("TLD API", fmt.Sprintf("returned HTTP %d", resp.StatusCode),
			"The API may be temporarily down. Results will be queued.")
	}
	return ok("TLD API", fmt.Sprintf("reachable (%s)", apiBaseURL))
}

func checkGitHub() checkResult {
	client := &http.Client{Timeout: 5 * time.Second}
	resp, err := client.Get("https://github.com")
	if err != nil {
		return warn("GitHub", "unreachable",
			"'tld sync' will fall back to the API if GitHub is unavailable.")
	}
	defer resp.Body.Close()
	return ok("GitHub", "reachable")
}

func printSection(title string) {
	fmt.Printf("%s%s%s\n", colorBold, title, colorReset)
}

func printResults(results []checkResult) (warnings, errs int) {
	labelWidth := 12
	for _, r := range results {
		if len(r.label) > labelWidth {
			labelWidth = len(r.label)
		}
	}

	for _, r := range results {
		var icon, color string
		switch r.status {
		case statusOK:
			icon = "✅"
			color = colorGreen
		case statusWarning:
			icon = "⚠️ "
			color = colorYellow
			warnings++
		case statusError:
			icon = "❌"
			color = colorRed
			errs++
		}

		padding := labelWidth - len(r.label)
		fmt.Printf("  %s  %s%s%s%*s  %s%s%s\n",
			icon,
			color, r.label, colorReset,
			padding, "",
			colorDim, r.detail, colorReset,
		)
		if r.hint != "" {
			fmt.Printf("         %*s  %s→ %s%s\n",
				labelWidth, "",
				colorDim, r.hint, colorReset,
			)
		}
	}
	return warnings, errs
}

func printSummary(totalWarnings, totalErrors int) {
	fmt.Println(colorDim + "──────────────────────────────────────────────────────" + colorReset)

	if totalErrors == 0 && totalWarnings == 0 {
		fmt.Printf("%s✅  All checks passed. You're ready to run TLD labs!%s\n\n", colorGreen, colorReset)
	} else {
		if totalErrors > 0 {
			fmt.Printf("%s❌  %d error(s)%s", colorRed, totalErrors, colorReset)
			if totalWarnings > 0 {
				fmt.Printf(" and %s⚠️  %d warning(s)%s", colorYellow, totalWarnings, colorReset)
			}
		} else {
			fmt.Printf("%s⚠️  %d warning(s)%s", colorYellow, totalWarnings, colorReset)
		}
		fmt.Println(" found. Follow the hints above to fix them.")
		fmt.Println()
	}
}

