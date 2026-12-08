// agent/internal/cache/lookup.go
package cache

import (
	"fmt"
	"os"
	"path/filepath"
)

func LoadModule(baseDir, moduleID string) (*Module, error) {
	moduleDir := filepath.Join(baseDir, moduleID)
	jsonPath := filepath.Join(moduleDir, "module.json")
	yamlPath := filepath.Join(moduleDir, "module.yaml")
	if _, err := os.Stat(jsonPath); err == nil {
		return parseModuleJSON(jsonPath)
	}
	return ParseModuleYAML(yamlPath)
}

func ListModules(baseDir string) ([]string, error) {
	entries, err := os.ReadDir(baseDir)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var ids []string
	for _, e := range entries {
		if e.IsDir() {
			ids = append(ids, e.Name())
		}
	}
	return ids, nil
}

func FindLab(baseDir, labID string) (*Lab, error) {
	modules, err := ListModules(baseDir)
	if err != nil {
		return nil, err
	}
	for _, modID := range modules {
		sectionsDir := filepath.Join(baseDir, modID, "sections")
		sections, err := os.ReadDir(sectionsDir)
		if err != nil {
			continue
		}
		for _, sec := range sections {
			if !sec.IsDir() {
				continue
			}
			labsDir := filepath.Join(sectionsDir, sec.Name(), "labs")
			labs, err := os.ReadDir(labsDir)
			if err != nil {
				continue
			}
			for _, l := range labs {
				if l.IsDir() && l.Name() == labID {
					return loadLab(baseDir, modID, sec.Name(), labID)
				}
			}
		}
	}
	binName := filepath.Base(os.Args[0])
	if binName == "" {
		binName = "tld"
	}
	return nil, fmt.Errorf("lab '%s' not found — run '%s sync --all' first", labID, binName)
}

func LoadLabsForModule(baseDir, moduleID string) ([]*Lab, error) {
	sectionsDir := filepath.Join(baseDir, moduleID, "sections")
	sections, err := os.ReadDir(sectionsDir)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var labs []*Lab
	for _, sec := range sections {
		if !sec.IsDir() {
			continue
		}
		ls, err := LoadLabsForSection(baseDir, moduleID, sec.Name())
		if err != nil {
			continue
		}
		labs = append(labs, ls...)
	}
	return labs, nil
}

func LoadLabsForSection(baseDir, moduleID, sectionID string) ([]*Lab, error) {
	labsDir := filepath.Join(baseDir, moduleID, "sections", sectionID, "labs")
	entries, err := os.ReadDir(labsDir)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var labs []*Lab
	for _, e := range entries {
		if !e.IsDir() {
			continue
		}
		lab, err := loadLab(baseDir, moduleID, sectionID, e.Name())
		if err != nil {
			fmt.Fprintf(os.Stderr, "warn: skipping lab %s: %v\n", e.Name(), err)
			continue
		}
		labs = append(labs, lab)
	}
	return labs, nil
}

func CountAll(baseDir string) (int, int) {
	modules, _ := ListModules(baseDir)
	totalLabs := 0
	for _, modID := range modules {
		labs, _ := LoadLabsForModule(baseDir, modID)
		totalLabs += len(labs)
	}
	return len(modules), totalLabs
}

func loadLab(baseDir, moduleID, sectionID, labID string) (*Lab, error) {
	labDir := filepath.Join(baseDir, moduleID, "sections", sectionID, "labs", labID)
	jsonPath := filepath.Join(labDir, "lab.json")
	yamlPath := filepath.Join(labDir, "lab.yaml")

	var lab *Lab
	if _, err := os.Stat(jsonPath); err == nil {
		l, err := parseLabJSON(jsonPath)
		if err != nil {
			return nil, err
		}
		lab = l
	} else {
		l, err := parseLabYAML(yamlPath)
		if err != nil {
			return nil, err
		}
		lab = l
	}

	lab.ID = labID
	lab.SectionID = sectionID
	lab.ModuleID = moduleID
	lab.LabDir = labDir
	if parentMod, err := LoadModule(baseDir, moduleID); err == nil && parentMod != nil {
		lab.ModuleSharedSeed = parentMod.SharedSeed
	}
	shPath := filepath.Join(labDir, "validator.sh")
	pyPath := filepath.Join(labDir, "validator.py")
	if _, err := os.Stat(pyPath); err == nil {
		lab.ValidatorPath = pyPath
	} else {
		lab.ValidatorPath = shPath
	}
	return lab, nil
}

