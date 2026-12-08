package tui

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/ui"
)

type syncDoneMsg struct {
	summary string
	err     error
	tracks  []cache.TrackGroup
}

type syncRow struct {
	isHeader bool
	left     string
	right    string
}

type syncModel struct {
	workspace string
	running   bool
	frame     int
	summary   string
	err       error
	rows      []syncRow
	modCount  int
	labCount  int
	scroll    int
}

func newSyncModel(workspace string) syncModel {
	return syncModel{
		workspace: workspace,
		running:   true,
	}
}

func runSyncCmd(fn func() error, challengesDir string) tea.Cmd {
	return func() tea.Msg {
		out, err := captureOutput(fn)
		tracks, _ := cache.LoadTracks(challengesDir)
		summary := ""
		for _, line := range strings.Split(strings.TrimSpace(out), "\n") {
			t := strings.TrimSpace(line)
			if t != "" {
				summary = t
			}
		}
		if summary == "" && err == nil {
			summary = "Sync complete."
		}
		return syncDoneMsg{
			summary: summary,
			err:     err,
			tracks:  tracks,
		}
	}
}

func (s *syncModel) advanceSpinner() {
	s.frame++
}

func (s *syncModel) setResult(msg syncDoneMsg) {
	s.running = false
	s.summary = msg.summary
	s.err = msg.err
	s.scroll = 0
	s.modCount, s.labCount = 0, 0
	s.rows = nil

	for _, t := range msg.tracks {
		s.modCount += len(t.Modules)
		s.labCount += t.TotalLabs
		s.rows = append(s.rows, syncRow{
			isHeader: true,
			left:     t.Name,
			right:    ui.Plural(len(t.Modules), "module", "modules") + " · " + ui.Plural(t.TotalLabs, "lab", "labs"),
		})
		for _, ms := range t.Modules {
			diff := ms.Module.Difficulty
			if diff == "" {
				diff = "core"
			}
			s.rows = append(s.rows, syncRow{
				isHeader: false,
				left:     ms.Module.ID,
				right:    renderDifficultyBadge(diff) + " " + ui.Muted.Render(ui.Plural(ms.LabCount, "lab", "labs")),
			})
		}
	}
}

func (s *syncModel) handleKey(msg tea.KeyMsg, bodyHeight int) (back, resync bool) {
	if s.running {
		return false, false
	}
	maxView := max(4, bodyHeight-6)
	maxScroll := max(0, len(s.rows)-maxView)

	switch msg.String() {
	case "esc", "enter", "backspace", "left", "h":
		return true, false
	case "r":
		return false, true
	case "up", "k":
		if s.scroll > 0 {
			s.scroll--
		}
	case "down", "j":
		if s.scroll < maxScroll {
			s.scroll++
		}
	case "pgup":
		s.scroll = max(0, s.scroll-maxView)
	case "pgdown":
		s.scroll = min(maxScroll, s.scroll+maxView)
	}
	return false, false
}

func (s syncModel) view(width, height int) string {
	var b strings.Builder
	maxView := max(4, height-6)
	end := min(len(s.rows), s.scroll+maxView)
	titleLine := breadcrumbStyle.Render("Home › Sync Curriculum")
	if !s.running && len(s.rows) > maxView {
		titleLine += "  " + ui.Muted.Render(fmt.Sprintf("[%d-%d / %d]", s.scroll+1, end, len(s.rows)))
	}
	b.WriteString(titleLine + "\n")

	if s.running {
		spin := ui.Accent.Render(spinFrames[s.frame%len(spinFrames)])
		barW := 24
		pos := s.frame % (barW - 6)
		bar := strings.Repeat(" ", pos) + "======" + strings.Repeat(" ", barW-6-pos)
		loader := fmt.Sprintf(
			"\n  %s Syncing workspace '%s'...\n\n  [%s]\n\n  %s\n",
			spin,
			ui.Accent.Render(s.workspace),
			ui.Success.Render(bar),
			ui.Muted.Render("Checking offline queue and fetching curriculum bundle..."),
		)
		b.WriteString(wrapPanel(width, loader))
		return b.String()
	}

	var statusLine string
	if s.err != nil {
		statusLine = ui.Danger.Render("[x] ") + s.err.Error()
	} else {
		statusLine = ui.Success.Render("[ok] ") + s.summary + "  " +
			ui.Muted.Render("("+ui.Plural(s.modCount, "module", "modules")+" · "+ui.Plural(s.labCount, "lab", "labs")+")")
	}

	var listBuf strings.Builder
	listBuf.WriteString("  " + statusLine + "\n")
	if len(s.rows) > 0 {
		listBuf.WriteString("  " + ui.Divider(max(20, width-10)) + "\n")
	}

	rowW := width - 8
	if width < 80 {
		rowW = width - 4
	}
	for i := s.scroll; i < end; i++ {
		r := s.rows[i]
		if r.isHeader {
			line := fmt.Sprintf("  %s  %s", ui.HeaderTitle.Render(r.left), ui.Muted.Render("("+r.right+")"))
			listBuf.WriteString(line + "\n")
			continue
		}
		leftTxt := ui.Truncate(r.left, max(12, rowW-28))
		prefix := "    " + ui.Success.Render("[ok]") + " " + leftTxt
		rightPlain := stripANSI(r.right)
		pad := max(1, rowW-len([]rune(stripANSI(prefix)))-len([]rune(rightPlain)))
		listBuf.WriteString(prefix + strings.Repeat(" ", pad) + r.right + "\n")
	}

	b.WriteString(wrapPanel(width, listBuf.String()))
	return b.String()
}
