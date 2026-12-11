# Catalog expansion — 2026-11-19

## Update 2026-11-20
Local credential recovered without displaying it. TLS trust issue resolved for acquisition by using installed certifi CA bundle (certificate verification remained enabled). Real TMDB acquisition completed: 1,400 returned rows, 1,399 unique valid entries. Combined with Phase 1 catalog yields 1,500 unique bundled films: en 298, zh 200, cn 200, ja 200, ko 200, fr 200, es 201, hi 1. Localized titles/original titles/release dates now included. Model and catalog tests passed. Provider enrichment was NOT requested in this batch; only 189 archived titles currently have any provider record. Country and language are distinct. No Douban records added. Live iOS API search remains pending.

Official API references: https://developer.themoviedb.org/reference/discover-movie ; https://developer.themoviedb.org/reference/search-movie ; https://developer.themoviedb.org/docs/faq . Search supports original, translated and alternative titles. `language=zh-CN` localizes output; `with_original_language` chooses content cohorts, not production countries.

Implemented acquisition program: `data-scripts/expand_catalog_v2.py`. Seven language cohorts (Mandarin, Cantonese, English, Japanese, Korean, French, Spanish), default ten pages each (up to 1,400 candidate records before deduplication). No two-region-availability inclusion rule. Optional provider requests. Results and manifest go to new `data/phase2/` files, preserving Phase 1 raw data. Program refuses overwrite and never logs credentials.

Current execution environment has neither TMDB_API_KEY nor TMDB_READ_TOKEN. Real acquisition not run; actual library remains 189. Test fixtures do not constitute fetched catalog expansion. This program prepares batch acquisition, not live iOS search.

Next: configure existing TMDB credential locally; run small acquisition and inspect response, then full batch. Add localized title/year schema and merge providers by source/time; generate updated app bundle; verify catalog counts and matching. For live app search, implement a backend/proxy with server-held credentials and pagination, not a token committed in Swift source. Hosting and credential setup remain pending.
