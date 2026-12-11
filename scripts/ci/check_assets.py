"""Validate frozen app resources and, optionally, the built unsigned bundle."""
import argparse
import json
from pathlib import Path
import plistlib
import subprocess
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / 'product/ios/MoodCheck'
RESOURCES = [
    'SeasideBackdropV2.png', 'SeasideAtlasV2.png', 'SeasideShellCaseV2.png',
    'SeasideDeskCorrections.png', 'SeasideWritingItems.png', 'DeskBackground.png', 'DeskStickers.png',
    'FlowerShopBackdrop.png', 'FlowerShopAtlas.png', 'FlowerPotsAligned.png',
    'CafeBackdrop.png', 'CafeAtlas.png', 'MusicSeaside.wav', 'MusicFlowerShop.wav', 'MusicCafe.wav',
]


def validate_catalog(path):
    films = json.loads(path.read_text())
    ids = [film['id'] for film in films]
    assert len(films) >= 1500 and len(set(ids)) == len(ids), 'Catalog missing titles or contains duplicate IDs'
    assert all(type(value) is int and value > 0 for value in ids), 'Invalid catalog ID'
    return len(films)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--built-app', type=Path)
    parser.add_argument('--output', type=Path, default=ROOT / 'build/ci/assets.json')
    args = parser.parse_args()
    count = validate_catalog(APP / 'films.json')
    for resource in RESOURCES:
        assert (APP / resource).stat().st_size > 0, f'Missing resource: {resource}'
    with Image.open(APP / 'Assets.xcassets/AppIcon.appiconset/AppIcon.png') as image:
        assert image.size == (1024, 1024) and 'A' not in image.getbands(), 'Icon must be opaque 1024 square'
        image.verify()
    tracked = subprocess.check_output(['git', 'ls-files', '-z'], cwd=ROOT).decode().split('\0')
    for path in filter(None, tracked):
        assert not any(part in path for part in ('xcuserdata/', '.xcuserstate', 'evaluation/media/raw/')), f'Local data tracked: {path}'
        assert not path.endswith(('.p12', '.p8', '.mobileprovision')), f'Signing material tracked: {path}'
    report = {'status': 'passed', 'catalog_titles': count, 'resource_files': len(RESOURCES), 'opaque_icon': True}
    if args.built_app:
        bundle = args.built_app
        info = plistlib.loads((bundle / 'Info.plist').read_bytes())
        assert info['CFBundleDisplayName'] == 'Mood Harbour', 'Unexpected display name'
        assert info['CFBundleIdentifier'] == 'com.hanyushan.MoodCheck', 'Unexpected bundle identifier'
        primary_icon = info.get('CFBundleIcons', {}).get('CFBundlePrimaryIcon', {})
        assert (info.get('CFBundleIconName') or primary_icon.get('CFBundleIconName')) == 'AppIcon', 'Missing icon metadata'
        assert (bundle / info['CFBundleExecutable']).is_file(), 'Missing executable'
        assert (bundle / 'Assets.car').is_file(), 'Missing compiled asset catalog'
        for resource in RESOURCES:
            assert (bundle / resource).is_file(), f'Resource not packaged: {resource}'
        assert validate_catalog(bundle / 'films.json') == count, 'Packaged catalog differs'
        report.update({'built_bundle_checked': True, 'phone_installation_verified': False})
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()
