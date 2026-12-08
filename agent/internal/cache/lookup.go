// agent/internal/cache/lookup.go
package cache

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"sort"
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

// LoadTracks groups all synced modules by topic (track), sorted alphabetically.
func LoadTracks(baseDir string) ([]TrackGroup, error) {
	ids, err := ListModules(baseDir)
	if err != nil {
		return nil, err
	}

	trackMap := make(map[string][]ModuleSummary)
	for _, id := range ids {
		m, err := LoadModule(baseDir, id)
		if err != nil {
			continue
		}
		topic := m.Topic
		if topic == "" {
			topic = "Other"
		}
		labs, _ := LoadLabsForModule(baseDir, m.ID)
		trackMap[topic] = append(trackMap[topic], ModuleSummary{
			Module:   m,
			LabCount: len(labs),
		})
	}

	trackNames := make([]string, 0, len(trackMap))
	for name := range trackMap {
		trackNames = append(trackNames, name)
	}
	sort.Strings(trackNames)

	tracks := make([]TrackGroup, 0, len(trackNames))
	for _, name := range trackNames {
		mods := trackMap[name]
		sort.Slice(mods, func(i, j int) bool {
			return mods[i].Module.ID < mods[j].Module.ID
		})
		totalLabs := 0
		for _, m := range mods {
			totalLabs += m.LabCount
		}
		tracks = append(tracks, TrackGroup{
			Name:      name,
			Modules:   mods,
			TotalLabs: totalLabs,
		})
	}
	return tracks, nil
}

// LoadModuleSections loads all sections and their labs for a module, sorted by order/dirname.
func LoadModuleSections(baseDir, moduleID string) ([]SectionGroup, error) {
	sectionsDir := filepath.Join(baseDir, moduleID, "sections")
	entries, err := os.ReadDir(sectionsDir)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}

	var groups []SectionGroup
	for _, e := range entries {
		if !e.IsDir() {
			continue
		}
		secDir := filepath.Join(sectionsDir, e.Name())
		sec := loadSectionMeta(secDir, e.Name())
		labs, _ := LoadLabsForSection(baseDir, moduleID, e.Name())
		sort.Slice(labs, func(i, j int) bool {
			return labs[i].ID < labs[j].ID
		})
		groups = append(groups, SectionGroup{
			DirName: e.Name(),
			Section: sec,
			Labs:    labs,
		})
	}

	sort.Slice(groups, func(i, j int) bool {
		if groups[i].Section.Order != groups[j].Section.Order {
			return groups[i].Section.Order < groups[j].Section.Order
		}
		return groups[i].DirName < groups[j].DirName
	})
	return groups, nil
}

func loadSectionMeta(secDir, dirName string) *Section {
	jsonPath := filepath.Join(secDir, "section.json")
	if data, err := os.ReadFile(jsonPath); err == nil {
		var s struct {
			ID    string `json:"id"`
			Title string `json:"title"`
			Order int    `json:"order"`
		}
		if err := json.Unmarshal(data, &s); err == nil && (s.ID != "" || s.Title != "") {
			if s.ID == "" {
				s.ID = dirName
			}
			if s.Title == "" {
				s.Title = s.ID
			}
			return &Section{ID: s.ID, Title: s.Title, Order: s.Order}
		}
	}
	yamlPath := filepath.Join(secDir, "section.yaml")
	if s, err := ParseSectionYAML(yamlPath); err == nil && s != nil {
		if s.ID == "" {
			s.ID = dirName
		}
		if s.Title == "" {
			s.Title = s.ID
		}
		return s
	}
	return &Section{ID: dirName, Title: dirName}
}
