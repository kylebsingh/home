---
name: audit
description: Audit a repo's code quality against the always-on rule-book and score it on a fixed rubric, so audits are repeatable and comparable over time. Use when asked to audit, review, grade, or score a codebase (not a diff).
---

# Audit

Grades a whole codebase against the always-on rule-book, `~/.agents/rule-books/a-philosophy-of-software-design.md`.
Its rubric and measurements stay fixed, so a score this month can be compared
with last month's. To review a diff or PR, use a code-review workflow instead.

## Steps

1. **Orient.**
   - Read the repo's `AGENTS.md`.
   - Record the branch and commit you audited.
   - The repo's own rules are part of the standard: hold it to both.
2. **Measure.** Run `~/.agents/skills/audit/measure.sh <repo> [source-dirs]`,
   passing source dirs when they aren't `src`.
   - Its numbers are leads, not findings. Generated files (catalogs, vendored code) inflate them; name any you exclude.
   - Grep can't measure interface width. Find it by reading: for each large or central module, count its public interface's members and how many only forward to another module.
3. **Run the checks.** Run the repo's typecheck, lint, and unit tests, as named in its `AGENTS.md` or build config (for example, the `scripts` in `package.json`). Report the results as they came out, including what you skipped (for example, e2e tests that need a display).
4. **Read.** Read in full:
   - the entry points
   - the port or boundary modules
   - the 3–5 largest non-generated modules

   Then sample at least one file per top-level folder. Say how much you read versus sampled.
5. **Report.**
   - **Strengths:** a short list.
   - **Findings:** most important first. Each needs a `file:line`, the rule it breaks, evidence (counts, call sites), and a concrete fix.
   - **Scorecard:** the rubric below.

   Don't pad: when a dimension has no findings, say so.

## Rubric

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

Write each score as `score — one-line reason with evidence`.
