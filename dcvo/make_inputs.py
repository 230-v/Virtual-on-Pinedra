#!/usr/bin/env python3
"""make_inputs.py DISC.gdi: from the user's own disc image of the US Dreamcast release (the .gdi with its tracks beside it), all that building the Dreamcast version
needs and the repository does not hold: tr/res.bin (the program), blocks/*.bin (its overlays, unpacked), and the sound program's translation,
../game/port/runtime/aica_tr_dc.h. After it: build.sh -t (PC) or build_arm.sh -t (MiSTer)."""
import os, re, struct, subprocess, sys, zlib
if len(sys.argv) != 2: sys.exit(__doc__)
gdi = os.path.abspath(sys.argv[1]); here = os.path.dirname(os.path.abspath(__file__)); T = []
for l in open(gdi).read().splitlines()[1:]:
    m = re.match(r'\s*\d+\s+(\d+)\s+(\d+)\s+(\d+)\s+(?:"([^"]+)"|(\S+))', l)
    if m and m[2] == '4': T.append((int(m[1]), int(m[3]), open(os.path.join(os.path.dirname(gdi), m[4] or m[5]), 'rb')))
def sectors(lba, n):
    out = []
    for s in range(lba, lba + n):
        first, size, f = [t for t in T if t[0] <= s][-1]
        f.seek((s - first) * size + (16 if size == 2352 else 0)); out.append(f.read(2048))
    return b''.join(out)
root = sectors(45016, 1)
if root[1:6] != b'CD001': sys.exit('no Dreamcast file system in ' + gdi)
root = root[156:190]; at, size = struct.unpack_from('<I', root, 2)[0], struct.unpack_from('<I', root, 10)[0]
d = sectors(at, (size + 2047) // 2048); F = {}; q = 0
while q < size:
    if not d[q]: q = (q // 2048 + 1) * 2048; continue
    F[d[q + 33:q + 33 + d[q + 32]].decode('latin-1').split(';')[0].upper()] = struct.unpack_from('<I', d, q + 2)[0], struct.unpack_from('<I', d, q + 10)[0]; q += d[q]
def file(name):
    if name not in F: sys.exit('%s is not on this disc: is it the US release of Virtual-On?' % name)
    a, n = F[name]; return sectors(a, (n + 2047) // 2048)[:n]
os.chdir(here); os.makedirs('blocks', exist_ok=True); os.makedirs('out', exist_ok=True); os.makedirs('build/native', exist_ok=True)
open('tr/res.bin', 'wb').write(file('1ST_READ.BIN'))
for b in ('ZOPEN54', 'ZGAME54', 'ZTRAINING54', 'ZVS54', 'ZCABLEVS54', 'ZENDING54', 'ZCHRSEL'):
    open('blocks/%s.bin' % b, 'wb').write(zlib.decompress(file(b + '.BIN')))
with open('out/sound.prof', 'wb') as f:                 # the places that ran, as tr/sound.txt has them, and the program they lie in
    for l in open('tr/sound.txt'):
        if l[0] != '#':
            p, q = (int(x, 16) for x in l.split())
            for a in range(p, q + 4, 4): f.write(struct.pack('<II', a, 1))
open('out/sound.prof.ram', 'wb').write(zlib.decompress(file('ZSOUND.MRG'))[64:64 + 0x10000])
subprocess.run([sys.executable, '-B', 'tools/10-port/aica_tr.py', 'out/sound.prof'], check=True, env=dict(os.environ, PORT_DC='1'))
