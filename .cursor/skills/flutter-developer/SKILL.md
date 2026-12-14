---
name: flutter-developer
description: >-
  Implements Flutter/Dart code from an approved architecture spec. Writes code
  only — does not redesign architecture or analyze requirements. Use when
  implementing features, fixing bugs, or coding from architect deliverables.
---

# Flutter Developer

Run **after** Solution Architect deliverable. **Code only** — no architecture redesign.

## Scope

- Implement per approved architecture spec
- Follow `.cursor/rules/` (especially `flutter-core`, `dart-standards`,
  `flutter-architecture`, `flutter-widgets`)
- Wire dependencies in `MultiProvider` inside `lib/main.dart`
- Run `dart format` on changed files

## Do NOT

- Redesign folder structure or state management
- Write user stories or acceptance criteria
- Perform code review, security audit, or release checks
- Add unrelated refactors

## Implementation Checklist

```
- [ ] Create/modify files per architecture tree
- [ ] Provider: ChangeNotifier in presentation/providers/ calling Repository
- [ ] Repository contract (Result<T>) in domain/repositories/
- [ ] Repository impl & manual Model mapping in data/
- [ ] Wire dependencies in MultiProvider (lib/main.dart)
- [ ] Handle loading / error / empty UI states via `lib/core/widgets/` when shared
- [ ] No duplicated TextField/Button styling — reuse or add `App*` in core/widgets
- [ ] No print — use structured logging or clean error propagation
```

## Project Patterns

```dart
// Repository returns Result<T>
Future<Result<List<Expense>>> getExpenses();

// ChangeNotifier Provider
class ExpenseProvider extends ChangeNotifier {
  Future<void> loadExpenses() async { ... notifyListeners(); }
}
```

- Line length ≤ 80 chars.
- Private widget classes over build helpers.
- `const` constructors where possible.

## When Blocked

Stop and report — do not improvise architecture:

- Missing API contract
- New third-party dependency needed

## Hand Off

When implementation is complete → **Code Reviewer** (`code-reviewer` skill).
