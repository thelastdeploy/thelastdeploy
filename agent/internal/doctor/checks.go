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
	"github.com/thelastdeploy/agent/internal/ui"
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
	fmt.Printf("%s  %s\n\n", ui.HeaderTitle.Render("TLD Doctor"), ui.Muted.Render("Checking system readiness for TLD labs"))

	cfg, cfgErr := config.Load()

	var warnings, errs int

	printSection("System Requirements")
	w, e := printResults([]checkResult{
		checkDocker(),
		checkBash(),
		checkPython3(),
		checkKind(),
		checkKubectl(),
		checkDisk(),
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
	connResults = append(connResults, mirrorChecks(probe)...)
	connResults = append(connResults, checkRegistry("GHCR", "https://ghcr.io/v2/"), checkRegistry("Docker Hub", "https://registry-1.docker.io/v2/"))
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
			"Needed for Kubernetes labs (https://kind.sigs.k8s.io)")
	}
	return ok("kind", path)
}

func checkKubectl() checkResult {
	path, err := exec.LookPath("kubectl")
	if err != nil {
		return warn("kubectl", "not installed",
			"Needed for Kubernetes labs (https://kubernetes.io/docs/tasks/tools/)")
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
	return ok("Labs synced", fmt.Sprintf("%d modules, %d labs", moduleCount, labCount))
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
			"'tld update' requires GitHub access to check or download CLI releases.")
	}
	defer resp.Body.Close()
	return ok("GitHub", "reachable")
}

func printSection(title string) {
	fmt.Println(ui.HeaderTitle.Render(title))
}

func printResults(results []checkResult) (warnings, errs int) {
	labelWidth := 12
	for _, r := range results {
		if len(r.label) > labelWidth {
			labelWidth = len(r.label)
		}
	}

	for _, r := range results {
		var badge string
		switch r.status {
		case statusOK:
			badge = ui.Success.Render("[ok]  ")
		case statusWarning:
			badge = ui.Warning.Render("[warn]")
			warnings++
		case statusError:
			badge = ui.Danger.Render("[fail]")
			errs++
		}

		padding := labelWidth - len(r.label)
		fmt.Printf("  %s  %s%*s  %s\n",
			badge,
			ui.SectionHdr.Render(r.label),
			padding, "",
			ui.Muted.Render(r.detail),
		)
		if r.hint != "" {
			fmt.Printf("          %*s  %s\n",
				labelWidth, "",
				ui.Muted.Render("-> "+r.hint),
			)
		}
	}
	return warnings, errs
}

func printSummary(totalWarnings, totalErrors int) {
	fmt.Println(ui.Divider(54))

	if totalErrors == 0 && totalWarnings == 0 {
		fmt.Printf("%s\n\n", ui.Success.Render("[ok] All checks passed. Ready to run TLD labs."))
	} else {
		if totalErrors > 0 {
			fmt.Print(ui.Danger.Render(fmt.Sprintf("[fail] %d error(s)", totalErrors)))
			if totalWarnings > 0 {
				fmt.Print(" and " + ui.Warning.Render(fmt.Sprintf("[warn] %d warning(s)", totalWarnings)))
			}
		} else {
			fmt.Print(ui.Warning.Render(fmt.Sprintf("[warn] %d warning(s)", totalWarnings)))
		}
		fmt.Println(ui.Muted.Render(" found. Follow the hints above to fix them."))
		fmt.Println()
	}
}
