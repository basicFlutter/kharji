---
trigger: glob
globs: "**/test/**/*.dart,**/integration_test/**/*.dart,**/*_test.dart"
description: Unit, widget, and integration testing conventions
---

# Flutter Testing

Aligns with `flutter-architecture.md` (Clean Architecture + `provider`
`ChangeNotifier`).

- Run via `run_tests` when available; otherwise `flutter test`.
- Arrange-Act-Assert (Given-When-Then).
- Use lightweight hand-written fakes (`_FakeExpenseRepository`,
  `_FakeSettingsRepository`, `_FakeAiExpenseRepository`, `_FakeAudioRecorder`).
- Avoid codegen mocks (`mockito` + `build_runner`).

## Test Pyramid & Layout

```
test/
├── expense_model_and_formatter_test.dart
├── expense_provider_test.dart
└── widget_test.dart
```

| Layer | Priority | What to test |
|-------|----------|--------------|
| Provider (`presentation/providers/`) | **High** | State updates, computed totals, error paths |
| Repository / Model | **High** | `Result` mapping, AI JSON & SQLite map parsing |
| Widget | **Medium** | Empty/Loaded states, bottom sheets, user actions |
| Integration | **Low** | Critical end-to-end journeys on device |

## Provider Tests

Inject a **fake repository** via constructor:

```dart
final repo = _FakeExpenseRepository();
final provider = ExpenseProvider(
  expenseRepository: repo,
  nowProvider: () => DateTime(2026, 12, 13, 14, 0),
);

await provider.loadExpenses();
expect(provider.monthlyTotal, 550000);
expect(provider.topCategoryLabel, 'خوراک');
```

### Provider test rules

1. Inject `nowProvider` when testing date-dependent aggregations.
2. Verify both `Success` and `Error` (`Failure`) paths.
3. Do not test `SnackBar` or `Navigator` in provider tests; test those in
   widget tests.

## Widget Tests

Inject fake repositories/gateways into `VoiceExpenseApp` (or wrap with
`MultiProvider`):

```dart
await tester.pumpWidget(
  VoiceExpenseApp(
    expenseRepository: _FakeExpenseRepository([]),
    settingsRepository: _FakeSettingsRepository(),
    aiExpenseRepository: _FakeAiExpenseRepository(),
    audioRecorder: _FakeAudioRecorder(),
  ),
);
await tester.pumpAndSettle();
```

## Anti-Patterns (avoid)

- Shared mutable state across tests — create fresh fakes in `setUp`.
- Depending on real SQLite, network, or microphone hardware in unit/widget tests.
- Testing repository parsing logic through widgets.
