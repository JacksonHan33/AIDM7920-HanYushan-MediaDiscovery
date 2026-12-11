# Native iOS CI and artifact delivery plan

Goal: execute the existing automated checks and a real unsigned Release build on GitHub-hosted macOS; save independently inspectable results and a clearly labeled build artifact.
Architecture: portable scripts under scripts/ci, a checked-in shared Xcode scheme, and a least-privilege GitHub Actions workflow on main pushes, PRs, version tags and manual dispatch. Existing phone app and Phase1 history remain unchanged.

- [ ] Package the existing nine Swift executables as a portable fail-fast runner; save logs and a machine-readable result.
- [ ] Validate bundled catalog/icon/resource packaging and prohibit local personal/signing material in tracked files.
- [ ] Add shared MoodCheck scheme, minimal Python CI dependencies, and macOS15/Xcode26.3 workflow.
- [ ] Run checks locally; validate scheme/YAML; review workflow and artifact labeling.
- [ ] Commit/push only CI files and reviewed non-health capture evidence. Follow actual GitHub execution until final status; investigate failures from logs.
- [ ] Record the observed run URL/commit/result. Do not call an unsigned ZIP an installable release or claim UI tests/clinical evidence.

Runner inventory verified from actions/runner-images images/macos/macos-15-Readme.md on 2026-12-12: /Applications/Xcode_26.3.app, iOS26.2 SDK. The initial generic macos-15 label queued on ARM and failed to acquire capacity; corrected to the official macos-15-intel x64 label. No system modification or Xcode download is required. A missing runner toolchain must fail explicitly rather than lowering the deployment target.
