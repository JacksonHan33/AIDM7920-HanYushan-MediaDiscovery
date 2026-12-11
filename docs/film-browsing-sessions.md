# Film browsing sessions

Approved behavior (2026-12-11): a true app background or cold launch starts a new film exploration session. Switching tabs or temporarily becoming inactive does not reset browsing.

`ContentView` changes only the film NavigationStack identity on `.background`. This discards transient search, filter draft, applied type/language/toggles, selected film, navigation and pagination. Other tabs, saved favorites and history remain intact. The next film subtree loads the saved region from `moodharbour.film.region` and a fresh session order. `moodharbour.film.previousBatch` stores only up to five film IDs, to deprioritize the last batch across process restarts.

`FilmBrowsingSession` fixes one shuffled catalog order per session, then applies the existing eligibility filters without reshuffling on rendering. All eligible titles remain available. The first five prefer films outside the last batch; with fewer than ten eligible titles, overlap may be necessary. Explicit title searches keep rating order. “换一批” uses the currently displayed first five as the avoided batch and retains current filters. “再显示5部” extends the same order. The loaded guard prevents a tab-driven task restart from refreshing an existing session.

Verification: new Swift session checks cover clearing temporary filters, retaining region, favorites eligibility, no lost or duplicate films, avoiding the previous first batch, stable rerenders, keeping filters on manual refresh, explicit searches and catalogs of 0–5 films. Existing model/catalog tests also pass. iOS source typecheck is recorded separately; actual tab/background/force-quit behavior still requires phone acceptance.

Visual scope: no theme/color changes in this implementation. The one generated color concept board remains a preview for user review, not a phone screenshot or an applied design.
