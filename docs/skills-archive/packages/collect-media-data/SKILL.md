---
name: collect-media-data
description: Use when archiving existing media acquisition provenance or preparing an explicitly authorized new, versioned media-data collection.
---

# collect-media-data

Archive package v1, first written 2026-12-12. Reusable project guidance newly packaged from existing records. Not installed or historically invoked. Paths below are relative to repository root.

## Inputs

Approved source/scope; existing raw archives and acquisition manifests; access conditions. Start from data/phase2/tmdb_catalog.manifest.json and analysis/phase2_catalog/provenance.json.

## Outputs

A source manifest with path, SHA256, recorded retrieval time, endpoint, cohort/selection rule, and access limitations; distinguish archived records from a newly executed collection.

## Steps

1. Inspect existing manifests before considering a network request. Record the source timestamp as recorded, never filesystem modification time or today by default.
2. For archive-only requests, hash files and describe the retained collection method. A script and its output evidence a workflow, not a logged invocation of this package.
3. For an independently authorized acquisition, review allowed API access and output paths before execution. Keep credentials in the environment. Inspect data-scripts/expand_catalog_v2.py first; its output already exists, so it must not be rerun against the frozen location. Arrange a new, approved versioned output before collection.
4. Record whether provider endpoints were requested. Preserve legacy sampling and expansion cohorts separately; do not imply provider enrichment where providers_requested is false.

## Checks

Compare manifest counts and hashes with actual files; distinguish 1,400 retrieved expansion rows from 1,399 unique IDs. Preserve unknown legacy retrieval dates. Retain source terms/attribution without claiming legal clearance not documented.

## Stopping conditions

Stop on missing access authorization, absent provenance needed for a claim, credentials in outputs, or risk of replacing frozen data. Request missing facts only when necessary; otherwise record unknown. Archive-only scope never authorizes new collection.

## Executable references

Existing collection entry points: scripts/pilot_tmdb.py, data-scripts/expand_pilot.py, data-scripts/expand_catalog_v2.py. They are references, not commands executed in this archive task. For read-only provenance inspection: `python3 -m json.tool data/phase2/tmdb_catalog.manifest.json`.

## Provenance and limits

Archived acquisition manifest and source data support collection work; no named project-skill invocation log verified.

Source record routes:
- `data/phase2/tmdb_catalog.manifest.json`
- `analysis/phase2_catalog/provenance.json`
- `data-scripts/expand_catalog_v2.py`
- `scripts/pilot_tmdb.py`

Authored for this archive by Codex using the OpenAI skill-creator structure (inputs, outputs, steps, checks, stopping conditions). The five category names follow the applicable assignment brief Table 2; no external skill text was copied. Static package checks are distinct from agent behavioral validation. No new behavioral or participant test was performed.
