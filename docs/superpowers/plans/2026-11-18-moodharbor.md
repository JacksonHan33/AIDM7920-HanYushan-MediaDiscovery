# MoodHarbor Implementation Plan

> **For agentic workers:** use superpowers:executing-plans task by task.

**Goal:** working native iPhone first increment plus reproducible evidence baseline.
**Architecture:** SwiftUI views, Foundation-only tested models, JSON local persistence; archived movie catalog. HealthKit is a separately verified integration.
**Tech Stack:** Swift, SwiftUI, Xcode 26.3, Python standard library.
**Spec:** ../specs/2026-11-18-moodharbor-design.md

## Global Constraints
- Preserve Phase 1 tag and raw files; branch phase2/moodharbor-ios.
- Deadline 2026-12-12; no invented user evidence or inferred health measurements.
- No upload of personal health data.

## Review Focus
- Invalid stress/mood values must be rejected.
- Paused/cancelled breathing must not create completed sessions.
- Local decode errors must be visible and must not overwrite history.
- Movie genres describe content, not validated emotional effects.
- Secondary data are not trial results for this app.

## Tasks
1. [ ] Test check-in validation and timer transitions using a Foundation-only Swift executable; observe red then green. Implement Models.swift and tests/swift/main.swift.
2. [ ] Implement SwiftUI check-in, breathing, reflection and history with file persistence and visible errors. Verify unsigned iOS device build with xcodebuild.
3. [ ] Generate bundled film metadata and descriptive JSON statistics from archived TMDB JSON using analysis/scripts/phase2_catalog.py; expose explainable filtering and watch links.
4. [ ] Document verified external research sources, analysis questions/variables/methods and acquisition limitations. Include a source manifest; no fabricated p values.
5. [ ] Review, run model tests and unsigned build; hand off exact Xcode project path for physical-device testing. Remaining roadmap: HealthKit entitlement probe, game, richer statistics, pilot, CI/CD and releases.

## Progress
2026-11-18: approved scope; attempted branch creation was denied by the environment; branch was NOT created. Desktop connectivity sample copied into course repository. Execution is inline in current chat per user request to continue development. First increment deliberately bounded; full product remains in progress.

## Deferred backlog — updated 2026-11-19
- [ ] **Douban ratings/provider integration: deferred by HanYushan.** Revisit when the app has a usable overall shape (core flows, movie module, health integration assessment and game). Then reassess official API/data authorization, permitted fields and cost. Do not send the draft cooperation email or implement acquisition while deferred. No approval or usable API obtained yet.
- [ ] TMDB catalog expansion continues independently. A TMDB_API_KEY configuration name was found in the local shell profile; key validity and network access remain unverified. Values were not displayed. Recover securely before asking the student to retrieve a replacement key.
