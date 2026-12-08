package tui

import (
	"strings"

	"github.com/charmbracelet/lipgloss"
	"github.com/thelastdeploy/agent/internal/ui"
)

var (
	headerBarStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(ui.TextColor).
			Background(ui.CardBg).
			Padding(0, 1)

	brandPillStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(lipgloss.Color("#09090b")).
			Background(ui.BrandColor).
			Padding(0, 1)

	workspacePillStyle = lipgloss.NewStyle().
				Bold(true).
				Foreground(ui.AccentColor).
				Background(lipgloss.Color("#14261c")).
				Padding(0, 1)

	activePillStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(lipgloss.Color("#09090b")).
			Background(ui.AccentColor).
			Padding(0, 1)

	footerBarStyle = lipgloss.NewStyle().
			Background(ui.CardBg).
			Padding(0, 1)

	footerKeyStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(ui.AccentColor)

	footerDescStyle = lipgloss.NewStyle().
			Foreground(ui.MutedColor)

	summaryCardStyle = lipgloss.NewStyle().
				Border(lipgloss.RoundedBorder()).
				BorderForeground(ui.SubtleColor).
				Background(ui.CardBg).
				Padding(0, 1)

	panelBoxStyle = lipgloss.NewStyle().
			Border(lipgloss.RoundedBorder()).
			BorderForeground(ui.SubtleColor).
			Padding(0, 1)

	selectedRowStyle = lipgloss.NewStyle().
				Bold(true).
				Foreground(ui.AccentColor).
				Background(ui.HighlightBg)

	normalRowStyle = lipgloss.NewStyle().
			Foreground(ui.TextColor)

	breadcrumbStyle = lipgloss.NewStyle().
			Bold(true).
			Foreground(ui.BrandColor)

	previewBoxStyle = lipgloss.NewStyle().
			Border(lipgloss.RoundedBorder()).
			BorderForeground(ui.SubtleColor).
			Padding(0, 1)

	searchPromptStyle = lipgloss.NewStyle().
				Bold(true).
				Foreground(ui.WarnColor)
)

func renderDifficultyBadge(diff string) string {
	d := strings.ToLower(strings.TrimSpace(diff))
	if d == "" {
		d = "core"
	}
	var fg lipgloss.Color
	switch d {
	case "foundational":
		fg = ui.AccentColor
	case "beginner":
		fg = lipgloss.Color("#38bdf8")
	case "intermediate":
		fg = ui.WarnColor
	case "advanced":
		fg = ui.ErrorColor
	case "expert":
		fg = lipgloss.Color("#c084fc")
	default:
		fg = ui.MutedColor
	}
	return lipgloss.NewStyle().Foreground(fg).Render("[" + d + "]")
}
