// cmd/list.go
package cmd

import (
	"fmt"

	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/curriculum"
)

func runList(args []string) error {
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}
	query := ""
	if len(args) > 0 {
		query = args[0]
	}
	return curriculum.PrintList(cfg, query)
}
