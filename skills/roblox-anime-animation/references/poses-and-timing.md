# Poses and timing

## The five poses
1. **Start** - the pose he was already in. Combos start from where the last hit ended, not from idle.
2. **Wind-up** - the opposite of the move: before going right, go left; before going up, sink. Longest part of a heavy hit.
3. **Contact** - the picture people remember. Most extreme pose of the whole move.
4. **Follow-through** - the body carries on 10-20 degrees past contact and slows down. This is what gives weight.
5. **Settle** - back to guard, soft.

Speed up into contact (`in`), slow down out of it (`out`). An even speed all the way is what makes a move look like a robot arm.

## On block bodies
- **No elbows, no knees.** Fake them by sliding limbs out of the socket: arms up to about 1.3 studs, legs about 1.8. Past that they look detached.
- **The body does the hitting.** Turn the torso 70-110 degrees from wind-up to contact. An arm swinging on a still body reads as a toy.
- **Hips follow by about a third** of the shoulder turn, or the legs cross.
- **Wide feet.** One forward, one back (25-55 degrees each), hips low. Straight legs side by side kill any fighting pose.
- **The head stays on the target** while everything else turns. This one thing makes a fighter look aware.
- **Sword:** hand low and forward, blade up at about 30-40 degrees in guard. The blade should point somewhere useful in every key.
- **Exaggerate.** If it looks slightly too much on the still, it looks right at speed and on a phone.
- **Runs:** the body is lowest just after the foot lands and highest while both feet are off the ground. The other way round feels like bouncing.
- **Idles** need two poses and a slow breath (1.2-2 s). Never fully still, never busy.
- Asymmetry: arms and legs should not reach their extremes in mirror image, except in the run.

## Timing at 30 frames per second
| Move | Wind-up | To contact | Hold/follow | Settle | Total |
|---|---|---|---|---|---|
| Light slash | 0.07-0.09 | 0.05-0.06 | 0.10 | 0.17 | ~0.42 |
| Thrust | 0.09 | 0.05 | 0.12 | 0.20 | ~0.46 |
| Finisher | 0.42 (with the jump) | 0.08 | 0.22 | 0.28 | ~1.0 |
| Parry | none, it must answer at once | 0.05 | 0.15 | 0.20 | ~0.40 |
| Getting hit | none | 0.05 | 0.10 | 0.22 | ~0.36 |
| Hard landing | - | 0.07 | 0.17 | 0.31 | ~0.55 |

For a video, contact must last at least 2 frames or be held (hit-stop, see camera-light-fx), or viewers miss it.

## Measured from working Roblox games
Real R6 parkour clips, measured with `read_place.py --measure`. Angles in degrees, minus = forward, plus = back. Use them as a sanity range.

| Move | Length | Body lean | Body turn | Arms | Legs |
|---|---|---|---|---|---|
| Walk | 1.17 s | 2-3 | small | -35 to 20 | -28 to 47 |
| Run | 0.53-0.67 s | 21-32 | up to 27 each way | up to -153 to 50 | -70 to 99 |
| Sprint | 0.60 s | 15-20 | 16 each way | -134 to 42 | -45 to 86 |
| Wall run | 0.50-0.60 s | 0-23, rolled 14-24 | 7-15 | wall-side arm to -138 | like the run |
| Slide (start / loop) | 0.78 / 0.28 s | -75 / -80 (leaning back) | 57 / 81 | - | body 2 studs lower |
| Roll | 0.55-0.67 s | full turn | - | tucked | body 2.2 studs lower |
| Vault | 0.43 s | -70 to 35 | - | - | to -60 |
| Mantle / ledge climb | 0.33 / 0.43 s | 0-46 | - | from -158 | - |
| Side dodge | 0.28 s | 34 to the side | - | lead arm -143 | - |
| Back dash | 0.27 s | 13 back | - | - | - |
| Light landing | 0.28 s | small | - | - | dips 0.2 studs |

The AnimeSprint here is on purpose outside this range (lean 44-48, arms back at about 50, 0.44 s): that is the anime look.
To tie running to speed: `playback speed = real speed / speed the clip was made for`, and keep it between 0.8 and 1.4.
