package tui

import (
	"fmt"
	"io"
	"os"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/ui"
)

type outputDoneMsg struct {
	title  string
	output string
	err    error
}

type outputModel struct {
	title   string
	running bool
	frame   int
	lines   []string
	err     error
	scroll  int
}

func newOutputModel(title string) outputModel {
	return outputModel{
		title:   title,
		running: true,
	}
}

func runCapturedCmd(title string, fn func() error) tea.Cmd {
	return func() tea.Msg {
		out, err := captureOutput(fn)
		return outputDoneMsg{
			title:  title,
			output: out,
			err:    err,
		}
	}
}

func captureOutput(fn func() error) (string, error) {
	if fn == nil {
		return "", nil
	}
	origOut := os.Stdout
	origErr := os.Stderr
	r, w, pipeErr := os.Pipe()
	if pipeErr != nil {
		return "", fn()
	}

	os.Stdout = w
	os.Stderr = w

	var buf strings.Builder
	doneCh := make(chan struct{})
	go func() {
		_, _ = io.Copy(&buf, r)
		close(doneCh)
	}()

	err := fn()

	_ = w.Close()
	os.Stdout = origOut
	os.Stderr = origErr
	<-doneCh
	_ = r.Close()

	return strings.TrimRight(buf.String(), "\n"), err
}

func (o *outputModel) advanceSpinner() {
	o.frame = (o.frame + 1) % len(spinFrames)
}

func (o *outputModel) setResult(msg outputDoneMsg) {
	o.running = false
	o.err = msg.err
	raw := strings.TrimSpace(msg.output)
	if raw == "" && msg.err == nil {
		raw = "Done."
	}
	if raw != "" {
		o.lines = strings.Split(raw, "\n")
	}
	if msg.err != nil {
		o.lines = append(o.lines, "", ui.Danger.Render("Error: "+msg.err.Error()))
	}
	o.scroll = 0
}

func (o *outputModel) handleKey(msg tea.KeyMsg, bodyHeight int) (back bool) {
	if o.running {
		return false
	}
	maxView := max(4, bodyHeight-4)
	maxScroll := max(0, len(o.lines)-maxView)

	switch msg.String() {
	case "esc", "enter", "backspace", "left", "h":
		return true
	case "up", "k":
		if o.scroll > 0 {
			o.scroll--
		}
	case "down", "j":
		if o.scroll < maxScroll {
			o.scroll++
		}
	case "pgup":
		o.scroll = max(0, o.scroll-maxView)
	case "pgdown":
		o.scroll = min(maxScroll, o.scroll+maxView)
	}
	return false
}

func (o outputModel) view(width, height int) string {
	var b strings.Builder
	titleLine := breadcrumbStyle.Render("Home › " + o.title)
	maxView := max(4, height-4)
	if !o.running && len(o.lines) > maxView {
		endIdx := min(len(o.lines), o.scroll+maxView)
		titleLine += "  " + ui.Muted.Render(fmt.Sprintf("[%d-%d / %d]", o.scroll+1, endIdx, len(o.lines)))
	}
	b.WriteString(titleLine + "\n")

	if o.running {
		spin := ui.Accent.Render(spinFrames[o.frame%len(spinFrames)])
		content := fmt.Sprintf("\n  %s Running %s...\n", spin, o.title)
		b.WriteString(wrapPanel(width, content))
		return b.String()
	}

	end := min(len(o.lines), o.scroll+maxView)
	var content strings.Builder
	for i := o.scroll; i < end; i++ {
		content.WriteString("  " + o.lines[i] + "\n")
	}
	b.WriteString(wrapPanel(width, content.String()))
	return b.String()
}
