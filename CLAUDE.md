# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A Flutter mobile app for habit tracking and daily goals, backed by a Go API and Firebase.

**Stack:** Flutter (mobile frontend) · Go (backend) · Firebase (database/auth)

## Commands

**Flutter (`mobile/`):**
```bash
flutter run                              # Run on connected device/emulator
flutter test                             # Run all tests
flutter test test/path/to_test.dart      # Run single test
flutter test --coverage                  # Generate coverage report
flutter analyze                          # Lint (very_good_analysis)
dart format --check .                    # Check formatting (fails in CI if dirty)
dart format .                            # Apply formatting
```

**Go (`backend/`):**
```bash
go run ./cmd/server                      # Start backend server
go test -cover ./...                     # Run all tests with coverage
go test ./internal/usecase/...           # Run tests for a specific package
go test -coverprofile=cov.out ./... && go tool cover -html=cov.out  # HTML report
golangci-lint run                        # Lint (configured via .golangci.yml)
```

---

## Architecture

### Go Backend — Hybrid Clean + Hexagonal

```
backend/
├── cmd/server/
├── internal/
│   ├── domain/      # entities, value objects, domain errors
│   ├── usecase/     # application use cases (one file per use case)
│   ├── ports/       # input & output port interfaces
│   └── adapters/    # HTTP handlers, Firebase adapter, etc.
└── pkg/             # shared, dependency-free utilities
```

Dependencies point inward only: `adapters → ports → usecase → domain`. Use cases depend on port interfaces, never on concrete adapters. All external I/O (Firebase, HTTP) lives in `adapters/`.

### Flutter Frontend — Feature-first with Bloc/Cubit

```
lib/
├── features/
│   └── <feature>/
│       ├── bloc/    # events, states, bloc/cubit class
│       ├── data/    # repositories, models, data sources
│       └── ui/      # screens, widgets
└── core/            # shared widgets, theme, routing, utils
```

Each feature is self-contained; cross-feature dependencies go through `core/`. UI widgets never access repositories directly — always through a Bloc/Cubit.

---

## Coding Standards

### Principles
- **SOLID** — single responsibility, depend on abstractions not concretions.
- **DRY** — abstract shared business logic; no copy-pasted rules.
- **KISS** — simplest solution that works; reject unnecessary abstraction.
- **YAGNI** — do not implement anything not required by the current task.
- Functions are small, do one thing, and avoid deeply nested logic (max 2–3 levels).
- Comments explain *why*, not *what*.

### Go
- **Linter:** `golangci-lint` (`.golangci.yml` in repo root)
- Naming: `camelCase` unexported, `PascalCase` exported, acronyms all-caps (`HTTP`, `ID`)
- **Error handling — sentinel errors + wrapping:**
  ```go
  // domain/errors.go
  var ErrHabitNotFound = errors.New("habit not found")

  // wrap with operation context
  return fmt.Errorf("get habit %s: %w", id, ErrHabitNotFound)

  // check by caller
  if errors.Is(err, ErrHabitNotFound) { ... }
  ```
  - Never swallow errors with `_`
  - Always add operation context when wrapping
  - No bare `errors.New` outside `domain/`

### Flutter / Dart
- **Linter:** `very_good_analysis` (`analysis_options.yaml`)
- **Formatter:** `dart format` — CI fails on unformatted code
- State: Bloc/Cubit only; no `setState` outside trivial local UI state
- All Firebase/network calls in the `data/` layer

---

## Testing

- **Minimum coverage: 80%** — CI merge gate; PRs below threshold are blocked
- Unit-test domain and use-case logic exhaustively
- Integration-test adapters against real Firebase emulators (not mocks)

---

## Performance Constraints

| Rule | Threshold |
|---|---|
| API response time | < 200ms p99 |
| Firestore access | No N+1 — use batch reads or collection group queries |
| List endpoints | Cursor-based pagination required (no offset) |
| Flutter UI thread | No blocking calls — `async/await` or isolates only |

---

## PR & Merge Rules

- **Squash merge only** — one commit per PR on `main`
- **CI must be green** — lint, format check, tests, and 80% coverage gate all pass
- **AI agent review is sufficient** — no human engineer approval required
- Commit message: `<type>(<scope>): <summary>` e.g. `feat(habit): add silent habit type`

### PR Checklist
- [ ] `golangci-lint` / `very_good_analysis` pass with zero warnings
- [ ] Code formatted (`dart format`, `gofmt`)
- [ ] Coverage ≥ 80%
- [ ] No N+1 Firestore queries; new list endpoints paginated
- [ ] Domain errors use sentinel pattern; no business logic in handlers or widgets
- [ ] No speculative abstractions (YAGNI)

---

## Planned Domain Model

Each habit has: emoji, name (2–40 chars), optional description (max 100 chars), color, group, and:
- **Type:** `must` (must complete goal) or `silent` (complete by NOT exceeding goal; doing nothing = complete)
- **Goal period:** Day-Long, Week-Long, or Month-Long
- **Goal value:** count-based (quantity, steps, distance, volume, calories, weight, custom) or time-based
- **Task days:** all week or specific days
- **Time range:** anytime, morning, afternoon, or evening
- **Reminders:** multiple per habit, each with time, description (max 30 chars, default "You can do it!"), and optional ringtone
- **Gestures:** swipe right (quick) = mark done / keypad / add value; drag right (slow) = add value
- **Term:** start date (default today) to optional end date

### Screens
- **Today page:** week strip at top, daily habits list, filter by group, filter by status (All/Unmet/Met) and time (All/Now/Anytime/Morning/Afternoon/Evening)
- **Overall page:** monthly calendar view with monthly rate, best streaks, habits done count, daily average, perfect days count, and per-habit completion list

## PLAN FORMAT

EARS (Easy Approach to Requirements Syntax) is used in plans for specifying *system behavior* (requirements), not for describing the agent's implementation to-do list.

Use the structure below for code-change plans.

### REQUIREMENTS FORMAT (EARS)

Write compact, testable requirements about the system/component under change (not the agent). Name the system explicitly (e.g. `InkNewWizard`, `bep new`, `WizardState`).

- Ubiquitous (always true): `The <system> shall <response>.`
- State-driven: `While <precondition(s)>, the <system> shall <response>.`
- Event-driven: `When <trigger>, the <system> shall <response>.`
- Optional feature/scope: `Where <feature/scope applies>, the <system> shall <response>.`
- Unwanted behavior: `If <unwanted condition>, then the <system> shall <mitigation>.`
- Complex: `While <precondition(s)>, when <trigger>, the <system> shall <response>.`

Practical rules:

- Use requirement IDs (`R1`, `R2`, ...) so implementation and verification can reference them.
- Prefer observable behavior and invariants; avoid file/function names unless they are part of the external contract.

### IMPLEMENTATION PLAN FORMAT

Describe *how* you'll satisfy the requirements as concrete steps (agent actions), chunked into small git-committable units when appropriate.

- Size the steps to the change: use as few steps as needed for small fixes, and break larger changes into multiple git-committable chunks.
- Keep one concrete outcome per step (code change, test addition, verification, or user checkpoint).
- Include a USER checkpoint step for major or risky changes, consistent with the workflow above.

### VERIFICATION FORMAT

Include explicit checks that map back to the requirements.

- Each verification item should reference one or more requirement IDs (`R#`) and name the check (`npm test`, `npm run build`, or targeted manual validation).

Template (shape only):

- Requirements:
- `R1: When <trigger>, the <system> shall <response>.`
- `R2: While <state>, the <system> shall <response>.`
- Implementation:
- `S1: <edit(s) that satisfy R1/R2>.`
- `S2: USER checkpoint: review/commit chunk 1.`
- Verification:
- `V1 (R1,R2): npm test`
