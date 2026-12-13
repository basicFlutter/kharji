---
trigger: glob
globs: **/lib/**/*.dart
description: Material theming, design tokens, colors, typography, and assets
---

# Theming & Visual Design

## Principles

- Centralized `ThemeData`; light + dark via `theme` / `darkTheme` / `themeMode`.
- `ColorScheme.fromSeed()` for harmonious palettes.
- Component themes (`appBarTheme`, `elevatedButtonTheme`, etc.) in `ThemeData`.
- `google_fonts` for custom fonts; define a consistent `TextTheme`.

## Design Tokens (`ThemeExtension`)

Define custom tokens extending `ThemeExtension<T>` with `copyWith` and `lerp`.
Register in `ThemeData.extensions`; access via `Theme.of(context).extension<T>()`.

## Component Styling

```dart
ButtonStyle(
  backgroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.pressed)) return Colors.green;
    return Colors.red;
  }),
);
```

## Color & Typography

- WCAG 2.1: normal text ≥ 4.5:1 contrast; large text ≥ 3:1.
- 60-30-10 palette rule. Limit to 1–2 font families.
- Line height 1.4×–1.6× font size; body line length 45–75 characters.

## Assets & Images

- Declare assets in `pubspec.yaml`. `Image.asset` for local; `Image.network` with
  `loadingBuilder` and `errorBuilder`. `cached_network_image` for caching.
