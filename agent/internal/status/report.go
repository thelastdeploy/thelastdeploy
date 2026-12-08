package status

import (
	"fmt"
	"net/http"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/lab"
	"github.com/thelastdeploy/agent/internal/localserver"
	"github.com/thelastdeploy/agent/internal/queue"
	"github.com/thelastdeploy/agent/internal/ui"
)

// PrintSummary renders the compact CLI status report for the current config and workspace.
func PrintSummary(cfg *config.Config) error {
	tldDir := filepath.Dir(cfg.DeviceKeyPath)

	fmt.Println()
	if config.IsDevEnv(cfg) {
		fmt.Printf("%s  %s (%s)\n", ui.HeaderTitle.Render("● Environment"), ui.Warning.Render("LOCAL DEV"), cfg.APIBaseURL)
	} else {
		fmt.Printf("%s  %s (%s)\n", ui.HeaderTitle.Render("● Environment"), ui.Success.Render("PRODUCTION"), cfg.APIBaseURL)
	}
	fmt.Printf("  %-14s %s\n", ui.Muted.Render("Config dir:"), tldDir)

	printAuthSection(cfg)
	printActiveLabSection()
	printSyncedSummary(cfg)

	if pending := queue.Count(tldDir); pending > 0 {
		fmt.Printf("\n%s %d pending result(s) %s\n", ui.Warning.Render("● Queue:"), pending, ui.Muted.Render("(run 'tld sync' to submit)"))
	}

	fmt.Println()
	return nil
}

func printAuthSection(cfg *config.Config) {
	fmt.Println()
	fmt.Println(ui.SectionHdr.Render("● Auth & Workspace"))
	if cfg.AuthToken == "" {
		fmt.Printf("  %s  %s\n", ui.Warning.Render("Not logged in"), ui.Muted.Render("(run 'tld login' to earn XP)"))
		return
	}

	username := fetchUsername(cfg)
	if username == "" {
		username = cfg.Username
	}
	if username != "" && cfg.Username != username {
		cfg.Username = username
		_ = config.Save(cfg)
	}
	activeOrg := cfg.ActiveOrg
	if activeOrg == "" || activeOrg == "tld" {
		activeOrg = "Personal (tld)"
	}
	fmt.Printf("  %-14s %s\n", ui.Muted.Render("User:"), username)
	fmt.Printf("  %-14s %s\n", ui.Muted.Render("Workspace:"), activeOrg)
}

func printActiveLabSection() {
	fmt.Println()
	fmt.Println(ui.SectionHdr.Render("● Active Lab"))
	session, err := lab.ReadSession()
	if err != nil {
		fmt.Printf("  %s\n", ui.Muted.Render("None — run 'tld' or 'tld start <lab-id>' to begin."))
		return
	}

	elapsed := time.Since(session.StartedAt).Round(time.Second)
	apiState := "not running"
	if localserver.IsRunning() {
		apiState = "http://127.0.0.1:7842 (ok)"
	}
	fmt.Printf("  %-14s %s %s\n", ui.Muted.Render("Lab:"), ui.Success.Render(session.LabID), ui.Muted.Render("("+session.ModuleID+")"))
	fmt.Printf("  %-14s %s  %s\n", ui.Muted.Render("Elapsed:"), elapsed, ui.Muted.Render("API: "+apiState))
	if session.ContainerID != "" && len(session.ContainerID) >= 12 {
		fmt.Printf("  %-14s %s  %s\n", ui.Muted.Render("Container:"), session.ContainerID[:12], ui.Muted.Render("["+session.EnvironmentProfile+"]"))
	}
	fmt.Printf("  %-14s %s\n", ui.Muted.Render("Actions:"), ui.Accent.Render("tld attach")+" · "+ui.Accent.Render("tld check")+" · "+ui.Accent.Render("tld stop"))
}

func printSyncedSummary(cfg *config.Config) {
	fmt.Println()
	fmt.Println(ui.SectionHdr.Render("● Synced Content"))
	tracks, _ := cache.LoadTracks(cfg.EffectiveChallengesDir())
	totalMods, totalLabs := 0, 0
	parts := make([]string, 0, len(tracks))
	for _, t := range tracks {
		totalMods += len(t.Modules)
		totalLabs += t.TotalLabs
		parts = append(parts, fmt.Sprintf("%s (%d)", t.Name, len(t.Modules)))
	}
	fmt.Printf("  %-14s %s, %s\n", ui.Muted.Render("Total:"), ui.Plural(totalMods, "module", "modules"), ui.Plural(totalLabs, "lab", "labs"))
	if len(parts) > 0 {
		fmt.Printf("  %-14s %s\n", ui.Muted.Render("Tracks:"), strings.Join(parts, " · "))
		fmt.Printf("  %-14s %s\n", ui.Muted.Render("Browse:"), ui.Accent.Render("tld list [track|module-id]")+" or "+ui.Accent.Render("tld"))
	}
}

func fetchUsername(cfg *config.Config) string {
	client := api.NewClient(cfg, 4*time.Second)
	var me struct {
		Username string `json:"username"`
	}
	status, _, err := client.GetJSON("/me", &me)
	if err != nil || status != http.StatusOK {
		return ""
	}
	return me.Username
}

