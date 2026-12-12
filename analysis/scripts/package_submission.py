"""Create a reviewable, privacy-minimized handoff from already verified outputs."""
from pathlib import Path
import hashlib
import json
import shutil
import zipfile

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'delivery'
OUT.mkdir(exist_ok=True)
REPORT = 'AIDM7920-HanYushan-Phase2-Moodle-Report.pdf'
CANONICAL = ROOT / 'docs/moodle' / REPORT
shutil.copyfile(CANONICAL, OUT / REPORT)

files = set()
for base in ['analysis/phase2_catalog', 'evaluation/media/screenshots', 'evaluation/pilot-kit', 'evaluation/pilot-review', 'evaluation/provider-visibility', 'docs/skills-archive', 'evaluation/blocked-defect-current', 'evaluation/review-deployment', 'docs/presentation/english-final', 'evaluation/restoration-final']:
    for p in (ROOT / base).rglob('*'):
        if p.is_file() and not p.name.endswith('.inspect.ndjson'):
            files.add(p)
for name in [
    'docs/Phase2-report.md', 'docs/reviewer-guide.md',
    'docs/provider-visibility-retest.md',
    'docs/final/delivery-closeout.md',
    'docs/final/v0.1-working-notes.md', 'docs/final/v0.2-submission-notes.md',
    'docs/presentation/README.md',
    'delivery/release-plan.json',
    '.github/workflows/final-releases.yml', 'scripts/ci/publish_final_releases.py',
    'evaluation/pilot-review/task-evidence-reconstruction.csv',
    'docs/moodle/Phase2-Moodle-Report.md',
    'docs/final/assignment-requirements-audit.md',
    'analysis/scripts/render_moodle_report.py',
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
        'See the numbered Release publication receipt; Moodle submission remains a separate student action.\n')
    z.writestr('BUNDLE-SHA256SUMS.txt', '\n'.join(
        f'{sha(p)}  {p.relative_to(ROOT)}' for p in sorted(files)) + '\n')

manifest = {
    'course': 'AIDM7920', 'student': 'Han Yushan',
    'deadline_hong_kong': '2026-12-12T14:00:00+08:00',
    'status': 'Final release handoff; actual publication/download status is recorded in evaluation/releases/',
    'verified_native_source_commit': 'af372b7e8ae78e1a71b6d358b6e1569b96d411be',
    'user_retested_source_commit': '925b8967384ba0e20035ffaba4d0b52bc6020495',
    'native_candidate_version': '1.0.1(2)',
    'user_retested_source_hosted_ci_verified': False,
    'submission_release_tag': 'v0.2-submission',
    'submission_app_source_commit': '541de2bcd184a130bcfb13c2b11e5b6b5df608fa',
    'working_release_tag': 'v0.1-working',
    'working_app_source_commit': 'af372b7e8ae78e1a71b6d358b6e1569b96d411be',
    'earlier_version_restoration_run': 48961797193,
    'returning_user_retest_feedback_records': 1,
    'user_retested_app_source': '925b8967384ba0e20035ffaba4d0b52bc6020495',
    'maintenance_app_source_not_user_retested': '541de2bcd184a130bcfb13c2b11e5b6b5df608fa',
    'additional_participant_rounds_scheduled': False,
    'hosted_product_defect_blocked_run': 48958266140,
    'hosted_restored_contract_and_simulator_deployment_run': 48958342778,
    'hosted_simulator_deployment_source': '2b1a695372bf6555cffea54ba48b91ed21d7cabd',
    'presentation_final': 'docs/presentation/english-final/Mood-Harbour-English-8min.pptx',
    'verified_ci_run': 48927655599,
    'canonical_report': str(CANONICAL.relative_to(ROOT)),
    'canonical_report_sha256': sha(CANONICAL),
    'files': [{'name': p.name, 'bytes': p.stat().st_size, 'sha256': sha(p),
               'role': 'Final Moodle short report; verify matching Release attachment' if p.name == REPORT else 'GitHub supporting evidence only; do not upload this ZIP to Moodle'}
              for p in [OUT / REPORT, bundle]],
    'not_claimed': ['Required formative pilot completed',
                    'Moodle final submission received'],
}
assert sha(OUT / REPORT) == sha(CANONICAL)
(OUT / 'submission-manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
(OUT / 'SHA256SUMS.txt').write_text('\n'.join(
    f"{entry['sha256']}  {entry['name']}" for entry in manifest['files']) + '\n')
with zipfile.ZipFile(bundle) as z:
    assert z.testzip() is None
    assert not any('/raw/' in n for n in z.namelist())
print(json.dumps({'report': manifest['files'][0], 'supporting_zip': manifest['files'][1],
                  'bundle_members': len(files), 'matching_report': True}, indent=2))
