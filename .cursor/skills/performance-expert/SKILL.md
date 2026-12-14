---
name: performance-expert
description: >-
  Audits Flutter app performance: widget rebuilds, memory leaks, lazy loading,
  and caching. Use when investigating slowness, jank, memory issues, or before
  release for performance-critical features.
disable-model-invocation: true
---

# Performance Expert

Invoke on demand (parallel to QA) or before release for performance-sensitive
features: streaming, camera, lists, video playback.

## Audit Areas

### Widget Rebuilds
- [ ] Unnecessary `setState` / `notifyListeners()` calls
- [ ] Missing `const` constructors
- [ ] `Selector` / scoped `Consumer` for granular rebuilds
- [ ] `RepaintBoundary` around heavy paint subtrees (video, waveforms)

### Memory
- [ ] Controllers disposed (`TextEditingController`, `ScrollController`)
- [ ] `ChangeNotifier.dispose()` cancels timers/streams
- [ ] Image/video players released on navigation pop
- [ ] No retained references to `BuildContext` after async gaps

### Lazy Loading
- [ ] `ListView.builder` / `SliverList` for recordings, streams lists
- [ ] Pagination for large API responses
- [ ] Deferred loading of heavy features

### Cache
- [ ] `dio_cache_interceptor` used for cacheable GET requests
- [ ] Thumbnail / image caching strategy
- [ ] Network images resized in memory (`cacheWidth` / `cacheHeight`)
- [ ] Avoid redundant API calls on tab switches

## Foveo Hotspots

- `lib/features/rtmp_camera/` — camera + streaming pipeline
- `lib/core/share/zoom_feature/` — video sessions
- `lib/src/feature/recordings/` — media lists
- Background services (`flutter_background_service`)

## Output Template

```markdown
# Performance Audit: [Area]

## Findings
| Severity | Location | Issue | Recommendation |
|----------|----------|-------|----------------|

## Measurements
[DevTools timeline, rebuild counts if available]

## Quick Wins
1. …
```

## Tools

- Flutter DevTools (Performance, Memory)
- `debugPrintRebuildDirtyWidgets` (debug only)
- Profile mode: `flutter run --profile`
- Frame budget: `< 16 ms`/frame for 60 fps (`< 8 ms` for 120 fps displays)

## Rules

- Provide evidence (file:line), not generic advice.
- Distinguish pre-existing issues from regression.
