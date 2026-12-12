# Mood Harbour — reviewer guide

[Repository overview](../README.md) · [Submission checklist](submission-checklist.md) · [Catalog evidence](../analysis/phase2_catalog/README.md)

## Review route

1. Read the [Moodle short report](moodle/AIDM7920-HanYushan-Phase2-Moodle-Report.pdf) and [requirements audit](final/assignment-requirements-audit.md). It has no evidence appendices; the earlier [six-page overview](AIDM7920-HanYushan-Phase2-Report.pdf) is GitHub supporting material, prepared before the brief audit. The completed delivery routes and bounded historical task-record gaps are tracked in the current checklist.
2. Inspect the [catalog statistics PDF](../analysis/phase2_catalog/Mood-Harbour-Catalog-Evidence.pdf), [workbook](../analysis/phase2_catalog/Mood-Harbour-Catalog-Codebook.xlsx) and [45-variable codebook](../analysis/phase2_catalog/codebook.csv). These support the report; the catalog PDF is not the final report.
3. View the [eight genuine public phone screenshots](../evaluation/media/screenshots/) and their [manifest](../evaluation/media/screenshots-manifest.json). Read the [media limitations](../evaluation/media/README.md). Artwork previews under `docs/previews/` are not phone screenshots.
4. Run the native app from source using the steps below. Instructor `fffchaobu` has verified WRITE access; no access change is required.

## Run in Xcode

Requirements: macOS, full Xcode 26.3, iOS 26.2 SDK and an installed iOS 26.2-or-later simulator runtime or compatible physical iPhone. The deployment target is iOS 26.2. The project/scheme name remains MoodCheck; the displayed app is Mood Harbour.

```sh
git clone https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery.git
cd AIDM7920-HanYushan-MediaDiscovery
open product/ios/MoodCheck.xcodeproj
```

1. Select the **MoodCheck** scheme in Xcode's toolbar.
2. Select an installed iPhone simulator (iOS 26.2 or later). Use **Product → Run** (⌘R).
3. For a real iPhone, open **MoodCheck target → Signing & Capabilities**, choose your own authorized development Team and configure automatic signing. If necessary, choose a unique bundle identifier for your local copy. Retain the HealthKit capability; trust/enable the device for development as requested by Xcode/iOS, then select it and Run.

The repository includes no private signing credentials or provisioning profiles. Simulator Health data can be absent; optional Health authorization must not block film browsing or scene use. No API key is needed for the bundled catalog. Posters, TMDB links and watch links require internet access and may vary by region or become unavailable.

## Suggested manual checks

These are reviewer tasks, not claims that every task has independently passed.

| Area | Check |
|---|---|
| Today / History | Enter a check-in, complete the one-minute breathing flow and feedback, then confirm the saved record in History. Use non-sensitive test inputs. |
| Optional Health | Decline or omit authorization and confirm the app remains usable. If authorized data is absent, expect an empty/limited state rather than a stress diagnosis. |
| Film discovery | Browse, apply filters, favorite a film and extend pagination. Switching tabs should preserve the exploration. “换一批” should retain filters and prefer a new first five where enough eligible alternatives exist. |
| Search / lifecycle | Explicit title searches should retain rating order. Background and reopen, then separately cold-launch: transient search/filters/pagination should reset, with region and favorites retained. A temporary inactive state alone should not reset exploration. |
| Scenes | Open seaside desk, flower shop and café; place/return items, save/reopen and reset a scene. Confirm the scenes retain independent state. Toggle music; test sound on the device. |

## Reproduce automated checks

From the repository root with full Xcode selected for command-line tools:

```sh
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
python3 -m pip install -r scripts/ci/requirements.txt
python3 -m unittest discover -s tests -p 'test_*.py' -v
python3 scripts/ci/run_swift_checks.py
python3 scripts/ci/check_assets.py
```

The Swift checks use the macOS SDK to exercise native models/resources; they are not an iPhone UI test. An unsigned device Release build can be reproduced without a signing Team:

```sh
xcodebuild -project product/ios/MoodCheck.xcodeproj \
  -scheme MoodCheck -configuration Release -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build/reviewer \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= build
```

Latest verified successful hosted execution: [48927655599](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48927655599) for [`af372b7e8ae78e1a71b6d358b6e1569b96d411be`](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/commit/af372b7e8ae78e1a71b6d358b6e1569b96d411be): 9 Python tests, 9 Swift suites, unsigned Release. Earlier green run [48829872329](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48829872329) had 5 Python tests and 9 Swift suites. Open the latest run's **Artifacts** section for logs and packaging evidence; artifacts have 30-day retention. A successful unsigned build is not an installable phone distribution. No TestFlight/App Store release is supplied.

## Evidence boundaries

The catalog audit describes a selected 1,500-title dataset, not market share or comprehensive live availability. Phase 1's 31 response rows have unresolved label issues documented in the [reuse audit](../analysis/phase2_catalog/phase1-reuse.json); they are not a trial of the native app. Developer/student use and automated checks do not establish relief, clinical benefit or profitability.

The original recording includes personal information, is silent and remains in ignored `evaluation/media/raw/`. Do not publish raw captures. The [90-second privacy-minimized public cut](../evaluation/media/Mood-Harbour-Demo.mp4) preserves real visible operations from source seconds 36–126 and excludes personal check-in/history segments. Its [manifest](../evaluation/media/demo-manifest.json) records edits, hash and review scope. It has no audio stream. Device music audibility is student-reported.

The [Phase 1 tag](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/tree/phase1-analytics) and HTML [VibePick](../product/vibepick.html) / [MoodFlix](../product/moodflix.html) are historical browser prototypes. They do not run or represent the native app. The current [submission checklist](submission-checklist.md) tracks the final report and demo alongside pending releases and Moodle delivery; older planning/audit documents retain historical snapshots.


## Final delivery routes

Use Releasev0.2-submission for the frozen App1.0.2(build3) source541de2b. Its source differs from the user-retested1.0.1(build2),925b896; keep those identities separate. The final PDF and evidence are Release attachments generated from the separately recorded publishing integration commit.

Native simulator deployment48958342778 built/installed/launched and checked the App process after8seconds; controlled failure48958266140 blocked that job. Earlier-version restoration48961797193 additionally restored af372b7 and passed9Python/9Swift/resource checks plus native simulator execution. This is actual ephemeral execution, not physical distribution, permanent interactive hosting or a new participant test. Logs are retained under evaluation/review-deployment/ and evaluation/restoration-final/.
