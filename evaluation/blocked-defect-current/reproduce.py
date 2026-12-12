#!/usr/bin/env python3
"""Local product-defect regression experiment; never modifies repository inputs."""
import argparse
import datetime
import difflib
import hashlib
import json
import os
from pathlib import Path
import resource
import shlex
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--repo', type=Path, required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()
repo, output = args.repo.resolve(), args.output.resolve()
output.mkdir(parents=True, exist_ok=True)
def digest(data):
    return hashlib.sha256(data).hexdigest()
def sha(path):
    return digest(path.read_bytes())
model_path = repo / 'product/ios/MoodCheck/Models.swift'
test_path = repo / 'tests/swift/film_result_counts_checks.swift'
workflow_paths = sorted((repo / '.github/workflows').glob('*'))
inputs = [model_path, test_path] + [p for p in workflow_paths if p.is_file()]
before = {str(p.relative_to(repo)): sha(p) for p in inputs}
original = model_path.read_bytes()
test = test_path.read_bytes()
original_text = original.decode()
assert original_text.count('        let savedRegion = region\n') == 1
assert original_text.count('        region = savedRegion\n') == 1
mutated_text = original_text.replace('        let savedRegion = region\n', '', 1).replace('        region = savedRegion\n', '', 1)
mutated = mutated_text.encode()
(output / 'Models.original.swift').write_bytes(original)
(output / 'Models.regression.swift').write_bytes(mutated)
(output / 'film_result_counts_checks.swift').write_bytes(test)
(output / 'mutation.patch').write_text(''.join(difflib.unified_diff(original_text.splitlines(True), mutated_text.splitlines(True), fromfile='original/Models.swift', tofile='regression/Models.swift')))
records = []
def run(label, command, cwd):
    started = datetime.datetime.now(datetime.timezone.utc).isoformat()
    env = os.environ.copy()
    env['SWIFT_BACKTRACE'] = 'enable=no'
    result = subprocess.run(command, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    (output / (label + '.stdout.txt')).write_bytes(result.stdout)
    (output / (label + '.stderr.txt')).write_bytes(result.stderr)
    record = {'step': label, 'command': command, 'shell_display': shlex.join(command), 'cwd': str(cwd), 'started_utc': started, 'finished_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'exit_code': result.returncode, 'signal': -result.returncode if result.returncode < 0 else None, 'stdout': label + '.stdout.txt', 'stderr': label + '.stderr.txt'}
    records.append(record)
    (output / 'commands.json').write_text(json.dumps(records, indent=2) + '\n')
    print(label, 'exit', result.returncode, flush=True)
    return result
resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
with tempfile.TemporaryDirectory(prefix='mood-harbour-reset-regression-', dir='/private/tmp') as temporary:
    isolated = Path(temporary)
    model = isolated / 'Models.swift'
    main = isolated / 'main.swift'
    binary = isolated / 'film-result-counts-checks'
    main.write_bytes(test)
    model.write_bytes(mutated)
    compiler = ['xcrun', '--sdk', 'macosx', 'swiftc', '-module-cache-path', str(isolated / 'module-cache'), str(model), str(main), '-o', str(binary)]
    toolchain = run('toolchain', ['xcrun', '--sdk', 'macosx', 'swiftc', '--version'], isolated)
    assert toolchain.returncode == 0
    compile_bad = run('regression-compile', compiler, isolated)
    assert compile_bad.returncode == 0, 'Mutation must compile to prove a product assertion failure'
    failing = run('regression-test', [str(binary)], isolated)
    assert failing.returncode != 0
    assert b'reset preserves viewing region and title query' in failing.stderr, failing.stderr.decode(errors='replace')
    # Restore the exact original source bytes inside the isolated directory only.
    model.write_bytes(original)
    assert sha(model) == digest(original)
    compile_good = run('restored-compile', compiler, isolated)
    assert compile_good.returncode == 0
    passing = run('restored-test', [str(binary)], isolated)
    assert passing.returncode == 0
    assert b'PASS: catalog/regional/visible counts' in passing.stdout
    assert sha(main) == digest(test)
    isolation = {'temporary_directory': str(isolated), 'original_sha256': digest(original), 'regression_sha256': digest(mutated), 'restored_sha256': sha(model), 'test_sha256': digest(test), 'copied_test_unchanged': True, 'temporary_directory_cleaned_on_exit': True}
after = {str(p.relative_to(repo)): sha(p) for p in inputs}
assert before == after, 'Shared input changed during run; investigate concurrent edits'
report = {'kind': 'local product-defect run; not hosted CI', 'created_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'repository': str(repo), 'scope': 'Existing deterministic Swift model test only; no participant or phone UI tests', 'hypothesis': 'Removing region preservation from FilmFilter.resetPreferences resets US to default HK and the existing reset assertion detects it.', 'mutation': 'Remove savedRegion capture and region restoration; retain query restoration and every other production/test line.', 'regression_test_exit_code': failing.returncode, 'regression_failure_assertion': 'reset preserves viewing region and title query', 'restored_test_exit_code': passing.returncode, 'isolation': isolation, 'shared_inputs_before': before, 'shared_inputs_after': after, 'shared_inputs_unchanged': before == after, 'workflow_files': [str(p.relative_to(repo)) for p in workflow_paths if p.is_file()]}
(output / 'result.json').write_text(json.dumps(report, indent=2) + '\n')
for p in workflow_paths:
    if p.is_file():
        (output / ('workflow-' + p.name + '.txt')).write_bytes(p.read_bytes())
(output / 'SHA256SUMS.txt').write_text(''.join(f'{sha(p)}  {p.name}\n' for p in sorted(output.iterdir()) if p.is_file() and p.name != 'SHA256SUMS.txt'))
print('PASS: injected product regression failed at the expected assertion; exact source restoration passed; shared inputs unchanged.', flush=True)
