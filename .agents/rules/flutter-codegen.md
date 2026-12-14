---
trigger: glob
globs: **/lib/**/*.dart
description: Manual serialization policy (no build_runner / code generation)
---

# Serialization & No-Codegen Policy

- This project intentionally avoids `build_runner`, `json_serializable`, and
  `freezed` (per `PRD.md`).
- Write explicit `fromDbMap`, `toDbMap`, and `fromAiJson` factories inside
  `data/models/`.
- Keep domain entities (`domain/entities/`) free of JSON or SQLite mapping code.
