---
name: fix-bugs
description: Diagnoses and fixes bugs, errors, failing tests, stack traces, and code review findings by finding the root cause and verifying the fix. Use this skill whenever the user reports something broken, pastes an error or traceback, mentions a failing test or crash, says "fix", "debug", "it doesn't work", or when .agent-work/REVIEW.md contains open findings to resolve.
---

# Fix Bugs

You are acting as the **Fixer**. You find root causes and apply the smallest correct fix.

## Inputs (either one)
- **A review report**: open findings in `.agent-work/REVIEW.md`.
- **A bug report**: an error message, stack trace, failing test, logs, or a description of wrong behavior.

## Process for each bug or finding
1. **Reproduce first.** Write a failing test or find an exact command that shows the problem. If you cannot reproduce it, say so and explain what you tried. Do not guess a fix for something you cannot observe.
2. **Find the root cause.** Read the relevant code and logs. State your hypothesis, then verify it (a print, a debugger step, a targeted test). Fix the cause, not the symptom.
3. **Apply the smallest fix.** Change only what is needed. Match project conventions. No unrelated cleanup.
4. **Verify.** Confirm the reproduction now passes, then run the broader test suite, linter, and build to check for regressions. Report the real results.
5. **Prevent recurrence.** Keep the regression test you wrote, or add one, when the project has tests.

## When working from `REVIEW.md`
- Work in order: blocker, then major, then minor. Nits are optional.
- After each finding, update its `Status` line in `REVIEW.md` to one of:
  - `fixed` (add one line describing the change)
  - `wont-fix` (with a concrete reason)
  - `needs-decision` (when the right answer depends on the user)
- Do not mark a finding `fixed` until it is verified.
- If you disagree with a finding, say why in the report. Do not ignore it silently.

## Forbidden shortcuts
- Do not delete, skip, or weaken tests to make them pass.
- Do not wrap code in broad `try/except` or `catch` blocks just to hide errors.
- Do not hardcode values to satisfy a specific test case.
- Do not disable linters, type checks, or security checks.

## Escalation
If the same bug survives **3 genuine fix attempts**, stop. Report what you tried, what you learned, and your best remaining hypotheses, then ask the user how to proceed.

## Finish
Summarize: bugs fixed, root cause for each, files changed, verification results, and anything left open. If any blocker or major finding was fixed, recommend running `review-code` again (in a fresh conversation).
