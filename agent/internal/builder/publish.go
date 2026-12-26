package builder

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/contenthash"
)

// PublishModule parses a local module directory, computes content hashes,
// prints the ownership plan, and uploads it to the active workspace.
func PublishModule(cfg *config.Config, folderPath string) error {
	fmt.Printf("Parsing module directory: %s ...\n", folderPath)

	module, err := parseAndHashModuleDirectory(folderPath)
	if err != nil {
		return err
	}

	if module.EstimatedMinutes == nil {
		defaultMin := 45
		module.EstimatedMinutes = &defaultMin
	}
	for i := range module.Sections {
		if module.Sections[i].XP == 0 {
			module.Sections[i].XP = 25
		}
		for j := range module.Sections[i].Labs {
			if module.Sections[i].Labs[j].XP == 0 {
				module.Sections[i].Labs[j].XP = 30
			}
		}
	}

	printPublicationPlan(module)

	payload, err := json.Marshal(module)
	if err != nil {
		return fmt.Errorf("serialize module structure: %w", err)
	}

	client := api.NewClient(cfg, 30*time.Second)
	req, err := client.NewRequest(http.MethodPost, "/builder/modules", bytes.NewReader(payload))
	if err != nil {
		return err
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := client.Do(req)
	if err != nil {
		return fmt.Errorf("network request failed: %w", err)
	}
	defer resp.Body.Close()

	bodyBytes, _ := io.ReadAll(resp.Body)
	if resp.StatusCode != http.StatusOK && resp.StatusCode != http.StatusCreated {
		return fmt.Errorf("server returned status %d: %s", resp.StatusCode, string(bodyBytes))
	}

	fmt.Printf("\x1b[32m✓ Module '%s' successfully published!\x1b[0m\n", module.ID)
	fmt.Println("Status: published (unverified, rewards 0 XP until approved).")
	fmt.Println("Unmodified TLD sections/labs will inherit future TLD updates automatically.")

	return nil
}

func printPublicationPlan(module *BuilderModuleInput) {
	fmt.Printf("\nContent Ownership & Publication Plan:\n")
	modOwner := "Custom/Org-owned"
	if !module.IsOrgOwned {
		modOwner = "TLD Core"
	}
	fmt.Printf("Module: %s (%s, hash: %.8s...)\n", module.ID, modOwner, module.ContentHash)
	for _, sec := range module.Sections {
		secOwner := "Custom/Org-owned"
		if !sec.IsOrgOwned {
			secOwner = "TLD Core (inherited)"
		}
		fmt.Printf("  ├── Section: %s [%s] (hash: %.8s...)\n", sec.ID, secOwner, sec.ContentHash)
		for _, lab := range sec.Labs {
			labOwner := "Custom/Org-owned"
			if !lab.IsOrgOwned {
				labOwner = "TLD Core (inherited)"
			}
			fmt.Printf("  │   └── Lab: %s [%s] (hash: %.8s...)\n", lab.ID, labOwner, lab.ContentHash)
		}
	}
	fmt.Println()
}

type yamlMap map[string]string

func readSimpleYAML(path string) (yamlMap, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}

	res := make(yamlMap)
	for _, line := range strings.Split(string(data), "\n") {
		trimmed := strings.TrimSpace(line)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}
		idx := strings.Index(trimmed, ":")
		if idx == -1 {
			continue
		}
		key := strings.TrimSpace(trimmed[:idx])
		val := strings.Trim(strings.TrimSpace(trimmed[idx+1:]), `"'`)
		res[key] = val
	}
	return res, nil
}

func parseAndHashModuleDirectory(root string) (*BuilderModuleInput, error) {
	var baseline *TLDBaseline
	baselinePath := filepath.Join(root, ".tld-baseline.json")
	if baselineBytes, err := os.ReadFile(baselinePath); err == nil {
		var b TLDBaseline
		if err := json.Unmarshal(baselineBytes, &b); err == nil {
			baseline = &b
		}
	}

	modYamlPath := filepath.Join(root, "module.yaml")
	modRawBytes, err := os.ReadFile(modYamlPath)
	if err != nil {
		return nil, fmt.Errorf("read module.yaml: %w", err)
	}
	modData, err := readSimpleYAML(modYamlPath)
	if err != nil {
		return nil, fmt.Errorf("parse module.yaml: %w", err)
	}

	id := modData["id"]
	title := modData["title"]
	topic := modData["topic"]
	difficulty := modData["difficulty"]
	if id == "" || title == "" || topic == "" || difficulty == "" {
		return nil, fmt.Errorf("module.yaml is missing required fields (id, title, topic, difficulty)")
	}

	description := modData["description"]
	var estMin *int
	if minStr, ok := modData["estimated_minutes"]; ok {
		if val, err := strconv.Atoi(minStr); err == nil {
			estMin = &val
		}
	}

	modHash := contenthash.ComputeModuleHash(modRawBytes)

	isModDirectlyModified := true
	origModID := ""
	if baseline != nil {
		origModID = baseline.OriginalModuleID
		if baseline.BaselineModuleHash != "" && baseline.BaselineModuleHash == modHash {
			isModDirectlyModified = false
		}
	}

	sectionsDir := filepath.Join(root, "sections")
	secEntries, err := os.ReadDir(sectionsDir)
	if err != nil {
		return nil, fmt.Errorf("read sections/ directory: %w", err)
	}

	sections := []BuilderSectionInput{}
	orderSec := 1
	anySectionOrgOwned := false

	for _, secEntry := range secEntries {
		if !secEntry.IsDir() {
			continue
		}
		secInput, secOrgOwned, err := parseSectionFolder(filepath.Join(sectionsDir, secEntry.Name()), secEntry.Name(), orderSec, baseline)
		if err != nil {
			return nil, err
		}
		if secInput == nil {
			continue
		}
		if secOrgOwned {
			anySectionOrgOwned = true
		}
		sections = append(sections, *secInput)
		orderSec++
	}

	// If any section in this module is org-owned, propagate ownership upward to the module.
	isModuleOrgOwned := isModDirectlyModified || anySectionOrgOwned

	return &BuilderModuleInput{
		ID:               id,
		Title:            title,
		Description:      &description,
		Topic:            topic,
		Difficulty:       difficulty,
		EstimatedMinutes: estMin,
		ContentHash:      modHash,
		IsOrgOwned:       isModuleOrgOwned,
		OriginalID:       origModID,
		Sections:         sections,
	}, nil
}

func parseSectionFolder(secFolder, entryName string, order int, baseline *TLDBaseline) (*BuilderSectionInput, bool, error) {
	secYamlPath := filepath.Join(secFolder, "section.yaml")
	secRawBytes, err := os.ReadFile(secYamlPath)
	if os.IsNotExist(err) {
		return nil, false, nil
	} else if err != nil {
		return nil, false, fmt.Errorf("read section.yaml in %s: %w", entryName, err)
	}

	secData, err := readSimpleYAML(secYamlPath)
	if err != nil {
		return nil, false, fmt.Errorf("read section.yaml in %s: %w", entryName, err)
	}

	secID := secData["id"]
	secTitle := secData["title"]
	if secID == "" || secTitle == "" {
		return nil, false, fmt.Errorf("section.yaml in %s is missing required fields (id, title)", entryName)
	}

	var content *string
	var contentMDBytes []byte
	if mdBytes, err := os.ReadFile(filepath.Join(secFolder, "content.md")); err == nil {
		contentMDBytes = mdBytes
		cStr := string(mdBytes)
		content = &cStr
	}

	secHash := contenthash.ComputeSectionHash(secRawBytes, contentMDBytes)

	isSecDirectlyModified := true
	origSecID := ""
	if baseline != nil {
		if baseSec, ok := baseline.Sections[secID]; ok {
			origSecID = baseSec.OriginalID
			if baseSec.BaselineHash != "" && baseSec.BaselineHash == secHash {
				isSecDirectlyModified = false
			}
		}
	}

	labs, anyLabInSecOrgOwned, err := parseLabsInSection(filepath.Join(secFolder, "labs"), baseline)
	if err != nil {
		return nil, false, err
	}

	// If any lab in this section is org-owned, propagate ownership upward to the section.
	isSectionOrgOwned := isSecDirectlyModified || anyLabInSecOrgOwned

	return &BuilderSectionInput{
		ID:          secID,
		Title:       secTitle,
		Order:       order,
		XP:          0,
		Content:     content,
		ContentHash: secHash,
		IsOrgOwned:  isSectionOrgOwned,
		OriginalID:  origSecID,
		Labs:        labs,
	}, isSectionOrgOwned, nil
}

func parseLabsInSection(labsDir string, baseline *TLDBaseline) ([]BuilderLabInput, bool, error) {
	labs := []BuilderLabInput{}
	anyLabOrgOwned := false

	if _, err := os.Stat(labsDir); err != nil {
		return labs, false, nil
	}
	labEntries, err := os.ReadDir(labsDir)
	if err != nil {
		return labs, false, nil
	}

	orderLab := 1
	for _, labEntry := range labEntries {
		if !labEntry.IsDir() {
			continue
		}
		labInput, err := parseLabFolder(filepath.Join(labsDir, labEntry.Name()), labEntry.Name(), orderLab, baseline)
		if err != nil {
			return nil, false, err
		}
		if labInput == nil {
			continue
		}
		if labInput.IsOrgOwned {
			anyLabOrgOwned = true
		}
		labs = append(labs, *labInput)
		orderLab++
	}
	return labs, anyLabOrgOwned, nil
}

func parseLabFolder(labFolder, entryName string, order int, baseline *TLDBaseline) (*BuilderLabInput, error) {
	labYamlPath := filepath.Join(labFolder, "lab.yaml")
	labRawBytes, err := os.ReadFile(labYamlPath)
	if os.IsNotExist(err) {
		return nil, nil
	} else if err != nil {
		return nil, fmt.Errorf("read lab.yaml in %s: %w", entryName, err)
	}

	labData, err := readSimpleYAML(labYamlPath)
	if err != nil {
		return nil, fmt.Errorf("read lab.yaml in %s: %w", entryName, err)
	}

	labID := labData["id"]
	labTitle := labData["title"]
	if labID == "" || labTitle == "" {
		return nil, fmt.Errorf("lab.yaml in %s is missing required fields (id, title)", entryName)
	}

	var labEstMin *int
	if labMinStr, ok := labData["estimated_minutes"]; ok {
		if val, err := strconv.Atoi(labMinStr); err == nil {
			labEstMin = &val
		}
	}

	profile := "tld-ubuntu"
	if p, ok := labData["profile"]; ok && p != "" {
		profile = p
	}

	seedCmds := parseSeedCommands(string(labRawBytes))

	var cleanupBytes []byte
	var cleanupScript *string
	if cBytes, err := os.ReadFile(filepath.Join(labFolder, "cleanup.sh")); err == nil {
		cleanupBytes = cBytes
		cStr := string(cBytes)
		cleanupScript = &cStr
	}

	var valScript *string
	var valBytes []byte
	isPyVal := false
	valPath := filepath.Join(labFolder, "validator.sh")
	if _, err := os.Stat(valPath); os.IsNotExist(err) {
		valPath = filepath.Join(labFolder, "validator.py")
		isPyVal = true
	}
	if vBytes, err := os.ReadFile(valPath); err == nil {
		valBytes = vBytes
		vStr := string(vBytes)
		valScript = &vStr
	}

	labHash := contenthash.ComputeLabHash(labRawBytes, cleanupBytes, valBytes, isPyVal)

	isLabDirectlyModified := true
	origLabID := ""
	if baseline != nil {
		if baseLab, ok := baseline.Labs[labID]; ok {
			origLabID = baseLab.OriginalID
			if baseLab.BaselineHash != "" && baseLab.BaselineHash == labHash {
				isLabDirectlyModified = false
			}
		}
	}

	return &BuilderLabInput{
		ID:                 labID,
		Title:              labTitle,
		Order:              order,
		XP:                 0,
		EstimatedMinutes:   labEstMin,
		EnvironmentProfile: profile,
		SeedCommands:       seedCmds,
		ValidatorScript:    valScript,
		CleanupScript:      cleanupScript,
		ContentHash:        labHash,
		IsOrgOwned:         isLabDirectlyModified,
		OriginalID:         origLabID,
	}, nil
}

func parseSeedCommands(rawYAML string) []string {
	seedCmds := []string{}
	inSeedCmds := false
	inBlock := false
	listIndent := 0
	blockIndent := -1
	var blockLines []string

	flushBlock := func() {
		if !inBlock {
			return
		}
		cmd := strings.TrimRight(strings.Join(blockLines, "\n"), "\n")
		if strings.TrimSpace(cmd) != "" {
			seedCmds = append(seedCmds, cmd)
		}
		inBlock = false
		blockIndent = -1
		blockLines = nil
	}

	for _, line := range strings.Split(rawYAML, "\n") {
		trimmed := strings.TrimSpace(line)
		indent := len(line) - len(strings.TrimLeft(line, " "))

		if inBlock {
			if trimmed == "" {
				if blockIndent >= 0 {
					blockLines = append(blockLines, "")
				}
				continue
			}
			if blockIndent == -1 && indent > listIndent {
				blockIndent = indent
			}
			if blockIndent >= 0 && indent >= blockIndent {
				blockLines = append(blockLines, line[blockIndent:])
				continue
			}
			flushBlock()
		}

		if strings.HasPrefix(trimmed, "seed_commands:") {
			inSeedCmds = true
			continue
		}
		if inSeedCmds {
			if trimmed == "" || strings.HasPrefix(trimmed, "#") {
				continue
			}
			if indent == 0 || (strings.Contains(trimmed, ":") && !strings.HasPrefix(trimmed, "-")) {
				inSeedCmds = false
				continue
			}
			if strings.HasPrefix(trimmed, "-") {
				afterDash := strings.TrimSpace(trimmed[1:])
				if afterDash == "|" || afterDash == "|-" || afterDash == "|+" || afterDash == ">" || afterDash == ">-" {
					inBlock = true
					listIndent = indent
					blockIndent = -1
					blockLines = nil
					continue
				}
				cmd := unquoteYAMLSeed(afterDash)
				if cmd != "" {
					seedCmds = append(seedCmds, cmd)
				}
			}
		}
	}
	flushBlock()
	return seedCmds
}

func unquoteYAMLSeed(s string) string {
	s = strings.TrimSpace(s)
	if len(s) >= 2 {
		if s[0] == '"' && s[len(s)-1] == '"' {
			return strings.ReplaceAll(s[1:len(s)-1], `\"`, `"`)
		}
		if s[0] == '\'' && s[len(s)-1] == '\'' {
			return strings.ReplaceAll(s[1:len(s)-1], "''", "'")
		}
	}
	return s
}
