# Product evidence register — 2026-11-18

## What is already available
Phase 1 surveyed media discovery, not efficacy of a multi-module wellbeing app. Reuse paired transparency results as exploratory interface-design evidence with the original sample/limitations. Preserve the original results and tag. `analysis/scripts/phase2_catalog.py` produces a descriptive audit of the actual archived catalog, with title/region denominators. It cannot estimate market share or profitability.

## Verified external sources
1. Balban et al. (2023), Brief structured respiration practices enhance mood and reduce physiological arousal. Cell Reports Medicine, 4, 100895. https://doi.org/10.1016/j.xcrm.2022.100895 ; open full text https://pmc.ncbi.nlm.nih.gov/articles/PMC9873947/ . Randomized month-long study of daily 5-minute breathing conditions and mindfulness. Supports testing brief breathing activities; our 4s/6s timer is NOT the studied cyclic-sighing protocol. Published p values are the authors' results, not ours.
2. Hongn et al. (2025), Wearable Device Dataset from Induced Stress and Structured Exercise Sessions, v1.0.1. https://physionet.org/content/wearable-device-dataset/1.0.1/ ; DOI https://doi.org/10.13026/he0v-tf17 . Source describes 36 stress-session participants aged 18–30 and Empatica E4 recordings; baseline/stressor/rest segments and self-report stress. Public source located; files NOT downloaded or analyzed yet. Check license, signal quality, timestamps and annotations before acquisition. Hardware and protocol differ from Apple Watch daily HRV.
3. WESAD original institution landing page: https://ubi29.informatik.uni-siegen.de/usi/data_wesad.html . Candidate only; license and acquisition pending. Do not train on it until permitted use and contents are checked.

## Next reproducible analysis
- Unit: participant, with repeated condition summaries; physiological windows are not independent participants.
- Primary question: within participants, do stressor vs baseline self-report and physiological summaries differ?
- Define segment labels and artifact rules BEFORE running comparisons. Aggregate per person per condition.
- Report eligible/retrieved/excluded/analyzed subjects, missing signals, duration, and device units.
- Paired mean difference with 95% CI and paired t test if assumptions fit; Wilcoxon sensitivity, paired effect size; correct multiple endpoints (Holm). Report non-significant results as well.
- Exploratory Spearman association between within-person physiological change and self-report change. No universal HRV stress threshold; Apple Health SDNN must not be equated with RMSSD or raw E4 pulse variability.
- Evidence on brief games and user demand/profitability remains to be acquired. No fabricated reviews, interviews, agreement measures or efficacy claims.

## Release and evaluation
Small actual-use pilot must assess task completion, errors, comfort and usefulness. Any before/after stress scores are exploratory, uncontrolled observations. Commercial viability additionally requires cost, willingness-to-pay and retention evidence; existing data do not establish profitability.
