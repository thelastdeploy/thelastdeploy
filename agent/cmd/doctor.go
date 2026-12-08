// cmd/doctor.go
package cmd

import "github.com/thelastdeploy/agent/internal/doctor"

func runDoctor(_ []string) error {
	return doctor.RunAll()
}
