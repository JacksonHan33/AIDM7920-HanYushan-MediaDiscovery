# Native automatic review deployment — local inspection

Scope: local `.github/workflows/` inspection only. No remote workflow dispatch, secret/account inspection, release, deployment, commit or push was performed. The single workflow inspected is copied alongside this note with its source hash in `result.json`.

## Observed route

`mood-harbour-ci.yml` triggers for main pushes, version tags, main pull requests and manual dispatch (lines 3–9). Its sole job runs tests/resource checks, builds a generic-device unsigned Release and uploads logs plus an unsigned `.app` ZIP (lines 18–84). This is automatic build-evidence delivery; no automatic installable native reviewer deployment route is configured.

## Concrete blockers in this workflow

1. Signing is explicitly disabled: `CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM=` (line 63). The resulting device app is not a signed installable reviewer package. An authorized signing/distribution setup must be selected and supplied for a signed device route; this inspection does not establish whether the owner has suitable credentials elsewhere.
2. The command ends in `build`, not an archive/export operation (lines 58–64). No `archive`, `-exportArchive`, export options or IPA export step is configured. Only the unsigned `.app` is zipped (lines 67–69).
3. No TestFlight/App Store Connect, ad-hoc/enterprise distribution, reviewer invitation/install-link or other native preview deployment/upload step appears in any workflow. No signing-key/profile or distribution authentication references appear there. Account eligibility, secrets and Apple approvals were not inspected and must not be described as verified missing.
4. The only upload is `actions/upload-artifact@v4` for `build/ci/`, retained for 30 days (lines 77–84). Actions artifacts are build evidence, not a phone installation service or persistent reviewer deployment URL.
5. Version-tag triggers do not create GitHub Releases: no release-publishing step is present and the workflow token has `contents: read` (lines 11–12). Publishing with that token would require appropriate write authorization plus a publishing step; a GitHub Release alone would still not sign or deploy a native app.

The currently documented native reviewer route remains source checkout plus full Xcode and the reviewer's own authorized Team for physical-device execution. No deployment or hosted-CI success is claimed by the companion local regression experiment. The existing suite is wired into `scripts/ci/run_swift_checks.py` as `film-result-counts`; this run executes that existing test directly in isolation rather than invoking the hosted workflow.

## Inspection commands

From the repository root:

```sh
rg --files --hidden .github/workflows
nl -ba .github/workflows/mood-harbour-ci.yml
rg -n 'film-result|film_result' scripts/ci/run_swift_checks.py
rg -n 'archive|exportArchive|ExportOptions|testflight|TestFlight|app-store|App Store|fastlane|pilot|altool|notary|deploy|deployment|environment:|secrets\.' .github/workflows
```

The keyword search returned exit 1 (no matches), not a runtime deployment failure. Findings above follow the complete workflow content, not the keyword search alone.
