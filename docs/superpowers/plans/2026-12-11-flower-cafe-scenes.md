# Flower shop and café scenes implementation plan

**Goal:** implement both user-approved watercolor sticker scenes following the supplied composition, direction and support/occlusion relationships.

**Architecture:** keep the existing fixed-viewport SwiftUI game and seaside state file. Add data-driven scene definitions, asset sources, per-scene validation and independent save files. A gallery opens each scene with a fresh view identity. All loose items remain playable; no completed objects are baked into empty backgrounds.

**Tech Stack:** SwiftUI, Foundation model tests, built-in image generation, AppKit offscreen composition QA, xcodebuild.

**Approved reference:** user attachment `codex-clipboard-80e56fca-318b-474f-a7d8-d06241618761.png`. This is implementation of the already selected visual design, not a new art-direction proposal.

## Constraints and review focus
- Preserve all seaside art, old-position migration and saved progress.
- Flowers stand in vessels/on shelf surfaces; scissors/gloves lie flat on counter.
- Coffee jars/bottles stand on shelves; pastries lie on plates/stands, glass cover is in front of its contents; cup handle points right.
- Separate scene save paths; invalid/duplicate IDs rejected; reset empties each scene.
- Actual sprite alpha bounds determine crops, rather than assuming generated cells are exact.
- Preview with the same model/source/crop/depth definitions used by the app; do not call previews actual iOS screenshots.

## Tasks
1. [x] Generate empty backgrounds and transparent item atlases for both scenes. Inspect actual art and alpha bounds.
2. [x] Add regression tests for independent persistence, valid target bounds, scene item counts, tray fit and support relationships. Resource presence check failed before asset integration, then passed.
3. [x] Add scene definitions and shared image loading; parameterize the existing game and add a scene gallery.
4. [x] Render empty/full compositions; adjust positions/scales/layers against the reference.
5. [x] All scene/seaside/app model checks and three Python catalog tests passed. Final unsigned iOS build succeeded; all four new art files verified inside app bundle. Previews and provenance retained. No commit/push or device-validation claim.

## Execution record
- Existing user-opened Xcode project retained in place; no branch/worktree move or repository history mutation.
- Flower shop has18 playable items. Café has23 instances:18 atlas items, repeated stand/cover and shelf cups, plus the matching cream-vase flowers from the flower atlas to follow the reference counter arrangement. This uses the same art style and individual placement state, not a baked completed background.
- Empty/full offscreen previews inspected; positions anchored to actual generated shelf surfaces. Revised café tart/menu/cookie spacing after visual inspection.
- Fresh independent code review found no important scene-isolation, resource/indexing, coordinate or depth issues. Review did not claim UI/device verification.
- Generated images and tested model geometry remain an interpretation of the approved design, not a pixel-identical recreation. Physical-device play check remains for HanYushan after installing.
