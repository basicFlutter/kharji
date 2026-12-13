---
name: solution-architect
description: >-
  Designs Flutter feature architecture: folder structure, data flow, dependencies,
  and state management. Use after requirements are defined and before writing
  implementation code.
disable-model-invocation: true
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

## Foveo Conventions

```
lib/features/<feature_name>/
├── data/
│   ├── datasources/         # remote/ + local/ (optional split)
│   ├── models/
│   └── repositories/        # repository_impl
├── domain/
│   ├── entities/
│   ├── params/              # input DTOs for write ops
│   ├── repositories/        # abstract contracts
│   └── usecases/            # optional — see flutter-architecture.mdc
└── presentation/
    ├── manager/             # BLoC layer (fixed name)
    │   └── status/          # per-event status files
    ├── pages/
    └── widgets/
```

- **State:** `flutter_bloc` + `equatable` for new features; avoid new MobX.
- **DI:** `get_it` via `lib/core/service_locator.dart`.
- **Errors:** `fpdart` `Either<Failure, T>` or domain-specific errors.
- **Use cases:** optional — BLoC → Repository directly is acceptable
  (add `usecases/` only per `flutter-architecture.mdc` criteria).
- **Network:** `dio` through `lib/src/httpclient/foveo_client.dart`.
- **Models:** `json_serializable` with `fieldRename: FieldRename.snake`.
- **UI-heavy features:** consult the `ui-ux-pro-max` skill for style / palette /
  layout direction (`scripts/search.py "<query>" --design-system`) before
  designing new screens.

## Output Template

```markdown
# Architecture: [Feature]

## Overview
[One paragraph]

## Folder Structure
[Tree with new/modified files]

## Data Flow
[UI → Bloc → UseCase → Repository → DataSource]

## State Management
| Bloc/Event | States | Triggers |
|------------|--------|----------|

## Dependencies
| Package / Service | Purpose |
|-------------------|---------|

## DI Registration
[What to register in service_locator]

## API / Storage Contracts
[Endpoints, keys, secure storage needs]

## Migration / Legacy Notes
[Impact on lib/src/ if any]

## Risks & Trade-offs
- …
```

## Rules

- No implementation code beyond interfaces/signatures if needed.
- Reuse existing abstractions before creating new ones.
- Document breaking changes to shared `core/` modules.
