# Local product-defect run — reset region preservation

This is a controlled local production-code regression experiment, **not hosted CI**, a phone UI test or participant evaluation. The existing shared app/test sources were read but not edited. No commit, push or network mutation was performed.

## Result

| Step | Exit code | Observation |
|---|---:|---|
| Compile injected production regression | 0 | Valid Swift product code, not a compile-error simulation |
| Execute unchanged existing test against regression | -4 (signal 4 / SIGILL) | Fatal assertion: `reset preserves viewing region and title query` |
| Restore exact original model bytes and compile | 0 | Original source restored in the isolated copy |
| Execute the same unchanged test after restoration | 0 | PASS for counts, filters and region/query-preserving reset |

Mutation: remove only `let savedRegion = region` and `region = savedRegion` from `FilmFilter.resetPreferences()`. Reset then defaults the selected US region to HK while retaining query behavior. The existing test catches that real product-state regression. See `mutation.patch`, original/regressed source snapshots and unmodified `film_result_counts_checks.swift`.

`result.json` records original/regressed/restored SHA-256 values, shared-input hashes before/after and the temporary isolation directory. `commands.json` records exact compilation/execution commands, timestamps, stdout/stderr paths and exit codes. The isolated directory was automatically removed after the experiment; snapshots remain here. Both compilation stderr files are empty. `regression-test.stderr.txt` contains the exact fatal assertion; `restored-test.stdout.txt` contains the passing result.

## Storage and reproduction

Intended repository destination: `evaluation/blocked-defect-current/`. Creating that directory was denied by the filesystem sandbox (`mkdir: .../evaluation/blocked-defect-current: Operation not permitted`, exit 1). These files therefore use the user-authorized fallback `blocked-defect-staging/`. They have not been copied into the repository or published.

Run on a Mac with the selected Xcode/macOS Swift SDK, using an allowed output folder:

```sh
python3 /Users/apple/Documents/Codex/2026-10-11/ni-k/blocked-defect-staging/reproduce.py \
  --repo /Users/apple/Documents/AIDM7920-HanYushan-MediaDiscovery \
  --output /Users/apple/Documents/Codex/2026-10-11/ni-k/blocked-defect-staging
```

The script makes an isolated `/private/tmp/` copy of the model and test, disables core dumps, removes region preservation only there, compiles and captures the expected failing assertion, restores the original bytes and recompiles/reruns. It verifies shared model/test/workflow hashes did not change. It writes only its output folder and the disposable temporary directory.

## Automatic native review deployment

See `workflow-review.md`, the copied workflow and `workflow-inspection.json` with actual command outputs/exit codes. The existing workflow automatically tests/builds and uploads unsigned evidence. It has no automatic installable native reviewer deployment: signing is explicitly disabled, there is no archive/IPA export or distribution upload/invitation step, and Actions artifact retention is 30 days. Version-tag triggers do not create GitHub Releases; the token is read-only and no release-publishing step is configured. External account/secret availability was not inspected. None of these gaps was changed by this experiment.
