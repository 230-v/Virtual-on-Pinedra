"""filmsound.py REF RECORDING...: where each half second of the film's own sound (raw 16-bit stereo, 44100 Hz) lies in a recording: gaps (the place moves later) and repeats"""
import sys, numpy as np
def load(f): return np.fromfile(f, '<i2').reshape(-1, 2).astype(np.float32).mean(1)
ref = load(sys.argv[1]); H = 22050
for f in sys.argv[2:]:
    a = load(f); n = 1 << int(np.ceil(np.log2(len(a) + H))); A = np.fft.rfft(a, n); e = np.concatenate(([0], np.cumsum(a.astype(np.float64) ** 2)))
    print(f, 'length %.1f s' % (len(a) / 44100)); last = None; out = []
    for p in range(H, len(ref) - H, H):
        r = ref[p:p + H]; s = float((r.astype(np.float64) ** 2).sum())
        if s < H * 100.0 ** 2: continue
        c = np.fft.irfft(A * np.conj(np.fft.rfft(r, n)), n)[:len(a) - H]; w = e[H:H + len(c)] - e[:len(c)]
        q = c / np.sqrt(np.maximum(w, 1e6) * s); k = int(q.argmax()); out.append((p / 44100, (k - p) / 44100, float(q[k])))
    prev = None
    for t, d, q in out:
        if prev is None or abs(d - prev) > 0.003 or q < 0.9: print('  film %5.1f s: at +%.3f s (%+.0f ms), alike %.2f' % (t, d, 0 if prev is None else (d - prev) * 1000, q))
        prev = d
    print('  first +%.3f, last +%.3f; %d of %d pieces alike > 0.9' % (out[0][1], out[-1][1], sum(q > .9 for *_, q in out), len(out)))
