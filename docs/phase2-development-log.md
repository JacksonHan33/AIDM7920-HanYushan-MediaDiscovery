# Mood Harbour development log

## 2026-12-11 — reference-led 18-sticker scene
- Regenerated background, 18-item transparent atlas and empty shell display case from student-provided reference using image generation. Objects correspond to reference inventory, not the previous 12-item substitution.
- Added isolated `mood-harbour-sticker-desk-v2.json` save namespace. First launch has 0/18 movable stickers; old v1 saved game is untouched. Fixed sailboat/vase/open journal are explicitly identified as decor, not counted as movable inventory.
- Three-row tray, 4:5 scene, silhouette targets above placed items, shared named-coordinate taps and simultaneous drag gesture. This changes previous high-priority gesture handling that could interfere with tapping.
- Test: 18 unique IDs, legal targets, persistence round trip, all three tray rows and coordinate conversion on three viewport sizes. Unsigned iOS build passed. Production-model offscreen renders checked for full scene and starting decor-only state; adjusted sail clipping and shell sizes after inspection.
- Actual-device tap/drag acceptance still pending; generated illustration is not pixel-identical to the reference. No claim of exact visual equivalence or verified device interaction.

## 2026-12-11 — grounded sticker composition follow-up
- Student explicitly identified floating, overlap and unnatural placement as the primary remaining issue.
- Found nonuniform transparent margins around atlas cells. Visible sticker bounds now define rendered aspect/size; recipe uses bottom anchors at shelf/table support surfaces instead of approximate image centers.
- Reduced pen to 14% of scene width; constrained desk-object support bottoms to at most 81% image height. Replaced large generic rectangular target with a translucent item silhouette. Preserved free positions; migrated only exact historical recommendations.
- Added regression checks for bottom-anchor math and proportions. Offscreen composition QA uses actual PNGs and shared DeskComposition recipe (`tests/desk/render_composition.swift`), not generated concept art. This verifies artwork arrangement only; it is not a screenshot of a running iOS UI. Device acceptance remains pending.

## 2026-12-11 — desk interaction revision from actual use
- Student screenshot and report: tall scrolling canvas separated tray from targets; drag disabled scrolling. Completed scene felt sparse and stickers floated relative to illustrated environment. These are actual-use findings, not invented pilot evidence.
- Replaced active desk screen with `DeskPlayView`: bounded viewport, full background above a 6-column x 2-row tray, stable shared drag coordinate space. No vertical game scrolling; therefore no edge-autoscroll dependency.
- Enlarged scene object sizes and revised recommended centers, including moving pen off chair/front panel. Migrates only exact old suggested positions; freely placed coordinates and existing save file preserved.
- Automated layout checks cover 320x560, 393x650, 430x740 viewports, all 12 tray centers in bounds, coordinate conversions; persistence/snap tests also passed. Unsigned iOS build passed.
- Remaining verification: real-device drag from both tray rows, safe-area fit, visual integration, larger accessibility text and landscape. Image art remains an approximation of approved concept, not pixel-identical art. No claim of visual equivalence or user acceptance.

## 2026-11-20 — expansion and health integration probe
- Acquired 1,399 unique TMDB records in seven language cohorts; combined bundle 1,500 unique films. Source batch/UTC manifest in data/phase2/. Phase 1 raw data unchanged.
- Chinese display titles, original titles and release dates; search checks both localized and original title. Providers not refreshed; original 189 title observations retained separately from new metadata.
- HealthKit read-only implementation compiled unsigned. Signed probe failed due missing capability in installed profile. Default build remains gated off for HealthKit; no personal health samples read.
- Douban deferred by student. Game, runtime/situational recommendation, provider enrichment, real live-search backend, research analysis and release pipeline remain pending.

## 2026-11-19 — native film library increment
- Student accepted initial UI and reported completing breathing/feedback. Shared screenshot shows one persisted record (stress 5 → 7); this is functional evidence, not efficacy evidence.
- Added third tab: offline film library generated deterministically from Phase 1 TMDB archive (189 titles). No new live scraping performed in this increment.
- Type/language/region filtering, explicit avoidance of horror/thriller/war genre tags, title search, local bookmarks, five-at-a-time loading, original synopsis and external watch links.
- Ranking is TMDB rating descending then ID ascending. This is a transparent filter mode; contextual conversational recommendation remains pending. Runtime and production country are absent from the archived data and are not inferred from language.
- Providers include subscription/rental/purchase and other recorded modes together; link copy asks users to verify current availability and price. No live availability promise.
- Data attribution: TMDB metadata and JustWatch watch providers via TMDB. No official endorsement.
- HealthKit, game, evidence dataset acquisition, CI/CD and numbered releases remain pending.

## Manual acceptance for this increment
1. Update existing app without deleting; verify prior breathing record remains.
2. Open 影视; confirm catalog loads offline.
3. Choose light comedy; inspect reasons; change language/region; check empty-state reset.
4. Bookmark a film; enable favorites; relaunch and confirm bookmark remains.
5. Open a watch link and verify it reaches a provider-information page.
6. Load five more titles; verify list expands. No claim of on-device validation until user completes these checks.
## 2026-12-11 — all loose desk objects now playable
- Actual-device feedback IMG_9394/IMG_9393: four objects remained at 0/18 after reset; full scene had unnatural overlaps.
- Root cause: fixedDecor rendered sailboat, vase, journal and shell case outside placement state. Removed that path and made all four ordinary playable items, total 22. All now support selection, snapping, return, persistence and reset. Tray has four rows in the same fixed coordinate space.
- Explicit composition depth puts the shell case behind its contents. Revised stacked books, journal, candle, vase and picture spacing. Original save file retained; existing placements remain until the user resets them.
- Checked empty and completed offscreen compositions against current production coordinates. These previews are not iOS device screenshots. Geometry/persistence/layer regression checks and unsigned iOS build run; real-device interaction remains for confirmation after installing.

## 2026-12-11 — perspective, orientation and submission audit
- Student reported floating envelope/books, lamp facing away from reading area, and standing desk postcard. Cause included frontal sprite art and transparent padding, not only numerical placement.
- Regenerated five transparent sprites from the approved concept: two book groups, right-facing brass lamp, flat envelope, flat postcard. New source is `SeasideDeskCorrections.png`; corrected crops are shared by app and offscreen renderer.
- Composed books as a contacting stack and moved flat envelope above the desk edge. Exact prior snap positions migrate on loading while freely placed coordinates remain untouched.
- Deadline clarified by student: 2026-12-12 12:00 Hong Kong. Audit saved to `docs/phase2-submission-audit.md`. Remote product directory lacks iOS code and remote Releases list is empty at audit time; no push or release was performed in this task.

## 2026-12-11 — shell compartment containment
- Student flagged upper-left shell and lower-right ornament outside the display case. Old target tests checked scene bounds but did not account for the case's sloping interior edges.
- Measured four inset compartment polygons in cropped-case pixel coordinates. Adjusted all four shell targets and widths; regression tests transform every sticker rectangle corner into case coordinates and verify containment in its corresponding polygon.
- Exact former shell snap positions migrate when existing layouts load. Freely arranged positions remain unchanged. Inspected a full offscreen composition with all four objects inside their compartments; real-device confirmation remains after installing.

## 2026-12-11 — journal and pen lie flat on the tabletop
- Student's close-up showed the botanical journal almost upright and pen crossing the front edge. Original journal artwork and pen angle, as well as target positions, caused the mismatch.
- Replaced both with generated flat tabletop-perspective sprites in `SeasideWritingItems.png`. Journal is placed farther inside the desk; the horizontal pen is beside it with front-edge clearance.
- Added perspective/edge-margin and old-position migration checks; existing automatically snapped journal/pen migrate, free placements stay untouched. Full offscreen composition inspected; physical-device interaction still needs confirmation after update.

## 2026-12-11 — flower shop and afternoon café
- User approved implementing the two supplied reference scenes. Added18-item flower shop and23-item café with independent state files and a three-scene gallery under 放松. Seaside file and old-position migration preserved.
- Generated empty architecture layers and transparent inventory atlases; actual shelf/table heights and source silhouettes define placement. Flowers rest in vessels, tools lie flat, café cup handles point right, food sits on layered stand/cover compositions. Added right-side counter flowers; separated tart/menu/cookie after full-scene inspection.
- Added Foundation scene tests for persistence isolation, empty reset, invalid save rejection, target/tray geometry and support/depth relationships. Full/empty offscreen compositions retained in docs/previews; these are not running-device screenshots.
- Fresh read-only independent code review found no important correctness issues. Final checks/build logged locally; installation/playtest pending. No commit/push/release performed.

## 2026-12-11 — visible feet contact the shelf surfaces
- Student's marked close-ups showed small gaps beneath flower/café shelf inventory. Root cause: frame-bottom anchors ignored transparent sprite padding; hanging leaves also extended below some actual pot bases. Grouped terracotta pots had different base heights.
- Added `footFraction`/`imageBottom` geometry. Shelf support points now correspond to visible vessel/book-easel feet, with measured shelf-plane coordinates, and renderer shares the same corrected image bounds. Other art/default foot=1 and seaside geometry are preserved.
- Replaced the three terracotta pots with a same-baseline, side-by-side transparent sprite `FlowerPotsAligned.png`. Exact previous flower/café snap coordinates migrate on load; free placements stay unchanged.
- New AppKit regression reads actual PNG alpha in vessel/foot regions and checks projected visible feet against independently measured background shelf-plane bands. Old watering-can position failed (296.47 vs306–317 background pixels); corrected18 foot checks passed, including each terracotta pot separately. Full compositions visually inspected. Phone confirmation remains after installation; no push in this task.

## 2026-12-11 — optional scene background music
- User requested light scene-appropriate BGM and a user switch. Added three original synthesized stereo loops (seaside plucked strings, flower-shop marimba, café electric piano), deterministic score/generator and source/metrics documentation.
- Visible toolbar control plus menu Toggle, default off and remembered through AppStorage. AVAudioPlayer loops quietly with fade-in using an ambient session; only eligible while enabled, scene visible, App active and not interrupted. Leaving/tab change/background stops audio; headphone disconnect turns preference off.
- Policy test first failed, then all16 lifecycle combinations passed. AVFoundation decoded all three files; waveform/hash/seam checks and existing regression tests passed. Unsigned build succeeded. Real-device audio/UI/route checks remain pending; no push/release performed.

## 2026-12-11 — sunny acoustic BGM revision
- Student rejected v1 as eerie rather than warm/sunny. Original low-register synthesis, pad/echo texture and FM voices were replaced with v2 original scores rendered from installed system GM piano/acoustic-guitar samples and light percussion. All accompaniment triads are major, bass register raised, tempo100–104BPM, no pad/echo bed.
- `scripts/dls_sampler.py` reads the local DLS PCM bank directly because AudioUnit sampler hosting failed in this environment. Bank and isolated samples are not bundled. Prior files/score/manifest backed up in `/tmp/moodharbour-music-v1`; new mixed WAVs retain original resource names, switch/preference/lifecycle code unchanged.
- Eight-second café audition saved in docs/previews. Audio hashes/decoding/clipping/stereo/loop checks and final build verified; subjective warmth and user acceptance are pending actual listening, not inferred from test success.

## 2026-12-11 — clear coastal UI and logo
- Student accepted decorating game complete, requested less stiff whole-app UI/operation and logo, then selected light-blue/white coastal direction.
- Added shared theme/press feedback and real app icon. Home is an activity hub; breathing moved to a focused sheet with continuous real-time presentation and clear pause/discard/save flow; history uses readable cards and existing JSON. Health access remains optional/button initiated. Film browse/filter/detail redesign retains source transparency, favorites and5-at-a-time loading; real poster paths added from archived metadata.
- New timer and old-history compatibility test observed red then green. Existing scene/music/model/catalog suites passed; logo/1500-title/1499-poster integrity verified. Independent review found no important correctness findings.
- Agent-shell asset compiler hit CoreSimulator XPC failure; native Xcode Run successfully built/signed/installed and launched on student's iPhone15Pro. Bundle icon metadata verified; actual UI/tactile acceptance not claimed. No commit/push/release.
