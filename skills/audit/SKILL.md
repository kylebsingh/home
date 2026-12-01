---
name: audit
description: Audit a repo's code quality and architecture against the APOSD and Fundamentals of Software Architecture rule-books and score it on a fixed rubric, so audits are repeatable and comparable over time. Use when asked to audit, review, grade, or score a codebase (not a diff).
---

# Audit

Grades a whole codebase against two rule-books:
- `~/.agents/rule-books/a-philosophy-of-software-design.md` (APOSD): module and code design.
- `~/.agents/rule-books/fundamentals-of-software-architecture.md` (FSA): partitioning, coupling, and decisions.

Its rubric and measurements stay fixed, so a score this month can be compared with last month's. The rubric is
versioned: compare only scores with the same rubric version. To review a diff or PR, use the `code-review-loop` skill
instead.

## Steps

1. **Orient.**
   - Read the repo's `AGENTS.md`.
   - Record the branch and commit you audited.
   - The repo's own rules are part of the standard: hold it to both.
2. **Measure.** Run `~/.agents/skills/audit/measure.sh <repo> [source-dirs]`,
   passing source dirs when they aren't `src`.
   - Its numbers are leads, not findings. Generated files (catalogs, vendored code) inflate them; name any you exclude.
   - Grep can't measure interface width. Find it by reading: for each large or central module, count its public interface's members and how many only forward to another module.
   - Grep can't measure coupling either. Pick 2–3 recent features from `git log` and count the top-level folders each
     one touched (FSA: 4+ technical folders for one feature means technical partitioning). Note any shared database
     tables or lockstep deploys between deployable units.
3. **Run the checks.** Run the repo's typecheck, lint, and unit tests, as named in its `AGENTS.md` or build config (for example, the `scripts` in `package.json`). Report the results as they came out, including what you skipped (for example, e2e tests that need a display).
4. **Read.** Read in full:
   - the entry points
   - the port or boundary modules
   - the 3–5 largest non-generated modules
   - any ADRs or architecture docs, and the configs that enforce boundaries (import linters, arch tests)

   Then sample at least one file per top-level folder. Say how much you read versus sampled.
5. **Report.**
   - **Strengths:** a short list.
   - **Findings:** most important first. Each needs a `file:line`, the rule it breaks (book and rule, e.g. `APOSD
     Hard Anti-Pattern: shallow abstractions`, `FSA Rule 2`), evidence (counts, call sites), and a concrete fix.
   - **Scorecard:** the rubric below, headed with its version.

   Don't pad: when a dimension has no findings, say so.

## Rubric (v2)

v2 added the last three rows (FSA). To compare with a v1 audit, compare the first ten rows only.

Score each dimension from 1 to 5 using the anchors below. Half points are allowed. The overall score is the
rounded mean, and you may adjust it by up to ±0.5 if you state why.

| Dimension | 5 | 3 | 1 |
|---|---|---|---|
| Module depth | Small interfaces hide large internals; few forwarders | Deep at the leaves, wide facades on top (>15 members, or >⅓ forwarders) | Mostly pass-through layers |
| Information hiding | Each volatile decision has one owner, guarded by tooling | Occasional duplicated knowledge | One change touches many files |
| Boundaries | Layers enforced by lint, typecheck, or tests | Layers by convention only | No discernible layers |
| Errors defined out | Invalid states can't be represented; few guards | Some special state checked in 3+ places | Defensive checks everywhere |
| Interface simplicity | No flags passed down; small export surface | A few flags passed through 2+ signatures, wide barrel exports | Mode flags and config knobs throughout |
| Comments | Why, invariants, contracts only | Good why-comments mixed with narration or module lists | Missing, or restating code |
| Readability | Within the line limit, one idea per line, few assertions | Many over-long lines or dense expressions | Hard to read safely |
| Naming | Domain vocabulary, consistently used | Some grab-bag or how-named modules | Names mislead |
| Tests | Public contracts, property or boundary tests, green | Good coverage that leans on internals | Sparse or red |
| Tooling & process | One verify command, CI, rules backed by checks | Partial checks | None |
| Partitioning | Top-level components are domain slices; a feature stays in one | Mixed domain and technical layers | Pure technical layers; every feature touches 4+ folders |
| Architectural coupling | Narrow, static interfaces between components; each deployable unit owns its data | Some shared mutable models or order/timing coupling across components | Distributed monolith: shared tables, lockstep deploys, chatty entity services |
| Decisions & fitness | Structural decisions have ADRs naming trade-offs; key rules are fitness functions in CI | Some decisions recorded, or rules in docs only | Patterns adopted without stated trade-offs; nothing enforced |

Write each score as `score — one-line reason with evidence`.
