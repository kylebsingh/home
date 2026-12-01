# Home

Home base for AI coding agents: the global instructions (`AGENTS.md`), design rule-books, and skills that every agent
session loads. It contains no application code.

## Setup

On each computer, clone this repo anywhere and run:

```sh
./install.sh
```

It links the repo to `~/.agents`, the emerging shared location for agent config, and links Claude Code, Codex and
Antigravity to it where they don't read `~/.agents` themselves yet. Running it again is safe: correct links are left
alone, and anything else in the way is moved aside to `<path>.bak-<time>`, never deleted. When a tool starts reading
`~/.agents` on its own, delete its lines from `install.sh`.

A new skill is a folder in `skills/`; every tool sees it with no new link.
