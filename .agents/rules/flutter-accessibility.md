---
trigger: glob
globs: **/lib/**/*.dart
description: Accessibility (a11y) requirements for Flutter UI
---

# Accessibility

Design for diverse abilities, ages, and assistive technologies.

- **Contrast:** Text ≥ 4.5:1 against background (WCAG).
- **Dynamic text:** UI must remain usable at increased system font sizes.
- **Semantics:** `Semantics` widget with clear, descriptive labels.
- **Screen readers:** Test with TalkBack (Android) and VoiceOver (iOS).
