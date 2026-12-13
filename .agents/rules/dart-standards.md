---
trigger: always_on
---
# Dart Standards

Follow [Effective Dart](https://dart.dev/effective-dart).

## Organization

- Related classes in the same library; export private sub-libraries from a top-level
  library for large modules.
- Group related libraries in the same folder.
- Document all public APIs with `///` doc comments.

## Language

- Sound null safety; avoid `!` unless guaranteed non-null.
- `async`/`await` with robust error handling; `Future` for single ops, `Stream`
  for event sequences.
- Exhaustive `switch` expressions where they simplify logic.
- Records for lightweight multi-value returns; arrow syntax for one-liners.
- `try-catch` with appropriate exception types; custom exceptions for domain
  errors.
- Comments explain *why*, not *what*. No trailing comments.

## API Design

- Design from the consumer's perspective; intuitive and hard to misuse.
- Documentation is part of the API — clear, concise, with examples.
