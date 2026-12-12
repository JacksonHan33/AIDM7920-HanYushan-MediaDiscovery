# Five adult users post use feedback review

The student supplied `User1.docx` and explicitly confirmed in this chat that all five people personally used the App, were18 or older and voluntarily consented. The original User2 description was corrected by the student from17/year2 to18/year3; the original file is retained unchanged locally. This amendment is recorded in `provenance.json`. The student also confirmed that all five used the App during 8–11 December 2026; this is an aggregate window, not individually dated sessions.

The original includes personal household, financial and emotional details. It is not republished. `issues.csv` contains paraphrased product issues labelledP01–P05, without those personal profiles. Coding is an exploratory single-pass qualitative organization by Codex, not independent double coding or a validated demographic analysis.

## What the feedback supports

| Issue | Feedback record | Proposed response, not yet implemented |
|---|---|---|
| Saving a check-in currently requires completing breathing | P01/P02 request an independent recording route | Consider separating check-in and breathing record types; requires migration and persistence checks. |
| Too many steps before starting breathing | P05 requests immediate access | Define a shorter optional entry without inventing or silently recording a stress value. |
| Region and provider information hard to notice | P05 describes opening detail and scrolling to find regional records | Make the selected region and provider-record status visible in results; retain unknown≠unavailable. This preserves the media-discovery core. |
| Small text and reliance on visual breathing prompts | P04 reports readability and eyes-closed difficulty | Review Dynamic Type/layout and optional nonvisual cues; actual implementation and retesting remain pending. |
| Privacy concerns and restrictive mood wording | Several records request access protection or more expressive wording | Separate users' concerns from demonstrated privacy defects; evaluate controls and wording without promising diagnosis or complete offline operation. |
| Scene mode/empty space unclear | P01/P05 request clearer scene controls or explanation | Consider one short instruction and explicit save feedback; preserve the approved artwork. |

Positive comments concern the coastal tone, decorating activities and absence of compulsory streaks. These are individual preferences, not measured retention, clinical outcomes or market validation.

## Evidence still missing

The document contains narrative self-reports and technical/design suggestions, including references to source and recording. The student confirms hands-on use, but no systematic task-by-task attempt, assistance, completion or timing log accompanies it. The overall 8–11 December 2026 use window is student-confirmed; individual session dates, installed build identity are not supplied. A later one-person actual-App qualitative retest on12December2026 for1.0.1(build2) is now recorded separately in`../provider-visibility/retest-review.md`. Therefore no task-success percentage, app effect size, t test or p value is computed from these comments. Missing task outcomes remain unknown rather than failed or successful.

The text's schematic illustrations explain views and suggestions; they are not screenshots proving completed task attempts. Comments about feeling calmer are participant impressions and cannot establish efficacy.

The adult-user feedback now provides a genuine student-confirmed qualitative evidence stream. It does not by itself prove every requirement of the formal pilot, revision/retest or release process has been satisfied. If supplementary records exist, add the actual dates/version/tasks and observed outcomes without reconstructing guessed history.

## Scope decisions

These suggestions are review inputs, not instructions that automatically change approved scope. Keep film discovery as the project's media anchor. Do not immediately remove it because some participants prefer another module. Duration filtering needs reliable runtime data; external-platform playback resumption is not currently an App capability. Do not display invented live-user counts such as47 people. Health/Face ID/widgets are separate development decisions with tests, not quick text edits.

No App code was changed during this review. Earlier placement/music/readability fixes predate the newly supplied feedback; they are not relabelled as revisions caused by these five records. The region/provider visibility change was subsequently authorized, implemented as1.0.1(build2), and qualitatively retested by one returning user; see`../provider-visibility/retest-review.md`. Other suggestions were not automatically implemented.
