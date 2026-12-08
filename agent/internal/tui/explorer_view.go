package tui

import (
	"fmt"
	"strings"

	"github.com/thelastdeploy/agent/internal/ui"
)

func (e explorerModel) breadcrumb() string {
	parts := []string{"Home", "Tracks"}
	if e.level >= levelModules && e.trackIdx < len(e.tracks) {
		parts = append(parts, e.tracks[e.trackIdx].Name)
	}
	if e.level >= levelSections && e.trackIdx < len(e.tracks) && e.moduleIdx < len(e.tracks[e.trackIdx].Modules) {
		parts = append(parts, e.tracks[e.trackIdx].Modules[e.moduleIdx].Module.ID)
	}
	if e.level == levelLabs && e.sectionIdx < len(e.sections) {
		parts = append(parts, e.sections[e.sectionIdx].Section.Title)
	}
	if e.level == levelSearch {
		parts = append(parts, "Search")
	}
	return strings.Join(parts, " › ")
}

func (e explorerModel) view(width, height int) string {
	var b strings.Builder
	total := e.currentLen()
	pos := ""
	if total > 0 {
		pos = "  " + ui.Muted.Render(fmt.Sprintf("[%d / %d]", *e.currentCursor()+1, total))
	}
	b.WriteString(breadcrumbStyle.Render(ui.Truncate(e.breadcrumb(), max(15, width-16))) + pos + "\n")
	if e.level == levelSearch {
		b.WriteString(searchPromptStyle.Render("/ ") + e.searchQuery + "_\n")
	}

	if len(e.tracks) == 0 {
		b.WriteString(ui.Divider(max(20, width-2)) + "\n")
		b.WriteString(ui.Warning.Render("No synced modules in this workspace.") + "\n")
		b.WriteString(ui.Muted.Render("Return to Home Menu and select Sync Curriculum (s).") + "\n")
		return b.String()
	}

	rowsHeight := height - 3
	if e.level == levelSearch {
		rowsHeight--
	}
	if rowsHeight < 3 {
		rowsHeight = 3
	}

	showPreview := width >= 92 && rowsHeight >= 6
	listW := width - 2
	previewW := 0
	if showPreview {
		previewW = 36
		listW = width - previewW - 9
	} else if width >= 80 {
		listW = width - 8
	}

	listView := e.renderList(listW, rowsHeight)
	if showPreview {
		framedList := panelBoxStyle.Width(listW + 4).Height(rowsHeight).Render(strings.TrimSuffix(listView, "\n"))
		preview := previewBoxStyle.Width(previewW).Height(rowsHeight).Render(e.renderPreview(previewW - 4))
		b.WriteString(joinSideBySide(framedList, preview, listW+6, rowsHeight+2))
		return b.String()
	}
	b.WriteString(wrapPanel(width, listView))
	return b.String()
}

func (e explorerModel) renderList(listW, maxRows int) string {
	type row struct {
		left  string
		right string
	}
	var rows []row
	cur := *e.currentCursor()

	switch e.level {
	case levelTracks:
		for _, t := range e.tracks {
			rows = append(rows, row{
				left:  t.Name,
				right: ui.Plural(len(t.Modules), "module", "modules") + " · " + ui.Plural(t.TotalLabs, "lab", "labs"),
			})
		}
	case levelModules:
		for _, ms := range e.tracks[e.trackIdx].Modules {
			diff := ms.Module.Difficulty
			if diff == "" {
				diff = "core"
			}
			rows = append(rows, row{
				left:  ms.Module.ID,
				right: renderDifficultyBadge(diff) + " " + ui.Muted.Render(ui.Plural(ms.LabCount, "lab", "labs")),
			})
		}
	case levelSections:
		for _, s := range e.sections {
			rows = append(rows, row{
				left:  s.Section.Title,
				right: ui.Plural(len(s.Labs), "lab", "labs"),
			})
		}
	case levelLabs:
		for _, l := range e.sections[e.sectionIdx].Labs {
			title := l.Title
			if title == "" {
				title = l.ID
			}
			rows = append(rows, row{
				left:  title,
				right: l.ID,
			})
		}
	case levelSearch:
		for _, sr := range e.searchResults {
			tag := "[lab]"
			if sr.kind == "module" {
				tag = "[module]"
			}
			rows = append(rows, row{
				left:  tag + " " + sr.id,
				right: sr.title,
			})
		}
	}

	if len(rows) == 0 {
		return ui.Muted.Render("  (no matches)") + "\n"
	}

	start := 0
	if cur >= maxRows {
		start = cur - maxRows + 1
	}
	end := min(len(rows), start+maxRows)

	var out strings.Builder
	for i := start; i < end; i++ {
		prefix := "  "
		rightW := 0
		if listW >= 46 && rows[i].right != "" {
			rightW = min(28, listW/2)
		}
		leftMax := listW - len(prefix) - rightW - 2
		leftTxt := ui.Truncate(rows[i].left, max(8, leftMax))
		line := prefix + leftTxt
		if rightW > 0 {
			rightPlain := stripANSI(rows[i].right)
			rightTxt := rows[i].right
			if len([]rune(rightPlain)) > rightW {
				rightTxt = ui.Truncate(rightPlain, rightW)
			}
			pad := max(1, listW-len([]rune(line))-len([]rune(stripANSI(rightTxt))))
			line = line + strings.Repeat(" ", pad) + rightTxt
		}
		if i == cur {
			out.WriteString(selectedRowStyle.Width(listW).Render(stripANSI(line)) + "\n")
		} else {
			out.WriteString(normalRowStyle.Render(line) + "\n")
		}
	}
	return out.String()
}

func (e explorerModel) renderPreview(w int) string {
	switch e.level {
	case levelTracks:
		if e.trackIdx < len(e.tracks) {
			t := e.tracks[e.trackIdx]
			return fmt.Sprintf("%s\n\nModules: %d\nLabs:    %d\n\n%s",
				ui.HeaderTitle.Render(t.Name), len(t.Modules), t.TotalLabs,
				ui.Muted.Render("Press Enter to browse modules."))
		}
	case levelModules:
		if e.trackIdx < len(e.tracks) && e.moduleIdx < len(e.tracks[e.trackIdx].Modules) {
			m := e.tracks[e.trackIdx].Modules[e.moduleIdx].Module
			return fmt.Sprintf("%s\n%s\n\nDifficulty: %s\nEst. Time:  %dm\n\n%s",
				ui.HeaderTitle.Render(ui.Truncate(m.Title, w)),
				ui.Muted.Render(m.ID),
				m.Difficulty,
				m.EstimatedMinutes,
				ui.Muted.Render(ui.Truncate(m.Description, w*4)))
		}
	case levelSections:
		if e.sectionIdx < len(e.sections) {
			s := e.sections[e.sectionIdx]
			return fmt.Sprintf("%s\n\nLabs: %d\n\n%s",
				ui.HeaderTitle.Render(ui.Truncate(s.Section.Title, w)),
				len(s.Labs),
				ui.Muted.Render("Press Enter to view labs."))
		}
	case levelLabs:
		if e.sectionIdx < len(e.sections) && e.labIdx < len(e.sections[e.sectionIdx].Labs) {
			l := e.sections[e.sectionIdx].Labs[e.labIdx]
			profile := "tld-ubuntu"
			if l.Environment != nil && l.Environment.Profile != "" {
				profile = l.Environment.Profile
			}
			return fmt.Sprintf("%s\n%s\n\nProfile: %s\nTime:    %dm\n\n%s",
				ui.HeaderTitle.Render(ui.Truncate(l.Title, w)),
				ui.Muted.Render(l.ID),
				profile,
				l.EstimatedMins,
				ui.Success.Render("Enter: Start this lab"))
		}
	case levelSearch:
		if e.searchIdx < len(e.searchResults) {
			sr := e.searchResults[e.searchIdx]
			hint := "Enter: Open module"
			if sr.kind == "lab" {
				hint = "Enter: Start this lab"
			}
			return fmt.Sprintf("%s\n%s\n\n%s\n\n%s",
				ui.HeaderTitle.Render(ui.Truncate(sr.title, w)),
				ui.Muted.Render(sr.id),
				ui.Muted.Render(sr.sub),
				ui.Success.Render(hint))
		}
	}
	return ""
}

