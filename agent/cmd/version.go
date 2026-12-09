// cmd/version.go
package cmd

import (
	"fmt"
	"runtime"

	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/ui"
)

var Version = "v2.0.0"

func runVersion(_ []string) error {
	cfg, _ := config.Load()
	envMode := "production"
	if cfg != nil && config.IsDevEnv(cfg) {
		envMode = "local dev"
	}
	fmt.Printf("%s %s %s\n",
		ui.HeaderTitle.Render("tld CLI"),
		ui.Success.Render(Version),
		ui.Muted.Render(fmt.Sprintf("[%s] (%s/%s)", envMode, runtime.GOOS, runtime.GOARCH)),
	)
	return nil
}
