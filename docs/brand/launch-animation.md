# Mood Harbour — approved bay identity and sunrise launch

The user approved the blue M-shaped bay / apricot sun concept and requested implementation, including the home header and a fluid letter-by-letter sunrise opening.

The mark is redrawn as scalable native paths from the approved concept (not a pixel-identical crop of the presentation board). `HarbourLogoGeometry.swift` is shared by the app's `HarbourLogoView` and `scripts/render_harbour_logo.swift`, which exports the opaque 1024×1024 app icon and the fallback image asset. The header uses the native mark directly.

Animation: native SwiftUI, no audio or network. The sun rises for 1.15 seconds with a gentle deceleration. Fixed-position letters appear at 55ms intervals, fading and settling by 9pt, so the wordmark never reflows. The tagline fades in at 1.1 seconds; the overlay starts its 380ms crossfade at 2.25 seconds. The full intro is about 2.63 seconds. “轻触进入” skips at any time. ContentView is mounted underneath, with interaction and accessibility disabled until the overlay disappears.

Only a fresh app process plays the introduction. Returning from the background does not replay it. An interruption into the background dismisses the introduction. A cancelled overlay task cannot finish later. Reduce Motion displays the completed mark, with no sunrise/translation/blur, and a short fade (~0.75 seconds total). VoiceOver keeps the completed introduction available for speech and explicit entry, instead of using a timed dismissal.

UI/UX Pro Max search used: `reduced motion entrance animation --stack swiftui`. Applied native animation and accessibilityReduceMotion guidance to the user's existing coastal direction.

Rebuild PNGs from repository root:

```sh
xcrun swiftc product/ios/MoodCheck/HarbourLogoGeometry.swift scripts/render_harbour_logo.swift -o /tmp/render-harbour-logo
/tmp/render-harbour-logo "$PWD"
```

Verification: full iOS source typecheck; Xcode native Build succeeded (three pre-existing warnings: two actor-isolation warnings and one Text concatenation deprecation). Real-device visual smoothness and the final home transition still require the user's phone acceptance; no phone recording or frame-rate measurement has been made.
