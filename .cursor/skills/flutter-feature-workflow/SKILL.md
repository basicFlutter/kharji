---
name: flutter-feature-workflow
description: >-
  Orchestrates the full Foveo Flutter feature pipeline from requirements through
  release. Use when starting a new feature, running the full delivery workflow,
  or when the user asks which skill/role to run next.
disable-model-invocation: true
---

# Flutter Feature Workflow

Every new feature follows this pipeline **in order**. Do not skip stages unless
the user explicitly requests it.

```
Product Analyst
       ↓
Solution Architect
       ↓
Flutter Developer
       ↓
Code Reviewer
       ↓
QA Engineer
       ↓
Documentation Writer
       ↓
Release Manager
```

**Parallel (on demand):** Performance Expert · Security Reviewer · UI/UX Reviewer · Debugger

## Stage Map

| # | Role | Skill | Output |
|---|------|-------|--------|
| 1 | Product Analyst | `product-analyst` | User stories, AC, edge cases |
| 2 | Solution Architect | `solution-architect` | Architecture doc, folder tree |
| 3 | Flutter Developer | `flutter-developer` | Working code |
| 4 | Code Reviewer | `code-reviewer` | Review report |
| 5 | QA Engineer | `qa-engineer` | Tests + QA report |
| 6 | Documentation | `documentation-writer` | Feature docs, ADR, **release notes**, dartdoc |
| 7 | Release Manager | `release-manager` | Version, validate release notes, merge OK |

## When to Invoke Parallel Roles

| Trigger | Skill |
|---------|-------|
| Auth, tokens, storage, API | `security-reviewer` |
| New screens, theming, layouts | `ui-ux-reviewer` |
| Camera, streaming, video, long lists | `performance-expert` |
| Bug, crash, failing test, unexpected behavior | `debugger` |

## How to Run

### Full feature
```
Run flutter-feature-workflow for: [feature description]
```

### Single stage
```
Use product-analyst skill for: [feature]
Use solution-architect skill — here is the analyst output: …
```

### Resume pipeline
Identify the last completed stage from conversation context, then invoke the
**next** skill only.

### Rewrite existing feature

Same pipeline, different emphasis. Start with:

```
@flutter-feature-workflow
Rewrite existing feature: [name]
Path: lib/features/[name]/ (or lib/src/...)
Reason: [tech debt / bugs / architecture / performance]
Behaviors to preserve: [list]
```

Extra deliverables vs new feature:
- Product Analyst — document problems in current code + preserve behaviors
- Solution Architect — old vs new comparison, migration plan, files to delete
- QA — regression tests (old behavior = new behavior)
- Documentation — ADR explaining *why* rewrite; migration in technical release notes

Do **not** skip Analyst/Architect and go straight to Developer.

See `docs/cursor-workflow-guide.md#بازنویسی-feature-موجود` for full guide (Persian).

## Gate Rules

| Gate | Requirement |
|------|-------------|
| Architect → Developer | Analyst output + architecture doc approved |
| Developer → Reviewer | Code compiles; scope matches architecture |
| Reviewer → QA | No 🔴 Critical items open |
| QA → Docs | Tests pass; AC covered |
| Docs → Release | Docs committed or N/A noted |
| Release → Merge | Full checklist green |

## Quick Commands

| Task | Command |
|------|---------|
| New feature (full) | `@flutter-feature-workflow` + description |
| Rewrite existing | `@flutter-feature-workflow` + path + reason + preserve list |
| Requirements only | `@product-analyst` |
| Architecture only | `@solution-architect` |
| Implement only | `@flutter-developer` + arch spec |
| Review PR | `@code-reviewer` |
| Write tests | `@qa-engineer` |
| Debug an issue | `@debugger` + symptom |
| Pre-merge | `@release-manager` |

## Project References

- Rules: `.cursor/rules/flutter-*.mdc`
- Features: `lib/features/<name>/`
- Legacy: `lib/src/`
- DI: `lib/core/service_locator.dart`
- Version: `pubspec.yaml`
- Docs: `docs/features/`, `docs/adr/`, `docs/releases/` (see `docs/README.md`)
