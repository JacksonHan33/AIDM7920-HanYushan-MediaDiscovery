---
name: analyze-and-report
description: Use when reporting existing media or usability evidence with explicit statistical units, provenance, literature limits, or retrospective task-record gaps.
---

# analyze-and-report

Archive package v1, first written 2026-12-12. Reusable project guidance newly packaged from existing records. Not installed or historically invoked. Paths below are relative to repository root.

## Inputs

Analysis plan, frozen outputs, source-verification records, actual task records, and applicable report requirements. Prefer aggregate evidence; do not expose private Health/mood records or participant profiles.

## Outputs

Evidence-linked report or retrospective matrix with observed facts, qualitative reports, unknowns and proposed future work separated.

## Steps

1. Establish whether evidence is descriptive catalog data, paired historical survey data, qualitative use feedback or actual logged task attempts. Keep these units separate.
2. Carry forward all source limits. The original explanation-clarity contrast uses a single 1-7 item; same-label rows leave attribution unresolved. Label sensitivities exploratory and intervals/p-values nominal/unadjusted.
3. For retrospective task mapping, create task slots, not invented attempts. General App use does not establish every journey. Preserve unknown outcome, assistance, exact date and installed build. Do not assign an unmapped returning participant to a convenient original ID.
4. Tie literature claims to actually read primary text/abstracts or label metadata-only. The breathing study does not validate the app's one-minute protocol or establish SDNN improvement.
5. Report main findings, implemented scope, user-led changes, delivery state and a bounded decision. Word count and formatting do not establish that pilot/release requirements are complete.

## Checks

Trace all numeric claims to named outputs and all participant statements to anonymized source records. Matrix slots with unknown attempts cannot enter a completion-rate denominator. Keep a returning user out of the independent participant count.

## Stopping conditions

Stop before inventing missing observations, changing the frozen statistical model, exposing profiles or asserting causal/clinical effects unsupported by a study. Keep gaps explicit instead of commissioning new testing under an archive-only request.

## Executable references

Existing executable references: python3 analysis/scripts/audit_phase1_reuse.py; python3 analysis/scripts/render_catalog_report.py; python3 analysis/scripts/render_moodle_report.py. These write fixed outputs and require a separately authorized reproduction task. Current archive reads saved outputs only.

## Provenance and limits

Saved analysis/report outputs and qualitative provenance evidence reporting work; this new package has no historical invocation.

Source record routes:
- `analysis/phase2_catalog/phase1-reuse.json`
- `analysis/phase2_catalog/sources/references.json`
- `evaluation/pilot-review/provenance.json`
- `evaluation/pilot-review/issues.csv`
- `evaluation/provider-visibility/retest-review.json`
- `analysis/scripts/audit_phase1_reuse.py`
- `analysis/scripts/render_moodle_report.py`

Authored for this archive by Codex using the OpenAI skill-creator structure (inputs, outputs, steps, checks, stopping conditions). The five category names follow the applicable assignment brief Table 2; no external skill text was copied. Static package checks are distinct from agent behavioral validation. No new behavioral or participant test was performed.
