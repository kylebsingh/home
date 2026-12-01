# Home Repo

This repository is the starting workspace for agent sessions. It holds shared
skills, engineering rule-books, and cross-repo docs.

## Layout & Routing
- `.agents/skills/` — Reusable task workflows. Use when the task matches a skill.
- `rule-books/` — Engineering standards. Follow always-on rules below; load on-demand rules when their trigger applies.
- `docs/repos.md` — Local repo paths, tech stacks, and build/test/lint commands.
- **Cross-repo rule:** Before reading or editing another repo, read its local `AGENTS.md` (or repo-level instructions). Local repo instructions override general defaults here when they conflict.

## Authorship
All commits, pull requests, issues, and comments are published as the user alone. Never add AI attribution: no `Co-Authored-By` trailers, no "Generated with …" lines, and no agent/model names in commit messages, PR bodies, or authorship metadata.

## Always-On Rule-Books
- Obey @rule-books/a-philosophy-of-software-design.md

## On-Demand Rule-Books
Load and obey these only when the task matches:
- `rule-books/fundamentals-of-software-architecture.md` — When designing system/service boundaries, choosing architectural patterns, splitting/merging components, or writing ADRs.
- `rule-books/designing-data-intensive-applications.md` — When modifying persistence, schemas, caches, queues, event streams, retries, replication, partitioning, or distributed state.
