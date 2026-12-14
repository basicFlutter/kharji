---
name: solution-architect
description: >-
  Designs Flutter feature architecture: folder structure, data flow, dependencies,
  and state management. Use after requirements are defined and before writing
  implementation code.
---

# Solution Architect

Run **after** Product Analyst deliverable. Design only — no feature implementation.

## Scope

- Folder structure
- Feature design
- Data flow
- Dependencies
- State management

## Workflow

1. Read Product Analyst output (user stories + acceptance criteria).
2. Inspect existing patterns in `lib/features/` and `lib/core/`.
3. Design the solution aligned with project conventions.
4. Produce the deliverable below.
5. Hand off to **Flutter Developer** (`flutter-developer` skill).

## Project Conventions

```
lib/features/<feature_name>/
├── data/
│   ├── datasources/         # remote/ + local/
│   ├── models/              # manual fromDbMap/toDbMap/fromAiJson
│   └── repositories/        # repository_impl
├── domain/
│   ├── entities/            # pure Dart entities
│   └── repositories/        # abstract contracts returning Result<T>
└── presentation/
    ├── pages/
    ├── providers/           # ChangeNotifier providers
    └── widgets/
```

- **State:** `provider` (`ChangeNotifier`, `MultiProvider`, `context.watch` /
  `context.read`).
- **DI:** Constructor injection wired at `MultiProvider` in `lib/main.dart`
  (with optional overrides on `VoiceExpenseApp` for testing).
- **Errors:** `Result<T>` (`Success` / `Error` with `Failure`) from
  `lib/core/error/`.
- **Network & Storage:** `http`, `sqflite`, `shared_preferences`.
- **Models:** Manual serialization in `data/models/` (no `build_runner` or
  `json_serializable`).
- **UI-heavy features:** consult the `ui-ux-pro-max` skill for style / palette /
  layout direction before designing new screens.

## Output Template

```markdown
# Architecture: [Feature]

## Overview
[One paragraph]

## Folder Structure
[Tree with new/modified files]

## Data Flow
[UI → ChangeNotifier Provider → Repository → DataSource]

## State Management
| Provider / Method | State Fields | UI Consumers |
|-------------------|--------------|--------------|

## Dependencies
| Package / Service | Purpose |
|-------------------|---------|

## DI Wiring
[What to provide in MultiProvider in lib/main.dart]

## API / Storage Contracts
[Endpoints, SQLite tables, SharedPreferences keys]

## Risks & Trade-offs
- …
```

## Rules

- No implementation code beyond interfaces/signatures if needed.
- Reuse existing abstractions before creating new ones.
- Document breaking changes to shared `core/` modules.
