# Mood Harbour · clear coastal UI

User asked to improve the entire app's stiff interface/interaction and add a logo, after accepting the decorating game as complete. User explicitly selected **清透海岸：浅蓝白、柔和渐变、轻盈卡片**. This specification records implementation choices within that requested redesign.

## Direction and scope
- Keep native SwiftUI navigation/tab bar, familiar four destinations (今日/影视/放松/记录). Sky-white palette, blue/teal accents, airy white cards, readable rounded typography, restrained spring/press/haptic feedback; respect Reduce Motion and Dynamic Type.
- Custom logo: simplified sheltered waves/harbour with warm sunrise, blue-white dominant, readable at small app-icon size. Wordmark stays native text. Include actual1024px iOS icon and in-app brand asset.
- Home becomes a concise mood check-in plus activity hub. The existing60-second breathing session moves to a focused sheet with clear ready/running/paused/completed/save stages. Existing history JSON path/schema remains compatible. Completion/save/favorite changes get visible feedback.
- Film browsing shows results promptly: compact quick filters; detailed filters in an apply/cancel sheet. Preserve existing filters, favorites key,5-at-a-time loading, transparent reasons, attribution and watch-source limitations. Use actual archived poster paths where available, with offline fallback. Details move into a readable sheet.
- Health remains optional, user-invoked, read-only. It must not crowd the first screen or become a diagnosis. Existing authorization and query scope preserved.
- History uses legible cards and a compact summary of actual stored sessions; do not invent outcomes or imply proven efficacy.
- Decorating game art, positions, controls, saved layouts, music preference and lifecycle are frozen. Only its gallery frame may adopt the new common visual language.

## Interaction safeguards
Only one active breathing draft; backgrounding pauses; closing a started/unsaved session asks before discarding. Saving must persist atomically before dismissing/showing success. Initial state is not a saved check-in. No fake recommendation/personalization claims. No extra new research collection or backend in this UI scope.

## Approaches considered
Retain the long Form with new colors (smallest change but fails the navigation/interaction complaint); native cards and focused sheets (selected implementation choice, reuses tested data); custom navigation/animation framework (unnecessary risk before submission).
