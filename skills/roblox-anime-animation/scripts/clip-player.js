// Plays the same clip JSON on any three.js (or other) R6 character, for rendered videos.
//   import { sampleClip } from './clip-player.js'
//   const parts = sampleClip(clip, t)      // {torso, head, RA, LA, RL, LL} -> {m: 3x3 rows, p: [x,y,z]}
// Space: studs, +X = his right, +Y up, -Z forward, feet on the ground at y = -3. Part centres, not joints.
// For a character that faces +Z, rotate its root by 180 degrees around Y.
const RIG = { RA: [[1, .5, 0], [-.5, .5, 0]], LA: [[-1, .5, 0], [.5, .5, 0]], RL: [[1, -1, 0], [.5, 1, 0]], LL: [[-1, -1, 0], [-.5, 1, 0]], head: [[0, 1, 0], [0, -.5, 0]] };
const LIMBS = ['RA', 'LA', 'RL', 'LL'], R = Math.PI / 180;
const rx = d => { const c = Math.cos(d * R), s = Math.sin(d * R); return [[1, 0, 0], [0, c, -s], [0, s, c]]; };
const ry = d => { const c = Math.cos(d * R), s = Math.sin(d * R); return [[c, 0, s], [0, 1, 0], [-s, 0, c]]; };
const rz = d => { const c = Math.cos(d * R), s = Math.sin(d * R); return [[c, -s, 0], [s, c, 0], [0, 0, 1]]; };
const mm = (...M) => M.reduce((A, B) => A.map(r => [0, 1, 2].map(j => r[0] * B[0][j] + r[1] * B[1][j] + r[2] * B[2][j])));
const mv = (A, v) => A.map(r => r[0] * v[0] + r[1] * v[1] + r[2] * v[2]), tr = A => [0, 1, 2].map(i => A.map(r => r[i])), add = (a, b, k = 1) => a.map((x, i) => x + k * b[i]);
const EASE = { linear: u => u, in: u => u ** 2.4, out: u => 1 - (1 - u) ** 2.4, inout: u => u * u * (3 - 2 * u), hold: u => u < 1 ? 0 : 1 };
function build(c) {                       // key -> flat numbers; a field left out keeps its last value
  if (c._k) return c._k;
  const k = { torso: { lean: 0, turn: 0, roll: 0, x: 0, y: 0, z: 0, air: 0 }, head: { pitch: 0, turn: 0 } };
  for (const l of LIMBS) k[l] = { swing: 0, out: 0, twist: 0, slide: [0, 0, 0] };
  return c._k = c.keys.map(q => {
    for (const p in k) Object.assign(k[p], q[p] ?? {});
    return { t: q.t, e: q.ease ?? c.ease ?? 'inout', v: [...Object.values(k.torso), ...Object.values(k.head), ...LIMBS.flatMap(l => [k[l].swing, k[l].out, k[l].twist, ...k[l].slide])] };
  });
}
function at(c, t) {
  const K = build(c), n = K.length - 1, D = K[n].t; t = c.loop ? ((t % D) + D) % D : Math.min(Math.max(t, 0), D);
  let i = 0; while (i < n - 1 && K[i + 1].t <= t) i++;
  const a = K[i], b = K[i + 1], h = b.t - a.t, u = (t - a.t) / h;
  if (!(c.spline ?? c.loop)) { const e = EASE[a.e](u); return a.v.map((x, j) => x + (b.v[j] - x) * e); }
  const g = j => { if (c.loop) { const q = Math.floor(j / n), m = j - q * n; return { t: K[m].t + D * q, v: K[m].v }; } const m = Math.min(Math.max(j, 0), n); return { t: K[m].t + (j - m) * .05, v: K[m].v }; };
  const p = g(i - 1), q = g(i + 2), u2 = u * u, u3 = u2 * u;
  return a.v.map((x, j) => { const y = b.v[j], m1 = (y - p.v[j]) / (b.t - p.t) * h, m2 = (q.v[j] - x) / (q.t - a.t) * h; return (2 * u3 - 3 * u2 + 1) * x + (u3 - 2 * u2 + u) * m1 + (3 * u2 - 2 * u3) * y + (u3 - u2) * m2; });
}
export function sampleClip(c, t) {
  const v = at(c, t), [lean, turn, roll, x, y0, z, air, hp, ht] = v, T = mm(ry(turn), rx(-lean), rz(roll)), Tt = tr(T), J = { head: [mm(Tt, ry(ht), rx(-hp)), [0, 0, 0]] };
  LIMBS.forEach((l, i) => {
    const [sw, out, tw, so, su, sf] = v.slice(9 + 6 * i, 15 + 6 * i), m = l[0] == 'R' ? 1 : -1; let M = mm(rz(m * out), rx(-sw), ry(m * tw)), P = [m * so, su, -sf];
    if (l[1] == 'L' && c.legs != 'body') { const Q = mm(Tt, ry(turn), ry(-turn * (1 - (c.pelvis ?? .35)))); M = mm(Q, M); P = mv(Q, P); }
    J[l] = [M, P];
  });
  const world = y => { const p = [x, y, -z], W = { torso: { m: T, p } }; for (const k in RIG) { const [a, b] = RIG[k], M = mm(T, J[k][0]); W[k] = { m: M, p: add(add(p, mv(T, add(a, J[k][1]))), mv(M, b), -1) }; } return W; };
  let W = world(y0); if (c.free) return W;
  let low = 1e9; for (const l of ['RL', 'LL']) for (const a of [-.5, .5]) for (const b of [-.5, .5]) low = Math.min(low, W[l].p[1] + mv(W[l].m, [a, -1, b])[1]);
  return world(y0 - 3 + air - low);
}
