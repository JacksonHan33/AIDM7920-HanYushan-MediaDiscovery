"""Compile and run existing native-model checks; no Xcode UI or phone required."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / 'product/ios/MoodCheck'
SCENE = ['DeskGame.swift', 'StickerSceneModel.swift', 'DecorScene.swift']
CASES = [
    ('models', 'tests/swift/main.swift', ['Models.swift'], []),
    ('breathing', 'tests/swift/ui_flow_checks.swift', ['Models.swift', 'BreathingTimeline.swift'], []),
    ('film-session', 'tests/swift/film_session_checks.swift', ['Models.swift', 'FilmBrowsingSession.swift'], []),
    ('provider-visibility', 'tests/swift/provider_visibility_checks.swift', ['Models.swift', 'FilmBrowsingSession.swift'], []),
    ('film-result-counts', 'tests/swift/film_result_counts_checks.swift', ['Models.swift'], []),
    ('desk', 'tests/desk/main.swift', ['DeskGame.swift'], []),
    ('scenes', 'tests/desk/scene_checks.swift', SCENE, []),
    ('stickers', 'tests/desk/sticker_checks.swift', SCENE, []),
    ('shelves', 'tests/desk/shelf_checks.swift', SCENE, [str(APP)]),
    ('music-policy', 'tests/desk/music_checks.swift', ['MusicPlaybackPolicy.swift'], []),
    ('music-decode', 'tests/desk/music_decode_checks.swift', ['MusicPlaybackPolicy.swift'], [str(APP)]),
]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT / 'build/ci')
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    report = {'commit': os.environ.get('GITHUB_SHA'), 'suites': [], 'status': 'running'}
    try:
        with tempfile.TemporaryDirectory(prefix='mood-harbour-swift-') as directory:
            temporary = Path(directory)
            for name, test, sources, run_args in CASES:
                work = temporary / name
                work.mkdir()
                (work / 'main.swift').write_bytes((ROOT / test).read_bytes())
                command = ['xcrun', '--sdk', 'macosx', 'swiftc', '-module-cache-path', str(temporary / 'module-cache')]
                command += [str(APP / source) for source in sources]
                command += [str(work / 'main.swift'), '-o', str(work / 'checks')]
                result = {'suite': name, 'status': 'running'}
                report['suites'].append(result)
                with (output / (name + '.log')).open('w') as log:
                    for step in (command, [str(work / 'checks')] + run_args):
                        process = subprocess.run(step, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
                        log.write(process.stdout)
                        print(process.stdout, end='', flush=True)
                        if process.returncode:
                            result['status'] = 'failed'
                            result['exit_code'] = process.returncode
                            raise RuntimeError(f'{name} failed with exit code {process.returncode}')
                result['status'] = 'passed'
                print(f'PASS suite: {name}', flush=True)
        report['status'] = 'passed'
    except Exception as error:
        report['status'] = 'failed'
        report['error'] = str(error)
        raise
    finally:
        (output / 'swift-checks.json').write_text(json.dumps(report, indent=2) + '\n')


if __name__ == '__main__':
    main()
