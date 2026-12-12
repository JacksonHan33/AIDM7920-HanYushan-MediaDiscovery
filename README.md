# AIDM7920 — Mood Harbour

Han Yushan · [JacksonHan33](https://github.com/JacksonHan33) · Instructor: Professor Charles Feng ([fffchaobu](https://github.com/fffchaobu)).

Mood Harbour is a native SwiftUI iPhone prototype combining media discovery with optional everyday relaxation activities. It is the current Phase 2 product for AIDM7920. The four tabs are **今日 (Today)**, **影视 (Films)**, **放松 (Relax)** and **记录 (History)**. It is a working student prototype, with five adult users’ hands-on qualitative feedback confirmed by the student; task-level logs remain incomplete; one returning user has now provided mixed qualitative retest feedback on1.0.1(build2) and no clinical, stress-relief or profit outcomes are demonstrated.

**Final deadline: December 12, 2026, 14:00 Asia/Hong_Kong (UTC+8).** This user-confirmed correction supersedes the earlier 12:00 time and November 19 plan. The original brief has now been located; the student confirmed that its requirements also apply to AIDM7920. See the [requirements audit](docs/final/assignment-requirements-audit.md). Final source snapshots, report and evidence are indexed below. Historical task-level outcomes remain unknown where not recorded.

## Start here

| Item | Review path |
|---|---|
| Run and inspect the native prototype | [Reviewer guide](docs/reviewer-guide.md) · [Xcode project](product/ios/MoodCheck.xcodeproj) |
| Moodle short report (final) | [Final APA-formatted PDF](docs/moodle/AIDM7920-HanYushan-Phase2-Moodle-Report.pdf) · [Editable source](docs/moodle/Phase2-Moodle-Report.md) |
| Earlier evidence overview (GitHub only) | [Six-page overview](docs/AIDM7920-HanYushan-Phase2-Report.pdf), prepared before the original-brief audit; not the Moodle-format report |
| Latest descriptive statistics | [Catalog evidence PDF](analysis/phase2_catalog/Mood-Harbour-Catalog-Evidence.pdf) |
| Data and coding | [Workbook](analysis/phase2_catalog/Mood-Harbour-Catalog-Codebook.xlsx) · [45-variable codebook CSV](analysis/phase2_catalog/codebook.csv) · [Reproduction notes](analysis/phase2_catalog/README.md) |
| Evidence behind the features | [Design rationale](docs/phase2-evidence-to-features.md) · [Literature checks](docs/phase2-literature-verification.md) |
| Actual phone evidence | [Eight public screenshots](evaluation/media/screenshots/) · [Capture provenance and limits](evaluation/media/README.md) |
| Submission files | [Report, supporting ZIP and SHA-256 manifest](delivery/) |
| Formative-pilot preparation | [Task/event templates](evaluation/pilot-kit/) · [Five adult post-use feedback review](evaluation/pilot-review/) · [One returning-user retest](evaluation/provider-visibility/retest-review.md) — task-rate logs incomplete |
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

Instructor `fffchaobu` has verified **WRITE** access; retain that access. The source releases are [v0.1-working](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/releases/tag/v0.1-working) and [v0.2-submission](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/releases/tag/v0.2-submission). Actual publication/download verification is saved in [publication receipts](evaluation/releases/). Moodle upload remains a separate student action.

## Final source and evidence versions

- Submission App source: `541de2bcd184a130bcfb13c2b11e5b6b5df608fa`, App1.0.2(build3), tagv0.2-submission. Participant retest remains attributed to1.0.1(build2),925b896.
- [Hosted product-defect block and native simulator deployment](evaluation/review-deployment/): failure48958266140 followed by successful restored execution48958342778. The actual native source in that verification execution matches the submission source.
- [Earlier working version restored](evaluation/restoration-final/): run48961797193 restored af372b7;9Python tests,9Swift suites, assets and simulator build/install/launch passed.
- [English presentation and971-word script](docs/presentation/english-final/), [skills archive](docs/skills-archive/) and [retrospective task evidence](evaluation/pilot-review/task-evidence-reconstruction.csv).
- [Final report and delivery manifest](delivery/). Use the same short-report PDF attached to the submission Release for Moodle; the supporting ZIP stays in GitHub. Source tags and evidence-integration commits are separately recorded; generated PDFs do not claim their own Git hash.

## Historical Phase 1 evidence

The preserved [phase1-analytics tag](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/tree/phase1-analytics), [Phase 1 report](docs/Phase1-report.md) and HTML prototypes [VibePick](product/vibepick.html) / [MoodFlix](product/moodflix.html) document the earlier browser-based comparison. These HTML prototypes are historical artifacts, not the native Mood Harbour app.

Phase 1 contains 31 response rows; the original analysis retained 28. The [reuse audit](analysis/phase2_catalog/phase1-reuse.json) identifies six same-name prototype-label rows (five among the retained 28); exploratory label-consistent sensitivities use 23/25 rows. Recruitment, exposure and unique participant identity are not independently verified by that audit. These results inform design choices and do not validate the native app or its relaxation activities.
