package tui

// Handlers wires TUI actions directly to existing CLI command runners.
type Handlers struct {
	Start   func(labID string) error
	Attach  func() error
	Stop    func() error
	Check   func() error
	Sync    func() error
	Doctor  func() error
	Status  func() error
	Login   func() error
	Logout  func() error
	Version func() error
}
