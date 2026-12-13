---
name: documentation-writer
description: >-
  Writes project documentation: feature docs, ADRs, technical and product
  release notes, API docs, and dartdoc. Use when documenting features,
  architecture decisions, preparing a release, or after QA passes.
disable-model-invocation: true
---

# Documentation Writer

Run **after** QA Engineer sign-off. Documentation only — no feature code changes.

## Scope

- Feature docs, ADRs, API docs, dartdoc
- **Technical release notes** (`docs/releases/vX.Y.Z/technical.md`)
- **Product release notes** (`docs/releases/vX.Y.Z/product.md`)

## Documentation Layout

```
docs/
├── README.md
├── features/          # Feature docs + index
├── adr/               # ADRs + index
└── releases/          # Release notes per version
    ├── _template-technical.md
    ├── _template-product.md
    └── vX.Y.Z/
        ├── technical.md
        └── product.md
```

Legacy guides remain at `docs/*.md` — do not move unless asked.

## Deliverables

### 1. Feature doc · 2. ADR · 3. API docs · 4. Dartdoc

See paths in `docs/features/`, `docs/adr/`, and `.cursor/rules/flutter-documentation.mdc`.

### 5. Release Notes (every release or substantial feature batch)

Read `git log`, `git diff`, QA report, feature docs, and ADRs. Produce **both**
files for the target version from `pubspec.yaml`.

| File | Path | Audience |
|------|------|----------|
| Technical | `docs/releases/vX.Y.Z/technical.md` | Devs, QA, DevOps |
| Product | `docs/releases/vX.Y.Z/product.md` | Users, PM, App Store |

**Templates:** copy from `docs/releases/_template-technical.md` and
`_template-product.md`.

**Index:** add a row to `docs/releases/README.md`.

#### Technical vs Product

| Include in Technical | Include in Product |
|---------------------|-------------------|
| File paths, modules, APIs | User-visible benefits |
| Dependency bumps | Plain-language features |
| Breaking changes & migrations | Fixes users noticed |
| ADR / architecture links | No internal jargon |
| Deployment, Shorebird, flavors | Store-ready copy |
| Known issues with workarounds | Permissions only if changed |

Product notes must be understandable by a non-developer. Technical notes must be
actionable for the next developer touching the code.

## Rules

- Do not create docs the user did not ask for unless part of feature workflow.
- Keep prose concise; include code samples for non-obvious usage.
- Product release notes: no ticket IDs, class names, or `lib/` paths.
- Coordinate version with Release Manager — notes version must match `pubspec.yaml`.

## Hand Off

→ **Release Manager** (`release-manager` skill) validates release notes before merge.
