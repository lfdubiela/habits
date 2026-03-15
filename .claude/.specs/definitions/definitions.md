[prompt]
Improve Claude.md with detailed descriptions to follow:
- Good standards code:
    Readability: Code should be easy to read and understand, using consistent formatting, indentation, and clear naming conventions for variables and functions.
    Maintainability: Code should be structured to allow for easy updates and bug fixes. This involves keeping functions small and focused, reducing complexity, and avoiding deeply nested logic.
    Documentation: Clear comments and documentation explain the why behind complex logic, aiding future developers.
    Consistency: Following a defined style guide ensures the codebase looks like it was written by a single person, improving navigation and reducing cognitive load.
    Automation: Using tools (linters/formatters) automatically enforces styling rules, saving time during code reviews. 
- Essential Principals:
    SOLID: Principles for object-oriented design that improve flexibility and maintainability.
    DRY (Don't Repeat Yourself): Reduces redundancy by abstracting common functionality.
    KISS (Keep It Simple, Stupid): Prioritizes simplicity to avoid unnecessary complexity.
    YAGNI (You Ain't Gonna Need It): Avoids adding functionality until necessary.
    Code Reviews: Mandatory reviews ensure quality standards are met before merging. 
    Pull Checklist
- Hexagon and clean architecute for Golang
- Help definition of coding standard 
- Help defitinion of rules and constraints like mandatory rules like coverage, error handling strategies, ro performance optmization

[task]
Use the AskUserQuestion to interview me, your human engineer, about the prompt above. At least 5 questions and no more than 12 questions.
Then, you write these requirements below [requirements].

[requirements]

## Architecture

### Go Backend — Hybrid Clean + Hexagonal
Use Clean Architecture layers (entity → usecase → repository → delivery) with explicit ports/adapters naming in the outermost (delivery) layer.

```
backend/
├── cmd/server/
├── internal/
│   ├── domain/        # entities, value objects, domain errors
│   ├── usecase/       # application use cases (one file per use case)
│   ├── ports/         # input interfaces (driven by use cases) and output interfaces (repositories, external services)
│   └── adapters/      # HTTP handlers, Firebase adapter, etc.
└── pkg/               # shared, reusable, dependency-free utilities
```

**Rules:**
- Dependencies point inward only: adapters → ports → usecase → domain. No layer may import a layer outside of it.
- Use cases depend on output port interfaces, never on concrete adapters.
- All external I/O (Firebase, HTTP) lives in `adapters/`.

### Flutter Frontend — Feature-first with Bloc/Cubit
```
lib/
├── features/
│   └── <feature>/
│       ├── bloc/      # events, states, bloc or cubit class
│       ├── data/      # repositories, models, data sources
│       └── ui/        # screens, widgets
└── core/              # shared widgets, theme, routing, utils
```

**Rules:**
- Each feature is self-contained. Cross-feature dependencies go through `core/`.
- UI widgets must not access repositories directly — always through a Bloc/Cubit.
- No blocking calls on the main thread; all async work uses `async/await` or isolates.

---

## Coding Standards

### General Principles
- **SOLID**: Each class/function has one reason to change; depend on abstractions, not concretions.
- **DRY**: Abstract shared logic; do not copy-paste business rules.
- **KISS**: Prefer the simplest solution that works. Reject unnecessary abstraction.
- **YAGNI**: Do not implement functionality until it is required by a current task.
- **Readability first**: Names should reveal intent. Functions should be small and do one thing. Avoid deeply nested logic (max 2–3 levels).

### Go
- Formatter: `gofmt` (via `golangci-lint`)
- Linter: `golangci-lint` (single tool, configured via `.golangci.yml`)
- Naming: `camelCase` for unexported, `PascalCase` for exported; acronyms all-caps (`HTTP`, `ID`)
- Comments: every exported symbol has a doc comment explaining the *why*, not the *what*
- **Error handling**: use sentinel errors + wrapping
  ```go
  // domain/errors.go
  var ErrHabitNotFound = errors.New("habit not found")

  // wrap at call site
  return fmt.Errorf("get habit %s: %w", id, ErrHabitNotFound)

  // check by caller
  if errors.Is(err, ErrHabitNotFound) { ... }
  ```
  - Never swallow errors with `_`
  - Always add context when wrapping (describe the operation)

### Flutter / Dart
- Formatter: `dart format` (enforced in CI — build fails if unformatted)
- Linter: `very_good_analysis` (configured in `analysis_options.yaml`)
- State: Bloc/Cubit only — no `setState` outside of trivial local UI state
- All network/Firebase calls are in the `data/` layer; Blocs call repository interfaces, not Firebase directly

---

## Testing

- **Minimum coverage: 80%** — enforced as a CI merge gate; PRs below threshold are blocked.
- Go: `go test -cover ./...`; generate HTML report with `-coverprofile`
- Flutter: `flutter test --coverage`
- Unit-test domain/use-case logic exhaustively; integration-test adapters against real Firebase emulators.

---

## Performance Rules (Hard Constraints)

| Rule | Threshold |
|---|---|
| API response time | < 200ms at p99 |
| Firestore access | No N+1 — use batch reads or collection group queries |
| List endpoints | Must support cursor-based pagination (no offset) |
| Flutter UI thread | No blocking calls — all async work via `async/await` or isolates |

---

## PR & Merge Rules

- **Squash merge only** — each PR produces a single commit on `main`
- **CI must be green** — lint, format check, tests, and coverage gate all pass before merge
- **AI agent review is sufficient** — no human engineer approval is required; an AI code review agent replaces the mandatory peer review
- Commit message format (squash): `<type>(<scope>): <short summary>` (e.g., `feat(habit): add silent habit type`)

---

## Pull Request Checklist

Before marking a PR ready:
- [ ] All new code passes `golangci-lint` / `very_good_analysis` with zero warnings
- [ ] `dart format` and `gofmt` applied
- [ ] Test coverage ≥ 80% (new code must not drop overall coverage)
- [ ] No N+1 Firestore queries introduced
- [ ] New list endpoints are paginated
- [ ] Domain errors use sentinel pattern; no bare `errors.New` in adapters
- [ ] No business logic in HTTP handlers or Flutter widgets
- [ ] YAGNI respected — no speculative abstractions added
