"""Sunny acoustic v2: original major-key scores, rendered with system GM samples.

Requires numpy and installed macOS DLS bank. Exports mixed stereo WAV only,
not sound-bank files or isolated samples. No AudioUnit/device/network needed.
"""
import hashlib
import json
import math
from pathlib import Path
import wave
import numpy as np
from dls_sampler import DLSBank

ROOT = Path(__file__).resolve().parents[1]
RATE = 22050
REVISION = 'sunny-major-acoustic-v2'
TRACKS = {
    'MusicSeaside': dict(title='晴日海风', bpm=100, key='C major', seed=79211,
        melody_program=24, backing_program=0,
        chords=[[48,60,64,67],[53,60,65,69],[48,60,64,67],[55,59,62,67],
                [53,60,65,69],[48,60,64,67],[55,59,62,67],[48,60,64,67]],
        melody=[
            [(0,76,.75),(1,79,.5),(2,76,.5),(3,72,.75)],
            [(.5,69,.5),(1.5,72,.5),(2.5,69,.5),(3.25,67,.5)],
            [(0,67,.5),(.75,72,.5),(2,76,.75),(3,79,.5)],
            [(.5,71,.5),(1.5,74,.75),(3,79,.5)],
            [(0,69,.75),(1,72,.5),(2.5,77,.75)],
            [(.5,76,.5),(1.5,79,.5),(2.5,72,.75)],
            [(0,74,.75),(1,79,.5),(2,71,.5),(3,74,.5)],
            [(.5,72,.5),(1.5,76,.5),(2.5,74,.5),(3.25,72,.5)]]),
    'MusicFlowerShop': dict(title='花店好天气', bpm=104, key='D major', seed=79212,
        melody_program=0, backing_program=25,
        chords=[[50,62,66,69],[55,62,67,71],[50,62,66,69],[57,61,64,69],
                [55,62,67,71],[50,62,66,69],[57,61,64,69],[50,62,66,69]],
        melody=[
            [(0,74,.5),(.75,78,.5),(1.5,81,.5),(2.5,78,.5),(3.25,74,.5)],
            [(.5,79,.5),(1.5,74,.5),(2.5,71,.5),(3.25,74,.5)],
            [(0,78,.75),(1.5,81,.5),(2.5,78,.5),(3.25,76,.5)],
            [(.5,73,.5),(1.5,76,.5),(2.5,69,.75)],
            [(0,71,.5),(.75,74,.5),(2,79,.75),(3,74,.5)],
            [(.5,78,.75),(2,74,.5),(3,78,.5)],
            [(0,76,.5),(1,73,.5),(2,69,.5),(3,73,.5)],
            [(.5,74,.75),(2,78,.5),(3,74,.75)]]),
    'MusicCafe': dict(title='阳光拿铁', bpm=100, key='F major', seed=79213,
        melody_program=0, backing_program=24,
        chords=[[53,60,65,69],[58,62,65,70],[53,60,65,69],[48,60,64,67],
                [58,62,65,70],[53,60,65,69],[48,60,64,67],[53,60,65,69]],
        melody=[
            [(.5,69,.75),(1.75,72,.5),(3,77,.5)],
            [(0,74,.5),(1,70,.5),(2.5,65,.75)],
            [(.5,69,.5),(1.5,72,.75),(3,69,.5)],
            [(0,67,.75),(1.5,64,.5),(2.5,72,.75)],
            [(.5,70,.5),(1.5,74,.5),(2.5,77,.75)],
            [(0,72,.5),(1,69,.5),(2,65,.75),(3,69,.5)],
            [(.5,67,.5),(1.5,64,.5),(2.5,60,.75)],
            [(0,65,.75),(1.5,69,.5),(2.5,67,.5),(3.25,65,.5)]]),
}


def render(name, bank=None, sample_rate=RATE):
    bank = bank or DLSBank()
    cfg = TRACKS[name]
    beat = 60/cfg['bpm']
    frames = round(16*4*beat*sample_rate)
    tail = sample_rate
    mix = np.zeros((frames+tail, 2))
    rng = np.random.default_rng(cfg['seed'])

    def add(program, midi, at, duration, level, pan=.5, percussion=False):
        signal = bank.note(program, midi, duration, sample_rate, bank=0x80000000 if percussion else 0)
        start = round(at*sample_rate)
        count = min(len(signal), len(mix)-start)
        if count <= 0:
            return
        signal = signal[:count]*level
        mix[start:start+count, 0] += signal*math.cos(pan*math.pi/2)
        mix[start:start+count, 1] += signal*math.sin(pan*math.pi/2)

    for bar in range(16):
        root, *chord = cfg['chords'][bar % 8]
        base = bar*4*beat
        # Short acoustic accompaniment; no pads, FM bells or echo wash.
        for step in [0, 1, 2, 3]:
            for j, pitch in enumerate(chord if step % 2 == 0 else reversed(chord)):
                add(cfg['backing_program'], pitch, base+step*beat+j*.013,
                    .54*beat, .10*rng.uniform(.88,1.07), .30)
        for step, pitch in [(0,root),(2,root+7)]:
            add(24,pitch,base+step*beat,.65*beat,.12,.47)
        for when, pitch, duration in cfg['melody'][bar % 8]:
            add(cfg['melody_program'],pitch,base+when*beat,duration*beat,
                .25*rng.uniform(.93,1.06),.62)
        for step in [.5,1.5,2.5,3.5]:
            add(0,42,base+step*beat,.075,.016,.65,percussion=True)
        for step in [1,3]:
            add(0,37,base+step*beat,.06,.023,.40,percussion=True)

    mix[:tail] += mix[frames:frames+tail]
    mix = mix[:frames]
    mix -= mix.mean(axis=0)
    mix *= .68/max(float(np.abs(mix).max()),1e-6)
    return mix,cfg


def write_wav(path, samples):
    with wave.open(str(path),'wb') as output:
        output.setnchannels(2)
        output.setsampwidth(2)
        output.setframerate(RATE)
        output.writeframes(np.round(samples*32767).astype('<i2').tobytes())


def main():
    bank = DLSBank()
    manifest = []
    for name in TRACKS:
        samples,cfg = render(name,bank)
        dest = ROOT/'product/ios/MoodCheck'/(name+'.wav')
        write_wav(dest,samples)
        if name == 'MusicCafe':
            write_wav(ROOT/'docs/previews/scene-music-sunny-preview.wav',samples[:8*RATE])
        record = dict(resource=name,title=cfg['title'],bpm=cfg['bpm'],bars=16,key=cfg['key'],
                      arrangement=REVISION,renderer='PCM sample-based DLS renderer',
                      sample_source='Installed macOS General MIDI DLS bank; bank not bundled',
                      melody_program=cfg['melody_program'],backing_program=cfg['backing_program'],
                      seed=cfg['seed'],sample_rate=RATE,channels=2,duration_seconds=len(samples)/RATE,
                      pcm_peak=float(np.abs(samples).max()),pcm_rms=float(np.sqrt(np.mean(samples**2))),
                      loop_seam_delta=float(np.max(np.abs(samples[-1]-samples[0]))),
                      bytes=dest.stat().st_size,sha256=hashlib.sha256(dest.read_bytes()).hexdigest())
        manifest.append(record)
        print(f"{name}: {record['title']} / {record['key']} / {cfg['bpm']}BPM, "
              f"RMS={record['pcm_rms']:.3f}, seam={record['loop_seam_delta']:.6f}")
    (ROOT/'analysis/results/scene_music_manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')


if __name__ == '__main__':
    main()
