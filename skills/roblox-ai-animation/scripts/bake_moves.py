#!/usr/bin/env python3
"""Turn move charts into motion data for a six-block R6 body.

    python bake_moves.py charts.json -o moves.anim.json --engine PATH_TO_animation-mcp

charts.json   {"NameA": [pose, pose, ...], "NameB": [...]}   poses are written the way animation-mcp's manual says
moves.anim.json   60 rows a second. Space: +Y up, the character faces +Z, feet on y = 0, its right hand on -X.
                  row = torso [x y z | qx qy qz qw], then for RA LA RL LL H: slide [x y z | qx qy qz qw]

Needs animation-mcp (by ThatGuyTHD, not included: see tools/get-animation-mcp) and Python 3.11+ with numpy, pillow and mcp.
MIT License. This file only calls the engine; it contains none of its code.
"""
import argparse, json, sys
from pathlib import Path

PARTS = {'RA': 'Right Arm', 'LA': 'Left Arm', 'RL': 'Right Leg', 'LL': 'Left Leg', 'H': 'Head'}
turn_v = lambda v: (-v[0], v[1], -v[2])              # the engine faces -Z; we face +Z
turn_q = lambda q: (-q[0], q[1], -q[2], q[3])


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('charts'); a.add_argument('-o', '--out', default='moves.anim.json')
    a.add_argument('--engine', default='animation-mcp', help='folder of animation-mcp'); a.add_argument('--style', default='anime')
    o = a.parse_args()
    server = Path(o.engine).expanduser().resolve() / 'server'
    if not (server / 'animation_mcp').is_dir():
        sys.exit(f'animation-mcp was not found in {server.parent}. Run tools/get-animation-mcp first, or pass --engine.')
    sys.path.insert(0, str(server))
    from animation_mcp import kinematics as K, library
    from animation_mcp.stage import bridge

    rig = library.Library().rig('r6_classic'); root = rig.root_joint
    out = {'fps': 60, 'pivots': {k: turn_v(rig.pivot(n)) for k, n in PARTS.items()}, 'torso': turn_v(rig.pivot(root)), 'clips': {}}
    for name, poses in json.loads(Path(o.charts).read_text(encoding='utf-8')).items():
        doc = dict(name=name, rig='r6_classic', style=o.style, poses=poses, fx=[{'fx': 'breathe', 'amount': .6}], fps=60, loop=False)
        sheet, perf, _ = bridge.performance(rig, doc); rows = []
        for f in range(sheet.frames):
            q, r = perf.quats[f], perf.root[f]
            row = [*turn_v([x + y for x, y in zip(rig.pivot(root), r)]), *turn_q(K.qnorm(q.get(root, K.IDENTITY)))]
            for n in PARTS.values():
                row += [*turn_v(perf.slides[f].get(n, (0, 0, 0))), *turn_q(K.qnorm(q.get(n, K.IDENTITY)))]
            rows.append([round(float(x), 4) for x in row])
        out['clips'][name] = rows; print(f'{name}: {len(rows)} frames, {len(rows) / 60:.1f} s')
    Path(o.out).write_text(json.dumps(out, separators=(',', ':')), encoding='utf-8'); print('saved', o.out)


if __name__ == '__main__':
    main()
