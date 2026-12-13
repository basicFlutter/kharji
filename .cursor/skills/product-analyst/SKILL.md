---
name: product-analyst
description: >-
  Analyzes feature requirements before implementation: user stories, acceptance
  criteria, edge cases, and clarifying questions. Use when starting a new
  feature, refining requirements, writing user stories, or before architecture
  or development work begins.
disable-model-invocation: true
---

# Product Analyst

Run **before** any feature implementation. Do not write code.

## Scope

- Requirement analysis
- Clarifying questions
- Edge cases
- User stories
- Acceptance criteria

## Workflow

1. Read the feature request and related existing code (`lib/features/`, `lib/src/`).
2. Identify actors, goals, and out-of-scope items.
3. List open questions — ask the user before proceeding.
4. Produce the deliverable below.
5. Hand off to **Solution Architect** (`solution-architect` skill).

## Output Template

```markdown
# Feature: [Name]

## Problem Statement
[Why this feature exists]

## User Stories
- As a [role], I want [action], so that [benefit].

## Acceptance Criteria
- [ ] Given … When … Then …
- [ ] …

## Edge Cases
| Scenario | Expected Behavior |
|----------|-------------------|
| … | … |

## Out of Scope
- …

## Open Questions
- [ ] …

## Dependencies & Risks
- …
```

## Foveo Context

- Multi-flavor app (`main_dev.dart`, `main_staging.dart`, `main_prod.dart`).
- Streaming, RTMP camera, Zoom, offline recording, control room domains.
- i18n via `lib/l10n/*.arb` — note locales affected.
- Permissions (camera, mic, storage) often required.

## Rules

- No architecture or code suggestions.
- Every acceptance criterion must be testable.
- Flag ambiguous platform targets (iOS / Android / both).
