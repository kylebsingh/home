# Global Agent Instructions

These instructions apply to every agent session (Claude Code, Codex, Antigravity) in every repo. They live in
`~/.agents/AGENTS.md`, and shared skills in `~/.agents/skills/`; `~/.agents` is the version-controlled `home` repo.
Create or change shared instructions, rule-books, and skills only there, never in a tool's own config folder (such as
`~/.codex/skills/`), where the other tools would not see them.

## Repo Instructions
Before reading or editing a repo, read its own `AGENTS.md` (or `CLAUDE.md`) if your tool has not already loaded it. A
repo's instructions override these when they conflict.

## Authorship
All commits, pull requests, issues, and comments are published as the user alone. Never add AI attribution: no `Co-Authored-By` trailers, no "Generated with …" lines, and no agent/model names in commit messages, PR bodies, or authorship metadata.

## Working Rules
- **Done means verified:** Before calling work finished, run the repo's verify, typecheck, lint, and test commands (from its `AGENTS.md`, or its build config when that has none), and report what passed, what failed, and what was not run.
- **Rule strength:** A rule-book's *Hard Anti-Patterns* are never broken. Its *Concrete Design Rules* and *Decision Triggers* are judgment calls: when you deviate from one, say which rule and why in the PR description.
- **Audits:** To review a codebase's quality, use the `audit` skill, so scores stay comparable over time.

## Always-On Rule-Book
Before writing or changing any code, read and obey @~/.agents/rule-books/a-philosophy-of-software-design.md
(if your tool does not load that file for you, open it yourself; it applies to every task, however small).

## On-Demand Rule-Books
Read and obey these only when the task matches:
- `~/.agents/rule-books/fundamentals-of-software-architecture.md` — When designing system/service boundaries, choosing architectural patterns, splitting/merging components, or writing ADRs.
- `~/.agents/rule-books/designing-data-intensive-applications.md` — When modifying persistence, schemas, caches, queues, event streams, retries, replication, partitioning, or distributed state.
