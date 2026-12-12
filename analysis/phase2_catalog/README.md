# AIDM7920 — Mood Harbour catalog, codebook and design evidence

Open **Mood-Harbour-Catalog-Evidence.pdf** first (8 pages, clickable contents and PDF bookmarks), then **Mood-Harbour-Catalog-Codebook.xlsx** (Summary / Codebook / Catalog). The45-variable codebook is also available as UTF-8 CSV. The Chinese design rationale is `docs/phase2-evidence-to-features.md` at repository root. This bundle supports the final Phase2 report; it is not itself the final submission report.

## Actual findings

- 189 legacy unique titles +1399 expansion unique titles -88 overlapping IDs =1500 unique bundled films. Every bundle field exactly reconciles to the documented source merge.
- Eight source-language codes, deliberately quota/popularity selected; legacy cn is normalized to yue for Cantonese only in the analysis. Language is not production country.
- Historical provider information exists for189/1500 (12.6%);1311 new titles have no positive provider record. Missing does not mean unavailable. US188,GB188,HK168,JP164,CN0 positive records; separate denominators1500 and189 are retained.
- Missing metadata:64 synopsis,1 poster path,2 genre lists. Fourteen zero-vote titles are unrated. Among1486 rated titles: mean7.041,SD0.935,median7.147. Five of eight ratings>=9 have fewer than10 votes.
- The old31-response transparency result is reproducible, but six rows have same-name prototype labels (five retained in the original28). Label-consistent23/25-row sensitivities are exploratory, not repaired participant records or proof of the native app's benefit.

## Reproduction (from repository root)

```sh
python3 analysis/scripts/audit_current_catalog.py
python3 analysis/scripts/build_phase2_codebook.py
python3 analysis/scripts/audit_phase1_reuse.py
python3 analysis/scripts/plot_current_catalog.py
python3 -m unittest discover -s tests -p 'test_*.py' -v
```

Analysis Python needs pandas/numpy/scipy for the Phase1 audit and matplotlib for figures. The PDF builder uses ReportLab; pypdf is used to verify output. The run's actual versions are recorded in software.txt and phase1-reuse.json. Raw data acquisition is not rerun; no TMDB key is required.

Workbook creation uses the configured bundled `@oai/artifact-tool` Node runtime. Copy `analysis/scripts/build_catalog_workbook.mjs` into a temporary directory with a node_modules symlink to that runtime, then run it with the repository path as its sole argument. It writes formulas, recalculates and checks key totals before exporting. Summary ratios link to the1,500-row Catalog input; no live Excel session was tested.

```sh
python3 analysis/scripts/render_catalog_report.py
```

## Evidence map

`audit.json`: exact catalog statistics. `provenance.json`: source hashes and acquisition/merge rules. `tables/`: analysis inputs and compact results. `codebook.csv`: variable definitions/coding/missingness/uses. `figures/`: exported scientific charts and workbook verification previews. `phase1-reuse.json`: independent reconstruction and sensitivity caveats. `sources/references.json`: bounded literature claims, verification status and direct primary URLs. `sources/retrieval-manifest.json`: hashes of locally read source responses; full papers are not republished. `verification.txt`, `workbook-verification.json`, `run.json`: audit trail. Existing Phase1 raw files, results and phase1-analytics tag were not changed.

No private device Health/mood captures or inferred clinical/financial outcomes are included. Finite-catalog counts are not population market-share estimates. No p value or confidence interval was added to the catalog audit merely to imply stronger evidence.
