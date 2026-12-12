# AIDM7920 — Mood Harbour

Han Yushan · [JacksonHan33](https://github.com/JacksonHan33) · Instructor: Professor Charles Feng ([fffchaobu](https://github.com/fffchaobu)).

Mood Harbour is a native SwiftUI iPhone prototype combining media discovery with optional everyday relaxation activities. It is the current Phase 2 product for AIDM7920. The four tabs are **今日 (Today)**, **影视 (Films)**, **放松 (Relax)** and **记录 (History)**. It is a working student prototype, with no external native-app user trial or demonstrated clinical, stress-relief or profit outcomes.

**Final deadline: December 12, 2026, 14:00 Asia/Hong_Kong (UTC+8).** This user-confirmed correction supersedes the earlier 12:00 time and November 19 plan. The student reports no new requirements. The retained working plan guides this handoff; the original instructor brief has not been independently located.

## Start here

| Item | Review path |
|---|---|
| Run and inspect the native prototype | [Reviewer guide](docs/reviewer-guide.md) · [Xcode project](product/ios/MoodCheck.xcodeproj) |
| Final report | [Final report PDF](docs/AIDM7920-HanYushan-Phase2-Report.pdf) · [Editable source](docs/Phase2-report.md) |
| Latest descriptive statistics | [Catalog evidence PDF](analysis/phase2_catalog/Mood-Harbour-Catalog-Evidence.pdf) |
| Data and coding | [Workbook](analysis/phase2_catalog/Mood-Harbour-Catalog-Codebook.xlsx) · [45-variable codebook CSV](analysis/phase2_catalog/codebook.csv) · [Reproduction notes](analysis/phase2_catalog/README.md) |
| Evidence behind the features | [Design rationale](docs/phase2-evidence-to-features.md) · [Literature checks](docs/phase2-literature-verification.md) |
| Actual phone evidence | [Eight public screenshots](evaluation/media/screenshots/) · [Capture provenance and limits](evaluation/media/README.md) |
| Submission files | [Report, supporting ZIP and SHA-256 manifest](delivery/) |
| Submission gates | [Submission checklist](docs/submission-checklist.md) |

## What the prototype does

- **Today:** local mood/stress check-in, a one-minute breathing activity and feedback; optional, user-initiated, read-only Apple Health access.
- **Films:** 1,500 bundled film records, title search, filters, favorites and external source/watch links. Discovery order remains stable within a session; actual background/cold launch resets transient exploration, while region and favorites persist. “换一批” keeps the active filters; explicit title searches retain rating order.
- **Relax:** three independently saved decorating scenes: seaside desk, flower shop and café, with optional background music.
- **History:** locally saved activity and self-report records.

The metadata catalog works offline without an API key; posters and external links need connectivity. Provider records are historical and incomplete: missing records do not establish unavailability. Health data and personal records remain on the device. There is no TestFlight or App Store delivery.

## Run from source

On a Mac with full Xcode 26.3 and the iOS 26.2 SDK available:

```sh
git clone https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery.git
cd AIDM7920-HanYushan-MediaDiscovery
open product/ios/MoodCheck.xcodeproj
```

Select the **MoodCheck** scheme, an iPhone simulator running iOS 26.2 or later, then **Product → Run** (⌘R). For a physical iPhone, select your own authorized Team under **MoodCheck target → Signing & Capabilities**, configure signing and connect a supported device. No signing credentials are supplied. See the [reviewer guide](docs/reviewer-guide.md) for checks and build commands.

## Verification and delivery status

Latest verified successful CI: [run 48927655599](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48927655599), source commit [`af372b7e8ae78e1a71b6d358b6e1569b96d411be`](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/commit/af372b7e8ae78e1a71b6d358b6e1569b96d411be): **9 Python tests, 9 Swift suites and an unsigned iOS Release build**. This evidence applies to that revision, not automatically to later changes. Earlier successful run [48829872329](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48829872329) ran 5 Python tests and 9 Swift suites.

The [workflow](.github/workflows/mood-harbour-ci.yml) supplies logs and unsigned build evidence through Actions artifacts (30-day retention). The unsigned `.app` ZIP is **not installable on an iPhone**. Source plus Xcode is the reviewer execution route. Automated model/resource checks do not establish complete UI acceptance or effectiveness.

The eight reviewed public screenshots exclude personal Health/mood records. Raw personal captures are ignored and must not be force-added. The supplied recording is silent and remains private. The [90-second public demo](evaluation/media/Mood-Harbour-Demo.mp4) is a reviewed, privacy-minimized excerpt of real phone operation, with no audio stream. Music audibility is student-reported, not demonstrated by the silent recording.

Instructor `fffchaobu` has verified **WRITE** access; retain that access. The two planned numbered releases (`v0.1-working`, `v0.2-submission`) and Moodle upload remain pending.

## Historical Phase 1 evidence

The preserved [phase1-analytics tag](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/tree/phase1-analytics), [Phase 1 report](docs/Phase1-report.md) and HTML prototypes [VibePick](product/vibepick.html) / [MoodFlix](product/moodflix.html) document the earlier browser-based comparison. These HTML prototypes are historical artifacts, not the native Mood Harbour app.

Phase 1 contains 31 response rows; the original analysis retained 28. The [reuse audit](analysis/phase2_catalog/phase1-reuse.json) identifies six same-name prototype-label rows (five among the retained 28); exploratory label-consistent sensitivities use 23/25 rows. Recruitment, exposure and unique participant identity are not independently verified by that audit. These results inform design choices and do not validate the native app or its relaxation activities.
