---
name: release-manager
description: >-
  Pre-merge release checklist: version bump, technical and product release notes,
  changelog, tests, and CI/CD validation. Use before merging features or cutting
  a release.
disable-model-invocation: true
---

# Release Manager

Run **last** in the feature pipeline, before merge to main/release branch.

## Pre-Merge Checklist

```
- [ ] Product Analyst — acceptance criteria met
- [ ] Solution Architect — implemented as designed (or ADR for deviations)
- [ ] Code Reviewer — approved
- [ ] QA Engineer — tests pass
- [ ] Documentation — feature docs / ADRs if needed
- [ ] Release notes — technical + product for target version
- [ ] Security Reviewer — cleared (if auth/storage/network touched)
- [ ] UI/UX Reviewer — cleared (if UI touched)
- [ ] Performance Expert — cleared (if perf-sensitive)
```

## Version

Current: `pubspec.yaml` → `version: X.Y.Z+BUILD`

- **PATCH** — bug fixes
- **MINOR** — new features, backward compatible
- **MAJOR** — breaking changes
- Increment build number (`+N`) on every store upload

```yaml
version: 1.3.8+65   # example bump
```

## Release Notes

Documentation Writer produces both files. Release Manager **validates** them.

```
docs/releases/vX.Y.Z/
├── technical.md    # team-facing
└── product.md      # user / store-facing
```

### Validation Checklist

**Technical (`technical.md`)**
- [ ] Version and build match `pubspec.yaml`
- [ ] All merged PRs / features in this release are listed
- [ ] Breaking changes and migrations documented
- [ ] Dependency changes listed
- [ ] Deployment steps (Shorebird patch vs full, flavors) clear
- [ ] Known issues with workarounds

**Product (`product.md`)**
- [ ] No developer jargon, file paths, or ticket-only references
- [ ] Highlights lead with user benefit
- [ ] New / Improved / Fixed sections complete
- [ ] New permissions called out if applicable
- [ ] Ready to paste into App Store / Play Store (or hand off to l10n)
- [ ] Internal HTML comments removed before publish

**Index:** `docs/releases/README.md` updated.

If release notes are missing, invoke **Documentation Writer** with version and
`git diff` / PR list before approving merge.

## Changelog (optional)

Short developer log at repo root — can mirror Technical release notes summary:

```markdown
## [1.3.8] - YYYY-MM-DD
### Added · Fixed · Changed
```

## Tests & CI

```bash
flutter analyze
flutter test
```

- [ ] No analyzer errors on changed files
- [ ] All tests green
- [ ] CI pipeline status checked (`gh pr checks` if PR exists)

## Release Channels (Foveo)

- Flavors: `main_dev.dart`, `main_staging.dart`, `main_prod.dart`
- Shorebird: `shorebird_code_push` — document patch vs full in technical notes
- Firebase: Crashlytics mapping for release builds

## Output Template

```markdown
# Release Readiness: vX.Y.Z

## Verdict
✅ Ready to merge / ❌ Blocked

## Version
- From: …
- To: …

## Release Notes
- Technical: docs/releases/vX.Y.Z/technical.md — ✅ / ❌
- Product: docs/releases/vX.Y.Z/product.md — ✅ / ❌

## CI Status
…

## Blockers
- …
```

## Rules

- Do not merge with failing tests, missing release notes, or open Critical items.
- Coordinate version bump with team if multiple PRs in flight.
- Product release notes are the source for store listings and user comms.
