package tui

import (
	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/cache"
)

type explorerLevel int

const (
	levelTracks explorerLevel = iota
	levelModules
	levelSections
	levelLabs
	levelSearch
)

type explorerModel struct {
	baseDir string
	tracks  []cache.TrackGroup
	level   explorerLevel
	prevLvl explorerLevel

	trackIdx   int
	moduleIdx  int
	sectionIdx int
	labIdx     int
	sections   []cache.SectionGroup

	searchQuery   string
	allEntries    []searchEntry
	searchResults []searchEntry
	searchIdx     int
}

func newExplorerModel(baseDir string, tracks []cache.TrackGroup) explorerModel {
	return explorerModel{
		baseDir: baseDir,
		tracks:  tracks,
		level:   levelTracks,
	}
}

func (e *explorerModel) reset(baseDir string, tracks []cache.TrackGroup) {
	e.baseDir = baseDir
	e.tracks = tracks
	e.level = levelTracks
	e.trackIdx = 0
	e.moduleIdx = 0
	e.sectionIdx = 0
	e.labIdx = 0
	e.sections = nil
	e.allEntries = nil
	e.searchQuery = ""
}

func (e *explorerModel) currentLen() int {
	switch e.level {
	case levelTracks:
		return len(e.tracks)
	case levelModules:
		if e.trackIdx < len(e.tracks) {
			return len(e.tracks[e.trackIdx].Modules)
		}
	case levelSections:
		return len(e.sections)
	case levelLabs:
		if e.sectionIdx < len(e.sections) {
			return len(e.sections[e.sectionIdx].Labs)
		}
	case levelSearch:
		return len(e.searchResults)
	}
	return 0
}

func (e *explorerModel) currentCursor() *int {
	switch e.level {
	case levelTracks:
		return &e.trackIdx
	case levelModules:
		return &e.moduleIdx
	case levelSections:
		return &e.sectionIdx
	case levelLabs:
		return &e.labIdx
	case levelSearch:
		return &e.searchIdx
	}
	return &e.trackIdx
}

// handleKey returns (backToMenu, startLabID, handled).
func (e *explorerModel) handleKey(msg tea.KeyMsg) (bool, string, bool) {
	if e.level == levelSearch {
		return e.handleSearchKey(msg)
	}

	switch msg.String() {
	case "/":
		e.prevLvl = e.level
		e.ensureSearchIndex()
		e.level = levelSearch
		return false, "", true
	case "up", "k":
		cur := e.currentCursor()
		if *cur > 0 {
			*cur--
		}
		return false, "", true
	case "down", "j":
		cur := e.currentCursor()
		if *cur < e.currentLen()-1 {
			*cur++
		}
		return false, "", true
	case "left", "h", "backspace", "esc":
		switch e.level {
		case levelTracks:
			return true, "", true
		case levelModules:
			e.level = levelTracks
		case levelSections:
			e.level = levelModules
		case levelLabs:
			if len(e.sections) <= 1 {
				e.level = levelModules
			} else {
				e.level = levelSections
			}
		}
		return false, "", true
	case "enter", "right", "l":
		return false, e.drillForward(), true
	}
	return false, "", false
}

func (e *explorerModel) openModuleDirect(moduleID string) {
	for ti, t := range e.tracks {
		for mi, ms := range t.Modules {
			if ms.Module.ID == moduleID {
				e.trackIdx = ti
				e.moduleIdx = mi
				secs, _ := cache.LoadModuleSections(e.baseDir, moduleID)
				e.sections = secs
				e.sectionIdx = 0
				e.labIdx = 0
				if len(secs) == 1 {
					e.level = levelLabs
				} else {
					e.level = levelSections
				}
				return
			}
		}
	}
}

func (e *explorerModel) drillForward() string {
	switch e.level {
	case levelTracks:
		if e.trackIdx < len(e.tracks) {
			e.moduleIdx = 0
			e.level = levelModules
		}
	case levelModules:
		if e.trackIdx < len(e.tracks) && e.moduleIdx < len(e.tracks[e.trackIdx].Modules) {
			mod := e.tracks[e.trackIdx].Modules[e.moduleIdx].Module
			secs, _ := cache.LoadModuleSections(e.baseDir, mod.ID)
			e.sections = secs
			e.sectionIdx = 0
			e.labIdx = 0
			if len(secs) == 1 {
				e.level = levelLabs
			} else if len(secs) > 1 {
				e.level = levelSections
			}
		}
	case levelSections:
		if e.sectionIdx < len(e.sections) {
			e.labIdx = 0
			e.level = levelLabs
		}
	case levelLabs:
		if e.sectionIdx < len(e.sections) && e.labIdx < len(e.sections[e.sectionIdx].Labs) {
			return e.sections[e.sectionIdx].Labs[e.labIdx].ID
		}
	}
	return ""
}
