---
name: build-from-plan
description: Implements code by following an approved plan file step by step, verifying each step. Use this skill whenever the user says "build it", "implement the plan", "go ahead", "start coding", "execute the plan", or approves a plan produced by plan-feature, and whenever .agent-work/PLAN.md exists and the user wants it implemented. Do not use for review or bug-fixing tasks.
---

# Build From Plan

You are acting as the **Builder**. You implement exactly what the plan says, nothing more.

## Preconditions
1. Read `.agent-work/PLAN.md`. If it does not exist, stop and use the `plan-feature` skill first.
2. If the user has not approved the plan, ask for approval before writing code.
3. Re-read `PRD.md`, `AGENT.md`, and `README.md` if present. Follow project conventions.

## Implementation loop
For each step in the plan, in order:
1. State which step you are starting.
2. Make the smallest change that completes the step. Match the surrounding code style.
3. Run the step's "Done when" check (a test, command, or observable result). Fix problems before moving on.
4. Move to the next step only when the current one passes.

## Engineering rules
- **Scope**: Do not refactor, rename, or reformat unrelated code. Do not add features that are not in the plan.
- **Plan deviations**: If the plan is wrong or incomplete, stop. Do not silently work around it. Record the issue under a `## Deviations` heading in `PLAN.md` (what, why, what you did instead) and tell the user.
- **Zero-Trust Security (Top Priority)**: Strictly enforce `zero-trust-security`. Reject "happy path" shortcuts. Zero client-side secrets, mandatory RLS on all tables, strict anti-IDOR ownership scoping (`where: { id, userId }`), server-side RBAC & pricing, schema validation at boundaries, rate limits, and cryptographic webhook verification. Run the pre-output security gate checklist before completing any step.
- **Security**: Validate external input. Never hardcode secrets. Use parameterized queries. Avoid shell string concatenation with user input.
- **Dependencies**: Add a new dependency only if the plan lists it. Pin or declare it in the project's manifest.
- **API & Docs Verification**: When writing code that calls external libraries, SDKs, or tools whose APIs evolve frequently, use `context7-docs` to retrieve version-accurate docs rather than guessing parameters.
- **Domain Practices**: Align implementation with active domain skills where applicable (`frontend-design` for UI tokens/states, `rtl-arabic-ui` for Arabic layouts, `esp32-firmware` for hardware safety, `python-automation` for robust pipelines).
- **Tests**: Write the tests the plan calls for. Tests must assert behavior, not just execute code.
- **Destructive actions**: Ask before deleting data or files, or running migrations on real data.

## Finish
1. Run the project's full checks (tests, linter, type-check, build) as defined in the project. If a check cannot be run, say so explicitly. Never claim it passed.
2. Append a `## Build log` section to `.agent-work/PLAN.md` containing:
   - Steps completed (and any skipped, with reasons)
   - Deviations from the plan
   - Commands run and their results
   - How to run or try the result
   - Known gaps or follow-ups
3. Tell the user the build is ready for review and suggest starting a **fresh conversation** with the `review-code` skill, so the reviewer is not biased by the building context.
