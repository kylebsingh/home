# Home Repo

This repository is the starting workspace for agent sessions. It holds shared
skills, engineering rule-books, and cross-repo docs.

## Layout & Routing
- `.agents/skills/` — Reusable task workflows. Use when the task matches a skill.
- `rule-books/` — Engineering standards. Follow always-on rules below; load others when relevant.
- `docs/repos.md` — Local repo paths, tech stacks, and build/test/lint commands.
- **Cross-repo rule:** Before reading or editing another repo, read its local `AGENTS.md` (or repo-level instructions). Local repo instructions override general defaults here when they conflict.

## Always-On Rule-Books
- Obey `./rule-books/a-philosophy-of-software-design.md`
