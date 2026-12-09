---
title: "Interactive TUI (tld)"
description: "Navigate tracks, search labs, switch workspaces, and run diagnostics from the interactive terminal UI."
section: "CLI"
---

Running `tld` with no arguments (or `tld tui`) in an interactive terminal opens the full-screen TUI. When piped or executed inside a lab container, `tld` falls back to standard CLI help output.

## Home Menu

The Home Menu displays your signed-in user, active workspace, synced module/lab counts, and active lab status:

| Shortcut | Action | Behavior |
| :--- | :--- | :--- |
| `a` | Attach to active lab | Suspends TUI, attaches to the running lab shell, and resumes TUI on exit *(shown when a lab is active)* |
| `c` | Check Solution | Runs the active lab validator inside the TUI |
| `x` | Stop Lab | Destroys the active container environment inside the TUI |
| `b` | Browse Labs | Opens the 4-level curriculum explorer |
| `s` | Sync Curriculum | Syncs the active workspace with an animated loader and scrollable module list |
| `w` | Switch Workspace | Opens the async workspace switcher (`role` and `XP` per workspace) |
| `i` | System Status | Shows the compact status summary inside the TUI |
| `d` | System Doctor | Runs environment readiness checks inside the TUI |
| `l` / `o` | Login / Logout | Authenticates (suspend & resume) or signs out |
| `v` | Version | Displays CLI version and build details |
| `q` | Quit | Exits the TUI |

## Browse Labs & Instant Search

Inside **Browse Labs**, drill down through **Tracks → Modules → Sections → Labs** using arrow keys (`↑`/`↓`) or `j`/`k`, `Enter`/`→` to open, and `←`/`Backspace`/`Esc` to go back.

- Press **`/`** from any level to open instant search across all synced modules and labs.
- Press `Esc`, `/`, or `Backspace` on an empty query to close search.
- Pressing `Enter` on a lab suspends the TUI, boots the disposable container identically to `tld start <lab-id>`, and returns you to the TUI when you exit the shell.

