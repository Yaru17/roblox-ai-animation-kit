#!/usr/bin/env python3
"""One R6 move as data -> look at it, check it, turn it into a Roblox animation.

  clip.py sheet  CLIP.json... -o out.png        contact sheet: side view on top, 3/4 view below
  clip.py video  CLIP.json    -o out.mp4        side + 3/4 view, plays it 4 times
  clip.py check  CLIP.json...                   numbers: hit reach, body turn, foot slip, loop seam
  clip.py model  CLIP.json... -o Pack.rbxmx     Studio file: a Folder of KeyframeSequences (Insert from File)

Needs: numpy, opencv-python (video also needs ffmpeg).
The clip format is explained in references/clip-format.md.
"""
import sys, json, math, argparse, subprocess
import numpy as np

LIMBS = ('RA', 'LA', 'RL', 'LL')
ROBLOX = {'RA': 'Right Arm', 'LA': 'Left Arm', 'RL': 'Right Leg', 'LL': 'Left Leg'}
# Roblox body frame: +X right, +Y up, -Z forward. (joint on torso, joint on part, half size)
RIG = {'RA': ((1, .5, 0), (-.5, .5, 0), (.5, 1, .5)), 'LA': ((-1, .5, 0), (.5, .5, 0), (.5, 1, .5)),
       'RL': ((1, -1, 0), (.5, 1, 0), (.5, 1, .5)), 'LL': ((-1, -1, 0), (-.5, 1, 0), (.5, 1, .5)),
       'head': ((0, 1, 0), (0, -.5, 0), (.6, .6, .6)), 'torso': ((0, 0, 0), (0, 0, 0), (1, 1, .5))}
CR = {'r': np.array([[0,0,1],[0,1,0],[-1,0,0]], float), 'l': np.array([[0,0,-1],[0,1,0],[1,0,0]], float), 't': np.array([[-1,0,0],[0,0,1],[0,1,0]], float)}
D0 = {'torso': dict(lean=0, turn=0, roll=0, x=0, y=0, z=0, air=0), 'head': dict(pitch=0, turn=0)}
L0 = dict(swing=0, out=0, twist=0, slide=[0, 0, 0])   # slide = [out, up, forward] studs

def rx(d): a = math.radians(d); c, s = math.cos(a), math.sin(a); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def ry(d): a = math.radians(d); c, s = math.cos(a), math.sin(a); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def rz(d): a = math.radians(d); c, s = math.cos(a), math.sin(a); return np.array([[c,-s,0],[s,c,0],[0,0,1]])
EASE = {'linear': lambda u: u, 'in': lambda u: u**2.4, 'out': lambda u: 1-(1-u)**2.4, 'inout': lambda u: u*u*(3-2*u), 'hold': lambda u: 0.0 if u < 1 else 1.0}

def vec(key, prev):
    """key -> flat vector; anything left out keeps the value of the key before."""
    k = json.loads(json.dumps(prev))
    for p in ('torso', 'head') + LIMBS:
        for n, v in key.get(p, {}).items():
            if n not in k[p]: sys.exit(f'unknown field {p}.{n}')
            k[p][n] = v
    return k

def flat(k): return np.array([*k['torso'].values(), *k['head'].values(), *[x for l in LIMBS for x in (k[l]['swing'], k[l]['out'], k[l]['twist'], *k[l]['slide'])]], float)

class Clip:
    def __init__(s, fn):
        s.d = json.load(open(fn)); s.fn = fn; d = s.d; k = {**D0, **{l: dict(L0) for l in LIMBS}}; s.t, s.v, s.e = [], [], []
        for q in d['keys']:
            k = vec(q, k); s.t.append(q['t']); s.v.append(flat(k)); s.e.append(q.get('ease', d.get('ease', 'inout')))
        s.dur = s.t[-1]; s.loop = d.get('loop', False); s.free = d.get('free', False); s.name = d['name']; s.spline = d.get('spline', s.loop)
    def at(s, t):
        t = t % s.dur if s.loop else min(max(t, 0), s.dur); i = 0
        while i < len(s.t)-2 and s.t[i+1] <= t: i += 1
        a, b = s.t[i], s.t[i+1]; u = (t-a)/(b-a); V, n = s.v, len(s.t)-1
        if s.spline:      # smooth through every key; loops join without a kink
            g = lambda j: ((s.t[j % n] + s.dur*(j//n), V[j % n]) if s.loop else (s.t[min(max(j, 0), n)] + (j-min(max(j, 0), n))*.05, V[min(max(j, 0), n)]))
            (t0, p0), (t1, p1), (t2, p2), (t3, p3) = g(i-1), g(i), g(i+1), g(i+2); h = t2-t1; m1 = (p2-p0)/(t2-t0)*h; m2 = (p3-p1)/(t3-t1)*h
            return (2*u**3-3*u**2+1)*p1 + (u**3-2*u**2+u)*m1 + (-2*u**3+3*u**2)*p2 + (u**3-u**2)*m2
        return V[i] + (V[i+1]-V[i])*EASE[s.e[i]](u)
    def pose(s, t):
        """-> {part: (R, P)} local joint transforms in body axes, plus world placement of every part"""
        v = s.at(t); lean, turn, roll, x, y, z, air, hp, ht = v[:9]
        T = ry(turn) @ rx(-lean) @ rz(roll); J = {}; pel = ry(turn*(1-s.d.get('pelvis', .35))) # legs follow only part of the turn, so they never cross
        J['head'] = (T.T @ ry(ht) @ rx(-hp), np.zeros(3))
        for i, l in enumerate(LIMBS):
            sw, out, tw, so, su, sf = v[9+6*i:15+6*i]; m = 1 if l[0] == 'R' else -1
            M = rz(m*out) @ rx(-sw) @ ry(m*tw); P = np.array([m*so, su, -sf])
            if l[1] == 'L' and s.d.get('legs') != 'body': M = T.T @ ry(turn) @ pel.T @ M; P = T.T @ ry(turn) @ pel.T @ P     # legs are written upright, whatever the torso does
            J[l] = (M, P)
        W = s.world(T, np.array([x, y, -z]), J)
        if not s.free:
            low = min((W[l][1] + W[l][0] @ np.array([a, -1, b]))[1] for l in ('RL', 'LL') for a in (-.5, .5) for b in (-.5, .5))
            y += -3 + air - low; W = s.world(T, np.array([x, y, -z]), J)
        J['torso'] = (T, np.array([x, y, -z])); return J, W
    @staticmethod
    def world(T, p, J):
        W = {'torso': (T, p)}
        for k in ('head',)+LIMBS:
            a, b, _ = RIG[k]; R, P = J[k]; M = T @ R; W[k] = (M, p + T @ (np.array(a) + P) - M @ np.array(b))
        return W
    def frames(s, fps=30): n = max(1, round(s.dur*fps)); return [s.dur*i/n for i in range(n+1)]

# ---------------------------------------------------------------- drawing
COL = {'torso': (120, 86, 64), 'head': (150, 200, 235), 'RA': (70, 105, 200), 'LA': (150, 200, 235), 'RL': (96, 74, 60), 'LL': (130, 102, 84)}
def boxes(W, prop):
    B = [(W[k][0], W[k][1], np.array(RIG[k][2], float), COL[k]) for k in W]
    R, p = W['RA']; h = p + R @ np.array([0, -1, 0])
    if prop == 'sword': B += [(R, h + R @ np.array([0, 0, -2.6]), np.array([.05, .16, 2.1]), (240, 120, 200)), (R, h + R @ np.array([0, 0, -.45]), np.array([.1, .4, .07]), (60, 160, 210))]
    if prop == 'cannon': B += [(R, h + R @ np.array([0, -.9, 0]), np.array([.36, 1.1, .36]), (235, 215, 160))]
    R, p = W['head']; B += [(R, p + R @ np.array([q*.24, .05, -.605]), np.array([.07, .12, .01]), (30, 30, 30)) for q in (-1, 1)]
    return B
def draw(W, prop, yaw, size=(260, 260), scale=26, ghost=None, floor=True):
    import cv2
    w, h = size; I = np.full((h*2, w*2, 3), 236, np.uint8); V = rx(9) @ ry(yaw); S = scale*2
    pj = lambda P: (np.array([w, h*1.12]) + np.array([1, -1])*(np.atleast_2d(P) @ V.T)[:, :2]*S)
    if floor:
        g = pj(np.array([[-4.6, -3, -4.6], [4.6, -3, -4.6], [4.6, -3, 4.6], [-4.6, -3, 4.6]])); cv2.fillConvexPoly(I, (g*16).astype(np.int32), (214, 214, 214), cv2.LINE_AA, 4)
        for q in np.arange(-4, 4.1, 2): cv2.polylines(I, [(pj(np.array([[-4.6, -3, q], [4.6, -3, q]]))*16).astype(np.int32)], False, (200, 200, 200), 2, cv2.LINE_AA, 4)
    if ghost is not None and len(ghost) > 1: cv2.polylines(I, [(pj(np.array(ghost))*16).astype(np.int32)], False, (250, 150, 220), 6, cv2.LINE_AA, 4)
    Z = np.full(I.shape[:2], -1e9, np.float32); L = np.array([.35, .85, .5]); L /= np.linalg.norm(L)
    for R, p, hs, c in boxes(W, prop):
        for ax in range(3):
            for sg in (-1, 1):
                n = V @ R[:, ax]*sg
                if n[2] <= 1e-3: continue
                a, b = [i for i in range(3) if i != ax]; q = np.zeros((4, 3)); q[:, ax] = sg*hs[ax]; q[:, a] = hs[a]*np.array([-1, 1, 1, -1]); q[:, b] = hs[b]*np.array([-1, -1, 1, 1]); q = p + q @ R.T
                P2 = pj(q); x0, y0 = np.maximum(np.floor(P2.min(0)).astype(int), 0); x1, y1 = np.minimum(np.ceil(P2.max(0)).astype(int)+1, (I.shape[1], I.shape[0]))
                if x1 <= x0 or y1 <= y0: continue
                m = np.zeros((y1-y0, x1-x0), np.uint8); cv2.fillConvexPoly(m, np.round(P2-[x0, y0]).astype(np.int32), 1)
                k = np.linalg.lstsq(np.c_[P2, np.ones(4)], (q @ V.T)[:, 2], rcond=None)[0]; gx, gy = np.meshgrid(np.arange(x0, x1), np.arange(y0, y1)); z = (k[0]*gx + k[1]*gy + k[2]).astype(np.float32)
                ok = (m > 0) & (z > Z[y0:y1, x0:x1]); Z[y0:y1, x0:x1][ok] = z[ok]; I[y0:y1, x0:x1][ok] = [min(255, int(x*(.62 + .42*max(0, n @ L)))) for x in c]
    return cv2.resize(I, (w, h), interpolation=cv2.INTER_AREA)
def tip(W): R, p = W['RA']; return p + R @ np.array([0, -1, -4.6])
def strip(c, n):
    import cv2
    T = [c.dur*i/(n if c.loop else n-1) for i in range(n)]
    if not c.loop:       # always show the exact key poses
        T = sorted(set(c.t) | {m['t'] for m in c.d.get('markers', [])}); T = T if len(T) >= n else sorted(T + [t for t in np.linspace(0, c.dur, n) if min(abs(t-x) for x in T) > c.dur/n*.6])[:max(n, len(T))]
    rows = []
    for yaw in (-90, 148):  # from his right side, then 3/4 from the front
        row = []
        for t in T[:n+3]:
            pr = c.d.get('prop'); gh = [tip(c.pose(max(0, t-q/90))[1]) for q in range(9)] if pr == 'sword' and c.d.get('trail') else None
            I = draw(c.pose(t)[1], pr, yaw, ghost=gh); mk = [m['name'] for m in c.d.get('markers', []) if abs(m['t']-t) < 1e-6]
            cv2.putText(I, f'{t:.2f}s '+' '.join(mk), (6, 16), 0, .45, (30, 30, 200) if mk else (60, 60, 60), 1, cv2.LINE_AA); row.append(I)
        rows.append(np.hstack(row))
    I = np.vstack(rows); cv2.putText(I, c.name, (6, I.shape[0]-8), 0, .6, (0, 0, 0), 2, cv2.LINE_AA); return I

# ---------------------------------------------------------------- output
def check(c):
    print(f'\n{c.name}: {c.dur:.2f}s loop={c.loop} priority={c.d.get("priority")}'); F = [(t, *c.pose(t)) for t in c.frames(60)]; bad = []
    T = [c.at(t)[1] for t, _, _ in F]; print(f'  body turn {min(T):.0f}..{max(T):.0f} deg')
    for m in c.d.get('markers', []):
        W = c.pose(m['t'])[1]; r = np.array([W[l][1] + W[l][0] @ np.array([0, -1, 0]) for l in ('RA', 'LA')]); print(f"  {m['name']} at {m['t']:.2f}s: hand reaches {-r[:,2].min():.2f} studs forward" + (f', sword tip {-tip(W)[2]:.2f}' if c.d.get('prop') == 'sword' else ''))
        if m['name'] == 'Hit' and -r[:, 2].min() < 1.9 and not (c.d.get('prop') == 'sword' and -tip(W)[2] > 3.6): bad.append('hit is timid: push the shoulder forward (slide) or turn the body more')
    if c.loop:
        a, b = c.pose(0)[1], c.pose(c.dur-1e-6)[1]; e = max(np.abs(a[k][1]-b[k][1]).max() for k in a); print(f'  loop seam {e:.4f} studs')
        if e > .02: bad.append('loop does not close')
    for (t0, J0, _), (t1, J1, _) in zip(F, F[1:]):
        for k in LIMBS:
            a = math.degrees(math.acos(max(-1, min(1, (np.trace(J0[k][0].T @ J1[k][0])-1)/2))))
            if a > 90: bad.append(f'{k} jumps {a:.0f} deg in one 60 fps frame at {t1:.2f}s')
    for t, J, _ in F:
        for k in LIMBS:
            s = np.linalg.norm(J[k][1]); lim = 1.35 if k[1] == 'A' else 1.8
            if s > lim: bad.append(f'{k} slides {s:.2f} studs at {t:.2f}s: limb looks detached (limit {lim})'); break
    print('  ' + ('PROBLEMS:\n   - ' + '\n   - '.join(dict.fromkeys(bad)) if bad else 'ok')); return not bad

def bake(c, fps=30):
    K = []; T = sorted(set(round(t, 4) for t in c.frames(fps)) | {round(m['t'], 4) for m in c.d.get('markers', [])} | ({round(t, 4) for t in c.t} if not c.loop else set()))
    T = [t for i, t in enumerate(T) if i == 0 or t-T[i-1] > .004 or t in c.t]
    for t in T:
        J, _ = c.pose(min(t, c.dur-1e-7) if c.loop else t); P = {}
        for k, (R, p) in J.items():
            C = CR['r' if k[0] == 'R' and k in LIMBS else 'l' if k in LIMBS else 't']; r = C.T @ R @ C; q = C.T @ p
            P[ROBLOX.get(k, k.capitalize())] = [round(float(x), 4) + 0 for x in (*q, *r.flatten())]
        m = [m['name'] for m in c.d.get('markers', []) if abs(m['t']-t) < 1e-3]; K.append({'t': t, 'p': P, **({'m': m} if m else {})})
    return {'name': c.name, 'loop': c.loop, 'priority': c.d.get('priority', 'Action'), 'keys': K}

def model(clips, folder):
    """A normal Studio model file: a Folder of KeyframeSequences. No code, nothing to paste."""
    PR = {'Core': 1000, 'Idle': 0, 'Movement': 1, 'Action': 2, 'Action2': 3, 'Action3': 4, 'Action4': 5}; n = [0]
    def it(cls, props, kids=''): n[0] += 1; return f'<Item class="{cls}" referent="R{n[0]}"><Properties>{props}</Properties>{kids}</Item>'
    nm = lambda x: f'<string name="Name">{x}</string>'
    def pose(name, v, kids='', w=1):
        v = v or [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]; T = ('X', 'Y', 'Z', 'R00', 'R01', 'R02', 'R10', 'R11', 'R12', 'R20', 'R21', 'R22')
        return it('Pose', nm(name) + '<CoordinateFrame name="CFrame">' + ''.join(f'<{a}>{b}</{a}>' for a, b in zip(T, v)) + f'</CoordinateFrame><token name="EasingDirection">0</token><token name="EasingStyle">0</token><float name="Weight">{w}</float>', kids)
    out = ''
    for c in clips:
        d = bake(c); K = ''
        for k in d['keys']:
            P = k['p']; tor = pose('Torso', P['Torso'], ''.join(pose(a, b) for a, b in P.items() if a != 'Torso'))
            K += it('Keyframe', nm('Keyframe') + f'<float name="Time">{k["t"]}</float>', pose('HumanoidRootPart', None, tor, 0) + ''.join(it('KeyframeMarker', nm(m) + '<string name="Value"></string>') for m in k.get('m', [])))
        out += it('KeyframeSequence', nm(d['name']) + f'<bool name="Loop">{str(d["loop"]).lower()}</bool><token name="Priority">{PR[d["priority"]]}</token>', K)
    return '<roblox version="4">' + it('Folder', nm(folder), out) + '</roblox>'

if __name__ == '__main__':
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('cmd', choices=['sheet', 'video', 'check', 'model']); a.add_argument('clips', nargs='+'); a.add_argument('-o'); a.add_argument('-n', type=int, default=8); a.add_argument('--folder', default='AnimePack')
    o = a.parse_args(); C = [Clip(f) for f in o.clips]
    if o.cmd == 'check': sys.exit(0 if all([check(c) for c in C]) else 1)
    if not o.o: sys.exit('give an output file with -o')
    if o.cmd == 'sheet':
        import cv2; S = [strip(c, o.n) for c in C]; w = max(s.shape[1] for s in S); cv2.imwrite(o.o, np.vstack([np.pad(s, ((0, 8), (0, w-s.shape[1]), (0, 0)), constant_values=255) for s in S]))
    if o.cmd == 'video':
        p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', '960x480', '-r', '30', '-i', '-', '-pix_fmt', 'yuv420p', o.o], stdin=-1); c = C[0]
        F = [np.hstack([draw(c.pose(t)[1], c.d.get('prop'), y, (480, 480), 48) for y in (-90, 148)]).tobytes() for t in c.frames()]; F = F[:-1] if c.loop else F + [F[-1]]*12
        for _ in range(4): p.stdin.write(b''.join(F))
        p.stdin.close(); p.wait()
    if o.cmd == 'model': open(o.o, 'w').write(model(C, o.folder))
    print('wrote', o.o)
