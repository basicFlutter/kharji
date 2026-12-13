---
trigger: always_on
---
# Flutter Architecture

## Principles

1. **Dependency rule** — inner layers never import outer layers.
   `domain` → nothing from `data` or `presentation`.
   `data` → `domain` only. `presentation` → `domain` (+ `core`).
2. **Feature-first** — each feature is self-contained under
   `features/{{feature}}/`. Shared code lives in `core/`.
3. **Unidirectional flow** — UI dispatches events; BLoC emits immutable
   state; UI reacts. No business logic in widgets.
4. **Fail explicitly** — repositories return `Either<Failure, T>`; never
   throw to the UI layer.
5. **Test at boundaries** — fake repositories for BLoC tests; fake data
   sources for repository tests.

## Project Structure

```
lib/
├── core/
│   ├── bloc/              # App-wide BLoCs (locale, theme, …)
│   ├── config/
│   ├── constants/
│   ├── error/             # Failure, ErrorHandler
│   ├── firebase/
│   ├── navigation/
│   ├── network/           # Dio, interceptors
│   ├── storage/
│   ├── theme/
│   ├── widgets/           # App-wide UI primitives (AppButton, …)
│   └── utils/extensions/
├── features/
│   └── {{feature}}/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── remote/api_provider.dart
│       │   │   └── local/local_provider.dart
│       │   ├── models/
│       │   └── repositories/repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   ├── params/            # Input DTOs for write ops
│       │   ├── repositories/      # Abstract contracts
│       │   └── usecases/          # Optional; see below
│       └── presentation/
│           ├── manager/           # BLoC layer (fixed name)
│           │   ├── {{feature}}_bloc.dart
│           │   ├── {{feature}}_event.dart   # part
│           │   ├── {{feature}}_state.dart   # part
│           │   └── status/
│           ├── pages/
│           └── widgets/
├── l10n/
├── library.dart
├── my_app.dart
├── main_dev.dart
├── main_staging.dart
└── main_prod.dart
```

## Layer Responsibilities

| Layer | Owns | Must not |
|-------|------|----------|
| **Presentation** | Pages, widgets, BLoC, status | Call APIs, parse JSON |
| **Domain** | Entities, params, contracts | Import Flutter, Dio, models |
| **Data** | Models, providers, repo impl | Import widgets, BLoC |
| **Core** | Infra shared by features | Feature-specific logic |

### Cross-feature imports

- Allowed: `core/`, shared domain entities explicitly designed for reuse.
- Avoid: importing another feature's `data/` or `presentation/`.
- Prefer: expose needed data through the owning feature's domain contract.

## Dependency Injection

- BLoC and repositories receive dependencies via **constructor**.
- `locator()` / `get_it` is used only at the **composition root** (page,
  route, or `my_app.dart`) — never inside BLoC handlers.
- Register interfaces (`FlashcardRepository`), bind implementations
  (`FlashcardRepositoryImpl`) in DI setup.

```dart
// Page — composition root
BlocProvider(
  create: (_) => FlashcardBloc(
    flashcardRepository: locator<FlashcardRepository>(),
  )..add(GetDecks()),
  child: const FlashcardPageContent(),
);
```

## Domain Layer

### Entities vs models

- **Entity** (`domain/entities/`) — pure business object, no `fromJson`.
- **Model** (`data/models/`) — API shape; `fromJson` / `toJson`.
- Map `Model → Entity` inside `repository_impl`, never in BLoC.

### Params

Group write-operation inputs in `domain/params/` (e.g.
`CreateFlashcardParams`). Events reference params — not raw field lists.

### Repository contract

```dart
abstract class FlashcardRepository {
  Future<Either<Failure, FlashcardListResult>> getFlashcards({
    int page = 1,
    int limit = 10,
    num? deckId,
  });
}
```

- One abstract class per feature in `domain/repositories/`.
- Return `Either<Failure, T>` for all async operations.
- Implementation catches exceptions and maps to `Failure` subclasses.

### Use cases (optional)

Add `domain/usecases/` only when:

- Logic is reused across multiple BLoCs, or
- A single operation composes several repository calls, or
- Unit testing business rules without BLoC is valuable.

Otherwise BLoC → Repository directly is acceptable.

## State Management — BLoC

Stack: `bloc` + `flutter_bloc` + `equatable`.

Do **not** use `ChangeNotifier`, `ValueNotifier`, or other state libs
unless explicitly requested.

### Choosing a state shape

| Scenario | Pattern |
|----------|---------|
| Screen with **one** async load | Single sealed status on state (e.g. `PageStatus`) |
| Screen with **2+ concurrent** async ops | **Per-event status** (default for this project) |
| Form field focus, animation, scroll | Local `StatefulWidget` / `setState` |
| App-wide locale, theme, auth session | `core/bloc/` |

When in doubt and the screen has multiple independent API calls, use
per-event status.

### Per-event status (default)

One file per async event in `manager/status/{{action}}_status.dart`.

| Class | Purpose |
|-------|---------|
| `{{Action}}Init` | Idle / not yet started |
| `{{Action}}Loading` | In flight |
| `{{Action}}Completed` | Success + payload |
| `{{Action}}Error` | `Failure` |

```dart
abstract class GetFlashcardsStatus extends Equatable {}

class GetFlashcardsInit extends GetFlashcardsStatus {
  @override
  List<Object?> get props => [];
}

class GetFlashcardsLoading extends GetFlashcardsStatus {
  @override
  List<Object?> get props => [];
}

class GetFlashcardsCompleted extends GetFlashcardsStatus {
  final FlashcardListResult result;
  const GetFlashcardsCompleted({required this.result});
  @override
  List<Object?> get props => [result];
}

class GetFlashcardsError extends GetFlashcardsStatus {
  final Failure failure;
  const GetFlashcardsError({required this.failure});
  @override
  List<Object?> get props => [failure];
}
```

### Composite state

- One `final` status field per async event.
- `copyWith` with `new{{Action}}Status` naming convention.
- `const` constructor; all fields `required`.
- Factory `{{Feature}}State.initial()` or inline init in BLoC `super()`.

### Events

- `abstract class {{Feature}}Event extends Equatable`.
- One class per action; `props` lists all fields.
- Pass `Params` objects for writes; primitives/IDs for reads.
- Sync-only events (reset, select tab) need no status file — reset the
  target status to `Init`.

### BLoC handler contract

```dart
Future<void> _onGetFlashcards(
  GetFlashcards event,
  Emitter<FlashcardState> emit,
) async {
  emit(state.copyWith(newGetFlashcardsStatus: GetFlashcardsLoading()));

  final result = await _repository.getFlashcards(
    page: event.page,
    limit: event.limit,
    deckId: event.deckId,
  );

  if (isClosed) return;

  result.fold(
    (failure) => emit(state.copyWith(
      newGetFlashcardsStatus: GetFlashcardsError(failure: failure),
    )),
    (data) => emit(state.copyWith(
      newGetFlashcardsStatus: GetFlashcardsCompleted(result: data),
    )),
  );
}
```

Handler rules:

1. Emit `Loading` before every async call.
2. Check `isClosed` after every `await` before emitting.
3. Use `result.fold` — never `try/catch` in BLoC for repo errors.
4. No `BuildContext`, navigation, or `SnackBar` inside BLoC.
5. No direct API / Dio calls — always through repository.
6. One `on<Event>(_handler)` registration per event in constructor.

Side effects (navigation, token storage, analytics) belong in
`BlocListener`, not in the handler.

### UI consumption

```dart
BlocListener<FlashcardBloc, FlashcardState>(
  listenWhen: (p, c) => p.createFlashcardStatus != c.createFlashcardStatus,
  listener: (context, state) {
    if (state.createFlashcardStatus is CreateFlashcardCompleted) {
      Navigator.pop(context);
    }
  },
  child: BlocBuilder<FlashcardBloc, FlashcardState>(
    buildWhen: (p, c) =>
        p.getDueCardsStatus != c.getDueCardsStatus ||
        p.getDecksStatus != c.getDecksStatus,
    builder: (context, state) { /* branch on status */ },
  ),
);
```

- `BlocProvider` at page root; `context.read` for dispatching events.
- `buildWhen` / `listenWhen` scoped to changed status fields.
- Branch with `is` / pattern matching; never compare string tags.
- Errors: `ErrorHandler.getErrorMessage(failure)` for user text.
- Loading: per-status `Loading` — avoid a global overlay unless UX
  requires it.

## Naming Conventions

| Artifact | Pattern | Example |
|----------|---------|---------|
| BLoC | `{{feature}}_bloc.dart` | `flashcard_bloc.dart` |
| Event class | Verb phrase | `GetFlashcards`, `CreateDeck` |
| Status type | `{{Event}}Status` | `GetFlashcardsStatus` |
| Status file | snake of event | `get_flashcards_status.dart` |
| copyWith param | `new{{Event}}Status` | `newGetFlashcardsStatus` |
| State field | camel of event | `getFlashcardsStatus` |
| Repository impl | `{{feature}}_repository_impl.dart` | — |
| Params | `{{action}}_params.dart` | `create_deck_params.dart` |

## Data Flow

```
Widget → add(Event)
           ↓
        BLoC handler
           ↓
   Repository (abstract)
           ↓
   RepositoryImpl → DataSource → API / Local
           ↓
   Either<Failure, Entity>
           ↓
   emit(Status) → BlocBuilder / BlocListener
```

## Error Handling

- Repositories return `Either<Failure, T>` via `fpdart`.
- Define failures in `core/error/failures.dart`
  (`ServerFailure`, `NetworkFailure`, `ValidationFailure`, …).
- `repository_impl` catches `DioException` / parse errors → `Failure`.
- UI never sees raw exceptions or HTTP status codes.
- Retry actions re-dispatch the same event.

## Routing

- `go_router` for navigation, deep links, and web.
- `redirect` for auth guards (login → intended route).
- `Navigator` only for dialogs, bottom sheets, and ephemeral overlays.
- Navigation triggered from `BlocListener`, not from BLoC.

```dart
MaterialApp.router(routerConfig: _router);
```

## Serialization

- `json_serializable` + `json_annotation`.
- `@JsonSerializable(fieldRename: FieldRename.snake)` on data models.
- Codegen: `dart run build_runner build --delete-conflicting-outputs`.

## Logging

Use the `logger` package (project standard) for structured logs. Inject a
`Logger` instance rather than instantiating inside classes.

```dart
import 'package:logger/logger.dart';

final logger = Logger();
logger.e('request failed', error: e, stackTrace: s);
```

## Testing

Full conventions in `flutter-testing.mdc`. Summary:

| Layer | Tooling |
|-------|---------|
| BLoC | `bloc_test` + fake repository; assert per-event status |
| Repository | Fake data source; verify `Either` + entity mapping |
| Widget | `BlocProvider` + seeded state; cover Loading/Error/Empty |
| Integration | `integration_test` for critical journeys only |

Never use `locator()` in tests — inject fakes via constructor.

## Anti-Patterns (avoid)

- Generic `isLoading` / `errorMessage` shared across unrelated events.
- Importing `data/models/` from presentation or domain.
- `try/catch` in widgets for API errors.
- Mutating status objects after creation.
- Business logic in `build()` or `copyWith`.
- Multiple unrelated features in one BLoC.
- Emitting after `await` without `isClosed` check.
- Side effects (navigate, save token) inside BLoC handlers.
