---
name: code-review-loop
description: Review a diff or PR for bugs, security, tests, and the APOSD and Fundamentals of Software Architecture rule-books, fix what it finds, and re-review in a loop until only nits remain. Use when asked to review-and-fix, polish, or loop a code review on a change (not a whole codebase; use audit for that).
---

# Code Review Loop

Reviews a change, fixes every finding above a nit, verifies, and reviews again from scratch, until a full pass finds
nothing but nits. The standard is ordinary code review plus two rule-books:
- `~/.agents/rule-books/a-philosophy-of-software-design.md` (APOSD): module and code design.
- `~/.agents/rule-books/fundamentals-of-software-architecture.md` (FSA): partitioning, coupling, and decisions.

When the change touches persistence, schemas, caches, queues, retries, or distributed state,
`~/.agents/rule-books/designing-data-intensive-applications.md` applies too, as `AGENTS.md` says.

## Scope

- **Target:** the given PR, branch, or paths; otherwise the working tree's diff against the default branch.
- Read the repo's `AGENTS.md` first: its rules are part of the standard and override the rule-books on conflict.
- Review only the change and the code it affects (callers, contracts it alters). Pre-existing problems outside it are
  reported once at the end as `pre-existing`, never fixed in the loop.
- Never commit, push, or post comments unless asked.

## Severity

Every finding gets exactly one severity. The loop stops only on nits.

| Severity | Means | Examples |
|---|---|---|
| **blocker** | Wrong, unsafe, or breaks a never-break rule | Bug, data loss, security hole, failing check, broken repo rule, any rule-book *Hard Anti-Pattern* |
| **major** | Correct today, but costly or fragile | *Concrete Design Rule* or *Decision Trigger* violation, missing test for new behavior, unhandled edge case, stale comment |
| **nit** | Optional; reasonable reviewers could disagree | Naming taste, wording, ordering, a slightly tighter expression |

If unsure between two severities, pick the higher. A rule-book violation is never a nit.

## Loop

1. **Review.** Read the whole diff fresh each round, not just the last round's fixes; fixes cause new problems.
   If your tool can start a fresh-context subagent, run each review in one, so earlier rounds don't bias it.
   Check, in this order:
   - Correctness: logic, edge cases, error paths, concurrency, resource cleanup.
   - Security: input validation, injection, secrets, authz.
   - Tests: new behavior tested through public contracts; tests would fail without the change.
   - APOSD: each Hard Anti-Pattern, then the Concrete Design Rules and Decision Triggers.
   - FSA: partitioning, cross-boundary coupling, new services/queues/patterns without a stated trade-off,
     boundary rules that should be fitness functions.
   - The repo's own rules.

   Each finding needs a severity, `file:line`, the rule or reason (e.g. `APOSD Hard Anti-Pattern: shallow
   abstractions`, `FSA Rule 4`), and a concrete fix.
2. **Stop check.** If no blocker or major remains, go to **Report**.
3. **Fix** every blocker and major. A *Concrete Design Rule* or *Decision Trigger* may be kept deliberately instead:
   record the rule and the reason in the PR description draft, and it no longer counts. Hard Anti-Patterns can't be
   kept.
4. **Verify.** Run the repo's typecheck, lint, and tests. A failure is a blocker in the next round.
5. Go to step 1.

**Guards:**
- Stop after 5 rounds, and report what remains.
- If the same finding comes back after two fix attempts, or two findings keep undoing each other's fixes, stop and
  ask the user; the design question behind it is theirs.

## Report

- **Rounds:** how many, and what each fixed (one line per finding: severity, `file:line`, rule, fix).
- **Remaining nits:** listed, not fixed.
- **Deliberate deviations:** rule and reason, ready for the PR description.
- **Pre-existing:** problems outside the change, with `file:line`.
- **Checks:** what passed, failed, or was not run, from the final round.
