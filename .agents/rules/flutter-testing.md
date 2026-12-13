---
trigger: glob
globs: **/test/**/*.dart, **/integration_test/**/*.dart, **/*_test.dart
description: Unit, widget, and integration testing conventions
---

# Flutter Testing

Aligns with `flutter-architecture.mdc` (Clean Architecture + BLoC +
per-event status).

- Run via `run_tests` when available; otherwise `flutter test`.
- Arrange-Act-Assert (Given-When-Then).
- Dev deps: `bloc_test`, `mocktail` (only when fakes are impractical).

## Test Layout

Mirror `lib/features/` under `test/features/`:

```
test/
├── core/
│   └── error/error_handler_test.dart
└── features/
    └── {{feature}}/
        ├── data/
        │   ├── repositories/
        │   │   └── {{feature}}_repository_impl_test.dart
        │   └── datasources/          # optional
        └── presentation/
            └── manager/
                └── {{feature}}_bloc_test.dart
```

Widget tests live next to the widget or under
`test/features/{{feature}}/presentation/pages/`.

## Coverage Priorities

| Layer | Priority | Why |
|-------|----------|-----|
| BLoC (`manager/`) | **High** | Status transitions, error paths |
| Repository impl | **High** | `Either` mapping, model → entity |
| Domain (entities, params) | Medium | Pure logic, validation |
| Widgets | Medium | Key states (loading, error, empty) |
| Data sources | Low | Often covered via repository fakes |
| Integration | Selective | Critical user journeys only |

## General Practices

- Prefer **fakes/stubs** over mocks; implement the abstract repository
  or data-source contract with in-memory data.
- Use `mocktail` only when verifying call counts or throw-on-demand.
- Avoid mock codegen (`mockito` + `build_runner`) unless necessary.
- One logical assertion group per test; name tests as behaviour:
  `emits [Loading, Error] when getDecks fails with NetworkFailure`.
- Test **failure paths** as thoroughly as success paths.

## BLoC Tests (`bloc_test`)

Inject a **fake repository** — never use `locator()` in tests.

### Success path (per-event status)

Assert each emitted state's **specific status field**, not the whole
state blindly:

```dart
blocTest<FlashcardBloc, FlashcardState>(
  'emits [Loading, Completed] when GetDecks succeeds',
  build: () => FlashcardBloc(flashcardRepository: fakeRepo),
  act: (bloc) => bloc.add(GetDecks()),
  expect: () => [
    isA<FlashcardState>().having(
      (s) => s.getDecksStatus,
      'getDecksStatus',
      isA<GetDecksLoading>(),
    ),
    isA<FlashcardState>().having(
      (s) => s.getDecksStatus,
      'getDecksStatus',
      isA<GetDecksCompleted>(),
    ),
  ],
);
```

### Error path

```dart
blocTest<FlashcardBloc, FlashcardState>(
  'emits [Loading, Error] when GetDecks returns NetworkFailure',
  build: () => FlashcardBloc(flashcardRepository: failingRepo),
  act: (bloc) => bloc.add(GetDecks()),
  expect: () => [
    isA<FlashcardState>().having(
      (s) => s.getDecksStatus,
      'getDecksStatus',
      isA<GetDecksLoading>(),
    ),
    isA<FlashcardState>().having(
      (s) => s.getDecksStatus,
      'getDecksStatus',
      isA<GetDecksError>().having(
        (e) => e.failure,
        'failure',
        isA<NetworkFailure>(),
      ),
    ),
  ],
);
```

### Independent status fields

When an event must not disturb other statuses, use `verify` or
`expect` with `having` on unrelated fields:

```dart
verify: (bloc) {
  expect(bloc.state.getDueCardsStatus, isA<GetDueCardsInit>());
},
```

### Sync / reset events

```dart
blocTest<FlashcardBloc, FlashcardState>(
  'ResetSubmitReview sets submitReviewStatus to Init',
  seed: () => FlashcardState(/* … submitReviewStatus: Completed */),
  build: () => FlashcardBloc(flashcardRepository: fakeRepo),
  act: (bloc) => bloc.add(ResetSubmitReview()),
  expect: () => [
    isA<FlashcardState>().having(
      (s) => s.submitReviewStatus,
      'submitReviewStatus',
      isA<SubmitReviewInit>(),
    ),
  ],
);
```

### BLoC test rules

1. Never assert a generic `isLoading` — assert `{{Action}}Loading`.
2. Initial `build` state must match BLoC `super()` (all `Init` statuses).
3. Fake repository returns `Right` / `Left` — no real HTTP.
4. Do not test navigation or `SnackBar` in BLoC tests; those belong in
   widget / integration tests via `BlocListener`.

## Fake Repository Pattern

```dart
class FakeFlashcardRepository implements FlashcardRepository {
  Either<Failure, List<DeckEntity>> getDecksResult =
      Right(<DeckEntity>[]);

  @override
  Future<Either<Failure, List<DeckEntity>>> getDecks() async {
    return getDecksResult;
  }

  // … other methods with sensible defaults or UnimplementedError
}
```

- Override only methods the test exercises.
- Set `getDecksResult` per test in `setUp`.
- Keep entities minimal — only fields the assertion needs.

## Repository Tests

Fake the **data source**; test the impl in isolation:

```dart
test('getFlashcards maps model to entity and wraps in Right', () async {
  fakeApi.flashcardsJson = [/* … */];

  final result = await repository.getFlashcards();

  expect(result, isA<Right<Failure, FlashcardListResult>>());
  result.fold(
    (_) => fail('expected Right'),
    (data) => expect(data.cards, hasLength(1)),
  );
});

test('getFlashcards returns Left on DioException', () async {
  fakeApi.throwsDio = true;

  final result = await repository.getFlashcards();

  expect(result, isA<Left<Failure, FlashcardListResult>>());
});
```

Verify:

- JSON → model → entity mapping.
- Pagination / edge cases (empty list, null fields).
- `DioException` → correct `Failure` via `ErrorHandler`.

## Widget Tests

Pump with `BlocProvider` and a pre-seeded BLoC or fake:

```dart
testWidgets('shows loading when getDueCardsStatus is Loading', (tester) async {
  final bloc = FlashcardBloc(flashcardRepository: fakeRepo)
    ..emit(stateWithGetDueCardsLoading);

  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<FlashcardBloc>.value(
        value: bloc,
        child: const FlashcardPageContent(),
      ),
    ),
  );

  expect(find.byType(CustomLoading), findsOneWidget);
});
```

Cover at minimum per screen:

| Status | UI expectation |
|--------|----------------|
| `Loading` | Spinner / skeleton |
| `Error` | Message + retry |
| `Completed` empty | Empty state |
| `Completed` with data | Main content |

Use `pumpWidget` + `pump()` / `pumpAndSettle()` as needed.
Wrap with `ScreenUtilInit` or test helpers if layout depends on it.

### BlocListener side effects

Test navigation / snackbars in widget tests by dispatching events through
a real BLoC with fake repo, then `pumpAndSettle`:

```dart
testWidgets('pops on CreateFlashcardCompleted', (tester) async {
  fakeRepo.createResult = Right(testCard);
  // … pump page, tap submit, verify Navigator.pop
});
```

## Integration Tests

- `integration_test/` for end-to-end flows (login → dashboard → feature).
- Use test environment / `main_dev.dart` when available.
- Keep count low — cover happy path + one critical failure per flow.

## Anti-Patterns (avoid)

- Calling `locator()` in tests instead of injecting fakes.
- `blocTest` without asserting specific status subclasses.
- Testing repository logic through BLoC (test repository separately).
- Hard-coded delays (`Future.delayed`) — use fake async repos.
- Skipping error-path tests.
- Widget tests that hit real network or `Dio`.
