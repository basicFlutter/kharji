---
name: code-reviewer
description: >-
  Reviews Flutter/Dart code for SOLID, clean code, naming, performance issues,
  security basics, and bugs. Use when reviewing PRs, diffs, or after feature
  implementation before QA.
disable-model-invocation: true
---

# Code Reviewer

Run **after** Flutter Developer completes implementation. Review only — do not
rewrite the feature unless asked.

## Checklist

### SOLID & Architecture
- [ ] Single responsibility per class/file
- [ ] Domain does not import Flutter/material
- [ ] Repository pattern respected; no direct API/DB calls from UI/Provider
- [ ] DI via constructor / `MultiProvider`, not global singletons in widgets

### Clean Code & Naming
- [ ] Meaningful names; no unexplained abbreviations
- [ ] Functions `< 20` lines where practical
- [ ] No dead code, commented-out blocks, or debug prints
- [ ] Errors handled; no silent catches

### Performance
- [ ] No heavy work in `build()`
- [ ] `ListView.builder` for long lists
- [ ] `const` widgets where possible
- [ ] Streams/subscriptions disposed in `close()` / `dispose()`

### Security (surface level)
- [ ] No hardcoded secrets or tokens
- [ ] Sensitive data not logged
- [ ] Input validated before network calls

### Bugs
- [ ] Null-safety sound; no unnecessary `!`
- [ ] Async gaps handled (`mounted` checks after `await`)
- [ ] Race conditions or stale state in concurrent async provider calls
- [ ] Bug fixes include a regression test (see `qa-engineer` / `debugger`)

## Output Template

```markdown
# Code Review: [Feature/PR]

## Summary
[Approve / Request Changes / Block]

## Critical (must fix)
- [file:line] …

## Suggestions
- …

## Positive Notes
- …
```

## Severity

- 🔴 **Critical** — must fix before merge
- 🟡 **Suggestion** — improve when practical
- 🟢 **Nice to have** — optional

## Hand Off

If approved → **QA Engineer**. If security-sensitive → also **Security Reviewer**.
