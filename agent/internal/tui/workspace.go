package tui

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/ui"
)

type workspaceLoadedMsg struct {
	orgs []api.OrganizationItem
	err  error
}

type workspaceModel struct {
	orgs    []api.OrganizationItem
	active  string
	cursor  int
	errMsg  string
	loading bool
}

func (w *workspaceModel) beginLoad(cfg *config.Config) tea.Cmd {
	w.active = cfg.ActiveOrgSlug()
	w.errMsg = ""
	w.orgs = nil
	if cfg.AuthToken == "" {
		w.errMsg = "Not logged in. Run 'tld login' first."
		w.loading = false
		return nil
	}
	w.loading = true
	return func() tea.Msg {
		orgs, err := api.ListOrganizations(cfg)
		return workspaceLoadedMsg{orgs: orgs, err: err}
	}
}

func (w *workspaceModel) applyLoaded(msg workspaceLoadedMsg) {
	w.loading = false
	if msg.err != nil {
		w.errMsg = msg.err.Error()
		return
	}
	w.orgs = msg.orgs
	w.errMsg = ""
	for i, o := range w.orgs {
		if o.Slug == w.active {
			w.cursor = i
			break
		}
	}
}

// handleKey returns (backToMenu, switchedSlug, switchedType).
func (w *workspaceModel) handleKey(msg tea.KeyMsg) (bool, string, string) {
	switch msg.String() {
	case "esc", "left", "h", "backspace":
		return true, "", ""
	case "up", "k":
		if !w.loading && w.cursor > 0 {
			w.cursor--
		}
	case "down", "j":
		if !w.loading && w.cursor < len(w.orgs)-1 {
			w.cursor++
		}
	case "enter":
		if !w.loading && w.cursor >= 0 && w.cursor < len(w.orgs) {
			org := w.orgs[w.cursor]
			orgType := org.Type
			if org.IsPlatform || orgType == "platform" {
				orgType = "platform"
			}
			return true, org.Slug, orgType
		}
	}
	return false, "", ""
}

func (w workspaceModel) view(width int) string {
	var b strings.Builder
	title := breadcrumbStyle.Render("Home › Switch Workspace")
	if !w.loading && w.errMsg == "" {
		title += "  " + ui.Muted.Render(fmt.Sprintf("[%d available]", len(w.orgs)))
	}
	b.WriteString(title + "\n")

	if w.loading {
		b.WriteString(wrapPanel(width, "\n  "+ui.Accent.Render("Loading workspaces...")+"\n"))
		return b.String()
	}

	if w.errMsg != "" {
		b.WriteString(wrapPanel(width, "  "+ui.Warning.Render(w.errMsg)+"\n  "+ui.Muted.Render("Press Esc or Backspace to return.")))
		return b.String()
	}

	if len(w.orgs) == 0 {
		b.WriteString(wrapPanel(width, "  "+ui.Muted.Render("No workspaces available.")))
		return b.String()
	}

	framed := width >= 80
	listW := width - 2
	if framed {
		listW = width - 8
	}

	var listBuf strings.Builder
	for i, o := range w.orgs {
		roleStr := strings.Join(o.Roles, ", ")
		if roleStr == "" {
			roleStr = "member"
		}

		rightPlain := fmt.Sprintf("%s · %d XP", roleStr, o.TotalXP)
		rightStyled := ui.Accent.Render(roleStr) + ui.Muted.Render(fmt.Sprintf(" · %d XP", o.TotalXP))

		leftPlain := fmt.Sprintf("  %s (%s)", o.Name, o.Slug)
		maxLeft := max(12, listW-len([]rune(rightPlain))-4)
		leftTxt := ui.Truncate(leftPlain, maxLeft)
		pad := max(1, listW-len([]rune(leftTxt))-len([]rune(rightPlain)))

		if i == w.cursor {
			line := leftTxt + strings.Repeat(" ", pad) + rightPlain
			listBuf.WriteString(selectedRowStyle.Width(listW).Render(line) + "\n")
		} else {
			line := leftTxt + strings.Repeat(" ", pad) + rightStyled
			listBuf.WriteString(normalRowStyle.Render(line) + "\n")
		}
	}

	b.WriteString(wrapPanel(width, listBuf.String()))
	return b.String()
}
