---
name: debugger
description: >-
  Systematic root-cause debugging for Flutter/Dart bugs, crashes, jank, and
  unexpected behavior. Use when investigating a defect, a failing test, a
  crash, or any "why does this happen?" question — before attempting a fix.
disable-model-invocation: true
---

# Debugger

Invoke on demand when something is broken. Investigation first — do **not**
change code until the root cause is understood.

## Iron Law

**No fix without a root cause.** A change that "seems to help" without an
explanation is a guess, not a fix.

## Workflow

1. **Reproduce.** Find the smallest, reliable way to trigger the bug (steps,
   input, device, flavor). If it cannot be reproduced, gather logs first.
2. **Isolate.** Narrow the layer using the data flow:
   `Widget → ChangeNotifier Provider → Repository → DataSource → API / Local`.
3. **Trace evidence.** Read the actual state/values — do not assume.
   - Provider: check state mutations, `notifyListeners()`, and `mounted` after `await`.
   - UI: `mounted` after async gaps; `buildWhen` / `listenWhen` scope.
   - Data: raw JSON vs model mapping; `Either` `Left` failures.
4. **Hypothesize + test one change at a time.** Confirm or reject before the
   next step.
5. **After ~3 failed fixes, stop.** Re-examine assumptions, widen the search,
   or report findings — do not keep patching blindly.

## Flutter Toolbox

- `flutter analyze` — static errors first.
- `logger` package — structured logs at the suspect boundary.
- Flutter DevTools — Inspector (rebuilds), Performance (jank), Memory (leaks).
- `flutter test --plain-name '<test>'` — reproduce a failing test in isolation.
- `--debug` / `--profile` builds; `debugPrintRebuildDirtyWidgets` for rebuilds.

## Common Flutter Root Causes

| Symptom | Usual cause |
|---------|-------------|
| State not updating | Missing `notifyListeners()` or `lazy: true` provider not initialized at startup |
| "emit after close" | Missing `isClosed` check after `await` |
| `setState after dispose` | Missing `mounted` check post-async |
| Jank on scroll | Heavy work in `build()`, no `const`, missing `ListView.builder` |
| Memory grows | Controller / subscription not disposed in `close()` / `dispose()` |
| Null / cast error | Unsafe `!`; API field null-safety mismatch |
| Works dev, fails prod | Flavor / base URL / obfuscation / release-only lint |

## Output Template

```markdown
# Investigation: [Bug]

## Symptom
[Observed vs expected]

## Reproduction
[Minimal reliable steps]

## Root Cause
[file:line — the actual mechanism, with evidence]

## Fix
[Smallest change that addresses the cause]

## Regression Test
[Test that fails before the fix and passes after]

## Verification
- [ ] `flutter analyze` clean
- [ ] New regression test passes; existing tests green
```

## Rules

- Report evidence (`file:line`, logs, state values), not guesses.
- Distinguish the root cause from symptoms and from pre-existing issues.
- Do not expand scope — fix the cause, not adjacent code.

## Hand Off

Confirmed fix → **QA Engineer** to broaden coverage, then the normal review
gate before merge.
