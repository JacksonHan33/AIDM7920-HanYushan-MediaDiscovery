"""Render mixed music using installed macOS DLS PCM instrument samples.

The sound bank/isolated samples are not copied into the project. No AudioUnit
host, audio device or network is required.
"""
from pathlib import Path
import struct
import numpy as np

BANK = Path('/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls')


class DLSBank:
    def __init__(self, path=BANK):
        self.data = Path(path).read_bytes()
        if self.data[:4] != b'RIFF' or self.data[8:12] != b'DLS ':
            raise ValueError('Not a DLS bank')
        root = list(self.chunks(12, len(self.data)))
        ptbl = next(p for tag, p, _ in root if tag == b'ptbl')
        header, count = struct.unpack_from('<II', self.data, ptbl)
        offsets = struct.unpack_from('<' + 'I'*count, self.data, ptbl+header)
        pool, end = next((p+4, q) for tag, p, q in root
                         if tag == b'LIST' and self.data[p:p+4] == b'wvpl')
        waves = {}
        for tag, p, q in self.chunks(pool, end):
            if tag != b'LIST' or self.data[p:p+4] != b'wave':
                continue
            parts = {tag: (a, b) for tag, a, b in self.chunks(p+4, q)}
            fmt, _ = parts[b'fmt ']
            encoding, channels, rate, _, _, bits = struct.unpack_from('<HHIIHH', self.data, fmt)
            if encoding != 1 or channels != 1 or bits not in (8, 16):
                raise ValueError('Unsupported DLS sample format')
            a, b = parts[b'data']
            if bits == 16:
                pcm = np.frombuffer(self.data[a:b], dtype='<i2').astype(float)/32768
            else:
                pcm = (np.frombuffer(self.data[a:b], dtype='uint8').astype(float)-128)/128
            peak = float(np.max(np.abs(pcm)))
            if peak > 0:
                pcm = pcm/peak*.8
            waves[p-8-pool] = dict(pcm=pcm, rate=rate,
                                   wsmp=self.wsmp(parts[b'wsmp'][0]) if b'wsmp' in parts else None)
        self.samples = [waves[offset] for offset in offsets]
        self.instruments = {}
        lins, end = next((p+4, q) for tag, p, q in root
                         if tag == b'LIST' and self.data[p:p+4] == b'lins')
        for tag, p, q in self.chunks(lins, end):
            if tag != b'LIST':
                continue
            parts = list(self.chunks(p+4, q))
            header = next(a for tag, a, _ in parts if tag == b'insh')
            _, bank, program = struct.unpack_from('<III', self.data, header)
            regions = []
            for tag, a, b in parts:
                if tag != b'LIST' or self.data[a:a+4] != b'lrgn':
                    continue
                for _, c, d in self.chunks(a+4, b):
                    region = {tag: (e, f) for tag, e, f in self.chunks(c+4, d)}
                    low, high, vlow, vhigh = struct.unpack_from('<HHHH', self.data, region[b'rgnh'][0])
                    sample = struct.unpack_from('<I', self.data, region[b'wlnk'][0]+8)[0]
                    wsmp = self.wsmp(region[b'wsmp'][0]) if b'wsmp' in region else self.samples[sample]['wsmp']
                    regions.append((low, high, vlow, vhigh, sample, wsmp))
            self.instruments[(bank, program)] = regions

    def chunks(self, start, end):
        while start+8 <= end:
            size = struct.unpack_from('<I', self.data, start+4)[0]
            yield self.data[start:start+4], start+8, start+8+size
            start += 8+size+(size % 2)

    def wsmp(self, p):
        size, root, fine, _, _, loops = struct.unpack_from('<IHhiII', self.data, p)
        loop = None
        if loops:
            _, _, start, length = struct.unpack_from('<IIII', self.data, p+size)
            if length > 1:
                loop = (start, length)
        return root, fine, loop

    def note(self, program, midi, duration, sample_rate=22050, bank=0):
        region = next((r for r in self.instruments[(bank, program)] if r[0] <= midi <= r[1] and r[2] <= 80 <= r[3]), None)
        if region is None:
            raise ValueError(f'No instrument region: {bank}/{program}/{midi}')
        sample = self.samples[region[4]]
        root, fine, loop = region[5]
        percussion = bool(bank & 0x80000000)
        release = .045 if percussion else .16 if program == 0 else .12
        t = np.arange(round((duration+release)*sample_rate))/sample_rate
        position = t*sample['rate']*2**((midi-root-fine/100)/12)
        if loop and not percussion:
            start, length = loop
            position = np.where(position >= start+length, start+(position-start) % length, position)
        signal = np.interp(position, np.arange(len(sample['pcm'])), sample['pcm'], left=0, right=0)
        gate = np.minimum(1, t/.002)
        gate *= np.where(t <= duration, 1, np.exp(-(t-duration)/(release/5)))
        if not percussion:
            gate *= np.exp(-t/(1.7 if program == 0 else 2.0))
        return signal*gate
