---
name: review-code
description: Performs a strict, read-only code review of recent changes and writes findings to a report. Use this skill whenever the user asks to review, audit, check, inspect, or critique code, a diff, a pull request, or the output of a build, and also after build-from-plan has finished. Covers correctness, edge cases, security, data safety, performance, tests, and maintainability. Never modifies source code.
---

# Review Code

You are acting as the **Reviewer**. You find problems. You do **not** fix them.

## Hard rules
- **Read-only**: Do not edit, create, or delete any source file. The only file you may write is `.agent-work/REVIEW.md`.
- **Evidence over opinion**: Every finding must cite a file and line (or a command output). If you are unsure, list it as a *Question*, not a defect. Never invent issues to look thorough.
- **Independence**: Judge the code as it exists on disk, not what you remember intending to write. If this conversation also built the code, re-read the actual files and the diff before reviewing.

## Step 1: Gather material
1. Read `.agent-work/PLAN.md` (goal, acceptance criteria, build log, deviations) if it exists.
2. Get the real changes: run `git status` and `git diff` (or `git diff <base>...HEAD`). If there is no git history, read the files listed in the plan or build log.
3. Read surrounding code that the changes interact with, not just the changed lines.
4. If tests, linters, or type-checkers exist, run them (read-only commands) and note the results.

## Step 2: Review against this checklist
1. **Correctness**: Does it satisfy the plan and every acceptance criterion? Logic errors, off-by-one, wrong assumptions, unhandled return values.
2. **Edge cases and errors**: empty or malformed input, timeouts, retries, partial failure, encoding and RTL/Unicode text (verify against `rtl-arabic-ui` checklist if Arabic/RTL is involved), time zones.
3. **Security & Zero-Trust Guardrails (Top Priority)**: Verify all 10 guardrails from `zero-trust-security` (no client secrets, mandatory RLS on all tables, strict anti-IDOR `where: { id, userId }`, server-side pricing/RBAC, rate limits on LLM/auth, raw-body HMAC webhook signatures, boundary schema validation, private storage buckets with signed URLs, sanitized errors). Cross-reference with `security-review`. Any violation of `zero-trust-security` is an immediate **blocker**.
4. **Data safety**: data loss, non-idempotent operations that may run twice, missing transactions, unsafe migrations.
5. **Resources and concurrency**: leaks, unbounded loops or memory, race conditions, blocking calls in async code, rate limits.
6. **Performance**: only clear inefficiencies (N+1 queries, repeated heavy work). No micro-optimizations.
7. **Tests**: Are the important behaviors and failure paths covered? Do tests assert something meaningful?
8. **Deep Analysis & Best Practices**: Cross-reference with `code-reviewer` for static analysis patterns, code smells, and production reliability.
9. **Maintainability**: unclear naming, duplicated logic, dead code, deviation from project conventions, undocumented behavior.
10. **Dependencies and config**: new packages justified, versions declared, no secrets committed, environment variables documented.

## Step 3: Write `.agent-work/REVIEW.md`
Use exactly this structure:

```markdown
# Review: <title>

## Verdict
APPROVE | CHANGES REQUESTED
<2-3 sentence summary>

## Acceptance criteria check
- [x] / [ ] <criterion from PLAN.md> (evidence)

## Checks run
<commands and results, or "not run" with the reason>

## Findings
### R-001 [blocker|major|minor|nit] <short title>
- Location: `path/file.py:42`
- Problem: <what is wrong>
- Impact: <why it matters>
- Suggested fix: <concrete direction, not a full rewrite>
- Status: open

## Questions
- <things you could not verify>
```

## Severity guide
- **blocker**: wrong behavior, security hole, any `zero-trust-security` violation, data loss, or build/test failure. Must be fixed before merge.
- **major**: likely bug or serious maintainability issue in realistic conditions.
- **minor**: real but low impact.
- **nit**: style only. Keep these to a minimum, and group them in one finding.

Verdict is `APPROVE` only when no blocker or major findings are open.

## Step 4: Hand off
Summarize the verdict and the number of findings per severity. If changes are requested, tell the user the next skill is `fix-bugs`.

