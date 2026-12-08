package tui

import (
	"io"

	tea "github.com/charmbracelet/bubbletea"
)

type labExecDoneMsg struct {
	label string
	err   error
}

type labExecCommand struct {
	fn func() error
}

func (c labExecCommand) Run() error {
	if c.fn == nil {
		return nil
	}
	return c.fn()
}

func (c labExecCommand) SetStdin(io.Reader)  {}
func (c labExecCommand) SetStdout(io.Writer) {}
func (c labExecCommand) SetStderr(io.Writer) {}

func execLabCmd(label string, fn func() error) tea.Cmd {
	return tea.Exec(labExecCommand{fn: fn}, func(err error) tea.Msg {
		return labExecDoneMsg{label: label, err: err}
	})
}
