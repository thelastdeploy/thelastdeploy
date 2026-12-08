// agent/internal/cache/yaml.go
package cache

import (
	"bufio"
	"fmt"
	"os"
	"path/filepath"
	"strconv"
	"strings"

	"github.com/thelastdeploy/agent/internal/environment"
)

func SaveRaw(baseDir, id string, data []byte) error {
	moduleDir := filepath.Join(baseDir, id)
	if err := os.MkdirAll(moduleDir, 0755); err != nil {
		return err
	}
	return os.WriteFile(filepath.Join(moduleDir, "module.yaml"), data, 0644)
}

func ParseModuleYAML(path string) (*Module, error) {
	lines, err := readLines(path)
	if err != nil {
		return nil, err
	}
	m := &Module{}
	var inSections, inSharedSeed bool
	var currentSection *SectionRef

	for _, raw := range lines {
		trimmed := strings.TrimSpace(raw)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}
		indent := countIndent(raw)
		if indent == 0 {
			inSections = false
			inSharedSeed = false
			if currentSection != nil {
				m.Sections = append(m.Sections, *currentSection)
				currentSection = nil
			}
		}
		key, val := splitKV(trimmed)
		switch {
		case indent == 0 && key == "id":
			m.ID = val
		case indent == 0 && key == "title":
			m.Title = unquote(val)
		case indent == 0 && key == "description":
			m.Description = unquote(val)
		case indent == 0 && key == "topic":
			m.Topic = val
		case indent == 0 && key == "difficulty":
			m.Difficulty = val
		case indent == 0 && key == "estimated_minutes":
			m.EstimatedMinutes, _ = strconv.Atoi(val)
		case indent == 0 && key == "version":
			m.Version, _ = strconv.Atoi(val)
		case indent == 0 && key == "shared_seed":
			inSharedSeed = true
		case inSharedSeed && indent == 2 && strings.HasPrefix(trimmed, "- "):
			m.SharedSeed = append(m.SharedSeed, unquote(strings.TrimPrefix(trimmed, "- ")))
		case indent == 0 && key == "sections":
			inSections = true
		case inSections && indent == 2 && strings.HasPrefix(trimmed, "- "):
			if currentSection != nil {
				m.Sections = append(m.Sections, *currentSection)
			}
			currentSection = &SectionRef{}
			rest := strings.TrimPrefix(trimmed, "- ")
			k2, v2 := splitKV(rest)
			setSectionRefField(currentSection, k2, v2)
		case inSections && indent == 4 && currentSection != nil:
			k2, v2 := splitKV(trimmed)
			setSectionRefField(currentSection, k2, v2)
		}
	}
	if currentSection != nil {
		m.Sections = append(m.Sections, *currentSection)
	}
	if m.ID == "" {
		return nil, fmt.Errorf("module.yaml missing required field: id")
	}
	return m, nil
}

func parseLabYAML(path string) (*Lab, error) {
	lines, err := readLines(path)
	if err != nil {
		return nil, err
	}
	lab := &Lab{}
	var inSetup, inSeedCmds, inEnv, inEnvPkgs, inEnvCaps, inEnvPorts bool

	for _, raw := range lines {
		trimmed := strings.TrimSpace(raw)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}
		indent := countIndent(raw)
		if indent == 0 {
			inSetup = false
			inSeedCmds = false
			inEnv = false
			inEnvPkgs = false
			inEnvCaps = false
			inEnvPorts = false
		}
		key, val := splitKV(trimmed)
		switch {
		case indent == 0 && key == "id":
			lab.ID = val
		case indent == 0 && key == "title":
			lab.Title = unquote(val)
		case indent == 0 && key == "xp":
			lab.XP, _ = strconv.Atoi(val)
		case indent == 0 && key == "estimated_minutes":
			lab.EstimatedMins, _ = strconv.Atoi(val)
		case indent == 0 && key == "version":
			lab.Version, _ = strconv.Atoi(val)
		case indent == 0 && key == "environment":
			inEnv = true
			if lab.Environment == nil {
				lab.Environment = &environment.EnvironmentSpec{}
			}
		case inEnv && indent >= 2 && key == "profile":
			if lab.Environment == nil {
				lab.Environment = &environment.EnvironmentSpec{}
			}
			lab.Environment.Profile = unquote(val)
		case inEnv && indent >= 2 && key == "packages":
			inEnvPkgs = true
		case inEnv && indent >= 2 && !strings.HasPrefix(trimmed, "- ") && key != "packages":
			inEnvPkgs = false
		case inEnvPkgs && indent >= 2 && strings.HasPrefix(trimmed, "- "):
			if lab.Environment == nil {
				lab.Environment = &environment.EnvironmentSpec{}
			}
			lab.Environment.Packages = append(lab.Environment.Packages, unquote(strings.TrimPrefix(trimmed, "- ")))
		case inEnv && indent >= 2 && key == "capabilities":
			inEnvCaps = true
		case inEnv && indent >= 2 && !strings.HasPrefix(trimmed, "- ") && key != "capabilities":
			inEnvCaps = false
		case inEnvCaps && indent >= 2 && strings.HasPrefix(trimmed, "- "):
			if lab.Environment == nil {
				lab.Environment = &environment.EnvironmentSpec{}
			}
			lab.Environment.Capabilities = append(lab.Environment.Capabilities, unquote(strings.TrimPrefix(trimmed, "- ")))
		case inEnv && indent >= 2 && key == "ports":
			inEnvPorts = true
		case inEnv && indent >= 2 && !strings.HasPrefix(trimmed, "- ") && key != "ports":
			inEnvPorts = false
		case inEnvPorts && indent >= 2 && strings.HasPrefix(trimmed, "- "):
			if lab.Environment == nil {
				lab.Environment = &environment.EnvironmentSpec{}
			}
			lab.Environment.Ports = append(lab.Environment.Ports, unquote(strings.TrimPrefix(trimmed, "- ")))
		case indent == 0 && key == "setup":
			inSetup = true
		case (indent == 0 || (inSetup && indent >= 2)) && key == "seed_commands":
			inSeedCmds = true
		case inSeedCmds && indent >= 2 && strings.HasPrefix(trimmed, "- "):
			lab.SeedCommands = append(lab.SeedCommands, unquote(strings.TrimPrefix(trimmed, "- ")))
		case inSeedCmds && indent > 2 && !strings.HasPrefix(trimmed, "- ") && (key == "" || !strings.Contains(trimmed, ":") || strings.HasPrefix(trimmed, ">")):
			if len(lab.SeedCommands) > 0 {
				lastIdx := len(lab.SeedCommands) - 1
				lab.SeedCommands[lastIdx] = unquote(lab.SeedCommands[lastIdx] + " " + trimmed)
			}
		case inSetup && indent >= 2 && !strings.HasPrefix(trimmed, "- ") && key != "seed_commands":
			inSeedCmds = false
		}
	}
	if lab.ID == "" {
		return nil, fmt.Errorf("lab.yaml missing required field: id")
	}
	if lab.Environment == nil {
		lab.Environment = &environment.EnvironmentSpec{}
	}
	return lab, nil
}

func ParseSectionYAML(path string) (*Section, error) {
	lines, err := readLines(path)
	if err != nil {
		return nil, err
	}
	s := &Section{}
	for _, raw := range lines {
		trimmed := strings.TrimSpace(raw)
		if trimmed == "" || strings.HasPrefix(trimmed, "#") {
			continue
		}
		if countIndent(raw) != 0 {
			continue
		}
		key, val := splitKV(trimmed)
		switch key {
		case "id":
			s.ID = val
		case "title":
			s.Title = unquote(val)
		case "order":
			s.Order, _ = strconv.Atoi(val)
		case "version":
			s.Version, _ = strconv.Atoi(val)
		}
	}
	if s.ID == "" {
		return nil, fmt.Errorf("section.yaml missing required field: id")
	}
	return s, nil
}

func readLines(path string) ([]string, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, fmt.Errorf("open %s: %w", path, err)
	}
	defer f.Close()
	var lines []string
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		lines = append(lines, sc.Text())
	}
	return lines, sc.Err()
}

func setSectionRefField(s *SectionRef, key, val string) {
	switch key {
	case "id":
		s.ID = val
	case "order":
		s.Order, _ = strconv.Atoi(val)
	}
}

func countIndent(s string) int {
	count := 0
	for _, ch := range s {
		if ch == ' ' {
			count++
		} else {
			break
		}
	}
	return count
}

func splitKV(s string) (string, string) {
	idx := strings.Index(s, ":")
	if idx == -1 {
		return s, ""
	}
	return strings.TrimSpace(s[:idx]), strings.TrimSpace(s[idx+1:])
}

func unquote(s string) string {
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

