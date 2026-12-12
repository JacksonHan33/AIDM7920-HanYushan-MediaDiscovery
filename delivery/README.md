# Mood Harbour — submission handoff

This folder holds prepared files for student review. Deadline: **12 December 2026, 14:00 Hong Kong**. The student reports no new requirements; the original instructor brief and Moodle upload fields have not been independently located. File roles below are handoff recommendations, not certified Moodle requirements.

| File | Purpose |
|---|---|
| [Final report](AIDM7920-HanYushan-Phase2-Report.pdf) | Main report candidate: six pages, including real screenshots, research/revision evidence, AI disclosure, self-evaluation and references. Byte-identical to the canonical report under `docs/`. |
| [Supporting evidence](Mood-Harbour-Supporting-Evidence.zip) | Statistics PDF, workbook/codebook/tables, rationale, real screenshots, silent 90-second demo and provenance. Optional attachment if the submission permits supporting files; also preserved in GitHub. |
| [Checksums](SHA256SUMS.txt) / [manifest](submission-manifest.json) | Match the exact report and ZIP selected for delivery. These are verification records, not a submission receipt. |

Public native source: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery . Follow [the reviewer guide](../docs/reviewer-guide.md) for Xcode execution. The supporting ZIP is not an app installer; no installable IPA or TestFlight link is supplied. Historical Phase1 web pages do not run the native app.

Rebuild this folder after changing any included file with `python3 analysis/scripts/package_submission.py`. Do not change the report between GitHub publication and Moodle selection without rebuilding and rechecking hashes.

Before final submission: preview the PDF, verify the actual Moodle fields, select the exact report above and any permitted attachments, complete final submission, then reopen/download the submitted files and retain the receipt. Numbered GitHub Releases and Moodle submission remain pending until actually performed and verified.
