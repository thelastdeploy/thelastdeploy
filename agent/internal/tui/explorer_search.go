package tui

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/cache"
)

type searchEntry struct {
	kind   string // "lab" or "module"
	id     string
	title  string
	sub    string
	module *cache.Module
	lab    *cache.Lab
}

func (e *explorerModel) ensureSearchIndex() {
	if e.allEntries != nil {
		return
	}
	var entries []searchEntry
	for _, t := range e.tracks {
		for _, ms := range t.Modules {
			entries = append(entries, searchEntry{
				kind:   "module",
				id:     ms.Module.ID,
				title:  ms.Module.Title,
				sub:    fmt.Sprintf("track:%s (%d labs)", t.Name, ms.LabCount),
				module: ms.Module,
			})
			labs, _ := cache.LoadLabsForModule(e.baseDir, ms.Module.ID)
			for _, l := range labs {
				entries = append(entries, searchEntry{
					kind:   "lab",
					id:     l.ID,
					title:  l.Title,
					sub:    ms.Module.ID,
					module: ms.Module,
					lab:    l,
				})
			}
		}
	}
	e.allEntries = entries
	e.applySearchFilter()
}

func (e *explorerModel) applySearchFilter() {
	q := strings.ToLower(strings.TrimSpace(e.searchQuery))
	var out []searchEntry
	for _, item := range e.allEntries {
		if q == "" || strings.Contains(strings.ToLower(item.id), q) || strings.Contains(strings.ToLower(item.title), q) {
			out = append(out, item)
		}
	}
	e.searchResults = out
	if e.searchIdx >= len(out) {
		e.searchIdx = max(0, len(out)-1)
	}
}

func (e *explorerModel) handleSearchKey(msg tea.KeyMsg) (bool, string, bool) {
	key := msg.String()
	switch key {
	case "esc", "/":
		e.level = e.prevLvl
		e.searchQuery = ""
		return false, "", true
	case "up", "ctrl+p":
		if e.searchIdx > 0 {
			e.searchIdx--
		}
		return false, "", true
	case "down", "ctrl+n":
		if e.searchIdx < len(e.searchResults)-1 {
			e.searchIdx++
		}
		return false, "", true
	case "backspace":
		if len(e.searchQuery) > 0 {
			r := []rune(e.searchQuery)
			e.searchQuery = string(r[:len(r)-1])
			e.applySearchFilter()
		} else {
			e.level = e.prevLvl
		}
		return false, "", true
	case "enter":
		if e.searchIdx >= 0 && e.searchIdx < len(e.searchResults) {
			sel := e.searchResults[e.searchIdx]
			if sel.kind == "lab" && sel.lab != nil {
				return false, sel.lab.ID, true
			}
			if sel.kind == "module" && sel.module != nil {
				e.openModuleDirect(sel.module.ID)
			}
		}
		return false, "", true
	default:
		if len(msg.Runes) > 0 {
			e.searchQuery += string(msg.Runes)
			e.applySearchFilter()
		}
		return false, "", true
	}
}

