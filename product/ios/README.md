# Mood Harbour — native iOS project

Open `MoodCheck.xcodeproj` in Xcode. Select the **MoodCheck** scheme and an iPhone/simulator, then Run. The project name and bundle identifier retain the original MoodCheck naming to preserve the student's existing installation and local records; the displayed product name is **Mood Harbour**.

The project targets iOS 26.2 or later. The development environment used Xcode 26.3 on an Intel Mac. For a different developer's physical phone, select their own development Team and signing configuration in Signing & Capabilities; HealthKit capability and usage description are already present. No signing certificate, provisioning profile or private key is supplied. A simulator/unsigned build is not a redistributable phone installation.

Included modules: mood/stress check-in, a one-minute breathing activity and local feedback history; optional read-only Apple Health view; an offline 1,500-title movie metadata catalog with search, filters, favorites and source links; three independently saved decorating scenes and optional music.

No API key is required to browse the bundled metadata. Poster images use archived TMDB poster paths and load over the network; poster/source availability can differ by title or region. Empty provider data does not mean a film cannot be watched. See `docs/phase2-evidence.md`, `docs/scene-music.md` and the catalog/source documents at repository root for provenance and limitations.

The app uses the approved light coastal theme even when iOS is in Dark Mode. Personal mood, activity and scene records stay on the device. Health access is optional and user initiated; the app does not diagnose stress or establish a therapeutic effect.

`Assets.xcassets` and the scene/music resources are part of the app and must be retained. Xcode personal state and build products are intentionally excluded from version control. Existing standalone Swift and Python checks are in the repository's `tests/` directory. Automated execution and unsigned build artifacts are configured in `.github/workflows/mood-harbour-ci.yml`; see `docs/ci-delivery.md` at repository root.
