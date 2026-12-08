// cmd/check.go
package cmd

import (
	"context"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/lab"
	"github.com/thelastdeploy/agent/internal/queue"
	"github.com/thelastdeploy/agent/internal/runtime/docker"
	"github.com/thelastdeploy/agent/internal/validator"
)

func runCheck(args []string) error {
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}

	session, err := lab.ReadSession()
	if err != nil {
		return err
	}

	fmt.Printf("Running validator for lab: %s\n\n", session.LabID)

	var result *validator.Result
	if os.Getenv("TLD_IN_CONTAINER") == "1" {
		valPath := session.ValidatorPath
		if valPath == "" {
			valPath = "/tld/validator.sh"
		}
		if _, statErr := os.Stat(valPath); os.IsNotExist(statErr) {
			if _, pyErr := os.Stat("/tld/validator.py"); pyErr == nil {
				valPath = "/tld/validator.py"
			}
		}
		var valErr error
		result, valErr = validator.Run(session.LabID, session.SectionID, valPath, cfg.DeviceKeyPath)
		if valErr != nil {
			return fmt.Errorf("validator error: %w", valErr)
		}
	} else {
		ctx := context.Background()
		eng := docker.New()
		if err := eng.IsAvailable(ctx); err != nil {
			return err
		}

		var valErr error
		result, valErr = validator.RunContainerized(ctx, eng, session.ContainerID, session.LabID, session.SectionID, session.ValidatorPath, cfg.DeviceKeyPath)
		if valErr != nil {
			return fmt.Errorf("validator error: %w", valErr)
		}
	}

	fmt.Printf("Output:\n  %s\n\n", result.Output)

	if result.Passed {
		fmt.Println("[ok] PASSED")
	} else {
		fmt.Println("[fail] FAILED")
		fmt.Println("\nTry again and run 'tld check' when ready.")
		return nil
	}

	tldDir := filepath.Dir(cfg.DeviceKeyPath)
	err, retry := postResult(cfg.APIBaseURL, cfg.AuthToken, cfg.ActiveOrg, session.LabID, session.SectionID, result)
	if err != nil {
		if strings.Contains(err.Error(), "Validator script mismatch") {
			fmt.Println("\n[warn] INTEGRITY ERROR: Validator script mismatch!")
			fmt.Println("   The local validator script has been modified or is out of date.")
			fmt.Println("   To restore the official version, please run: tld sync")
		} else {
			fmt.Printf("\n(Submission failed: %v)\n", err)
		}
		if retry {
			entry := &queue.Entry{
				LabID:         session.LabID,
				SectionID:     session.SectionID,
				Passed:        result.Passed,
				Output:        result.Output,
				RanAt:         result.RanAt,
				Signature:     result.Signature,
				ValidatorHash: result.ValidatorHash,
			}
			if saveErr := queue.Save(tldDir, entry); saveErr != nil {
				fmt.Fprintf(os.Stderr, "warn: could not queue result: %v\n", saveErr)
				fmt.Println("Your pass was NOT saved — run 'tld check' again when the API is reachable.")
			} else {
				fmt.Println("Result queued — will sync automatically next time you run 'tld sync --all'.")
			}
		} else {
			if !strings.Contains(err.Error(), "Validator script mismatch") {
				fmt.Println("Your pass was NOT saved because the request was rejected by the server.")
			}
		}
	}
	return nil
}

type resultPayload struct {
	LabID         string    `json:"lab_id"`
	SectionID     string    `json:"section_id"`
	Passed        bool      `json:"passed"`
	Output        string    `json:"output"`
	RanAt         time.Time `json:"ran_at"`
	Signature     string    `json:"signature"`
	ValidatorHash string    `json:"validator_hash"`
}

func postResult(apiBaseURL, authToken, activeOrg, labID, sectionID string, r *validator.Result) (error, bool) {
	payload := resultPayload{
		LabID:         labID,
		SectionID:     sectionID,
		Passed:        r.Passed,
		Output:        r.Output,
		RanAt:         r.RanAt,
		Signature:     r.Signature,
		ValidatorHash: r.ValidatorHash,
	}

	err, retry, respBody := api.NewRawClient(apiBaseURL, authToken, activeOrg, 30*time.Second).PostJSON("/results", payload)
	if err != nil {
		return err, retry
	}

	if respBody != nil {
		if xp, ok := respBody["xp_awarded"]; ok {
			if xpVal, isFloat := xp.(float64); isFloat && xpVal > 0 {
				fmt.Printf("\n[ok] +%.0f XP awarded!\n", xpVal)
			} else {
				fmt.Println("\n[ok] Already completed — no new XP awarded.")
			}
		}
	}
	return nil, false
}
