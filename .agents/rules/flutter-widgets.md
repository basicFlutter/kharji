---
trigger: glob
globs: **/lib/**/*.dart
description: Flutter widget patterns, performance, and layout
---

# Flutter Widgets

## Shared primitives first

- Reusable Text / Field / Button / loading / empty / error →
  `lib/core/widgets/` (`App*` widgets). See rule `flutter-shared-widgets`.
- Feature `presentation/widgets/` = screen-only composition, not duplicates.

## Widget Patterns

- Immutable widgets; compose small widgets instead of deep inheritance.
- Prefer private `Widget` classes over helper methods returning `Widget`.
- Split large `build()` methods into smaller private widgets.
- `const` constructors wherever possible.

## Performance

- `ListView.builder` / `SliverList` for long lists.
- `compute()` for expensive work off the UI thread (e.g. JSON parsing).
- No network calls or heavy computation inside `build()`.
- `Key` on dynamic / reorderable list items to preserve element state.
- Resize network images in memory (`cacheWidth` / `cacheHeight`); use
  `cached_network_image` for disk caching + placeholder / error builders.

## Layout

| Widget | Use when |
|--------|----------|
| `Expanded` | Child fills remaining main-axis space |
| `Flexible` | Child shrinks; don't mix with `Expanded` in same axis |
| `Wrap` | Row/Column would overflow |
| `SingleChildScrollView` | Fixed-size content larger than viewport |
| `ListView.builder` / `GridView.builder` | Long lists/grids |
| `LayoutBuilder` | Decisions based on available space |
| `Stack` + `Positioned` / `Align` | Layered positioning |
| `OverlayPortal` | Dropdowns, tooltips above everything |

## Responsive UI

- `LayoutBuilder` or `MediaQuery` for adaptive layouts.
- Breakpoints (logical px): phone `< 600`, tablet `600–1100`, desktop `≥ 1100`.
- `Theme.of(context).textTheme` for text styles.
- Configure `textCapitalization`, `keyboardType`, and placeholders on fields.
