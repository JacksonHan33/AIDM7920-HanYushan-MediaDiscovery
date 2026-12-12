# Mood Harbour: From Media Discovery to an Everyday Self-Care Prototype

**AIDM7920 · Han Yushan · Phase2 final report · 12 December 2026**
Submission deadline confirmed by the student: **14:00 Hong Kong time**. Main report is followed by clearly separated evidence and reflection appendices. No newer instructor word-count or video-duration specification has been verified.

## 1. Problem and scope decision

Mood Harbour is a native iPhone prototype that places media discovery within a broader everyday self-care experience. Following tutorial feedback and the student's revised direction, the project expanded beyond the earlier VibePick and MoodFlix web concepts to offer a check-in, breathing activity, movie discovery and decorating activities. This is a documented scope change from the original browser-MVP plan, not a claim that Phase1 selected a statistically superior product. The intended use is optional personal reflection and leisure; the app does not diagnose stress or promise treatment.

## 2. Research evidence and design choices

The archived 31-response survey indicated practical discovery problems: 9/31 respondents selected not knowing which service carries a movie and 6/31 selected checking services individually. These observations motivated explicit provider information and filters. A new audit reconciled every field of the 1,500-title bundle to 189 legacy and 1,399 expansion records, with 88 overlapping IDs. Eight language codes describe the deliberately selected catalog, not national market shares. Only 189/1,500 titles have historical provider information; absent records remain unknown rather than unavailable.

The original transparency result reproduces t(27)=2.330,p=.02751,dz=.440, but five retained rows label both sessions as the same prototype. The report therefore treats it as provisional design evidence and discloses exploratory label-consistent sensitivity checks. It does not carry this result forward as proof that Mood Harbour works. Balban et al. (2023) provide context for breathing activities, while Ryan et al. (2006) inform autonomy and competence in game design. Their protocols and outcomes do not validate this app. Five-at-a-time film presentation is a design heuristic, not a scientifically established optimum.

## 3. Implemented product

Four SwiftUI tabs organize the experience. Today offers a mood/stress check-in and a 60-second, 4-second-in/6-second-out breathing activity with pause, feedback and local history. Films supplies offline metadata, posters, title search, filters, favorites and external provider-page links. Exploration refreshes after background/cold launch while preserving favorites and viewing region. Relax contains 22-item seaside, 18-item flower-shop and 23-item café scenes, each with independent layouts and optional music. Records shows saved breathing feedback. Optional HealthKit access displays recent heart rate and SDNN measurements with timestamps; it does not infer a stress score.

## 4. Evaluation and revisions

Development used automated checks and iterative feedback from the student on an iPhone 15 Pro; no independent native-app participant trial was conducted. Reported problems included floating objects, unclear drag access, overlapping artwork, uncomfortable music and unreadable dark-mode controls. Revisions aligned visible object feet with shelf surfaces, kept the tray reachable, corrected art/layering, replaced the musical arrangement and unified the approved light coastal theme. Eight reviewed phone screenshots show the resulting interfaces and completed scenes. The supplied 132.50-second recording was sampled for visible operations; its audio is silent, although the student separately confirmed hearing BGM in the app. A minimized public cut excludes personal check-in/history screens. These materials support functional demonstration and a documented revision process, not a clinical outcome or blanket UI-test pass.

## 5. Reproducibility, delivery and limits

GitHub Actions run nine Python tests, nine native Swift suites, catalog/resource checks and an unsigned iOS Release build. Run 48927655599 passed for source af372b7; logs and a 45.35 MB build-evidence artifact are available. The 45-variable codebook, source hashes, CSV tables, figures and a navigable audit report make the analysis inspectable. Instructor access remains preserved. Reviewers can inspect code/media or build using Xcode and their own signing team; the unsigned artifact is not an installable IPA.

Remaining limits include convenience sampling, unresolved earlier label attribution, sparse/stale provider records, no validated mood labels, no controlled native-app efficacy study and no profitability, retention or willingness-to-pay evidence. Douban, comprehensive mainland provider coverage, a live recommendation backend and App Store/TestFlight distribution remain outside this delivered prototype.

---

## Appendix A. Evidence map

| Claim / deliverable | Evidence |
|---|---|
| Native app implementation | `product/ios/MoodCheck.xcodeproj`, `product/ios/README.md` |
| Actual successful current CI | Run 48927655599; source af372b7; `docs/ci-delivery.md` |
| Catalog/codebook/reproducibility | `analysis/phase2_catalog/Mood-Harbour-Catalog-Evidence.pdf`, workbook, `run.json` |
| Phase1 reuse limitations | `analysis/phase2_catalog/phase1-reuse.json`; frozen Phase1 unchanged |
| Literature verification scope | `analysis/phase2_catalog/sources/references.json`, `docs/phase2-literature-verification.md` |
| Real phone captures and feedback | `evaluation/media/`, `evaluation/acceptance-2026-12-11.md` |
| Reviewer installation/access limits | `docs/reviewer-guide.md`; no claimed App Store deployment |

## Appendix B. AI use and human verification

Codex assisted code, test and analysis implementation, debugging, documentation and report drafting. UI/UX Pro Max informed the coastal styling and motion/accessibility guidance. Image generation produced the scene artwork and logo concepts; the selected logo was implemented as scalable paths. Music scores/arrangements were generated for the project and rendered from the installed macOS General MIDI sound bank; bank files and isolated samples are not bundled. These are AI-assisted/synthesized assets, not hand-painted art or recorded live musicians.

The student chose scope and visual direction, supplied real phone captures, rejected weak game/music designs and identified specific placement/readability bugs. Verification included actual source reconciliation, deterministic tests, artifact checks, literature-access disclosures and phone feedback. Earlier unsupported citation/interpretation claims were not silently reused. This account does not claim that AI output was automatically correct, that every suggested analysis ran, or that external people tested the native app.

## Appendix C. Self-evaluation

The strongest outcome is a functioning native prototype connected to an explicit evidence and reproducibility trail. The largest weakness is the gap between demonstrated functionality and validated user benefit. The scope change also introduces a delivery difference from the original web-first plan: installing a native build requires compatible Apple tooling/signing, so code, screenshots and demonstration media are necessary review alternatives. Without a verified revised instructor brief, this difference must remain visible rather than being treated as automatic requirement compliance.

Future work should first resolve original survey attribution where an independent exposure record exists, improve licensed provider coverage and test the native interaction with an appropriately designed study. Actual willingness-to-pay and cost/retention evidence would be needed before a commercial claim. No further participant recruitment is implied for this submission.

## References

Balban, M. Y., et al. (2023). Brief structured respiration practices enhance mood and reduce physiological arousal. *Cell Reports Medicine, 4*,100895. https://doi.org/10.1016/j.xcrm.2022.100895. Primary full text checked; study used daily 5-minute protocols, not this app's 1-minute exercise.

Ryan, R. M., Rigby, C. S., & Przybylski, A. (2006). The motivational pull of video games: A self-determination theory approach. *Motivation and Emotion, 30*. https://doi.org/10.1007/s11031-006-9051-8. Publisher abstract checked; no app-specific treatment inference.

Scheibehenne, B., Greifeneder, R., & Todd, P. M. (2010). Can there ever be too many options? A meta-analytic review of choice overload. *Journal of Consumer Research, 37*,409-425. https://doi.org/10.1086/651235. Author-hosted primary abstract checked; average effect virtually zero with substantial heterogeneity.

Gomez-Uribe, C. A., & Hunt, N. (2015). The Netflix recommender system. *ACM Transactions on Management Information Systems, 6*(4). https://doi.org/10.1145/2843948. Publisher-deposited abstract checked; industry context only.

Apple. (n.d.). *Authorizing access to health data*; *heartRateVariabilitySDNN*. https://developer.apple.com/documentation/healthkit/authorizing-access-to-health-data ; https://developer.apple.com/documentation/healthkit/hkquantitytypeidentifier/heartratevariabilitysdnn . Official technical definitions checked.

W3C. (2023). *Web Content Accessibility Guidelines 2.2*. https://www.w3.org/TR/WCAG22/ . Used as a design reference, not native iOS conformance certification.
