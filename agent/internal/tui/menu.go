package tui

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/ui"
)

type menuItem struct {
	id       string
	label    string
	desc     string
	shortcut string
}

type menuModel struct {
	items  []menuItem
	cursor int
}

func newMenuModel(activeLabID string, isLoggedIn bool) menuModel {
	var items []menuItem
	if activeLabID != "" {
		items = append(items,
			menuItem{id: "attach", label: "Attach to " + activeLabID, desc: "Re-enter the running lab container shell", shortcut: "a"},
			menuItem{id: "check", label: "Check Solution", desc: "Run the validator on " + activeLabID, shortcut: "c"},
			menuItem{id: "stop", label: "Stop Lab", desc: "Destroy the active container environment", shortcut: "x"},
		)
	}
	items = append(items,
		menuItem{id: "browse", label: "Browse Labs", desc: "Explore tracks, modules, sections, and labs", shortcut: "b"},
		menuItem{id: "sync", label: "Sync Curriculum", desc: "Download latest modules and labs for this workspace", shortcut: "s"},
		menuItem{id: "workspace", label: "Switch Workspace", desc: "Change active organization workspace", shortcut: "w"},
		menuItem{id: "status", label: "System Status", desc: "Show compact environment, auth, and queue summary", shortcut: "i"},
		menuItem{id: "doctor", label: "System Doctor", desc: "Check Docker, tools, and API connectivity", shortcut: "d"},
	)
	if isLoggedIn {
		items = append(items, menuItem{id: "logout", label: "Logout", desc: "Remove saved credentials from this device", shortcut: "o"})
	} else {
		items = append(items, menuItem{id: "login", label: "Login", desc: "Authenticate with The Last Deploy", shortcut: "l"})
	}
	items = append(items,
		menuItem{id: "version", label: "Version", desc: "Show CLI version and build info", shortcut: "v"},
		menuItem{id: "quit", label: "Quit", desc: "Exit TLD", shortcut: "q"},
	)
	return menuModel{items: items}
}

func (m *menuModel) handleKey(msg tea.KeyMsg) (selectedID string, handled bool) {
	switch msg.String() {
	case "up", "k":
		if m.cursor > 0 {
			m.cursor--
		}
		return "", true
	case "down", "j":
		if m.cursor < len(m.items)-1 {
			m.cursor++
		}
		return "", true
	case "enter", "right", "l":
		if m.cursor >= 0 && m.cursor < len(m.items) {
			return m.items[m.cursor].id, true
		}
		return "", true
	}

	for _, it := range m.items {
		if it.shortcut != "" && msg.String() == it.shortcut {
			return it.id, true
		}
	}
	return "", false
}

func (m menuModel) view(width, height int, isLoggedIn bool, workspaceLabel, activeLab string, modCount, labCount int) string {
	var b strings.Builder

	cardW := max(28, width-4)
	activeTxt := ui.Muted.Render("None")
	if activeLab != "" {
		activeTxt = ui.Success.Render(activeLab)
	}

	var topLeftLabel, topLeftVal string
	if isLoggedIn {
		topLeftLabel = "Workspace:"
		topLeftVal = ui.Accent.Render(ui.Truncate(workspaceLabel, max(12, cardW/2-12)))
	} else {
		topLeftLabel = "Auth:"
		topLeftVal = ui.Warning.Render("Not logged in (press 'l')")
	}

	cardContent := fmt.Sprintf(
		"%s %s   %s %s\n%s %s, %s   %s %s",
		ui.Muted.Render(topLeftLabel), topLeftVal,
		ui.Muted.Render("Active Lab:"), activeTxt,
		ui.Muted.Render("Synced:"), ui.Plural(modCount, "module", "modules"), ui.Plural(labCount, "lab", "labs"),
		ui.Muted.Render("Tip:"), ui.Muted.Render("Press '/' inside Browse to search"),
	)
	if width < 68 {
		cardContent = fmt.Sprintf(
			"%s %s\n%s %s · %s\n%s %s",
			ui.Muted.Render(topLeftLabel), topLeftVal,
			ui.Muted.Render("Synced:"), ui.Plural(modCount, "module", "modules"), ui.Plural(labCount, "lab", "labs"),
			ui.Muted.Render("Active:"), activeTxt,
		)
	}
	b.WriteString(summaryCardStyle.Width(cardW).Render(cardContent) + "\n")

	framed := width >= 80
	listWidth := width - 2
	if framed {
		listWidth = width - 8
	}
	showDesc := width >= 72

	cardLines := strings.Count(b.String(), "\n")
	maxRows := max(4, height-cardLines-2)
	start := 0
	if m.cursor >= maxRows {
		start = m.cursor - maxRows + 1
	}
	end := min(len(m.items), start+maxRows)

	var listBuf strings.Builder
	for i := start; i < end; i++ {
		it := m.items[i]
		tag := ""
		if it.shortcut != "" {
			tag = fmt.Sprintf("[%s] ", it.shortcut)
		}
		line := "  " + tag + it.label
		if showDesc {
			descTxt := ui.Truncate(it.desc, max(10, listWidth-36))
			if i == m.cursor {
				line = fmt.Sprintf("%-34s %s", ui.Truncate(line, 33), descTxt)
			} else {
				line = fmt.Sprintf("%-34s %s", ui.Truncate(line, 33), ui.Muted.Render(descTxt))
			}
		} else {
			line = ui.Truncate(line, listWidth)
		}

		if i == m.cursor {
			listBuf.WriteString(selectedRowStyle.Width(listWidth).Render(line) + "\n")
		} else {
			listBuf.WriteString(normalRowStyle.Render(line) + "\n")
		}
	}

	if framed {
		b.WriteString(panelBoxStyle.Width(cardW).Render(strings.TrimSuffix(listBuf.String(), "\n")) + "\n")
	} else {
		b.WriteString(breadcrumbStyle.Render("  Menu") + "\n" + listBuf.String())
	}
	return b.String()
}
