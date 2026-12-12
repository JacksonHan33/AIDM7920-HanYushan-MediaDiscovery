# Region and provider visibility implementation plan

> **For agentic workers:** Use superpowers:executing-plans to implement this authorized revision inline. Steps use checkbox syntax.

**Goal:** Make the viewing region and selected-region provider records visible without opening film detail.

**Architecture:** Add a Foundation-only provider presentation contract in Models.swift and a region-selection operation in FilmBrowsingSession.swift. Use that contract in the existing SwiftUI list/detail views. Keep catalog, source links, ranking, stored identifiers and light theme.

**Tech Stack:** Swift, SwiftUI, Xcode26.3; existing Python/Swift CI checks.

**Spec:** `docs/superpowers/specs/2026-12-12-provider-visibility-design.md`

## Global constraints

- Build1.0.1(2), unchanged bundle identifier/signing configuration.
- Missing provider records are unknown; positive records are historical, not guaranteed playback.
- No new acquisition, health behavior or destructive storage change.
- Unrelated existing report/pilot documentation remains uncommitted and untouched by the feature commit.

## Review focus

- Region changes must not retain a stale provider badge or clear unrelated filters.
- A provider in US must not create a positive HK badge.
- Empty/whitespace provider names and link-only records must remain unknown.
- Long platform names and accessibility text sizes must wrap, not be truncated into misleading state.
- Existing favorites, region persistence and independent detail/bookmark controls must survive.

## Task1: Provider state and region-change contract

Files: `product/ios/MoodCheck/Models.swift`, `product/ios/MoodCheck/FilmBrowsingSession.swift`, `tests/swift/provider_visibility_checks.swift`, `scripts/ci/run_swift_checks.py`.

Interfaces: `FilmProviderSummary(film: Film, region: String)` exposes `regionName`, `providerNames`, `hasRecords`, `statusText`, `platformText`, `caveat`; `FilmBrowsingSession.selectRegion(_:)` retains filters and resets limit.

- [x] Run existing baseline Python and Swift checks.
- [x] Write a failing Swift contract test for HK/US/empty/blank/link-only states and region changes preserving filters/favorites results; run and retain the expected failure.
- [x] Implement the minimal model/session contract and register its independent CI suite.
- [x] Run the new contract and existing suites; save pass results.

## Task2: Visible SwiftUI context and testable build

Files: `product/ios/MoodCheck/FilmLibraryView.swift`, `product/ios/MoodCheck.xcodeproj/project.pbxproj`, `docs/provider-visibility-retest.md`, `evaluation/provider-visibility/`.

- [x] Add the prominent current-region menu and per-card record state/names; move detail platforms before synopsis. Reuse semantic palette, native controls and scalable text.
- [x] Increment marketing/build to1.0.1(2); retain bundle/signing settings and user data keys.
- [x] Run meaningful regression checks, source packaging checks and unsigned iOS build; capture actual failures instead of claiming a pass.
- [x] Review diff and any available native UI; record simulator/device limitations.
- [x] Provide exact installation and region/filter/favorite retest steps, with observed outcome fields left empty.
- [x] Commit only feature/test/version/evidence paths when checks pass. No automatic public Release or Moodle submission.

Execution notes: external worktree creation was denied by the filesystem sandbox, so the authorized feature branch uses the original checkout. CLI Release asset compilation was blocked by CoreSimulator; native Xcode Debug device build then succeeded and was inspected as1.0.1(2). Shell certificate trust verification remains unverified/failed, so device installation is not claimed. Independent scoped code review found no important issues. Participant retest remains pending.
