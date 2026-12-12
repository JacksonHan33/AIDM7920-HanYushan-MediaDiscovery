---
name: test-and-release
description: Use when verifying a native build, evaluating CI artifacts, or preparing an explicitly authorized release and restoration evidence handoff.
---

# test-and-release

Archive package v1, first written 2026-12-12. Reusable project guidance newly packaged from existing records. Not installed or historically invoked. Paths below are relative to repository root.

## Inputs

Exact revision, saved test/build logs, actual CI run metadata, artifact identity, release state, installation route and any existing recovery evidence.

## Outputs

Version-specific check summary and delivery/release/restoration status with artifact expiry and remaining blockers.

## Steps

1. Read exact-source saved evidence before starting additional checks. Separate local contracts, hosted CI, native build, device installation, UI acceptance and participant retest.
2. When separately authorized, run the existing Python/Swift/resource checks and retain real failure output. A missing-API RED contract demonstrates local test-first development, not necessarily a hosted blocked-product-defect run. A capacity cancellation with no executed steps is infrastructure failure.
3. Validate an actual built bundle against source/catalog/assets and version. An unsigned ZIP is build evidence, not an installable distribution or deployed review environment.
4. Prepare release notes, full commit identity and matching report hashes before asking for any release approval required by the brief. Distinguish prepared notes from an actual numbered release and platform receipt.
5. Claim restoration only after an earlier version was actually restored and checked in an authorized isolated location. Preserve existing user data and Phase1 history; do not reset the live checkout to manufacture evidence.

## Checks

Retain source-specific suite counts: older hosted evidence has 5 Python/9 Swift, later reported hosted revision af372b7 has 9/9, local 1.0.1 has 9/10 and local 1.0.2 has 9/11. Inspect actual saved records rather than carrying a count forward. Note ephemeral artifact retention.

## Stopping conditions

Stop on failed or mismatched evidence. Keep deployment, numbered releases and tested restoration unknown/incomplete where no completed artifact exists. Archive-only authorization does not permit running CI, installing, publishing, committing or pushing.

## Executable references

Existing executable references: python3 -m unittest discover -s tests -p 'test_*.py' -v; python3 scripts/ci/run_swift_checks.py --output <approved-output-directory>; python3 scripts/ci/check_assets.py --built-app <actual-built-app> --output <approved-report.json>. These are reusable routes, not freshly executed evidence in this archive task.

## Provenance and limits

Saved tests/build/CI records evidence checks. Complete release/deployment/restoration workflow and invocation of this new package are not established.

Source record routes:
- `.github/workflows/mood-harbour-ci.yml`
- `scripts/ci/run_swift_checks.py`
- `scripts/ci/check_assets.py`
- `evaluation/ci-attempts.json`
- `docs/ci-delivery.md`
- `evaluation/provider-visibility/swift-checks.json`
- `evaluation/provider-counts-reset/verification.json`
- `evaluation/provider-counts-reset/native-built-bundle.json`

Authored for this archive by Codex using the OpenAI skill-creator structure (inputs, outputs, steps, checks, stopping conditions). The five category names follow the applicable assignment brief Table 2; no external skill text was copied. Static package checks are distinct from agent behavioral validation. No new behavioral or participant test was performed.
