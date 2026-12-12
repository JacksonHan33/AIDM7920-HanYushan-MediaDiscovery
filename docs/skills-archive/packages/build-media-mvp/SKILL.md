---
name: build-media-mvp
description: Use when implementing an explicitly approved, bounded native media-prototype revision with feature-to-evidence traceability and persistent-state constraints.
---

# build-media-mvp

Archive package v1, first written 2026-12-12. Reusable project guidance newly packaged from existing records. Not installed or historically invoked. Paths below are relative to repository root.

## Inputs

Approved feature spec, feedback identifier, exact baseline, permitted file set, existing storage keys and build/version requirement.

## Outputs

Scoped implementation, source/test hashes, evidence-to-feature link, version identity and honest build/installation limitations.

## Steps

1. Read the approved spec and actual baseline. Treat feedback as evidence, not automatic authorization for every requested feature.
2. Define invariants before changes: selected-region records are historical; missing is unknown; preserve favorites, region, history and independent scene layouts unless a migration is explicitly approved.
3. Use a meaningful failing contract for the requested behavior, save diagnostic content, make the bounded change, then save passing results. Source-only review cannot verify iPhone layout or VoiceOver.
4. Preserve unrelated student changes and frozen Phase1 files. Bump only intended version/build fields. Record actual configuration and source identity of a build; do not equate a candidate commit with the installed binary.
5. Supply a retest checklist as pending until actual outcomes arrive; never turn a developer build or a plan checkbox into a participant completion.

## Checks

Review count denominators under every other filter/favorite; draft reset applies only on Apply; existing storage keys and signing/bundle identifiers remain unchanged. Compare saved logs with the exact revision they tested.

## Stopping conditions

Stop at unauthorized scope/storage change or unresolved failing check. Do not recruit users, open Xcode/CUA, build, commit, push or publish unless separately authorized for the active task.

## Executable references

Existing executable references: python3 scripts/ci/run_swift_checks.py --output <approved-output-directory>; python3 scripts/ci/check_assets.py --output <approved-report.json>. Actual native build instructions live in .github/workflows/mood-harbour-ci.yml; a workflow definition alone is not a run.

## Provenance and limits

Specs, source, RED/GREEN records and build verification evidence implementation work. Plans name executing-plans; this is a plan declaration, not an independent invocation transcript.

Source record routes:
- `docs/superpowers/specs/2026-12-12-provider-visibility-design.md`
- `docs/superpowers/plans/2026-12-12-provider-visibility.md`
- `docs/superpowers/plans/2026-12-12-provider-counts-reset.md`
- `evaluation/provider-visibility/tdd.json`
- `evaluation/provider-counts-reset/tdd.json`
- `evaluation/provider-counts-reset/verification.json`

Authored for this archive by Codex using the OpenAI skill-creator structure (inputs, outputs, steps, checks, stopping conditions). The five category names follow the applicable assignment brief Table 2; no external skill text was copied. Static package checks are distinct from agent behavioral validation. No new behavioral or participant test was performed.
