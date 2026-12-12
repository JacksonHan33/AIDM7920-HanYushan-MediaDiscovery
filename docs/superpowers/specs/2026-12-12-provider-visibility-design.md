# Region and provider visibility

Authorization: the student requested implementing the previously proposed region/provider-visibility revision, then receiving a new version for actual retesting. This is the change requested by feedback P05, not evidence that the revision already improved usability.

Current issue: the selected region is small text in the detailed-filter control. Film rows omit provider records; the full platform section follows the synopsis in the detail sheet. Users can miss the region and make unnecessary detail visits.

Chosen approach: retain the approved coastal light design and current catalog. Add a standalone, plainly labelled current-region control above the results, with direct region selection. Each result row shows that same region, an explicit positive/unknown provider-record state and the recorded platform names where present. Put the platform section before the synopsis in details. Keep the warning that missing records do not prove unavailability and positive historical records do not guarantee current playback.

Alternatives considered: merely enlarging the existing region text still leaves platforms hidden; changing ranking or acquiring live data would not be a bounded visibility fix. No data acquisition or ranking change is authorized by this revision.

Switching region retains query, genre, language, favorite and other filter choices; resets pagination to five; immediately updates row/detail context and persists the region. Missing/empty/whitespace provider arrays count as unknown; provider presence in another region or a watch link alone does not establish records in the selected region.

Build version:1.0.1(2), same bundle identifier and signing configuration. Preserve saved favorites, viewing region and activity/scene data. No deletion or destructive storage migration. No new medical or efficacy claim, no live availability promise, no claim of a completed participant retest or published GitHub Release.

Verification: contract checks for selected-region status, neutral missing-data wording and cross-region/filter consistency, plus existing regression suites and a real unsigned iOS build. Provide a version-labelled human retest checklist. System sandbox prevented external worktree creation; edit only the relevant paths in the existing checkout, preserving the student's unrelated uncommitted report files.
