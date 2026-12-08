// agent/internal/cache/json.go
package cache

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"

	"github.com/thelastdeploy/agent/internal/environment"
)

func SaveModuleJSON(baseDir, id string, data []byte) error {
	moduleDir := filepath.Join(baseDir, id)
	if err := os.MkdirAll(moduleDir, 0755); err != nil {
		return err
	}
	return os.WriteFile(filepath.Join(moduleDir, "module.json"), data, 0644)
}

func SaveLabJSON(baseDir, moduleID, sectionID, labID string, data []byte) error {
	labDir := filepath.Join(baseDir, moduleID, "sections", sectionID, "labs", labID)
	if err := os.MkdirAll(labDir, 0755); err != nil {
		return err
	}
	return os.WriteFile(filepath.Join(labDir, "lab.json"), data, 0644)
}

func IsModuleVerified(baseDir, moduleID string) bool {
	moduleDir := filepath.Join(baseDir, moduleID)
	jsonPath := filepath.Join(moduleDir, "module.json")
	if _, err := os.Stat(jsonPath); os.IsNotExist(err) {
		yamlPath := filepath.Join(moduleDir, "module.yaml")
		if _, err := os.Stat(yamlPath); err == nil {
			return true
		}
		return false
	}

	bytes, err := os.ReadFile(jsonPath)
	if err != nil {
		return false
	}
	var info struct {
		IsOfficialVerified bool `json:"is_official_verified"`
	}
	if err := json.Unmarshal(bytes, &info); err != nil {
		return false
	}
	return info.IsOfficialVerified
}

func parseModuleJSON(path string) (*Module, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("read %s: %w", path, err)
	}
	var jf moduleJSONFile
	if err := json.Unmarshal(data, &jf); err != nil {
		return nil, fmt.Errorf("parse %s: %w", path, err)
	}
	if jf.ID == "" {
		return nil, fmt.Errorf("module.json missing required field: id")
	}
	return &Module{
		ID:               jf.ID,
		Title:            jf.Title,
		Description:      jf.Description,
		Topic:            jf.Topic,
		Difficulty:       jf.Difficulty,
		EstimatedMinutes: jf.EstimatedMinutes,
		SharedSeed:       jf.SharedSeed,
		Version:          jf.Version,
	}, nil
}

func parseLabJSON(path string) (*Lab, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("read %s: %w", path, err)
	}
	var jf labJSONFile
	if err := json.Unmarshal(data, &jf); err != nil {
		return nil, fmt.Errorf("parse %s: %w", path, err)
	}
	env := jf.Environment
	if env == nil {
		env = &environment.EnvironmentSpec{}
	}
	return &Lab{
		ID:            jf.ID,
		Title:         jf.Title,
		SeedCommands:  jf.SeedCommands,
		Environment:   env,
		XP:            jf.XP,
		EstimatedMins: jf.EstimatedMins,
		Version:       jf.Version,
	}, nil
}

