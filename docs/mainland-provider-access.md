# Mainland provider access investigation — 2026-11-19

Goal: extend actual title coverage and verified official program links. An indexed page is evidence of a page, not authorization to bulk reproduce its catalog or proof of full playback/territorial rights. No video streams, account cookies, or DRM data collected.

| Provider | Official source checked | Finding / acquisition route | Status |
|---|---|---|---|
| iQIYI | https://dev.tv.iqiyi.com/faq/Mediadata/ ; https://creator-open.iqiyi.com/api-reference | Media-data FAQ describes channel permission and authorization; creator APIs concern creator uploads, not blanket licensed-film catalog rights. Ask channel program for access/scope. | Search-index evidence located; FAQ direct retrieval timed out. No authorized catalog feed obtained. |
| Youku | https://developer.alibaba.com/docs/api.htm?apiId=37427 | `youku.tvspeech.video.search` officially documented, AppKey and signature required. “No authorization” label refers to end-user session parameter, not absence of app permission or redistribution conditions. Confirm app eligibility, TV vs mobile scope, cache/display rights. | Documentation opened; no AppKey or entitlement provisioned. |
| bilibili | https://open.bilibili.com/doc/ ; https://open.bilibili.com/agreement/developer-service | Creator/open platform documentation does not establish general licensed-film catalog search access. Request scope if available; distinguish licensed episodes from UGC/trailers. | No general authorized catalog API confirmed. |
| Tencent Video | https://rule.tencent.com/rule/399ab3d0-4989-4f34-9d7b-99c579b4cbdf | Official terms restrict unauthorized automated access. Tencent Cloud VOD hosting is not a Tencent Video licensed-film catalog. Seek content partnership permission. | No suitable general catalog API confirmed. |

## Official page candidates for manual verification
- Zootopia original: https://www.bilibili.com/bangumi/play/ep777105
- Zootopia Chinese dub: https://www.bilibili.com/bangumi/play/ep777135
Both appeared as film pages in search results; NOT yet checked for current full playback, fees, territorial conditions or metadata reuse permission. Do not import as confirmed availability. Sequel PV results are trailers and must be excluded.

## Terms and next acquisition steps
- iQIYI terms: https://www.iqiyi.com/user/register/protocol.html
- Youku terms: https://mapp.youku.com/service/useragreement
- Use issued credentials only within actual granted scope, keeping secrets outside app bundle/repository.
- If no feed permission is obtained, maintain a small manually verified official-link registry, with title/year matching, full-film vs trailer classification, evidence URL, observed time, and verification method. Verify permitted reuse before redistribution; public visibility alone is insufficient permission.
- Preserve original Phase 1 archive. Separate new observations from old TMDB/JustWatch records and preserve provenance.
- A new coverage analysis must report records per provider/language and verified title matches, not count search links as available films.

No mainland provider records were added to the app by this investigation. Coverage work remains pending access or manual verification. Do not invent provider mappings to make the region filter look complete.
