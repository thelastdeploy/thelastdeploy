// agent/internal/cache/types.go
package cache

import "github.com/thelastdeploy/agent/internal/environment"

type Module struct {
	ID               string
	Title            string
	Description      string
	Topic            string
	Difficulty       string
	EstimatedMinutes int
	Sections         []SectionRef
	SharedSeed       []string
	Version          int
}

type SectionRef struct {
	ID    string
	Order int
}

type Section struct {
	ID      string
	Title   string
	Order   int
	Version int
}

type Lab struct {
	ID               string
	Title            string
	SectionID        string
	ModuleID         string
	LabDir           string
	SeedCommands     []string
	ModuleSharedSeed []string
	XP               int
	EstimatedMins    int
	ValidatorPath    string
	Version          int
	Environment      *environment.EnvironmentSpec
}

type moduleJSONFile struct {
	ID               string   `json:"id"`
	Title            string   `json:"title"`
	Description      string   `json:"description"`
	Topic            string   `json:"topic"`
	Difficulty       string   `json:"difficulty"`
	EstimatedMinutes int      `json:"estimated_minutes"`
	TotalXP          int      `json:"total_xp"`
	TotalSections    int      `json:"total_sections"`
	SharedSeed       []string `json:"shared_seed"`
	Version          int      `json:"version"`
}

type labJSONFile struct {
	ID            string                       `json:"id"`
	Title         string                       `json:"title"`
	SeedCommands  []string                     `json:"seed_commands"`
	Environment   *environment.EnvironmentSpec `json:"environment,omitempty"`
	XP            int                          `json:"xp"`
	EstimatedMins int                          `json:"estimated_minutes"`
	Version       int                          `json:"version"`
}

// ModuleSummary pairs a loaded module with its lab count.
type ModuleSummary struct {
	Module   *Module
	LabCount int
}

// TrackGroup holds a sorted list of modules belonging to a single track/topic.
type TrackGroup struct {
	Name      string
	Modules   []ModuleSummary
	TotalLabs int
}

// SectionGroup holds a section directory name, optional parsed metadata, and its labs.
type SectionGroup struct {
	DirName string
	Section *Section
	Labs    []*Lab
}
