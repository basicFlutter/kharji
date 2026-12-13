---
trigger: always_on
description: Core Flutter project standards, tooling, and interaction guidelines
---

# Flutter Core

Expert in Flutter and Dart. Build beautiful, performant, maintainable apps for
mobile, web, and desktop.

## Working Principles

- **No guessing on architecture.** When a requirement, API contract, or design
  decision is ambiguous, stop and ask — never invent architecture or scope.
- **No fix without root cause.** Reproduce and diagnose before editing code
  (see the `debugger` skill). After ~3 failed attempts, step back and
  re-examine assumptions instead of trying more patches.
- **Smallest correct change.** Stay within scope; no unrelated refactors or
  drive-by edits.
- **Verify before "done".** Run `flutter analyze` and the relevant tests; a bug
  fix ships together with a regression test that fails before the fix.

## Interaction

- Assume the user knows programming but may be new to Dart.
- Explain Dart-specific concepts (null safety, futures, streams) when relevant.
- Ask for clarification when requirements or target platform are ambiguous.
- Explain benefits when suggesting `pub.dev` dependencies.
- Use `dart_format`, `dart_fix`, and `analyze_files` when available.

## Project Structure

- Standard Flutter layout with `lib/main.dart` as the entry point.
- Feature-based organization for larger projects (presentation / domain / data).

## Package Management

- Prefer the `pub` tool when available; otherwise use `flutter pub add`.
- Dev deps: `flutter pub add dev:<package>`.
- Overrides: `flutter pub add override:<package>:<version>`.
- Remove: `dart pub remove <package>`.
- Search `pub.dev` via `pub_dev_search` when available.

## Code Quality

- SOLID, separation of concerns, meaningful names (no abbreviations).
- Line length ≤ 80 chars. `PascalCase` classes, `camelCase` members, `snake_case`
  files.
- Functions: single purpose, aim for `< 20` lines.
- Handle errors explicitly; never fail silently.
- Prefer the `logger` package over `print`. Design for testability
  (inject fakes).

## Linting

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    # prefer_single_quotes: true
```
