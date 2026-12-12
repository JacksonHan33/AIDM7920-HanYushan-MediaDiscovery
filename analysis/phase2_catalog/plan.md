# AIDM7920 Phase2 catalog analysis card — 2026-12-12

Mode: descriptive / exploratory retrospective audit, not a preregistered population experiment. The target is the current archived Mood Harbour catalog, not the world's films or paying users. Analysis unit is a unique TMDB movie ID; title-region rows are dependent views of the same titles.

Questions:
- Q1: How was the current 1,500-title bundle assembled, and what language/genre/quality coverage is actually present?
- Q2: How much of the catalog has historical provider evidence in each supported region? Distinguish full-library denominators from the provider-enriched historical subset.
- Q3: Which observed research findings and primary sources justify the implemented functions, and which claims remain unsupported?

Inputs: immutable SHA256 references to data/pilot/tmdb_market_200.json, data/phase2/tmdb_catalog.json, its retrieval manifest, product/ios/MoodCheck/films.json and the existing Phase1 result/cleaned-survey files. Preserve all raw files and Phase1 results; reconstruct the documented merge and compare every bundled field before interpretation. Legacy metadata is overridden by expansion metadata where IDs overlap; historical provider dictionaries are combined as in the existing app-catalog builder.

Methods: exact counts, proportions with explicit denominators, multi-label genre counts, missing/invalid/duplicate checks; mean/SD/median/IQR/range for rated movies; descriptive sensitivity restricted to vote_count>=50. Source cohort quotas/popularity and the legacy >=2-region inclusion rule rule out representative-market interpretation. Do not add confidence intervals, p values, correlations or hypothesis tests to the finite catalog just to decorate the analysis. No fitting/model diagnostics apply.

Coding: preserve raw original-language values; normalize legacy cn to yue for analysis only, and keep zh labeled Chinese, not an inferred production country. Missing provider dictionaries mean unknown/not enriched, not unavailability. Missing synopsis/poster are counted rather than dropping titles. TMDB ratings with zero votes are unrated, not a zero-quality film. Country, runtime, age classification and validated mood labels were not collected.

Phase1 reuse: verify paired result reconstruction from existing files, maintain original statistics, label nominal p values and multiple-outcome/exclusion/design limitations. It can guide explanation/filter UI, not establish native-app stress reduction, personalization accuracy, profitability or market size. Literature metadata and accessible primary text are checked separately; unverified old citations are excluded from Phase2 support.

Outputs: tables/CSV, JSON audit, codebook, plots, evidence-to-feature matrix, a previewable workbook and navigable PDF, manifest with exact input hashes, independent row-count/proportion verification. No personal device Health or mood records enter this analysis.
