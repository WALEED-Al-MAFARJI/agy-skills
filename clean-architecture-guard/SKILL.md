---
name: clean-architecture-guard
description: Enforces modular project structure, clean data architecture, separation of concerns, and safe incremental refactoring when writing code, building web or backend applications, or restructuring existing monolithic Vibe Coding projects. Use whenever the user asks to build, architect, code, or refactor a web app, frontend, backend, API, or software project.
---

# Clean Architecture Guard

Prevents monolithic "Vibe Coding" anti-patterns by enforcing strict modular file organization, clean data structures, separation of concerns, and non-destructive refactoring workflows across frontend, backend, and full-stack projects.

## When to Use

- Starting any new web, frontend, backend, API, or full-stack software project.
- Adding new features, components, styles, or endpoints to an existing codebase.
- Refactoring or restructuring a monolithic codebase (such as a 5,000-line single-file HTML/CSS/JS dump) into a production-grade modular architecture without breaking working code.
- Reviewing or auditing code for architectural debt, spaghetti logic, or poor data modeling.

## Steps

### Phase 1: Architecture & Data Modeling First (Pre-Coding)

1. **Define the Directory Tree Before Writing Code**: Never dump code into a single file to avoid import paths. Establish a clear folder hierarchy first and verify module boundaries before generating implementation files.
2. **Design Clean Data Structures & Contracts**:
   - **Single Source of Truth**: Keep application state normalized and centralized. Avoid duplicating state across DOM attributes, global variables, and local arrays.
   - **Explicit Schemas & DTOs**: Define clear data models, interfaces, and validation schemas (e.g., User, Product, Order) in dedicated `models/` or `schemas/` files before writing business logic.
   - **Predictable State Transitions**: Use pure functions or dedicated state stores for state mutations rather than scattered inline variable reassignments.
3. **Establish Design Tokens & Base Configs**:
   - Create `styles/variables.css` (or theme config) for colors, spacing, typography, shadows, and breakpoints before writing component styles.
   - Centralize environment variables, constants, and API base URLs in `config/` instead of hardcoding magic strings or numbers across files.

### Phase 2: Modular Implementation Rules (Frontend & Backend)

1. **Enforce File Size & Single Responsibility Limits (SRP)**:
   - Keep individual files focused on a single responsibility, targeting **150 to 300 lines maximum** per file.
   - If a file exceeds 300 lines, split it into cohesive sub-modules (e.g., separate UI rendering, event handlers, data fetching, and validation).
2. **Apply Feature-Based & Layered Organization**:
   - **Frontend Structure**: Separate `components/` (reusable UI atoms/molecules), `features/` or `pages/` (domain views), `services/` (API clients and external integrations), `state/` or `hooks/` (state management), `styles/` (modular stylesheets), and `utils/` (pure helper functions).
   - **Backend 3-Tier Architecture**: Strictly separate HTTP handling from business logic and database queries:
     - `routes/`: Define endpoints and attach middlewares only.
     - `controllers/`: Parse requests, validate inputs, invoke services, and return formatted HTTP responses.
     - `services/`: Execute core business logic and orchestrate operations.
     - `models/` or `repositories/`: Handle database schemas, queries, and data persistence exclusively.
     - `middlewares/`: Centralize authentication, authorization, rate limiting, and global error handling.
3. **Write Modular, Scalable CSS**:
   - Never accumulate thousands of lines in a single `style.css` file or abuse `!important` to override broken specificity.
   - Organize styles into `variables.css` (tokens), `reset.css` (base normalization), `layout.css` (grid/flex shells), and `components/_component-name.css` (scoped component rules).

#### Reference Full-Stack Directory Blueprint

```text
project-root/
├── src/
│   ├── config/                  # Environment variables, DB config, constants
│   ├── models/                  # Data schemas, DTOs, and database models
│   ├── modules/                 # Feature-based backend/domain modules
│   │   ├── users/
│   │   │   ├── user.routes.js
│   │   │   ├── user.controller.js
│   │   │   ├── user.service.js
│   │   │   └── user.validator.js
│   │   └── orders/
│   ├── middlewares/             # Auth, error handling, request validation
│   ├── components/              # Reusable UI components (each < 250 lines)
│   ├── services/                # Frontend API clients and data adapters
│   ├── state/                   # Normalized application state stores
│   ├── styles/                  # Modular CSS architecture
│   │   ├── variables.css        # Design tokens (colors, fonts, spacing)
│   │   ├── layout.css           # Global grid and page structure
│   │   └── components/          # Component-specific stylesheets
│   └── utils/                   # Pure helper functions (date, currency, formatters)
├── public/                      # Static assets (images, fonts, icons)
├── tests/                       # Unit and integration tests mirroring src/
└── package.json
```

### Phase 3: Non-Destructive Refactoring of Legacy or Monolithic Projects

When presented with an existing project that violates these standards (such as a single-file monolith or spaghetti codebase), restructure it safely while keeping 100% of existing features working:

1. **Inventory & Behavior Lock (Do Not Delete Working Logic)**:
   - Audit the existing code to catalog all global variables, event listeners, DOM selectors, API endpoints, CSS classes, and side effects.
   - Preserve all existing feature behaviors, edge-case handlers, and UI states. Never delete or simplify working business logic just to make the file shorter.
2. **Incremental Extraction Order (Strangler Fig Pattern)**:
   - **Step 1 - Extract Constants & Configs**: Move hardcoded URLs, keys, and static data structures into `config/` and `models/` first.
   - **Step 2 - Extract Pure Utilities**: Move stateless helper functions (formatters, calculations, validators) into `utils/` and export/import them cleanly.
   - **Step 3 - Modularize Styles**: Extract inline styles and monolithic `<style>` blocks into `styles/variables.css`, `styles/layout.css`, and `styles/components/` without altering class names or visual output.
   - **Step 4 - Separate Data & API Services**: Move `fetch` / `axios` calls and database queries into dedicated `services/` or `repositories/` modules while keeping function signatures compatible.
   - **Step 5 - Split UI Components & Controllers**: Break down monolithic rendering functions or route handlers into modular files, wiring explicit imports and exports.
3. **Verify Import/Export Integrity & Runtime Parity**:
   - Double-check every relative path, module export (`export` / `module.exports`), and script tag (`type="module"`).
   - Ensure initialization order (`DOMContentLoaded`, state hydration, event binding) matches the original execution flow so zero runtime regressions occur.

### Phase 4: Post-Implementation Verification Checklist

Before completing any coding or refactoring task, verify all criteria:

- [ ] **No Monoliths**: No single CSS, JS, TS, or Python file exceeds 300 lines without explicit justification.
- [ ] **Strict Separation of Concerns**: Zero database queries inside route definitions; zero raw API calls mixed directly into UI layout templates; zero inline `<style>` or `<script>` dumps exceeding a few lines.
- [ ] **DRY Compliance**: Repeated UI patterns, validation rules, or styles are extracted into reusable components, utilities, or CSS classes.
- [ ] **Broken-Link & Import Audit**: Every `import`, `require`, and `<link>`/`<script>` path resolves to an existing file with matching named or default exports.
- [ ] **Functional Preservation (On Refactors)**: Every feature, event listener, data flow, and visual rule from the original codebase remains intact and operational.

## Gotchas

- **Single-File Monolith Trap**: Never merge HTML, 2,000+ lines of CSS, and 3,000+ lines of JS into a single file to "make it easy to run." Always use clean multi-file modularity unless the user explicitly demands a single-file bundle.
- **Spaghetti Patching (`!important` and Duplicate Functions)**: When fixing a bug or updating a style, inspect and update the existing module or CSS rule instead of appending a duplicate function or overriding CSS at the bottom of the file with `!important`.
- **Context Blindness on Large Refactors**: Never rewrite a 5,000-line file from scratch using memory summaries (which drops features and breaks subtle logic). Extract modules step-by-step, copying and rewiring the exact working logic cleanly.
- **Orphaned Event Listeners & Globals**: When splitting a monolithic JS file into ES Modules (`type="module"`), remember that top-level variables are no longer global (`window.*`). Replace inline `onclick="fn()"` HTML attributes with proper `addEventListener` bindings or explicit module exports.
