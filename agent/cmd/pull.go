// cmd/pull.go
package cmd

import (
	"fmt"
	"os"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/builder"
	"github.com/thelastdeploy/agent/internal/config"
)

func runPull(args []string) error {
	if os.Getenv("TLD_IN_CONTAINER") == "1" {
		fmt.Println("[info] Module pulling is managed on your host machine.")
		fmt.Println("   Please run 'tld pull' from your host terminal.")
		return nil
	}

	if len(args) < 1 {
		return fmt.Errorf("missing module ID. Usage: tld pull <module-id>")
	}

	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}
	if cfg.AuthToken == "" {
		return fmt.Errorf("you must be logged in to pull. Run 'tld login' first")
	}

	ws, err := api.ResolveActiveWorkspace(cfg)
	if err != nil {
		return fmt.Errorf("resolve active workspace: %w", err)
	}
	if ws.Type == "platform" || ws.IsPlatform || ws.Slug == "tld" {
		return fmt.Errorf("'tld pull' is not available in the platform workspace (%s). Switch to an organization workspace first", ws.Slug)
	}
	if !api.HasPermission(ws, "content.publish") {
		return fmt.Errorf("permission denied: 'content.publish' is required in workspace '%s' to pull modules", ws.Slug)
	}

	return builder.PullModule(cfg, args[0])
}
