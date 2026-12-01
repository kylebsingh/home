# Home Repo

This repository is the starting workspace for agent sessions. It holds shared
skills and engineering rule-books.

## Layout & Routing
- `.agents/skills/` — Reusable task workflows. Use when the task matches a skill.
- `rule-books/` — Engineering standards. Follow always-on rules below; load on-demand rules when their trigger applies.
- **Cross-repo rule:** Before reading or editing another repo, read its local `AGENTS.md` (or repo-level instructions). Local repo instructions override general defaults here when they conflict.

## Authorship
All commits, pull requests, issues, and comments are published as the user alone. Never add AI attribution: no `Co-Authored-By` trailers, no "Generated with …" lines, and no agent/model names in commit messages, PR bodies, or authorship metadata.

## Working Rules
- **Done means verified:** Before calling work finished, run the repo's verify, typecheck, lint, and test commands (from its `AGENTS.md`, or its build config when that has none), and report what passed, what failed, and what was not run.
- **Rule strength:** A rule-book's *Hard Anti-Patterns* are never broken. Its *Concrete Design Rules* and *Decision Triggers* are judgment calls: when you deviate from one, say which rule and why in the PR description.
- **Audits:** To review a codebase's quality, use the `audit` skill, so scores stay comparable over time.

## Always-On Rule-Books
- Obey @rule-books/a-philosophy-of-software-design.md

## On-Demand Rule-Books
Load and obey these only when the task matches:
- `rule-books/fundamentals-of-software-architecture.md` — When designing system/service boundaries, choosing architectural patterns, splitting/merging components, or writing ADRs.
- `rule-books/designing-data-intensive-applications.md` — When modifying persistence, schemas, caches, queues, event streams, retries, replication, partitioning, or distributed state.
