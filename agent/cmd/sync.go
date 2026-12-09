// agent/cmd/sync.go
package cmd

import (
	"fmt"
	"path/filepath"
	"time"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/sync"
)

func runSync(args []string) error {
	var (
		syncAll      bool
		targetModule string
		targetLab    string
	)

	for i := 0; i < len(args); i++ {
		switch args[i] {
		case "--all", "-a":
			syncAll = true
		case "-m", "--module":
			if i+1 < len(args) {
				targetModule = args[i+1]
				i++
			}
		case "-l", "--lab":
			if i+1 < len(args) {
				targetLab = args[i+1]
				i++
			}
		default:
			if targetModule == "" && targetLab == "" {
				targetModule = args[i]
			}
		}
	}

	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}

	if !syncAll && targetModule == "" && targetLab == "" {
		syncAll = true
	}

	tldDir := filepath.Dir(cfg.DeviceKeyPath)
	sync.DrainQueue(cfg, tldDir)

	challengesDir := cfg.EffectiveChallengesDir()
	fmt.Printf("Syncing workspace '%s'...\n", cfg.ActiveOrgSlug())
	if err := sync.FromBundle(cfg, challengesDir, targetModule, targetLab); err != nil {
		return err
	}

	modules, _ := cache.ListModules(challengesDir)
	sync.PrePullModuleImages(modules)

	if cfg.AuthToken != "" {
		if ws, wsErr := api.ResolveActiveWorkspaceWithTimeout(cfg, 2*time.Second); wsErr == nil && ws != nil {
			orgType := ws.Type
			if ws.IsPlatform || orgType == "platform" {
				orgType = "platform"
			}
			if orgType != "" && cfg.ActiveOrgType != orgType {
				cfg.ActiveOrgType = orgType
				_ = config.Save(cfg)
			}
		}
	}
	return nil
}
