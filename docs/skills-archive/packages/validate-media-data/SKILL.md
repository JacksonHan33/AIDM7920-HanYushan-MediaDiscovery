---
name: validate-media-data
description: Use when checking an archived movie bundle against its raw inputs, merge rules, variable definitions, or provider coverage denominators.
---

# validate-media-data

Archive package v1, first written 2026-12-12. Reusable project guidance newly packaged from existing records. Not installed or historically invoked. Paths below are relative to repository root.

## Inputs

Frozen legacy/expansion JSON, app films.json, acquisition manifest, audit specification, and an authorized output directory. Use analysis/phase2_catalog/README.md for existing reproduction routes.

## Outputs

Exact source-to-bundle reconciliation, duplicate/missingness checks, explicit units and denominators, codebook, hashes and validation limitations.

## Steps

1. Identify the unit as unique movie ID. Reconstruct the documented merge: expansion metadata wins; regional provider dictionaries merge legacy then expansion.
2. Compare every app field and ID set, not just row totals. Separate retrieved rows, unique IDs and overlaps.
3. Count missing provider information as unknown. Keep catalog and historical-provider-subset denominators distinct; language is not production country and genres are not validated emotions.
4. Use existing scripts only when their output writes are authorized. Preserve Phase1 inputs and results. Record coding/extraction agreement as not assessed if only one coder exists.

## Checks

Saved controls are 189 + 1,399 - 88 = 1,500 unique titles; 189 provider-positive titles; 7,500 title-region rows are not 7,500 independent movies. Recheck current inputs rather than hard-coding those values into new analyses.

## Stopping conditions

Stop on ID/field mismatch, unexpected input hash changes or invalid units. Do not repair raw records silently or claim independent coding agreement from a single-pass audit.

## Executable references

Existing executable references: python3 analysis/scripts/audit_current_catalog.py --output <approved-output-directory>; python3 analysis/scripts/build_phase2_codebook.py (fixed output locations: inspect before use). Neither was rerun in this archive task.

## Provenance and limits

Saved audit, exact reconciliation and codebook artifacts evidence validation work; named skill invocation not verified.

Source record routes:
- `analysis/phase2_catalog/audit.json`
- `analysis/phase2_catalog/provenance.json`
- `analysis/phase2_catalog/verification.txt`
- `analysis/phase2_catalog/codebook.csv`
- `analysis/scripts/audit_current_catalog.py`
- `analysis/scripts/build_phase2_codebook.py`

Authored for this archive by Codex using the OpenAI skill-creator structure (inputs, outputs, steps, checks, stopping conditions). The five category names follow the applicable assignment brief Table 2; no external skill text was copied. Static package checks are distinct from agent behavioral validation. No new behavioral or participant test was performed.
