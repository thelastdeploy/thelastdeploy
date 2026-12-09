// cmd/publish.go
package cmd

import (
	"fmt"
	"os"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/builder"
	"github.com/thelastdeploy/agent/internal/config"
)

func runPublish(args []string) error {
	if os.Getenv("TLD_IN_CONTAINER") == "1" {
		fmt.Println("[info] Module publishing is managed on your host machine.")
		fmt.Println("   Please run 'tld publish' from your host terminal.")
		return nil
	}

	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}
	if cfg.AuthToken == "" {
		return fmt.Errorf("you must be logged in to publish. Run 'tld login' first")
	}

	ws, err := api.ResolveActiveWorkspace(cfg)
	if err != nil {
		return fmt.Errorf("resolve active workspace: %w", err)
	}
	if !api.HasPermission(ws, "content.publish") {
		return fmt.Errorf("permission denied: 'content.publish' is required in workspace '%s' to publish modules", ws.Slug)
	}

	if len(args) < 1 {
		return fmt.Errorf("missing module folder path. Usage: tld publish <folder-path>")
	}

	return builder.PublishModule(cfg, args[0])
}
