# Phase 2 literature verification

Verified 12 December 2026. Scope: evidence for native Mood Harbour design and evaluation. This is a source-verification record, not evidence that the app is clinically effective. No participant or Health records were accessed. Phase 1 files and application code were not changed.

The machine-readable source of record is `analysis/phase2_catalog/sources/references.json`: a top-level array with the requested ten fields per entry, plus reference type, verification date, and primary URLs. Null year/DOI values identify undated technical documentation rather than invented bibliographic metadata. Supplied Crossref snapshots were read locally; no new Crossref requests were made. Network retrieval used system `/usr/bin/curl` with TLS verification enabled. Access failures below describe this run, not permanent unavailability.

| Reference ID | Actual evidence read | Allowed use and boundary |
| --- | --- | --- |
| `pu_chen_hu_2011` | Crossref metadata only; ACM HTTP 403 | Verified identity of the user-centric evaluation framework. Specific explanation effects, questionnaire items and validated evaluation dimensions were not verified. Treat these as proposed evaluation topics pending primary-text review. |
| `gomez_uribe_hunt_2015` | Publisher-deposited abstract in Crossref; direct ACM HTTP 403 | Supports distinguishing offline experimentation from online A/B evaluation of retention/engagement in Netflix. Does not validate Mood Harbour ranking or wellness efficacy. Online year 2015; print date 2016. No earnings/subscriber data extracted. |
| `adomavicius_tuzhilin_2005` | Crossref metadata only; IEEE HTTP 202 with empty body | Verified survey identity. Detailed taxonomy, context-aware extensions and algorithm performance were not checked against primary text and must not be reported as verified findings. |
| `balban_2023` | Primary PMC9873947 full-text JATS XML: metadata, Summary, Results, Figure 1, STAR Methods, study limitations | Daily five-minute protocols over 28 days; cyclic sighing improved positive affect and reduced respiratory rate relative to mindfulness meditation. No significant HRV/resting-heart-rate changes. Does not establish an immediate effect of an app exercise. |
| `ryan_rigby_przybylski_2006` | Springer publisher abstract, HTTP 200, matched to Crossref | Supports game-context associations between perceived autonomy/competence and enjoyment/preferences; relatedness also appears in the multiplayer survey. App choice and feedback are theory-informed hypotheses, not proven wellness interventions. |
| `scheibehenne_greifeneder_todd_2010` | Crossref metadata only; publisher HTTP 403; author-hosted PDF reachable but readable text not extracted | Five items per page is a product/layout heuristic. No optimal count is established. The requested heterogeneous-effects interpretation remains independently unverified in this bounded run; do not present this entry as primary-text confirmation of it. |
| `apple_healthkit_authorization` | Official Apple DocC primary content, HTTP 200 | Per-type authorization, usage descriptions, availability checks and privacy constraints on inferring read access. Technical guidance only. |
| `wcag_2_2` | Official W3C text, HTTP 200; SC 2.2.1, 2.2.2, 2.3.3, 2.5.8 | Accessibility design reference with stated levels/conditions; neither a native iOS compliance certificate nor efficacy evidence. |

## Balban: scope that must survive report summarization

[Primary full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC9873947/) identifies 108 enrolled adults and four conditions: cyclic sighing, box breathing, cyclic hyperventilation with retention, and mindfulness meditation. The strongest specific comparison here is cyclic sighing versus meditation for positive affect and respiratory rate. Do not generalize the result to every breathing pattern or to an arbitrary short relaxation timer.

The study measured WHOOP HRV as RMSSD, with summaries obtained during deep sleep. It found no significant HRV or resting-heart-rate changes. This does not validate HealthKit SDNN as an interchangeable endpoint or prove that breathing immediately raises SDNN. A dedicated official Apple SDNN definition record is not included: although its documentation endpoint was requested, its substantive definition was not retained as independently verified evidence in this handoff.

The authors describe an exploratory, retrospectively registered study; small individual groups; remote adherence constraints; four-week duration; and no additional follow-up. Those limits preclude a clinical treatment claim or a claim that Mood Harbour itself has demonstrated efficacy. The publication year is 2023 despite 2022 appearing in the DOI and copyright.

## Implementation and evaluation boundaries

- Explain native catalog rules as the app's documented rules. Do not imply that literature validates its particular weights, mood mapping or ranking accuracy.
- Treat explanations, perceived usefulness, autonomy and competence as proposed evaluation constructs unless the adopted instrument and exact source text are separately verified.
- State five recommendations per page as a design choice to evaluate. Do not describe it as an empirically optimal count or assume a universal choice-overload effect.
- Use HealthKit documentation to support API behavior and consent handling. Empty sample results cannot establish read denial or absence of health history. No HealthKit authorization or data query was performed during this task.
- WCAG SC 2.3.3 is AAA and concerns interaction-triggered motion. SC 2.5.8 is AA and uses CSS pixels with exceptions; it does not specify 44 iOS points. SC 2.2.2's automatic-motion condition includes duration greater than five seconds and parallel presentation; do not apply it indiscriminately to the short cold-launch sequence.

## Exclusions and audit notes

Kaplan 1995 was optional and is omitted: Crossref metadata was available, but the publisher returned HTTP 403 and no primary abstract/text was verified. No restoration benefit is attributed to the app's coastal imagery on this basis.

The unverified Bauer/Schedl cross-platform 2019 title is excluded. Netflix earnings subscriber figures are excluded because none were extracted. No full paper or copied abstract is reproduced in the deliverables; all claim summaries are paraphrases.

Local provenance: `/tmp/moodharbour-evidence-sources/{pu2011,netflix2015,survey2005,breathing2023,sdt2006,choice2010}.json` and `breathing-fulltext.xml`. Existing snapshots were read, not rewritten. The JSON contains direct primary links where substantive primary content was read or an author-hosted candidate was identified. A reachable PDF alone was not promoted to verified text.

## Parent verification update

The author-hosted choice-overload PDF was subsequently downloaded and its first-page abstract/opening text extracted with pypdf. It reports63 conditions,50 experiments,N=5,036, a mean effect size virtually zero and considerable between-study variance. Exactly five options remains an app heuristic, not a demonstrated optimum. This supersedes the earlier metadata-only status for this one entry.

The official Apple heartRateVariabilitySDNN DocC JSON was also read: SDNN is the standard deviation of normal RR intervals, typically measured in milliseconds, with automatic Apple Watch samples. It is distinct from the RMSSD metric in Balban etal. These updates are reflected in sources/references.json; no clinical inference is added.
