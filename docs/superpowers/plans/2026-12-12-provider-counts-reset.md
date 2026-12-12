# Provider counts and region preserving reset

> Implement inline with superpowers:executing-plans; authorized by the student's request to make only these two follow-up changes.

**Goal:** Explain matching catalog versus regional-provider-record counts; keep the viewing region when resetting detailed preferences.

**Design:** In Films, show the matching-title denominator and selected-region positive-record count separately. With provider-only off, show all matching titles including unknowns. With it on, show only matching titles with selected-region records, while retaining the denominator as context. Counts respect all other active filters and favorites, never pagination or hard-coded example numbers. Provider presence is archived evidence, not playback availability.

In the filter sheet, reset genre/language and switch preferences while retaining the current viewing region and title query. Keep changes in the sheet draft until Apply; Cancel/discard does not change active results. Rename the reset button to state region preservation. Stored favorites/history/scene state remain unchanged. Do not change default region, active-filter chips, runtime, ranking, provider data or other feedback items.

**Files:** Models.swift owns `FilmResultSummary(catalog:filter:favorites:)` and `FilmFilter.resetPreferences()`. FilmLibraryView.swift binds the summary and reset operation. Existing Xcode project versions advance to1.0.2(build3), same bundle/signing settings. A separate native contract suite covers counts and draft reset.

- [x] Save an expected RED on the new count/reset contract against baseline925b896.
- [x] Implement the model contract and wire exactly those two UI locations.
- [x] Run the focused contract, full Python/Swift regression suites and source/bundle checks.
- [x] Build the actual iPhone target through Xcode; record genuine version/configuration and any limitations. Do not claim a new hosted CI run or participant retest.
- [x] Review and commit only this follow-up's code/test/version/evidence paths; leave unrelated uncommitted reports intact.
- [x] Provide source location, version check and simple manual retest instructions. No automatic push, public Release or Moodle submission.
