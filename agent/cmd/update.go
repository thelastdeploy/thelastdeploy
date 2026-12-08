// cmd/update.go
package cmd

import (
	"errors"
	"flag"
	"fmt"
	"os"

	"github.com/thelastdeploy/agent/internal/updater"
)

func runUpdate(args []string) error {
	if os.Getenv("TLD_IN_CONTAINER") == "1" {
		fmt.Println("[info] CLI updates are managed on your host machine.")
		fmt.Println("   Please run 'tld update' from your host terminal.")
		return nil
	}

	fs := flag.NewFlagSet("update", flag.ContinueOnError)
	fs.Usage = func() {
		fmt.Printf(`Usage:
  tld update [options]

Update the TLD CLI binary to the latest release or bleeding edge build.

Options:
  --check          Check for available updates without installing
  --edge, --latest Update to the bleeding edge rolling build from main
  --force          Force re-download even if already up to date
  --version <tag>  Target a specific release version (e.g. v1.1.2)
  --help, -h       Show this help message
`)
	}
	edgeFlag := fs.Bool("edge", false, "Update to the bleeding edge rolling build from main")
	latestFlag := fs.Bool("latest", false, "Alias for --edge")
	checkFlag := fs.Bool("check", false, "Check for available updates without downloading or installing")
	forceFlag := fs.Bool("force", false, "Force re-download even if already on the requested version")
	versionFlag := fs.String("version", "", "Target a specific release version tag (e.g. v1.1.2)")

	if err := fs.Parse(args); err != nil {
		if errors.Is(err, flag.ErrHelp) {
			return nil
		}
		return err
	}

	return updater.Run(updater.Options{
		CurrentVersion: Version,
		Check:          *checkFlag,
		Edge:           *edgeFlag || *latestFlag,
		Force:          *forceFlag,
		Version:        *versionFlag,
	})
}
