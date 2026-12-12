# 1.0.1 build2 returning user review

Source: student-supplied `V0.2.docx`, describing a 12 December 2026 retest by the original issue-raising user. The student explicitly confirms real-App use of 1.0.1(build2). This is **one returning participant**, not five new tests and not a sixth independent participant. No original P01–P05 ID is guessed. Original document remains local and unchanged; hash and provenance are in `retest-review.json`.

## What the user reports

- Selected region is now easier to see on the list's first screen.
- The user did not interpret the wording as a guarantee of current playback.
- Preference/platform sections and original-language wording were positively noted; these also existed before this specific revision, so they are not all credited to 1.0.1.
- The overall outcome is **partial improvement**: visibility improved in the user's judgment, while accurate decision-making is still hindered by ambiguous counts, hidden active filters and repetitive caveats.

These are qualitative participant judgments. No timed speed improvement, unassisted task-success percentage, causal effect, retention or clinical benefit is inferred. One positive or negative comment does not establish a population result.

## Technical reconciliation before any further change

| Feedback point | Current evidence | Interpretation / next candidate |
|---|---|---|
| Region is more prominent | Native source has a standalone region menu and selected-region card status | Supports the intended visibility revision, subject to the user's qualitative report. |
| 1,500 remains visible when switching region | With provider-only off, the query intentionally includes matching catalog titles even if they lack regional provider records | The number is not a false database count; its label invites an availability interpretation. Prefer separate matching-title and selected-region record counts. |
| Suggested US 312 records | Frozen catalog actually has US 188, HK 168, GB 188, JP 164, CN 0 out of 1,500 titles, before other filters | 312 is an illustrative suggestion, not collected data. Never insert it into results or UI. |
| HK default versus US display | New-user default is HK; saved viewing-region preference can legitimately be US | This is a selected viewing region, not claimed geolocation. A clearer first-use choice or wording can be considered without overwriting an existing user's choice. |
| Region counted inside detailed-filter count |`activeFilterCount` includes`region != HK` while region is now a separate control | The summary can be clarified; active filters should be understandable without opening the sheet. |
| Reset silently returns region to HK | Current reset reconstructs`FilmFilter()` and restores only the query | Source-confirmed behavior. A bounded follow-up could preserve viewing region while resetting other preferences. |
| Caveats feel repetitive | Multiple list/filter/detail/source caveats exist | Keep truthful unknown/historical semantics, but make the next action clearer; do not remove all source caveats or imply current playback. |
| Tab bar obscures card | The supplied DOCX contains this report but no embedded screenshot | Keep as reported; reproduce on the actual device/text-size/orientation before declaring the exact layout cause or a fix. |
| Duration and resume capability absent | Runtime is not in the current film model; this App links out rather than streaming films itself | New capability/data scope, not part of the completed visibility revision. Do not promise external-player resumption. |

The document also contains pasted interface artefacts such as“Add to conversation/Zoom/Download”; they are not treated as controls in Mood Harbour.

## Evidence chain now available

1. Original five adult users' qualitative feedback, with student-confirmed use during 8–11 December 2026.
2. P05's region/provider discoverability concern motivated the bounded revision; the returning writer is described as the issue raiser but is not independently mapped to P05.
3. Local source commit`925b8967384ba0e20035ffaba4d0b52bc6020495`, app 1.0.1(build2): region menu, card record status/names and earlier detail provider section.
4. Saved local 9 Python/10 Swift checks, source/bundle verification and successful native Xcode Debug build. Earlier hosted CI belongs to`af372b7`, not automatically to this revision; shell Release/certificate limitations remain documented.
5. One returning user retested the actual App on 12 December and supplied mixed feedback. This establishes a documented revision-and-qualitative-retest iteration; it does not resolve all task-record, deployment, restoration or release requirements.

## Recommended bounded follow-up

First consider clarifying two counts and preserving viewing region on reset. With no other filters, an honest label could read“匹配片库1,500部，其中美国有片源记录188部”; with provider-only enabled, show the actual matching regional-record count. Counts must derive from current filters and data, never fixed example numbers. This is a proposal only: no App code was changed while reviewing this document.
