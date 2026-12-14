# Flutter Architecture

## Principles

1. **Dependency rule** — inner layers never import outer layers.
   `domain` → nothing from `data` or `presentation`.
   `data` → `domain` only. `presentation` → `domain` (+ `core`).
2. **Feature-first** — each feature is self-contained under
   `features/{{feature}}/`. Shared code lives in `core/`.
3. **Unidirectional flow** — UI calls `ChangeNotifier` provider methods;
   provider updates state and calls `notifyListeners()`; UI reacts via
   `context.watch` / `Selector`. No business logic or SQL/HTTP in widgets.
4. **Fail explicitly** — repositories return `Result<T>` (`Success` / `Error`
   with `Failure`); never throw raw exceptions to the UI layer.
5. **Test at boundaries** — fake repositories for provider & widget tests;
   fake HTTP/DB gateways for data tests.

## Project Structure

```
lib/
├── core/
│   ├── error/             # Failure, Result<T> (Success / Error)
│   ├── theme/             # AppColors, AppTheme
│   ├── utils/             # PersianFormatter, helpers
│   └── widgets/           # App-wide UI primitives (AppGlassCard, …)
├── features/
│   └── {{feature}}/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── local/
│       │   │   └── remote/
│       │   ├── models/
│       │   └── repositories/repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   └── repositories/      # Abstract contracts
│       └── presentation/
│           ├── pages/
│           ├── providers/         # ChangeNotifier state managers
│           └── widgets/
└── main.dart                      # MultiProvider composition root
```

## Layer Responsibilities

| Layer | Owns | Must not |
|-------|------|----------|
| **Presentation** | Pages, widgets, `ChangeNotifier` providers | Call HTTP/SQLite directly, parse JSON |
| **Domain** | Entities, repository contracts | Import `http`, `sqflite`, or `data/models/` |
| **Data** | Models, datasources, repo impls | Import widgets or providers |
| **Core** | Infra & shared UI primitives | Feature-specific business logic |

### Cross-feature imports

- Allowed: `core/`, shared domain entities explicitly designed for reuse.
- Avoid: importing another feature's `data/` or `presentation/`.
- Prefer: expose needed data through the owning feature's domain contract.

## Dependency Injection

- Providers and repositories receive dependencies via **constructor**.
- Wire concrete implementations at the **composition root** (`MultiProvider` in
  `main.dart`), with optional constructor parameters on `VoiceExpenseApp` so
  tests can inject fakes cleanly.

```dart
// Composition root in main.dart
MultiProvider(
  providers: [
    Provider<AiExpenseRepository>.value(value: aiRepo),
    ChangeNotifierProvider(
      lazy: false,
      create: (_) => ExpenseProvider(expenseRepository: expenseRepo)
        ..loadExpenses(),
    ),
  ],
  child: const MaterialApp(...),
);
```

- Use `lazy: false` for providers that must load persisted state at startup
  (such as `SettingsProvider` and `ExpenseProvider`).

## Domain Layer

### Entities vs models

- **Entity** (`domain/entities/`) — pure business object, no JSON/SQLite code.
- **Model** (`data/models/`) — API/DB shape; manual `fromAiJson`,
  `fromDbMap`, `toDbMap` (no `build_runner`).
- Map `Model → Entity` inside `repository_impl`, never in providers or UI.

### Repository contract

```dart
abstract class ExpenseRepository {
  Future<Result<List<Expense>>> getExpenses();
  Future<Result<List<Expense>>> addExpenses(List<Expense> expenses);
  Future<Result<void>> deleteExpense(int id);
}
```

- One abstract class per feature concern in `domain/repositories/`.
- Return `Result<T>` (`Success<T>` / `Error<T>`) for all async operations.
- Implementation catches exceptions and maps them to `Failure` subclasses.

## State Management — Provider (`ChangeNotifier`)

Stack: `provider` (`ChangeNotifier`, `MultiProvider`, `context.watch`,
`context.read`).

Do **not** introduce `flutter_bloc`, `riverpod`, `mobx`, or `build_runner`
unless explicitly requested.

### Provider structure

- One `ChangeNotifier` per cohesive state domain (e.g. `ExpenseProvider`,
  `SettingsProvider`) in `presentation/providers/`.
- Expose immutable views (`List.unmodifiable`) and computed getters
  (`monthlyTotal`, `todayTotal`, `categoryTotals`, `topCategoryLabel`).
- Track loading/error state explicitly (`isLoading`, `errorMessage`).
- Ephemeral UI state (text controllers, recording timer, modal sheets) lives
  in local `StatefulWidget` state.

### Provider method contract

```dart
Future<void> loadExpenses() async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  final result = await _expenseRepository.getExpenses();
  result.fold(
    (failure) => _errorMessage = failure.message,
    (items) => _expenses = List<Expense>.unmodifiable(items),
  );

  _isLoading = false;
  notifyListeners();
}
```

Rules:

1. Reset `_errorMessage` before each async call.
2. Use `result.fold(...)` — never `try/catch` in providers or widgets.
3. No `BuildContext`, navigation, or `SnackBar` inside `ChangeNotifier`.
4. No direct SQLite / HTTP calls — always through repository interfaces.

### UI consumption

- Read state reactively with `context.watch<T>()` or `context.select(...)`.
- Dispatch actions in callbacks with `context.read<T>()`.
- Check `if (!mounted) return;` after every `await` in `StatefulWidget`
  before calling `setState`, `Navigator`, or `ScaffoldMessenger`.

## Error Handling

- Repositories return `Result<T>` (`Success<T>` / `Error<T>`).
- Define failures in `core/error/failures.dart` (`DatabaseFailure`,
  `NetworkFailure`, `ServerFailure`, `InvalidAiResponseFailure`,
  `MissingApiKeyFailure`, `PermissionFailure`, `ShortAudioFailure`,
  `ValidationFailure`).
- UI never sees raw exceptions or HTTP status codes.
- Network errors surface a clear Persian message with a retry action.

## Navigation & Sheets

- Standard `Navigator` and `showModalBottomSheet` (e.g. `SettingsSheet.show`,
  `ReviewExpensesSheet.show`) for modal flows.

## Serialization

- Manual `fromDbMap` / `toDbMap` and `fromAiJson` / `parseAiResponseList` in
  `data/models/`.
- No `build_runner` or `json_serializable`.

## Testing

Full conventions in `flutter-testing.md`. Summary:

| Layer | Tooling |
|-------|---------|
| Provider | `flutter_test` + fake repository; verify state & computed totals |
| Model / Formatter | Pure Dart unit tests in `test/` |
| Widget | `VoiceExpenseApp` or `ChangeNotifierProvider` + fake repositories |

## Anti-Patterns (avoid)

- Importing `data/models/` from `presentation/` or `domain/`.
- `try/catch` in widgets for API or database errors.
- Mutating exposed lists in-place outside the provider.
- Business logic or JSON parsing inside `build()`.
- Using `BuildContext` or showing `SnackBar` inside a `ChangeNotifier`.
- Calling `context.read` in `build()` or `context.watch` inside callbacks.
