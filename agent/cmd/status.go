// cmd/status.go
package cmd

import (
	"fmt"

	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/status"
)

func runStatus(_ []string) error {
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}
	return status.PrintSummary(cfg)
}
