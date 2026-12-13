---
trigger: glob
globs: **/*.dart
description: dartdoc conventions and API documentation standards
---

# Documentation

## Philosophy

- Explain *why*, not *what*. Document where you'd look first for answers.
- Skip docs that only restate the identifier. Use consistent terminology.

## Style

- `///` for public APIs. One-sentence summary ending with a period, then blank
  line, then details.
- Don't document both getter and setter — pick one.
- Brief prose; minimal markdown; no HTML. Backtick fenced code blocks.
- Doc comments before annotations.

## Coverage

- Public APIs (required), private APIs (recommended), library-level overviews.
- Include samples, parameters, return values, and thrown exceptions where
  relevant.
