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

Observed GitHub run results will be recorded only after the workflow actually executes.

## First hosted attempt and runner correction

Run48825445563 did not acquire an ARM hosted runner; GitHub cancelled the job after repeated attempts, with no test steps executed. Its annotation states “The job was not acquired by Runner of type hosted even after multiple attempts” and cites ARM capacity constraints. The official runner-images README maps `macos-15` to ARM and `macos-15-intel` to x64, so the workflow now uses the explicit Intel label matching the verified software inventory. This infrastructure failure is retained as evidence, not reported as a test pass.
