package ui

import (
	"fmt"
	"strings"

	"github.com/charmbracelet/lipgloss"
)

var (
	BrandColor     = lipgloss.Color("#22c55e") // Emerald green matching web --accent-primary
	BrandDarkColor = lipgloss.Color("#16a34a") // Deep emerald green
	AccentColor    = lipgloss.Color("#4ade80") // Bright emerald highlight
	WarnColor      = lipgloss.Color("#f59e0b") // Amber
	ErrorColor     = lipgloss.Color("#ef4444") // Red
	MutedColor     = lipgloss.Color("#a1a1aa") // Zinc-400
	SubtleColor    = lipgloss.Color("#3f3f46") // Zinc-700 border
	TextColor      = lipgloss.Color("#f4f4f5") // Zinc-100
	CardBg         = lipgloss.Color("#18181b") // Zinc-900
	HighlightBg    = lipgloss.Color("#1f2e24") // Subtle emerald-tinted dark highlight

	HeaderTitle = lipgloss.NewStyle().Bold(true).Foreground(BrandColor)
	SectionHdr  = lipgloss.NewStyle().Bold(true).Foreground(TextColor)
	Muted       = lipgloss.NewStyle().Foreground(MutedColor)
	Success     = lipgloss.NewStyle().Bold(true).Foreground(AccentColor)
	Warning     = lipgloss.NewStyle().Bold(true).Foreground(WarnColor)
	Danger      = lipgloss.NewStyle().Bold(true).Foreground(ErrorColor)
	Accent      = lipgloss.NewStyle().Foreground(BrandColor)
	Badge       = lipgloss.NewStyle().Bold(true).Padding(0, 1)
)

// Truncate shortens s to maxLen runes, appending "…" if truncated.
func Truncate(s string, maxLen int) string {
	if maxLen <= 0 {
		return ""
	}
	r := []rune(s)
	if len(r) <= maxLen {
		return s
	}
	if maxLen <= 1 {
		return string(r[:maxLen])
	}
	return string(r[:maxLen-1]) + "…"
}

// Divider renders a clean horizontal rule of width w.
func Divider(w int) string {
	if w < 10 {
		w = 10
	}
	return lipgloss.NewStyle().Foreground(SubtleColor).Render(strings.Repeat("─", w))
}

// Plural formats a count with the singular or plural noun (e.g. "1 module", "7 modules").
func Plural(n int, singular, plural string) string {
	if n == 1 {
		return fmt.Sprintf("%d %s", n, singular)
	}
	return fmt.Sprintf("%d %s", n, plural)
}
