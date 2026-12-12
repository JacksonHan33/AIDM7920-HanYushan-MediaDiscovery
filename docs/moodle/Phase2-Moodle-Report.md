# Mood Harbour: Prototype Delivery and Evaluation

## Access block

Name: Han Yushan
Student identifier: 26414783
Course and phase: AIDM7920, Phase 2
Date: 12 December 2026
Repository: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery
Instructor collaborator: fffchaobu; current WRITE access verified on 12 December 2026.
Invitation date: approximately mid-October 2026, according to the student's recollection; exact date not verified in retained records.
Working release: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/releases/tag/v0.1-working
Submission release: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/releases/tag/v0.2-submission
Submission tag: v0.2-submission; full App-source commit: 541de2bcd184a130bcfb13c2b11e5b6b5df608fa; app 1.0.2 (build 3).
User-retested source: 925b8967384ba0e20035ffaba4d0b52bc6020495; app 1.0.1 (build 2). No participant retest of 1.0.2 is claimed.
Run instructions: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/blob/main/docs/reviewer-guide.md
Backup demonstration: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/blob/main/evaluation/media/Mood-Harbour-Demo.mp4
Phase 1 snapshot: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/tree/phase1-analytics

## Product and delivery

Mood Harbour is a native iPhone prototype helping adult streaming viewers filter films, inspect titles, save favorites and follow provider links. Tutorial feedback expanded VibePick/MoodFlix with optional reflection and leisure activities. The scope change is documented; the earlier comparison did not establish a statistically superior concept.

The app offers 1,500 offline film records, search, filters, favorites and regional provider links. Favorites and region persist while temporary exploration resets after backgrounding or relaunch. Three independently saved decorating scenes contain 22, 18 and 23 objects, with optional music. One-minute breathing supports pause and feedback; optional HealthKit displays dated readings without diagnosing stress. Balban et al. (2023) studied different, five-minute protocols, which do not validate this exercise. Ryan et al. (2006) inform voluntary choice and understandable feedback, not treatment claims.

The catalog audit reconciles 189 legacy and 1,399 expansion titles, minus 88 overlaps. Only 189/1,500 titles have historical provider information. Missing records mean unknown availability. The 45-variable codebook and reproducible tables expose these limits. In Phase 1, 9/31 responses identified uncertainty about which service carries a film. The original VibePick-minus-MoodFlix explanation-clarity contrast (single 1–7 item) reproduces a mean difference of 0.68 points, nominal 95% CI [0.08, 1.28], t(27) = 2.33, unadjusted p = .028. However, five retained rows have identical prototype labels across sessions; attribution is unresolved. This is provisional design evidence, not validation of the native app.

Hosted CI 48927655599 passed tests, assets and unsigned Release compilation for af372b7. Source 925b896, app 1.0.1 (build 2), passed local nine Python/ten Swift checks and native Xcode Debug build; that hosted run does not verify it. A separate hosted demonstration now blocks an injected region-reset defect; restoring the original source passes. Source instructions and a silent demo support review. The restored source also built, installed and launched in a hosted iOS simulator. Earlier source af372b7 was separately restored: nine Python tests, nine Swift suites and simulator execution passed. The numbered source snapshots and matching report accompany submission; no signed phone distribution is claimed.

## User evidence, revision, and final decision

Earlier student-led checks prompted object-placement, tray-access, music and readability fixes, documented by phone captures. Music audibility was student-confirmed; the recording is silent. These fixes predated the newly supplied feedback.

Five consenting adults supplied hands-on feedback during 8–11 December 2026, as confirmed by the student. They requested easier recording/breathing access, larger text, privacy controls and clearer regional provider information. Decorating and the non-punitive tone were valued. The provider-discoverability concern prompted 1.0.1(build2): a prominent region menu, selected-region platform records on cards and earlier detail information.

On 12 December 2026, one returning user retested the actual App and reported clearer region visibility without interpreting the wording as guaranteed playback. Decision clarity remained incomplete: catalog-versus-provider counts, hidden active filters and repetitive caveats caused confusion; reset also returns the region to HK. This is a documented revision-and-qualitative-retest iteration with mixed results. No timed speed improvement, standardized completion rate or causal benefit is claimed. The original five sessions' build identities remain unverified; the returning user's version is student-reported. The earlier 31-response HTML study remains separate evidence.

I recommend retaining this course prototype before wider distribution. The agreed single revision/retest is closed with remaining limitations. Maintenance 1.0.2 clarifies counts and preserves region on reset; local checks/build passed, without participant retesting. Skills and retrospective task evidence are archived, with missing outcomes unknown. Source-specific restoration and release records support this handoff. Broader distribution requires separate planning; profitability and wellbeing benefits remain unestablished.

Codex assisted implementation, analysis and drafting; generated images and synthesized music supported assets. I selected scope, checked phone behavior and challenged weak outputs. Saved tests and source checks support that supervision. Detailed evidence remains in GitHub.

## References

Balban, M. Y., Neri, E., Kogon, M. M., Weed, L., Nouriani, B., Jo, B., Holl, G., Zeitzer, J. M., Spiegel, D., & Huberman, A. D. (2023). Brief structured respiration practices enhance mood and reduce physiological arousal. *Cell Reports Medicine, 4*(1), Article 100895. https://doi.org/10.1016/j.xcrm.2022.100895

Ryan, R. M., Rigby, C. S., & Przybylski, A. (2006). The motivational pull of video games: A self-determination theory approach. *Motivation and Emotion, 30*(4), 344–360. https://doi.org/10.1007/s11031-006-9051-8
