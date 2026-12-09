// cmd/root.go
package cmd

import (
	"fmt"
	"os"
	"path/filepath"
	"time"

	"golang.org/x/term"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/tui"
	"github.com/thelastdeploy/agent/internal/ui"
)

func Execute() {
	if len(os.Args) < 2 {
		if os.Getenv("TLD_IN_CONTAINER") == "1" ||
			!term.IsTerminal(int(os.Stdin.Fd())) ||
			!term.IsTerminal(int(os.Stdout.Fd())) {
			printUsage()
			os.Exit(0)
		}
		if err := runTUI(); err != nil {
			fmt.Fprintln(os.Stderr, "tui:", err)
			os.Exit(1)
		}
		os.Exit(0)
	}

	switch os.Args[1] {
	case "sync":
		if err := runSync(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "sync:", err)
			os.Exit(1)
		}
	case "start":
		if err := runStart(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "start:", err)
			os.Exit(1)
		}
	case "attach":
		if err := runAttach(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "attach:", err)
			os.Exit(1)
		}
	case "stop":
		if err := runStop(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "stop:", err)
			os.Exit(1)
		}
	case "check":
		if err := runCheck(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "check:", err)
			os.Exit(1)
		}
	case "status":
		if err := runStatus(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "status:", err)
			os.Exit(1)
		}
	case "list":
		if err := runList(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "list:", err)
			os.Exit(1)
		}
	case "tui":
		if err := runTUI(); err != nil {
			fmt.Fprintln(os.Stderr, "tui:", err)
			os.Exit(1)
		}
	case "workspace", "workspaces":
		if err := runWorkspace(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "workspace:", err)
			os.Exit(1)
		}
	case "login":
		if err := runLogin(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "login:", err)
			os.Exit(1)
		}
	case "logout":
		if err := runLogout(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "logout:", err)
			os.Exit(1)
		}
	case "publish":
		if err := runPublish(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "publish:", err)
			os.Exit(1)
		}
	case "pull":
		if err := runPull(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "pull:", err)
			os.Exit(1)
		}
	case "doctor":
		if err := runDoctor(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "doctor:", err)
			os.Exit(1)
		}
	case "update":
		if err := runUpdate(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "update:", err)
			os.Exit(1)
		}
	case "version", "-v", "--version":
		if err := runVersion(os.Args[2:]); err != nil {
			fmt.Fprintln(os.Stderr, "version:", err)
			os.Exit(1)
		}
	case "help", "--help", "-h":
		printUsage()
	default:
		fmt.Fprintf(os.Stderr, "unknown command: %s\n", os.Args[1])
		printUsage()
		os.Exit(1)
	}
}

func printUsage() {
	binName := filepath.Base(os.Args[0])
	if binName == "" {
		binName = "tld"
	}

	banner := ` _________  ___       ________     
|\___   ___\\  \     |\   ___ \    
\|___ \  \_\ \  \    \ \  \_|\ \   
     \ \  \ \ \  \    \ \  \ \\ \  
      \ \  \ \ \  \____\ \  \_| \ \ 
       \ \__\ \ \_______\ \_______\
        \|__|  \|_______|\|_______|

    T H E   L A S T   D E P L O Y`
	fmt.Println(ui.HeaderTitle.Render(banner))
	showPublish := false
	showPull := false
	if cfg, err := config.Load(); err == nil && cfg.AuthToken != "" {
		if ws, err := api.ResolveActiveWorkspaceWithTimeout(cfg, 800*time.Millisecond); err == nil && api.HasPermission(ws, "content.publish") {
			showPublish = true
			if ws.Type != "platform" && !ws.IsPlatform && ws.Slug != "tld" {
				showPull = true
			}
		}
	}

	type cmdHelp struct {
		cmd  string
		desc string
	}
	cmds := []cmdHelp{
		{"tui", "Launch interactive terminal UI (default when run with no args)"},
		{"sync --all", "Download all modules and labs"},
		{"sync -m <module-id>", "Sync a specific module"},
		{"sync -l <lab-id>", "Sync a specific lab"},
		{"start <lab-id>", "Start a lab environment in disposable container"},
		{"attach", "Re-enter active lab container shell"},
		{"stop", "Stop running lab and destroy environment"},
		{"check", "Run the validator inside container and report pass/fail"},
		{"status", "Show compact auth, active lab, and synced summary"},
		{"list [track|module]", "List synced tracks, modules in a track, or labs in a module"},
		{"workspace", "View active workspace and available organizations"},
		{"workspace switch <slug>", "Switch active workspace context"},
		{"update", "Update CLI to latest release (--edge for bleeding edge)"},
		{"login", "Authenticate with The Last Deploy API"},
		{"logout", "Remove saved credentials"},
	}
	if showPublish {
		cmds = append(cmds, cmdHelp{"publish <folder-path>", "Publish a local module directory to the builder API"})
	}
	if showPull {
		cmds = append(cmds, cmdHelp{"pull <module-id>", "Pull an official verified curriculum module for local customization"})
	}
	cmds = append(cmds,
		cmdHelp{"doctor", "Check if your system is ready to run TLD labs"},
		cmdHelp{"version", "Show CLI version information"},
		cmdHelp{"help", "Show this help message"},
	)

	fmt.Println(ui.Muted.Render("The Last Deploy — local DevOps practice platform"))
	fmt.Println()
	fmt.Println(ui.SectionHdr.Render("Usage:"))
	fmt.Printf("  %s %s\n\n", ui.Accent.Render(binName), ui.Muted.Render("<command> [args]"))
	fmt.Println(ui.SectionHdr.Render("Commands:"))
	for _, c := range cmds {
		fmt.Printf("  %s %s\n", ui.Accent.Render(fmt.Sprintf("%-26s", c.cmd)), ui.Muted.Render(c.desc))
	}
	fmt.Println()
}

func runTUI() error {
	return tui.Run(tui.Handlers{
		Start:   func(labID string) error { return runStart([]string{labID}) },
		Attach:  func() error { return runAttach(nil) },
		Stop:    func() error { return runStop(nil) },
		Check:   func() error { return runCheck(nil) },
		Sync:    func() error { return runSync(nil) },
		Doctor:  func() error { return runDoctor(nil) },
		Status:  func() error { return runStatus(nil) },
		Login:   func() error { return runLogin(nil) },
		Logout:  func() error { return runLogout(nil) },
		Version: func() error { return runVersion(nil) },
	})
}
