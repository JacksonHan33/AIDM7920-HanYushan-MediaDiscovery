import hashlib
import json
from pathlib import Path
import unittest
import wave
import importlib.util
import sys

import numpy as np

ROOT = Path(__file__).resolve().parents[1]


class SceneMusicTests(unittest.TestCase):
    def test_revised_arrangement_uses_major_triads_and_acoustic_programs(self):
        scripts = str(ROOT / 'scripts')
        sys.path.insert(0, scripts)
        try:
            spec = importlib.util.spec_from_file_location('sunny_scene_music', ROOT / 'scripts/generate_scene_music.py')
            module = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            for cfg in module.TRACKS.values():
                self.assertIn(cfg['melody_program'], (0, 24, 25))
                self.assertIn(cfg['backing_program'], (0, 24, 25))
                self.assertGreaterEqual(cfg['bpm'], 96)
                for root, *chord in cfg['chords']:
                    self.assertEqual({(note-root) % 12 for note in chord}, {0, 4, 7})
                    self.assertGreaterEqual(root, 48, 'Avoid the former sub-bass register')
        finally:
            sys.path.remove(scripts)

    def test_all_three_distinct_stereo_loops_are_playable_pcm(self):
        records = json.loads((ROOT / 'analysis/results/scene_music_manifest.json').read_text())
        self.assertEqual({r['resource'] for r in records},
                         {'MusicSeaside', 'MusicFlowerShop', 'MusicCafe'})
        self.assertEqual(len({r['sha256'] for r in records}), 3)
        for record in records:
            with self.subTest(resource=record['resource']):
                self.assertEqual(record.get('arrangement'), 'sunny-major-acoustic-v2')
                path = ROOT / 'product/ios/MoodCheck' / (record['resource'] + '.wav')
                self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), record['sha256'])
                with wave.open(str(path)) as audio:
                    self.assertEqual(audio.getnchannels(), 2)
                    self.assertEqual(audio.getsampwidth(), 2)
                    self.assertEqual(audio.getframerate(), 22050)
                    samples = np.frombuffer(audio.readframes(audio.getnframes()), dtype='<i2').reshape(-1, 2) / 32768
                self.assertTrue(np.isfinite(samples).all())
                self.assertGreater(len(samples)/22050, 35)
                self.assertLess(len(samples)/22050, 55)
                self.assertLess(np.abs(samples).max(), .90, 'Clipped audio')
                self.assertGreater(np.sqrt(np.mean(samples**2)), .025, 'Silent/near-empty music')
                self.assertLess(np.abs(samples[-1]-samples[0]).max(), .02, 'Large discontinuity at loop boundary')
                self.assertGreater(np.sqrt(np.mean((samples[:, 0]-samples[:, 1])**2)), .005)
