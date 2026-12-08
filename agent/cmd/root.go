// cmd/root.go
package cmd

import (
	"fmt"
	"os"
	"path/filepath"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
)

func Execute() {
	if len(os.Args) < 2 {
		printUsage()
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

	fmt.Println("\x1b[1;36m" + ` _________  ___       ________     
|\___   ___\\  \     |\   ___ \    
\|___ \  \_\ \  \    \ \  \_|\ \   
     \ \  \ \ \  \    \ \  \ \\ \  
      \ \  \ \ \  \____\ \  \_| \ \ 
       \ \__\ \ \_______\ \_______\
        \|__|  \|_______|\|_______|

    T H E   L A S T   D E P L O Y` + "\x1b[0m")
	showPublish := false
	showPull := false
	if cfg, err := config.Load(); err == nil && cfg.AuthToken != "" {
		if ws, err := api.ResolveActiveWorkspace(cfg); err == nil && api.HasPermission(ws, "content.publish") {
			showPublish = true
			if ws.Type != "platform" && !ws.IsPlatform && ws.Slug != "tld" {
				showPull = true
			}
		}
	}

	publishLine := ""
	if showPublish {
		publishLine = "  publish <folder-path> Publish a local module directory to the builder API\n"
	}
	pullLine := ""
	if showPull {
		pullLine = "  pull <module-id>      Pull an official verified curriculum module for local customization\n"
	}

	fmt.Printf(`The Last Deploy — local DevOps practice platform

Usage:
  %s <command> [args]

Commands:
  sync --all            Download all modules and labs
  sync -m <module-id>   Sync a specific module
  sync -l <lab-id>      Sync a specific lab
  start <lab-id>        Start a lab environment in disposable container
  attach                Re-enter active lab container shell
  stop                  Stop running lab and destroy environment
  check                 Run the validator inside container and report pass/fail
  status                Show auth, synced content, and active lab
  workspace             View active workspace and available organizations
  workspace switch <slug> Switch active workspace context
  update                Update CLI to latest release (--edge for bleeding edge)
  login                 Authenticate with The Last Deploy API
  logout                Remove saved credentials
%s%s  doctor                Check if your system is ready to run TLD labs
  version               Show CLI version information
  help                  Show this help message
`, binName, publishLine, pullLine)
}
