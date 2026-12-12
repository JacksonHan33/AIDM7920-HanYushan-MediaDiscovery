# AIDM7920 — Phase 2 submission checklist

[Overview](../README.md) · [Reviewer guide](reviewer-guide.md)

**Controlling deadline: December 12, 2026, 14:00 Asia/Hong_Kong (UTC+8)**, corrected by the student. It supersedes 12:00 and the old November 19 plan. Older audit/plan documents are historical snapshots. Unchecked items below are pending; CI success is not a release or Moodle submission receipt.

## Verified evidence

- [x] Native SwiftUI source and shared MoodCheck scheme: [Xcode project](../product/ios/MoodCheck.xcodeproj); four tabs: Today, Films, Relax and History.
- [x] Latest verified green CI [48927655599](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48927655599), source `af372b7e8ae78e1a71b6d358b6e1569b96d411be`: 9 Python tests, 9 Swift suites and unsigned iOS Release. Earlier green run 48829872329 had 5 Python tests and 9 Swift suites.
- [x] Current catalog [statistics PDF](../analysis/phase2_catalog/Mood-Harbour-Catalog-Evidence.pdf), [workbook](../analysis/phase2_catalog/Mood-Harbour-Catalog-Codebook.xlsx), [45-variable CSV codebook](../analysis/phase2_catalog/codebook.csv) and [reproduction notes](../analysis/phase2_catalog/README.md) exist.
- [x] Eight reviewed non-sensitive [phone screenshots](../evaluation/media/screenshots/) and [provenance](../evaluation/media/README.md) are available. Personal raw captures remain ignored; do not force-add them.
- [x] Instructor `fffchaobu` has verified WRITE access. Preserve existing access without removal or downgrade.
- [x] [Phase 1 tag](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/tree/phase1-analytics) is retained; [reuse caveats](../analysis/phase2_catalog/phase1-reuse.json) distinguish 31 responses, original 28 retained and exploratory 23/25-row sensitivities from any native-app evaluation.

## Required confirmation and finalization gates

- [x] **Requirements status:** the student reports no new requirements. Retained working-plan details guide integration; the original instructor brief has not been independently located. Old word/video figures are not certified as teacher requirements.
- [x] **Final report:** generated and visually checked all six pages of [the canonical PDF](AIDM7920-HanYushan-Phase2-Report.pdf), including screenshots, references, study limitations, AI disclosure and reflection. This is separate from the catalog audit PDF.
- [ ] **Phone acceptance:** record actual results for the [reviewer tasks](reviewer-guide.md#suggested-manual-checks), especially complete breathing/save/history, film tab-versus-background/cold-launch behavior, region/favorite persistence and independent scene saves. Do not infer complete acceptance from screenshots or sampled recording frames.
- [x] **Public demonstration:** [90-second silent real-phone excerpt](../evaluation/media/Mood-Harbour-Demo.mp4), source seconds 36–126, with private check-in/history excluded. Dimensions 590×1278,30 fps; no added events/music or speed changes. Review and SHA-256 are in its manifest. This does not establish a required video duration or demonstrate audible BGM.
- [x] **Revision consistency:** integration changes documentation/media/packaging only; `product/`, `tests/`, `scripts/ci/` and `.github/` are unchanged from verified source af372b7. Its cited green run applies to native source; it is not claimed as a separate run on the later documentation commit. Artifacts retain their30-day expiry.
- [ ] **Reviewer access:** check the final repository and artifact links from GitHub. Provide source/Xcode instructions (iOS 26.2 SDK; own Team for signed device execution). Clearly label unsigned artifacts as not installable; no TestFlight or App Store delivery is claimed.
- [ ] **Working release:** create a real numbered `v0.1-working` release from the intended working revision, with truthful date, scope and evidence. It has not yet been created.
- [ ] **Submission release:** create `v0.2-submission` from the final reviewed revision; attach the final report and identify the matching CI/build evidence. It has not yet been created. Preserve `phase1-analytics`; do not backdate releases.
- [x] **Local matching report:** canonical PDF and delivery PDF have identical SHA-256; the supporting ZIP and file manifest are prepared under `delivery/`.
- [ ] **Published matching files:** compare the downloaded GitHub Release attachment and the exact Moodle file against `delivery/SHA256SUMS.txt`.
- [ ] **Moodle submission:** upload to the correct AIDM7920 Phase 2 entry, complete any final-submit action, then reopen/download the submission and verify attachments, readable report, timestamp and receipt before **14:00 Hong Kong time**. No upload or receipt is currently claimed.
- [ ] **Final readback:** update delivery links/status only after report, public demo (if required), releases and Moodle receipt are actually verified. Keep raw personal captures, keys, signing profiles and Xcode personal state excluded.

## Claims boundary

This is a student prototype with developer/student use and automated verification. There has been no external native-app user trial. Do not claim stress relief, treatment, clinical validation, profitability, exhaustive provider coverage or that the Phase 1 HTML study tested Mood Harbour. Preserve [Phase 1 HTML artifacts](../product/) as historical work and distinguish them from the native source.
