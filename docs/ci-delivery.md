# Automated verification and build delivery

Workflow: `.github/workflows/mood-harbour-ci.yml`. Triggers on main pushes, main pull requests, version tags (`v*`), and manual workflow dispatch. It uses a read-only repository token and no Apple signing secrets. The runner is `macos-15-intel` with Xcode26.3 selected explicitly; the runner image documentation was checked before configuration.

The job executes five existing Python catalog/music tests, nine existing native Swift model/resource suites, source asset/catalog/icon checks, then a real unsigned Release build for generic iOS devices. A shared MoodCheck scheme is checked in so the project is buildable from a fresh checkout. The dependency file is intentionally limited to numpy and Pillow; acquisition scripts are not run and no TMDB credentials are required.

Artifacts (30-day retention): per-suite logs, JSON check reports, toolchain/commit identifiers, xcodebuild log, result bundle and, on successful build, a `MoodHarbour-unsigned-<commit>.zip`. Download them from the workflow run's **Artifacts** section. Artifact upload runs even when a check fails, so logs remain available; a failed run is not a successful delivery.

This is continuous integration plus delivery of a reproducible build artifact. It does not deploy to App Store/TestFlight, sign an installable IPA, or create numbered GitHub Releases. Those require separate delivery decisions later in the submission plan. No private device capture or Health record is included in the workflow artifact path.

Local checks from repository root (macOS, full Xcode selected):

```sh
python3 -m pip install -r scripts/ci/requirements.txt
python3 -m unittest discover -s tests -p 'test_*.py' -v
python3 scripts/ci/run_swift_checks.py
python3 scripts/ci/check_assets.py
```

Outputs go to ignored `build/ci/`. Automated checks exercise models, timing, filters, persistence, layout constraints, actual artwork support points and audio files. They do not automate the phone UI or establish health effects. Existing Xcode actor-isolation/Text deprecation warnings are retained; they are not hidden with compiler flags.

Actual hosted execution results are recorded in `evaluation/ci-attempts.json`; see the verified successful run below.

## First hosted attempt and runner correction

Run48825445563 did not acquire an ARM hosted runner; GitHub cancelled the job after repeated attempts, with no test steps executed. Its annotation states “The job was not acquired by Runner of type hosted even after multiple attempts” and cites ARM capacity constraints. The official runner-images README maps `macos-15` to ARM and `macos-15-intel` to x64, so the workflow now uses the explicit Intel label matching the verified software inventory. This infrastructure failure is retained as evidence, not reported as a test pass.

## Verified successful hosted run

- Run: [48829872329](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48829872329), for source/workflow commit `f525d007eff521eaa64d8cd2957faa9d8c1f6b15`.
- Xcode26.3 on `macos-15-intel`: five Python tests and all nine Swift suites passed. Catalog/icon/resource checks passed (1,500 films,15 resource files).
- Actual unsigned Release build log contains `BUILD SUCCEEDED` at2026-12-12 00:58:47 Hong Kong. The built bundle passed packaging validation.
- Artifact16546864587 finalized and uploaded successfully:45,347,979 bytes. Open the run's **Artifacts** section to download the build evidence ZIP. Retention expires2027-01-10T16:58:52Z; retain any required submission copy before expiration.
- Report-only follow-up commits may use `[skip ci]`; no app/workflow/test changes are made by those documentation commits. The successful run above identifies the exact verified build revision.

## Latest analysis revision also verified

Run[48927655599](https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48927655599) passed for sourceaf372b7e8ae78e1a71b6d358b6e1569b96d411be. The new catalog-audit rules bring Python tests to9; all9Swift suites, asset checks, unsignedRelease build and packaging/upload also succeeded. Artifact16596826676 is45,347,930bytes and expires2027-01-11T03:59:06Z. Its SHA256 digest is8199c0100d9257bf3fcb4e7ec307af33618bc0dde8770647e3f91d16c795b606. The older5-test run remains a historical verification record.
