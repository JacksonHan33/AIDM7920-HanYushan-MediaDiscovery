# Mood Harbour brand and launch implementation plan

Goal: carry the approved M-shaped bay and apricot sun into the icon/home header, with a short sunrise and staggered wordmark launch.
Architecture: shared CoreGraphics geometry for SwiftUI and reproducible PNG export. A root-only SwiftUI overlay shows once per app session; ContentView stays mounted underneath.

- [x] Draw the approved silhouette as shared vector paths and export icon/header PNGs from the same geometry; verify alignment and opaque 1024 icon.
- [x] Add a 2.6-second native launch: sun rises, letters fade/settle at 55ms intervals, tagline fades in, overlay crossfades home. Keep text layout fixed and respect Reduce Motion/VoiceOver.
- [x] Dismiss safely on interruption; do not replay on foreground/tab changes. Offer skip. No audio, network or persistence dependency.
- [x] Verify timing/geometry, typecheck iOS sources, run native Xcode build if available. Save a reproducible preview and record actual verification limits.

Review: independent static review identified VoiceOver timed dismissal; changed to explicit entry. Device tactile/visual acceptance remains pending.
