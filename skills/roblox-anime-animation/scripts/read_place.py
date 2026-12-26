#!/usr/bin/env python3
"""Read a Roblox binary place/model (.rbxl/.rbxm) WITHOUT opening or running it.

  read_place.py FILE --list                 what is inside (classes, scripts, animations)
  read_place.py FILE --scripts OUTDIR       save every script as text
  read_place.py FILE --measure [FILTER]     numbers of every R6 KeyframeSequence (timing, angles)
  read_place.py FILE --measure FILTER --keys  the same, key by key

Needs: pip install lz4 zstandard
Angles are degrees in this pack's convention: a limb hanging down = 0, + = swung BACK, - = swung FORWARD.
Use the numbers to learn timing and size of motion. Do not copy a clip whose owner you cannot confirm.
"""
import sys, os, struct, math, argparse
from collections import Counter

def ints(b, n):
    out, a = [], 0
    for i in range(n):
        v = b[i] << 24 | b[n+i] << 16 | b[2*n+i] << 8 | b[3*n+i]
        a += (v >> 1) ^ -(v & 1); out.append(a)
    return out

def floats(b, n):  # interleaved, sign bit rotated to the end
    out = []
    for i in range(n):
        v = b[i] << 24 | b[n+i] << 16 | b[2*n+i] << 8 | b[3*n+i]
        out.append(struct.unpack('>f', struct.pack('>I', (v >> 1) | ((v & 1) << 31)))[0])
    return out

def basis(k):  # the 24 axis-aligned rotations are stored as one byte
    ax = [(1,0,0),(0,1,0),(0,0,1),(-1,0,0),(0,-1,0),(0,0,-1)]
    k -= 1; x, y = ax[k // 6], ax[k % 6]
    z = (x[1]*y[2]-x[2]*y[1], x[2]*y[0]-x[0]*y[2], x[0]*y[1]-x[1]*y[0])
    return [x[0],y[0],z[0], x[1],y[1],z[1], x[2],y[2],z[2]]

def load(fn):
    import lz4.block, zstandard
    d = open(fn, 'rb').read()
    if d[:8] != b'<roblox!': sys.exit('Not a binary Roblox file (for .rbxlx/.rbxmx just read the XML).')
    p, cls, inst, par = 32, {}, {}, {}
    while p < len(d):
        nm = d[p:p+4].rstrip(b'\0').decode(); c, u, _ = struct.unpack('<III', d[p+4:p+16]); p += 16
        b = d[p:p+(c or u)]; p += (c or u)
        if c: b = zstandard.ZstdDecompressor().decompress(b, max_output_size=u) if b[:4] == b'\x28\xb5\x2f\xfd' else lz4.block.decompress(b, uncompressed_size=u)
        if nm == 'INST':
            i, l = struct.unpack('<II', b[:8]); n = b[8:8+l].decode(); k = struct.unpack('<I', b[9+l:13+l])[0]
            ids = ints(b[13+l:13+l+4*k], k); cls[i] = (n, ids)
            for r in ids: inst[r] = {'c': n}
        elif nm == 'PROP':
            i, l = struct.unpack('<II', b[:8]); pn = b[8:8+l].decode(); t, q = b[8+l], 9+l; ids = cls[i][1]; n = len(ids)
            if t == 1 and pn in ('Name', 'Source'):
                for r in ids:
                    m = struct.unpack('<I', b[q:q+4])[0]; inst[r][pn] = b[q+4:q+4+m].decode('utf8', 'replace'); q += 4+m
            elif t == 4 and pn == 'Time':
                for r, v in zip(ids, floats(b[q:], n)): inst[r]['Time'] = v
            elif t == 2 and pn == 'Loop':
                for j, r in enumerate(ids): inst[r]['Loop'] = bool(b[q+j])
            elif t == 0x10 and pn == 'CFrame' and cls[i][0] == 'Pose':
                R = []
                for r in ids:
                    k = b[q]; q += 1
                    if k == 0: R.append(list(struct.unpack('<9f', b[q:q+36]))); q += 36
                    else: R.append(basis(k))
                X, Y, Z = (floats(b[q+4*n*j:], n) for j in range(3))
                for j, r in enumerate(ids): inst[r]['R'], inst[r]['P'] = R[j], (X[j], Y[j], Z[j])
        elif nm == 'PRNT':
            k = struct.unpack('<I', b[1:5])[0]; par = dict(zip(ints(b[5:5+4*k], k), ints(b[5+4*k:5+8*k], k)))
        elif nm == 'END': break
    kids = {}
    for a, b_ in par.items(): kids.setdefault(b_, []).append(a)
    return inst, par, kids

def path(inst, par, r):
    s = []
    while r in inst: s.append(inst[r].get('Name', '?')); r = par.get(r, -1)
    return '/'.join(reversed(s))

# An R6 joint moves a limb by C0 * Pose * C1^-1. With the standard C0/C1 rotations the pose axes become body axes:
S = {'Right Arm': 'r', 'Right Leg': 'r', 'Left Arm': 'l', 'Left Leg': 'l', 'Torso': 't', 'Head': 't'}
C = {'r': [[0,0,1],[0,1,0],[-1,0,0]], 'l': [[0,0,-1],[0,1,0],[1,0,0]], 't': [[-1,0,0],[0,0,1],[0,1,0]]}
def body(name, R, P):
    c = C[S[name]]; M = [R[0:3], R[3:6], R[6:9]]
    mul = lambda A, B: [[sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
    ct = [[c[j][i] for j in range(3)] for i in range(3)]
    return mul(mul(c, M), ct), [sum(c[i][k]*P[k] for k in range(3)) for i in range(3)]

def swing(m):  # body frame: +X right, +Y up, -Z forward. where does "down" point now?
    x, y, z = -m[0][1], -m[1][1], -m[2][1]
    return math.degrees(math.atan2(z, -y)), math.degrees(math.asin(max(-1, min(1, x))))   # + = back ; + = to the right

def torso(m):  # lean forward +, turn left +, roll
    up = (m[0][1], m[1][1], m[2][1]); f = (-m[0][2], -m[1][2], -m[2][2])
    return math.degrees(math.atan2(-up[2], up[1])), math.degrees(math.atan2(-f[0], -f[2])), math.degrees(math.asin(max(-1, min(1, -up[0]))))

def measure(inst, par, kids, flt, keys):
    seen = set()
    for r, v in inst.items():
        if v['c'] != 'KeyframeSequence': continue
        full = path(inst, par, r)
        if flt and flt.lower() not in full.lower(): continue
        kf = sorted((k for k in kids.get(r, []) if inst[k]['c'] == 'Keyframe'), key=lambda k: inst[k].get('Time', 0))
        if len(kf) < 2: continue
        rows = []
        for k in kf:
            row, st = {'t': inst[k].get('Time', 0)}, list(kids.get(k, []))
            while st:
                q = st.pop(); st += kids.get(q, []); o = inst[q]
                if o.get('Name') in S and 'R' in o: row[o['Name']] = body(o['Name'], o['R'], o['P'])
            rows.append(row)
        dur = rows[-1]['t'] - rows[0]['t']; sig = (v.get('Name'), round(dur, 3), len(rows))
        if sig in seen: continue
        seen.add(sig)
        print(f"\n{full}\n  {dur:.2f}s, {len(rows)} keys, loop={v.get('Loop')}")
        T = [torso(x['Torso'][0]) for x in rows if 'Torso' in x]
        if T:
            H = [x['Torso'][1][1] for x in rows if 'Torso' in x]
            print('  torso lean %.0f..%.0f  turn %.0f..%.0f  roll %.0f..%.0f  height %.2f..%.2f studs' % (min(a[0] for a in T), max(a[0] for a in T), min(a[1] for a in T), max(a[1] for a in T), min(a[2] for a in T), max(a[2] for a in T), min(H), max(H)))
        for n in ('Right Arm', 'Left Arm', 'Right Leg', 'Left Leg'):
            A = [(swing(x[n][0]), math.dist(x[n][1], (0,0,0))) for x in rows if n in x]
            if A: print('  %-9s swing %.0f..%.0f  side %.0f..%.0f  slide out of socket up to %.2f studs' % (n, min(a[0][0] for a in A), max(a[0][0] for a in A), min(a[0][1] for a in A), max(a[0][1] for a in A), max(a[1] for a in A)))
        if keys:
            for x in rows:
                print('   t=%.3f' % x['t'], *('%s %.0f/%.0f' % (n.replace(' ', '')[:6], *swing(x[n][0])) for n in ('Right Arm', 'Left Arm', 'Right Leg', 'Left Leg') if n in x), *(('lean %.0f turn %.0f' % torso(x['Torso'][0])[:2],) if 'Torso' in x else ()))

if __name__ == '__main__':
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('file'); a.add_argument('--list', action='store_true'); a.add_argument('--scripts'); a.add_argument('--measure', nargs='?', const=''); a.add_argument('--keys', action='store_true')
    o = a.parse_args(); inst, par, kids = load(o.file)
    if o.list or (o.scripts is None and o.measure is None):
        print(Counter(v['c'] for v in inst.values()).most_common(25))
        for r, v in inst.items():
            if 'Source' in v or v['c'] == 'KeyframeSequence': print(v['c'], path(inst, par, r), len(v.get('Source', '').splitlines()) or '')
    if o.scripts:
        os.makedirs(o.scripts, exist_ok=True)
        for j, (r, v) in enumerate((r, v) for r, v in inst.items() if 'Source' in v):
            open(os.path.join(o.scripts, '%03d_%s.lua' % (j, ''.join(ch if ch.isalnum() else '_' for ch in v.get('Name', '')))), 'w').write('-- %s: %s\n%s' % (v['c'], path(inst, par, r), v['Source']))
        print('saved to', o.scripts)
    if o.measure is not None: measure(inst, par, kids, o.measure, o.keys)
