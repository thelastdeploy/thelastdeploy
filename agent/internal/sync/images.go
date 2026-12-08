// agent/internal/sync/images.go
package sync

import (
	"context"
	"time"

	"github.com/thelastdeploy/agent/internal/environment"
	"github.com/thelastdeploy/agent/internal/runtime/docker"
)

// PrePullModuleImages asynchronously pre-pulls Docker images for the synced modules.
func PrePullModuleImages(moduleIDs []string) {
	if len(moduleIDs) == 0 {
		return
	}
	go func() {
		eng := docker.New()
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Minute)
		defer cancel()
		if err := eng.IsAvailable(ctx); err != nil {
			return
		}
		for _, img := range environment.GetProfilesForModules(moduleIDs) {
			_ = eng.PullQuiet(ctx, img)
		}
	}()
}
