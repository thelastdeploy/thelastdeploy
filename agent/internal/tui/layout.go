package tui

import (
	"strings"
	"time"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"
	"github.com/thelastdeploy/agent/internal/ui"
)

var spinFrames = []string{"|", "/", "-", "\\"}

type spinTickMsg struct{}

type keyHint struct {
	key  string
	desc string
}

func tickSpinner() tea.Cmd {
	return tea.Tick(120*time.Millisecond, func(time.Time) tea.Msg {
		return spinTickMsg{}
	})
}

func wrapPanel(width int, content string) string {
	trimmed := strings.TrimSuffix(content, "\n")
	if width >= 80 {
		return panelBoxStyle.Width(width-4).Render(trimmed) + "\n"
	}
	return ui.Divider(max(20, width-2)) + "\n" + trimmed + "\n"
}

func renderHeaderBar(w int, isLoggedIn bool, username, org, activeLab string) string {
	var left string
	if !isLoggedIn {
		left = brandPillStyle.Render("TLD") + " " + ui.Warning.Render("not logged in")
	} else {
		if username == "" {
			username = "authenticated"
		}
		if org == "" {
			org = "tld"
		}
		left = brandPillStyle.Render("TLD") + " " + ui.SectionHdr.Render(username) + " " + workspacePillStyle.Render("Workspace: "+org)
	}
	right := ""
	if activeLab != "" {
		right = activePillStyle.Render("ACTIVE: " + activeLab)
	}

	innerW := max(10, w-2)
	gap := max(1, innerW-lipgloss.Width(left)-lipgloss.Width(right))
	return headerBarStyle.Width(w).Render(left + strings.Repeat(" ", gap) + right)
}

func renderFooterBar(w int, pairs []keyHint) string {
	parts := make([]string, 0, len(pairs))
	for _, p := range pairs {
		parts = append(parts, footerKeyStyle.Render(p.key)+" "+footerDescStyle.Render(p.desc))
	}
	joined := strings.Join(parts, footerDescStyle.Render("  ·  "))
	if lipgloss.Width(joined) > w-2 {
		plain := make([]string, 0, len(pairs))
		for _, p := range pairs {
			plain = append(plain, p.key+":"+p.desc)
		}
		joined = footerDescStyle.Render(ui.Truncate(strings.Join(plain, " "), max(10, w-2)))
	}
	return footerBarStyle.Width(w).Render(joined)
}

func joinSideBySide(left, right string, leftW, rows int) string {
	lLines := strings.Split(strings.TrimSuffix(left, "\n"), "\n")
	rLines := strings.Split(strings.TrimSuffix(right, "\n"), "\n")
	total := min(rows+2, max(len(lLines), len(rLines)))
	var out strings.Builder
	for i := 0; i < total; i++ {
		l, r := "", ""
		if i < len(lLines) {
			l = lLines[i]
		}
		if i < len(rLines) {
			r = rLines[i]
		}
		pad := max(1, leftW-len([]rune(stripANSI(l)))+1)
		out.WriteString(l + strings.Repeat(" ", pad) + r + "\n")
	}
	return out.String()
}

func stripANSI(s string) string {
	var b strings.Builder
	inEsc := false
	for _, r := range s {
		if r == '\x1b' {
			inEsc = true
			continue
		}
		if inEsc {
			if (r >= 'a' && r <= 'z') || (r >= 'A' && r <= 'Z') {
				inEsc = false
			}
			continue
		}
		b.WriteRune(r)
	}
	return b.String()
}
