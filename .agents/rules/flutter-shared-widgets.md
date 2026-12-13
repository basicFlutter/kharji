---
trigger: always_on
description: >-
  Reusable UI primitives live in lib/core/widgets once; features compose them.
  Never duplicate TextField, Button, AppBar, etc. across screens.
---

# Shared Widgets (Design System)

## Rule

Any UI primitive used (or likely used) in **more than one place** is created
**once** under `lib/core/widgets/` and imported everywhere. Features only
compose shared widgets; they do not redefine the same control.

## Where things live

| Kind | Path | Examples |
|------|------|----------|
| App-wide primitives | `lib/core/widgets/` | `AppText`, `AppTextField`, `AppButton`, `AppAppBar`, `AppLoading`, `AppEmpty`, `AppErrorView` |
| Feature-only UI | `features/{{feature}}/presentation/widgets/` | Screen-specific layout pieces that will never leave that feature |

## Before writing a widget

1. Search `lib/core/widgets/` for an existing match.
2. If it exists → **use it** (extend via params, not a copy).
3. If missing and the control is generic (text, input, button, chip, dialog,
   loading, empty, error, list tile, card shell) → **add it under
   `lib/core/widgets/` first**, then use it in the feature.
4. Only keep a local private widget when it is truly one-screen and has no
   reuse path.

## Naming & API

- Prefix with `App` (`AppButton`, `AppTextField`).
- One public widget per file: `app_button.dart` → `AppButton`.
- Style from `Theme.of(context)` / `ColorScheme` / `textTheme` — no hard-coded
  colors or orphan `TextStyle`s.
- Prefer `const` constructors; expose only needed params (`onPressed`,
  `label`, `enabled`, variants via enum — not a copy of Material's full API).

## Forbidden

```dart
// ❌ Same TextField styling pasted in login + signup + profile
TextField(decoration: InputDecoration(border: OutlineInputBorder(...)))

 // ✅
AppTextField(controller: c, label: context.l10n.email)
```

- Do not put feature business widgets in `core/`.
- Do not create a second "shared" folder under a feature for app-wide UI.
- Changing look/feel of a primitive = edit the one file in `core/widgets/`.
