// Plays motion from bake_moves.py on a six-block body in three.js. MIT License.
//   const move = createMover(THREE, data)
//   move(body, 'Hero', seconds, { x: 0, z: 0, heading: Math.PI / 2 })
// body = { root, RA, LA, RL, LL, H }: three.js groups. root sits between the feet; the torso is a plain child of root.
// Each limb is a group whose own (0, 0, 0) is its joint: see `pivots` in the data for where the joints are.
export function createMover(THREE, data) {
  const parts = ['RA', 'LA', 'RL', 'LL', 'H'], a = new THREE.Quaternion(), b = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0);
  const torso = new THREE.Vector3(...data.torso);
  return (body, clip, t, { x = 0, z = 0, heading = 0 } = {}) => {
    const rows = data.clips[clip], f = Math.max(0, Math.min(rows.length - 1, t * data.fps)), i = Math.floor(f), u = f - i;
    const A = rows[i], B = rows[Math.min(i + 1, rows.length - 1)], n = (k) => A[k] + (B[k] - A[k]) * u;
    const quat = (k, out) => out.copy(a.set(A[k], A[k + 1], A[k + 2], A[k + 3])).slerp(b.set(B[k], B[k + 1], B[k + 2], B[k + 3]), u);
    const face = new THREE.Quaternion().setFromAxisAngle(up, heading), q = quat(3, new THREE.Quaternion());
    const p = new THREE.Vector3(n(0), n(1), n(2)).sub(torso.clone().applyQuaternion(q)).applyQuaternion(face);
    body.root.position.set(p.x + x, p.y, p.z + z); body.root.quaternion.copy(face).multiply(q);
    parts.forEach((name, j) => {
      const k = 7 + j * 7, P = data.pivots[name];
      body[name].position.set(P[0] + n(k), P[1] + n(k + 1), P[2] + n(k + 2)); quat(k + 3, body[name].quaternion);
    });
  };
}
