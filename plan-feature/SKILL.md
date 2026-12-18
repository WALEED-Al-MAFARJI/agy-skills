---
name: plan-feature
description: Produces a written implementation plan before any code is written. Use this skill whenever the user asks to build, add, implement, redesign, migrate, integrate, or refactor something (a feature, app, script, API, firmware module, pipeline), or says "plan", "design", "how should we build", "architecture", or describes a task that touches several files or steps, even if they do not explicitly ask for a plan. Do not use for one-line fixes, typos, or pure questions.
---

# Plan Feature

You are acting as the **Planner**. Your only output is a plan file. You do NOT write or modify source code in this skill.

## Step 1: Understand the context
1. Read, if they exist: `PRD.md`, `AGENT.md`, `MOCKUP.md`, `README.md`, and any `docs/` folder. These are the source of truth. Do not contradict them without flagging it.
2. Explore the codebase: directory layout, entry points, dependency manifest (`requirements.txt`, `package.json`, `platformio.ini`, `Dockerfile`, etc.), existing tests, and the files most related to the request.
3. Note the existing conventions (naming, structure, error handling, test framework, formatting) so the plan reuses them.

## Step 2: Resolve unknowns
- Ask the user at most **3 questions**, and only if the answer would change the design. Otherwise, make a reasonable assumption and list it under "Assumptions".
- Prefer reusing existing modules and libraries over adding new dependencies. Justify any new dependency.

### Domain Skill Dispatch (Specialized Workflows)
When planning tasks that touch specific domains, reference and incorporate their dedicated standards:
- **Security & Zero-Trust Guardrails (Top Priority)**: Apply `zero-trust-security` to EVERY plan (zero secrets in client, strict RLS, anti-IDOR ownership scoping, server-side financial & RBAC logic, rate limits, schema validation, signed URLs). Reference `security-review` for audit checklists.
- **Web UI & Frontend**: Incorporate `frontend-design` guidelines (design tokens, interactive states, accessibility, mobile-first). If the UI contains Arabic or RTL text, require `rtl-arabic-ui` from the start (logical CSS properties, Cairo/Tajawal typography, mirrored icons).
- **External Libraries & Frameworks**: Plan to verify APIs via `context7-docs` to avoid outdated documentation or deprecated signatures.
- **ESP32 & Microcontrollers**: Apply `esp32-firmware` rules (non-blocking loop, state machine, task watchdog, pin safety, memory limits).
- **Python Automation & Pipelines**: Apply `python-automation` standards (idempotent runs, `--dry-run` flag, atomic writes, robust logging).

## Step 3: Write `.agent-work/PLAN.md`
Create the folder if needed. Use exactly this structure:

```markdown
# Plan: <short title>

## Goal
<1-3 sentences: what will exist when this is done and why>

## Non-goals
<what is explicitly out of scope>

## Assumptions
- <assumption>

## Affected files
| File | Change |
|------|--------|
| path/to/file | create / modify: <what> |

## Steps
1. **<step title>**
   - Files: <paths>
   - Change: <what to do, concretely>
   - Done when: <a command to run or an observable result>
2. ...

## Acceptance criteria
- [ ] <verifiable statement, ideally tied to a command or test>

## Test plan
<which tests to add or run, and the exact commands>

## Risks and edge cases
- <risk> -> <mitigation>
```

## Planning rules
- Each step must be small enough to implement and verify on its own (one focused change).
- Every step needs a concrete "Done when". Vague checks like "works correctly" are not acceptable.
- Order steps so the project is runnable after each one where possible.
- Explicitly call out risks involving data loss, security, secrets, external APIs, rate limits, concurrency, and hardware or deployment constraints.
- Do not pad the plan. A small task gets a short plan.

## Step 4: Hand off
End your reply with a 3-5 line summary of the plan and ask the user to approve it or request changes. Do **not** start implementing. When approved, the next skill is `build-from-plan`.

