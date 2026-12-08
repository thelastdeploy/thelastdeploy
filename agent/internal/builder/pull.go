package builder

import (
	"encoding/json"
	"fmt"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
)

// PullModule exports a verified curriculum module from the API into a local
// directory with baseline hashes recorded in .tld-baseline.json.
func PullModule(cfg *config.Config, moduleID string) error {
	fmt.Printf("Fetching official verified curriculum module: %s ...\n", moduleID)

	client := api.NewClient(cfg, 30*time.Second)
	var modExport ModuleExportResponse
	status, body, err := client.GetJSON(fmt.Sprintf("/modules/%s/export", moduleID), &modExport)
	if err != nil {
		return err
	}
	if status != http.StatusOK {
		return fmt.Errorf("failed to pull module (status %d): %s", status, string(body))
	}

	destDir := filepath.Join(".", modExport.ID)
	if err := os.MkdirAll(destDir, 0755); err != nil {
		return fmt.Errorf("create destination directory: %w", err)
	}

	if err := writeModuleYAML(destDir, &modExport); err != nil {
		return err
	}

	baseline := TLDBaseline{
		OriginalModuleID:   modExport.ID,
		BaselineModuleHash: modExport.ContentHash,
		Sections:           make(map[string]BaselineSectionInfo),
		Labs:               make(map[string]BaselineLabInfo),
	}

	sectionsBaseDir := filepath.Join(destDir, "sections")
	if err := os.MkdirAll(sectionsBaseDir, 0755); err != nil {
		return fmt.Errorf("create sections directory: %w", err)
	}

	for _, sec := range modExport.Sections {
		if err := unpackExportedSection(sectionsBaseDir, &sec, &baseline); err != nil {
			return err
		}
	}

	baselineBytes, err := json.MarshalIndent(baseline, "", "  ")
	if err != nil {
		return fmt.Errorf("serialize baseline metadata: %w", err)
	}
	if err := os.WriteFile(filepath.Join(destDir, ".tld-baseline.json"), baselineBytes, 0644); err != nil {
		return fmt.Errorf("write .tld-baseline.json: %w", err)
	}

	fmt.Printf("\n\x1b[32m✓ Successfully pulled module '%s' into %s\x1b[0m\n", modExport.ID, destDir)
	fmt.Printf("Sections: %d | Total Labs: %d\n", len(modExport.Sections), len(baseline.Labs))
	fmt.Println("Baseline content hashes recorded in .tld-baseline.json.")
	fmt.Printf("To customize, edit the files in %s and run:\n", destDir)
	fmt.Printf("  tld publish %s\n", destDir)

	return nil
}

func writeModuleYAML(destDir string, modExport *ModuleExportResponse) error {
	modYAML := ""
	if modExport.RawModuleYAML != nil && *modExport.RawModuleYAML != "" {
		modYAML = *modExport.RawModuleYAML
	} else {
		desc := ""
		if modExport.Description != nil {
			desc = *modExport.Description
		}
		estMin := 30
		if modExport.EstimatedMinutes != nil {
			estMin = *modExport.EstimatedMinutes
		}
		modYAML = fmt.Sprintf("id: %s\ntitle: %q\ndescription: %q\ntopic: %s\ndifficulty: %s\nestimated_minutes: %d\n",
			modExport.ID, modExport.Title, desc, modExport.Topic, modExport.Difficulty, estMin)
	}
	if err := os.WriteFile(filepath.Join(destDir, "module.yaml"), []byte(modYAML), 0644); err != nil {
		return fmt.Errorf("write module.yaml: %w", err)
	}
	return nil
}

func unpackExportedSection(sectionsBaseDir string, sec *SectionExportItem, baseline *TLDBaseline) error {
	secFolderName := sec.ID
	if !strings.HasPrefix(secFolderName, fmt.Sprintf("%02d-", sec.Order)) &&
		!strings.HasPrefix(secFolderName, fmt.Sprintf("%d-", sec.Order)) {
		secFolderName = fmt.Sprintf("%02d-%s", sec.Order, sec.ID)
	}

	secDir := filepath.Join(sectionsBaseDir, secFolderName)
	if err := os.MkdirAll(secDir, 0755); err != nil {
		return fmt.Errorf("create section directory %s: %w", secFolderName, err)
	}

	secYAML := ""
	if sec.RawSectionYAML != nil && *sec.RawSectionYAML != "" {
		secYAML = *sec.RawSectionYAML
	} else {
		secYAML = fmt.Sprintf("id: %s\ntitle: %q\norder: %d\n", sec.ID, sec.Title, sec.Order)
	}
	if err := os.WriteFile(filepath.Join(secDir, "section.yaml"), []byte(secYAML), 0644); err != nil {
		return fmt.Errorf("write section.yaml: %w", err)
	}

	if sec.Content != nil {
		if err := os.WriteFile(filepath.Join(secDir, "content.md"), []byte(*sec.Content), 0644); err != nil {
			return fmt.Errorf("write content.md: %w", err)
		}
	}

	baseline.Sections[sec.ID] = BaselineSectionInfo{
		OriginalID:   sec.ID,
		BaselineHash: sec.ContentHash,
		Path:         filepath.Join("sections", secFolderName),
	}

	labsBaseDir := filepath.Join(secDir, "labs")
	if len(sec.Labs) > 0 {
		if err := os.MkdirAll(labsBaseDir, 0755); err != nil {
			return fmt.Errorf("create labs directory: %w", err)
		}
	}

	for _, lab := range sec.Labs {
		if err := unpackExportedLab(labsBaseDir, secFolderName, sec.ID, &lab, baseline); err != nil {
			return err
		}
	}
	return nil
}

func unpackExportedLab(labsBaseDir, secFolderName, secID string, lab *LabExportItem, baseline *TLDBaseline) error {
	labDir := filepath.Join(labsBaseDir, lab.ID)
	if err := os.MkdirAll(labDir, 0755); err != nil {
		return fmt.Errorf("create lab directory %s: %w", lab.ID, err)
	}

	labYAML := ""
	if lab.RawLabYAML != nil && *lab.RawLabYAML != "" {
		labYAML = *lab.RawLabYAML
	} else {
		estMin := 10
		if lab.EstimatedMinutes != nil {
			estMin = *lab.EstimatedMinutes
		}
		profile := "tld-ubuntu"
		if lab.EnvironmentProfile != "" {
			profile = lab.EnvironmentProfile
		}
		seedLines := ""
		if len(lab.SeedCommands) > 0 {
			seedLines = "\nseed_commands:\n"
			for _, cmd := range lab.SeedCommands {
				seedLines += fmt.Sprintf("  - %q\n", cmd)
			}
		}
		labYAML = fmt.Sprintf("id: %s\ntitle: %q\norder: %d\nestimated_minutes: %d\nenvironment:\n  profile: %s%s\n",
			lab.ID, lab.Title, lab.Order, estMin, profile, seedLines)
	}
	if err := os.WriteFile(filepath.Join(labDir, "lab.yaml"), []byte(labYAML), 0644); err != nil {
		return fmt.Errorf("write lab.yaml: %w", err)
	}

	if lab.CleanupScript != nil && *lab.CleanupScript != "" {
		if err := os.WriteFile(filepath.Join(labDir, "cleanup.sh"), []byte(*lab.CleanupScript), 0755); err != nil {
			return fmt.Errorf("write cleanup.sh: %w", err)
		}
	}

	if lab.ValidatorScript != nil && *lab.ValidatorScript != "" {
		valFileName := "validator.sh"
		if lab.IsPythonValidator {
			valFileName = "validator.py"
		}
		if err := os.WriteFile(filepath.Join(labDir, valFileName), []byte(*lab.ValidatorScript), 0755); err != nil {
			return fmt.Errorf("write validator script: %w", err)
		}
	}

	baseline.Labs[lab.ID] = BaselineLabInfo{
		OriginalID:   lab.ID,
		BaselineHash: lab.ContentHash,
		SectionID:    secID,
		Path:         filepath.Join("sections", secFolderName, "labs", lab.ID),
	}
	return nil
}

