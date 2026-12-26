# Clip format

```json
{ "name": "Uppercut", "loop": false, "priority": "Action2",
  "markers": [{ "t": 0.14, "name": "Hit" }],
  "keys": [
    { "t": 0,    "ease": "out",   "torso": { "lean": 8, "turn": -20 }, "RA": { "swing": 20, "slide": [0, 0, -0.2] } },
    { "t": 0.14, "ease": "out",   "torso": { "lean": -6, "turn": 40 }, "RA": { "swing": -150, "slide": [0, 0.4, 0.5] } },
    { "t": 0.40, "torso": { "lean": 0, "turn": 0 }, "RA": { "swing": 0, "slide": [0, 0, 0] } } ] }
```
**A field you leave out keeps its value from the key before.** Write only what changes, but remember to bring things back at the end.

| Field | Meaning |
|---|---|
| `torso.lean` | + forward, degrees. 360 = a full front flip |
| `torso.turn` | + swings the right shoulder forward. A right-hand hit winds up at about -60 and lands at +35 or more |
| `torso.roll` | + tips him to his left, - to his right |
| `torso.x y z` | shift in studs: right, up, forward |
| `torso.air` | height of the lowest foot above the ground (grounded clips only) |
| `head.pitch`, `head.turn` | + looks down / + looks to his left. The head does not follow the torso, so 0 keeps him looking ahead. In a flip, give the head the same angle as `lean` |
| `RA LA RL LL` | right arm, left arm, right leg, left leg |
| `.swing` | 0 = hanging straight down, - = forward, + = back. -90 = straight ahead, -180 = straight up |
| `.out` | + away from the body, - across it |
| `.twist` | turns the limb around its own length; for a sword hand this aims the blade |
| `.slide` | `[out, up, forward]` in studs: pulls the limb out of its socket. This is how blocks "bend" |

| Setting on the clip | Meaning |
|---|---|
| `loop` | last key must equal the first. Loops are smoothed through every key |
| `spline` | `true` gives that smoothing to a one-shot; one-shots normally use `ease` per key |
| `ease` | `in` (speeds up), `out` (slows down), `inout`, `linear`, `hold`. It shapes the stretch **from this key to the next** |
| `free` | `false`: feet are put on the ground for you. `true`: airborne or on a wall, you set `torso.y` |
| `legs` | default: legs stay upright whatever the torso does. `"body"`: legs follow the torso; needed for flips and rolls |
| `pelvis` | how much of the body turn the hips take, default 0.35. Higher and the legs start to cross |
| `prop` | `"sword"` or `"cannon"` in the right hand, preview only. `trail: true` draws the sword path |
| `priority` | Roblox AnimationPriority: Idle, Movement, Action, Action2, Action3, Action4 |

Feet on the ground: with `free: false` the lowest corner of either foot is set to ground + `air`, so the body rises and sinks by itself
when you raise or slide a leg. To crouch lower, push the legs up (`slide` up, about 0.4-1.2) instead of moving the torso down.
