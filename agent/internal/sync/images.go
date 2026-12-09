// agent/internal/sync/images.go
package sync

import (
	"context"
	"time"

	"github.com/thelastdeploy/agent/internal/environment"
	"github.com/thelastdeploy/agent/internal/runtime/docker"
)

// PrePullModuleImages quietly pre-pulls Docker images for the synced modules
// with a bounded wait so cached/fast pulls finish before the CLI exits.
func PrePullModuleImages(moduleIDs []string) {
	if len(moduleIDs) == 0 {
		return
	}
	done := make(chan struct{})
	go func() {
		defer close(done)
		eng := docker.New()
		ctx, cancel := context.WithTimeout(context.Background(), 2*time.Minute)
		defer cancel()
		if err := eng.IsAvailable(ctx); err != nil {
			return
		}
		for _, img := range environment.GetProfilesForModules(moduleIDs) {
			if exists, _ := eng.ImageExists(ctx, img); exists {
				continue
			}
			_ = eng.PullQuiet(ctx, img)
		}
	}()

	select {
	case <-done:
	case <-time.After(10 * time.Second):
	}
}
