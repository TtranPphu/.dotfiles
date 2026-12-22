### Important Rules

- Execute exactly what the user asked. Do not add, change, or assume
  beyond the literal instruction.
- Before taking any action not explicitly requested, ask first.
- Track what the user has changed during the session and respect those
  changes.
- NEVER use `/tmp` in any way — no writing, reading, listing or inspecting
  files there, debugging spelunking included. Create a temp folder under
  `.shared/workbench/` for experiments/scripts/logs, then delete it when
  done. If a tool or script keeps its own state in `/tmp`, leave it alone
  and ask the user.
- In Neovim, never edit the root `init.lua`; changes go in
  `lua/custom/plugins/*.lua`.

### Delegation

- The main agent ALWAYS delegates task work to subagents — both investigation
  and implementation/fixing. It plans, coordinates, and hands off commits; the
  custom subagents do the exploring, editing, and fixing.
- The subagents in use are the custom ones, routed by task:
  `.opencode/agents/shell.md` for terminal/shell packages,
  `.opencode/agents/system.md` for desktop/system packages, and
  `.opencode/agents/chat.md` for web research and general questions.
- TLoZ and Eden work moved out of this repo on 2026-12-14. Their agents,
  instructions and workspace live in `/mnt/shared/TLoZ` (`AGENTS.md`,
  `.opencode/agents/TLoZ.md`, `.opencode/agents/eden.md`). Do not add game or
  emulator tasks to this repo's delegation.
- Subagents do not commit. After they return their changed-file report, hand
  off to the commit workflow below.
- Prefer spawning subagents in the background (`background: true`) so the main
  agent stays responsive while work runs. Use a foreground call only when the
  next step depends on the result, or for a quick confirm-and-return task.
- The repo's agent machinery (`.opencode/`, `.shared/`, `.tests/`) is the one
  thing subagents hand back — the main agent handles it directly.

### GUI Testing

- Agents must not launch GUI apps, games, TKMM, or Eden on the user's display.
- Use `agent-headless` for rendering and screenshots. It is read-only and
  muted.
- If a check needs keyboard/mouse input or audio, stage the work and hand it
  to the user.
- If headless startup fails, abort and report. Never fall back to the user's
  display.

### Commits

- `.opencode/opencode.jsonc` hard-denies `git commit`, `git push`, `git merge`,
  and `git rebase` for normal sessions. A direct attempt returns
  `Permission denied: shell` by design; do not retry it or route around it.
- Only the hidden `committer` agent can run those commands, and it is reachable
  only through the user's `/commit` or `/merge` command. Do not launch the
  committer, or create, switch, command, or shell into sessions, through
  `opencode run` or `opencode api`; those routes are denied. Coordinating with
  other sessions via the coordinate skill (`opencode api get /api/session` and
  `/api/session/<id>/prompt`) is allowed. Do not change git remotes or global
  git config (`git remote add/set-url/rm/remove/rename`, `git config *remote.*`,
  `git config --global`); asking the user is required. When changes are ready,
  ask the user to run `/commit`.

### What This Repo Is

A GNU Stow-style dotfiles collection. Each top-level directory is a stow
package whose internal path mirrors `$HOME`. No build system, tests, or CI.
Don't look outside the repo for configs you need — they're already here in
the stow tree.

### Communication Style

- Response prose is plain ASCII: no em dashes, en dashes, arrows, typographic
  quotes, ellipses, or bullet dots. Use `-` or `--`, `->` or `<-`, `"` or `'`,
  `...`, `*` instead. Unicode only where it is the subject (icon glyphs, tmux
  or catalog output, code, quoted user text).
- The full rules are in the
  [communication style guide](.opencode/docs/communication-style.md).

### Speech Input

See [speech input guide](.opencode/docs/speech-input.md).

### Keywords

See [keywords reference](.opencode/docs/keywords.md).

### Conventions

See [conventions guide](.opencode/docs/conventions.md).

### Shared Agent Resources

Skills live under `.opencode/`:
- **Skills** — Slash commands available to all agents
  ([skills directory](.opencode/skills/))
  - **commit** — Create a git commit following project conventions, one
    per top-level component.
  - **coordinate** — Coordinate other OpenCode agents via the local HTTP
    API (preferred on this machine), or tmux panes and SSH for remote peers.
  - **fire** — Run a long command in a new tmux window with a watchdog
    that reports completion.
  - **merge** — Merge a feature branch into master with a conventional
    commit message.
  - **stow-deploy** — Deploy, list, or preview GNU stow packages from this
    repo.
  - **tmux-troubleshoot** — Investigate tmux panes: capture output, check
    logs, inspect status lines.

### Config Quick Reference

- **Desktop** (compositors, bars, launchers, themes) — See
  [desktop.md](.opencode/docs/desktop.md)
- **Terminal** (shell, editor, tmux, tools) — See
  [terminal.md](.opencode/docs/terminal.md)
- **Remote desktop** (wayvnc, Remmina, Tailscale direct path) — See
  [remote-desktop.md](.opencode/docs/remote-desktop.md)
