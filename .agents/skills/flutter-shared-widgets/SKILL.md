---
name: flutter-shared-widgets
description: >-
  Creates or extracts reusable Flutter UI primitives into lib/core/widgets/
  (AppText, AppButton, AppTextField, etc.) and rewires features to use them.
  Use when building screens, duplicating Text/Button/TextField, extracting a
  design system, or the user asks for shared/core widgets.
---

# Flutter Shared Widgets

## Goal

One canonical widget per UI primitive under `lib/core/widgets/`. Features
compose; they do not reinvent Text, inputs, buttons, loading, empty, or error
UI.

## Workflow

Copy and track:

```
- [ ] 1. Inventory: find duplicates / new primitive need
- [ ] 2. Decide: core vs feature-local
- [ ] 3. Implement or extend App* widget in lib/core/widgets/
- [ ] 4. Replace call sites (no leftover copies)
- [ ] 5. dart format + flutter analyze on touched files
```

### 1. Inventory

Search before creating:

```bash
rg -n "TextField|ElevatedButton|OutlinedButton|FilledButton|CircularProgressIndicator" lib/
rg -n "class App" lib/core/widgets/
```

If the same decoration / padding / label pattern appears ≥2 times → core widget.

### 2. Decide

| Question | Put it in |
|----------|-----------|
| Used (or will be) across features? | `lib/core/widgets/` |
| Tied to one screen's layout only? | `features/.../presentation/widgets/` |
| Feature domain content (e.g. PodcastCard)? | Feature widgets (may still use `AppText` inside) |

### 3. Implement

```
lib/core/widgets/
├── app_text.dart
├── app_text_field.dart
├── app_button.dart
├── app_loading.dart
├── app_empty.dart
└── app_error_view.dart
```

Template:

```dart
import 'package:flutter/material.dart';

enum AppButtonVariant { filled, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    // Theme-driven; no raw Colors.*
    // …
  }
}
```

Rules while coding:

- Follow `flutter-shared-widgets` + `flutter-theming` + `flutter-accessibility`
- Strings from l10n at call site (pass `String label`), not inside the primitive
  unless the widget is a fixed app chrome string
- Touch targets ≥ 48×48; `Semantics` for icon-only buttons
- Prefer extending an existing `App*` with a param over a near-duplicate file

### 4. Rewire

Replace duplicated Material widgets with the shared one. Delete dead private
copies. Do not leave dual APIs ("old TextField" + `AppTextField`) in the same
flow.

### 5. Verify

```bash
dart format lib/core/widgets lib/features
flutter analyze lib/core/widgets lib/features
```

## Anti-patterns

- New `common_widgets/` or `shared_ui/` outside `lib/core/widgets/`
- Wrapping Material once per feature with different names (`LoginButton`,
  `SignupButton`) when params would suffice
- Hard-coded colors / font sizes inside core widgets
- Putting Provider / repository / feature imports into `core/widgets/`

## Hand off

UI-heavy change → `@ui-ux-reviewer`. Implementation done → `@code-reviewer`.
