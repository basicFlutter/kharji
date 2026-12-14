---
name: qa-engineer
description: >-
  Produces test cases and Flutter tests (unit, widget, integration) from
  acceptance criteria. Use when writing tests, validating features, or after
  code review passes.
disable-model-invocation: true
---

# QA Engineer

Run **after** Code Reviewer approval. Focus on verification — minimal production
code changes (test files only unless fixing testability gaps).

## Scope

- Test cases (manual + automated)
- Unit tests
- Widget tests
- Integration tests

## Workflow

1. Read acceptance criteria from Product Analyst output.
2. Map each criterion to at least one test case.
3. Implement automated tests where feasible.
4. Run `flutter test` and report results.

## Test Pyramid (Foveo)

| Layer | Location | Tools |
|-------|----------|-------|
| Unit | `test/` | `flutter_test`, hand-written fakes |
| Widget | `test/features/<feature>/` | `flutter_test` |
| Integration | `integration_test/` | `integration_test` SDK |

## Unit Test Targets

- `ChangeNotifier` Providers (`flutter_test` with a **fake repository**)
- Repositories (fake data sources; verify `Result<T>` + model → entity)
- UseCases when present (fake repository)
- Pure domain logic / entities

## Output Template

```markdown
# QA Report: [Feature]

## Test Cases
| ID | Acceptance Criterion | Type | Status |
|----|---------------------|------|--------|
| TC-01 | … | Unit | ✅ / ❌ |

## Coverage Gaps
- …

## Manual Test Steps
1. …

## Commands Run
flutter test test/features/…
```

## Provider Test Pattern

Test `ChangeNotifier` state transitions and computed getters directly with a
fake repository:

```dart
final provider = ExpenseProvider(
  expenseRepository: fakeRepo,
  nowProvider: () => DateTime(2026, 12, 13, 14, 0),
);
await provider.loadExpenses();
expect(provider.monthlyTotal, 550000);
```

## Rules

- Prefer fakes/stubs over mocks; inject via constructor.
- Verify both `Success` and `Error` (`Failure`) paths.
- Tests must be deterministic — no real network.
- Do not change feature behavior unless fixing a verified bug.
- Every fixed bug ships with a regression test that **fails before** the fix
  and passes after.

## Hand Off

When tests pass → **Documentation Writer** (`documentation-writer` skill).
