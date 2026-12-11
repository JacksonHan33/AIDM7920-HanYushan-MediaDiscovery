# MoodHarbor — approved scope

HanYushan approved the native iPhone scope in this chat on 2026-11-18. Deadline supplied by student: 2026-12-12 (time unconfirmed).

SwiftUI app extending the Phase 1 media-discovery work. Journey: check in → choose activity → complete activity → reflect → history. Modules: self-reported mood/stress, optional recent Apple Health HRV/heart rate, explainable film discovery, paced breathing, gentle game, local history. No claim of diagnosis or demonstrated product efficacy. Health data remain on device; research exports must be explicit and exclude Health samples by default.

Approaches: native SwiftUI (selected, direct HealthKit integration); web container (less native integration); standalone watch app (deferred because the iPhone can read synchronized Apple Health samples). Preserve Phase 1 artifacts/tag. New sources cannot retroactively validate the entire product.

First increment: native check-in, timed 4s inhale/6s exhale practice with pause/cancel, explicit completion and reflection, persistent history; offline movie catalog from archived TMDB metadata; no inferred runtimes. Next increment: HealthKit signing probe, user-approved access, missing/stale-data states, game, evidence analysis, pilot and releases.

Local storage, no login. Text must support Dynamic Type. Breathing has no retention or forced deep breathing; user can stop when uncomfortable. Research protocol is distinct from this UI pacing pattern. Report timestamps, sources and limitations. No automatic stress diagnosis from absolute HRV thresholds.
