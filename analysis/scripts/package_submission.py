"""Create a reviewable, privacy-minimized handoff from already verified outputs."""
from pathlib import Path
import hashlib
import json
import shutil
import zipfile

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'delivery'
OUT.mkdir(exist_ok=True)
REPORT = 'AIDM7920-HanYushan-Phase2-Report.pdf'
shutil.copyfile(ROOT / 'docs' / REPORT, OUT / REPORT)

files = set()
for base in ['analysis/phase2_catalog', 'evaluation/media/screenshots']:
    for p in (ROOT / base).rglob('*'):
        if p.is_file() and not p.name.endswith('.inspect.ndjson'):
            files.add(p)
for name in [
    'docs/Phase2-report.md', 'docs/reviewer-guide.md',
    'docs/final/ai-use-and-self-evaluation.md',
    'docs/final/response-to-feedback.md', 'docs/final/release-notes.md',
    'docs/phase2-evidence-to-features.md',
    'docs/phase2-literature-verification.md', 'docs/ci-delivery.md',
    'evaluation/acceptance-2026-12-11.md',
    'evaluation/media/Mood-Harbour-Demo.mp4',
    'evaluation/media/README.md', 'evaluation/media/demo-manifest.json',
    'evaluation/media/screenshots-manifest.json',
    'analysis/scripts/audit_current_catalog.py',
    'analysis/scripts/build_phase2_codebook.py',
    'analysis/scripts/audit_phase1_reuse.py',
    'analysis/scripts/plot_current_catalog.py',
    'analysis/scripts/render_catalog_report.py',
    'analysis/scripts/build_catalog_workbook.mjs',
    'analysis/scripts/render_final_report.py',
    'analysis/scripts/package_submission.py',
]:
    p = ROOT / name
    if not p.is_file():
        raise FileNotFoundError(p)
    files.add(p)

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

bundle = OUT / 'Mood-Harbour-Supporting-Evidence.zip'
with zipfile.ZipFile(bundle, 'w', zipfile.ZIP_DEFLATED) as z:
    for p in sorted(files):
        z.write(p, str(p.relative_to(ROOT)))
    z.writestr('BUNDLE-README.txt',
        'Supporting evidence for AIDM7920 Mood Harbour.\n'
        'Final report is supplied separately with matching canonical PDF bytes.\n'
        'Native source and executable build instructions are in the GitHub repository.\n'
        'This ZIP is not an installable app. Demo is silent and privacy-minimized.\n'
        'No personal raw captures, signing credentials or source-paper full texts are included.\n'
        'Numbered Releases and Moodle submission are separate pending actions.\n')
    z.writestr('BUNDLE-SHA256SUMS.txt', '\n'.join(
        f'{sha(p)}  {p.relative_to(ROOT)}' for p in sorted(files)) + '\n')

manifest = {
    'course': 'AIDM7920', 'student': 'Han Yushan',
    'deadline_hong_kong': '2026-12-12T14:00:00+08:00',
    'status': 'Prepared for student review; not a Release or Moodle receipt',
    'verified_native_source_commit': 'af372b7e8ae78e1a71b6d358b6e1569b96d411be',
    'verified_ci_run': 48927655599,
    'canonical_report': 'docs/' + REPORT,
    'canonical_report_sha256': sha(ROOT / 'docs' / REPORT),
    'files': [{'name': p.name, 'bytes': p.stat().st_size, 'sha256': sha(p),
               'role': 'Main report candidate' if p.name == REPORT else 'Supporting evidence; upload if accepted by Moodle'}
              for p in [OUT / REPORT, bundle]],
    'not_claimed': ['Teacher upload-field requirements independently verified',
                    'GitHub Releases published', 'Moodle final submission received'],
}
assert sha(OUT / REPORT) == sha(ROOT / 'docs' / REPORT)
(OUT / 'submission-manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
(OUT / 'SHA256SUMS.txt').write_text('\n'.join(
    f"{entry['sha256']}  {entry['name']}" for entry in manifest['files']) + '\n')
with zipfile.ZipFile(bundle) as z:
    assert z.testzip() is None
    assert not any('/raw/' in n for n in z.namelist())
print(json.dumps({'report': manifest['files'][0], 'supporting_zip': manifest['files'][1],
                  'bundle_members': len(files), 'matching_report': True}, indent=2))
