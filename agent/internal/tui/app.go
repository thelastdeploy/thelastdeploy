package tui

import (
	"fmt"
	"strings"

	tea "github.com/charmbracelet/bubbletea"
	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/lab"
	"github.com/thelastdeploy/agent/internal/ui"
)

type screenKind int

const (
	screenMenu screenKind = iota
	screenExplorer
	screenWorkspace
	screenOutput
	screenSync
)

type model struct {
	cfg       *config.Config
	handlers  Handlers
	screen    screenKind
	menu      menuModel
	explorer  explorerModel
	workspace workspaceModel
	output    outputModel
	syncView  syncModel
	activeLab string
	modCount  int
	labCount  int
	statusMsg string
	errMsg    string
	width     int
	height    int
}

func newModel(cfg *config.Config, h Handlers) model {
	m := model{
		cfg:      cfg,
		handlers: h,
		screen:   screenMenu,
		width:    80,
		height:   24,
	}
	m.refreshState()
	return m
}

func (m *model) refreshState() {
	if latestCfg, err := config.Load(); err == nil {
		m.cfg = latestCfg
	}
	m.activeLab = ""
	if sess, err := lab.ReadSession(); err == nil && sess != nil {
		m.activeLab = sess.LabID
	}
	tracks, _ := cache.LoadTracks(m.cfg.EffectiveChallengesDir())
	m.modCount, m.labCount = 0, 0
	for _, t := range tracks {
		m.modCount += len(t.Modules)
		m.labCount += t.TotalLabs
	}
	m.menu = newMenuModel(m.activeLab, m.cfg.AuthToken != "")
	m.explorer.reset(m.cfg.EffectiveChallengesDir(), tracks)
}

func (m model) Init() tea.Cmd {
	return nil
}

func (m model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		m.width = msg.Width
		m.height = msg.Height
		return m, nil

	case spinTickMsg:
		if m.screen == screenOutput && m.output.running {
			m.output.advanceSpinner()
			return m, tickSpinner()
		}
		if m.screen == screenSync && m.syncView.running {
			m.syncView.advanceSpinner()
			return m, tickSpinner()
		}
		return m, nil

	case outputDoneMsg:
		m.output.setResult(msg)
		m.refreshState()
		return m, nil

	case syncDoneMsg:
		m.syncView.setResult(msg)
		m.refreshState()
		return m, nil

	case workspaceLoadedMsg:
		m.workspace.applyLoaded(msg)
		return m, nil

	case labExecDoneMsg:
		m.refreshState()
		m.screen = screenMenu
		if msg.err != nil {
			m.errMsg = msg.err.Error()
			m.statusMsg = ""
		} else {
			m.errMsg = ""
			m.statusMsg = fmt.Sprintf("Returned from %s", msg.label)
		}
		return m, nil

	case tea.KeyMsg:
		if msg.String() == "ctrl+c" {
			return m, tea.Quit
		}
		isSearching := m.screen == screenExplorer && m.explorer.level == levelSearch
		isRunningCmd := (m.screen == screenOutput && m.output.running) || (m.screen == screenSync && m.syncView.running)
		if msg.String() == "q" && !isSearching && !isRunningCmd {
			return m, tea.Quit
		}

		switch m.screen {
		case screenMenu:
			sel, handled := m.menu.handleKey(msg)
			if !handled {
				return m, nil
			}
			return m.handleMenuSelection(sel)

		case screenExplorer:
			backToMenu, startLabID, _ := m.explorer.handleKey(msg)
			if startLabID != "" && m.handlers.Start != nil {
				id := startLabID
				return m, execLabCmd("lab "+id, func() error {
					return m.handlers.Start(id)
				})
			}
			if backToMenu {
				m.screen = screenMenu
			}
			return m, nil

		case screenWorkspace:
			back, slug, orgType := m.workspace.handleKey(msg)
			if slug != "" && (slug != m.cfg.ActiveOrg || orgType != m.cfg.ActiveOrgType) {
				m.cfg.ActiveOrg = slug
				m.cfg.ActiveOrgType = orgType
				_ = config.Save(m.cfg)
				m.refreshState()
				m.errMsg = ""
				m.statusMsg = fmt.Sprintf("Switched workspace to '%s'", slug)
			}
			if back {
				m.screen = screenMenu
			}
			return m, nil

		case screenOutput:
			bodyHeight := max(4, m.height-4)
			if m.output.handleKey(msg, bodyHeight) {
				m.screen = screenMenu
			}
			return m, nil

		case screenSync:
			bodyHeight := max(4, m.height-4)
			back, resync := m.syncView.handleKey(msg, bodyHeight)
			if resync {
				return m.startSync()
			}
			if back {
				m.screen = screenMenu
			}
			return m, nil
		}
	}
	return m, nil
}

func (m model) handleMenuSelection(sel string) (tea.Model, tea.Cmd) {
	switch sel {
	case "attach":
		if m.handlers.Attach != nil {
			return m, execLabCmd("lab "+m.activeLab, m.handlers.Attach)
		}
		return m, nil
	case "browse":
		m.screen = screenExplorer
		return m, nil
	case "workspace":
		cmd := m.workspace.beginLoad(m.cfg)
		m.screen = screenWorkspace
		return m, cmd
	case "check":
		return m.startCaptured("Check Solution", m.handlers.Check)
	case "stop":
		return m.startCaptured("Stop Lab", m.handlers.Stop)
	case "sync":
		return m.startSync()
	case "status":
		return m.startCaptured("System Status", m.handlers.Status)
	case "doctor":
		return m.startCaptured("System Doctor", m.handlers.Doctor)
	case "login":
		if m.handlers.Login != nil {
			return m, execLabCmd("login", m.handlers.Login)
		}
		return m, nil
	case "logout":
		return m.startCaptured("Logout", m.handlers.Logout)
	case "version":
		return m.startCaptured("Version", m.handlers.Version)
	case "quit":
		return m, tea.Quit
	}
	return m, nil
}

func (m model) startCaptured(title string, fn func() error) (tea.Model, tea.Cmd) {
	m.output = newOutputModel(title)
	m.screen = screenOutput
	return m, tea.Batch(tickSpinner(), runCapturedCmd(title, fn))
}

func (m model) startSync() (tea.Model, tea.Cmd) {
	m.syncView = newSyncModel(m.cfg.ActiveOrgSlug())
	m.screen = screenSync
	return m, tea.Batch(tickSpinner(), runSyncCmd(m.handlers.Sync, m.cfg.EffectiveChallengesDir()))
}

func (m model) currentWorkspaceLabel() string {
	org := m.cfg.ActiveOrg
	if org == "" || org == "tld" {
		return "Personal (tld)"
	}
	return org
}

func (m model) View() string {
	w := max(30, m.width)
	h := max(10, m.height)

	isLoggedIn := m.cfg.AuthToken != ""
	header := renderHeaderBar(w, isLoggedIn, m.cfg.Username, m.cfg.ActiveOrg, m.activeLab)
	footer := m.renderFooter(w)
	bodyHeight := max(4, h-4)

	var body string
	switch m.screen {
	case screenMenu:
		body = m.menu.view(w, bodyHeight, isLoggedIn, m.currentWorkspaceLabel(), m.activeLab, m.modCount, m.labCount)
		if m.errMsg != "" {
			body += "\n" + ui.Danger.Render("  "+m.errMsg)
		} else if m.statusMsg != "" {
			body += "\n" + ui.Success.Render("  "+m.statusMsg)
		}
	case screenExplorer:
		body = m.explorer.view(w, bodyHeight)
	case screenWorkspace:
		body = m.workspace.view(w)
	case screenOutput:
		body = m.output.view(w, bodyHeight)
	case screenSync:
		body = m.syncView.view(w, bodyHeight)
	}

	bodyLines := strings.Count(body, "\n")
	pad := max(0, bodyHeight-bodyLines)
	return header + "\n" + body + strings.Repeat("\n", pad) + footer
}

func (m model) renderFooter(w int) string {
	var pairs []keyHint
	switch m.screen {
	case screenMenu:
		pairs = []keyHint{{"Up/Down", "Move"}, {"Enter", "Select"}, {"q", "Quit"}}
	case screenExplorer:
		if m.explorer.level == levelSearch {
			pairs = []keyHint{{"Type", "Filter"}, {"Enter", "Open/Start"}, {"Esc / /", "Close"}}
		} else {
			pairs = []keyHint{{"Up/Down", "Move"}, {"Enter", "Open/Start"}, {"Left/Bksp", "Back"}, {"/", "Search"}, {"q", "Quit"}}
		}
	case screenWorkspace:
		pairs = []keyHint{{"Up/Down", "Move"}, {"Enter", "Switch"}, {"Esc", "Back"}, {"q", "Quit"}}
	case screenOutput:
		if m.output.running {
			pairs = []keyHint{{"...", "Running command"}}
		} else {
			pairs = []keyHint{{"Up/Down", "Scroll"}, {"Enter/Esc", "Back to Menu"}, {"q", "Quit"}}
		}
	case screenSync:
		if m.syncView.running {
			pairs = []keyHint{{"...", "Syncing curriculum"}}
		} else {
			pairs = []keyHint{{"Up/Down", "Scroll"}, {"r", "Re-sync"}, {"Enter/Esc", "Back to Menu"}, {"q", "Quit"}}
		}
	}
	return renderFooterBar(w, pairs)
}

// Run launches the interactive TUI.
func Run(h Handlers) error {
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}

	p := tea.NewProgram(newModel(cfg, h), tea.WithAltScreen())
	_, err = p.Run()
	return err
}
