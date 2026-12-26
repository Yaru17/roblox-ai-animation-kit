# Movement: how each move works

Numbers marked **pack** are in the bundled scripts. The rest come from the sources in `source-map.md` and are starting points to tune.

| Move | Starts when | What happens | Clip | Camera |
|---|---|---|---|---|
| Walk / run / sprint | key held and moving | 12 / 20 / 36 studs/s (**pack**) | NormalRun, AnimeSprint | field of view 70 / 76 / 88 over 0.35 s (**pack**) |
| Double jump | Space in the air, once | up speed 55 (**pack**; a normal jump starts near 50) | DoubleJump | small shockwave under the feet |
| Hard landing | fell 25+ studs | speed 6 for 0.4 s (**pack**) | Landing | short downward kick |
| Wall run | airborne, W held, wall within 3.5 studs, moving 6+ | 85% of gravity cancelled, 1.6 s at most (**pack**) | WallRunLeft/Right | tilt away from the wall, 10-15 degrees is enough |
| Wall jump | Space on a wall | 42 away + 52 up; keys ignored 0.2 s; same wall not twice (**pack**) | WallJump | tilt back to level |
| Phase dash | Q | 35 studs in 0.25 s, server cooldown 3 s, only through walls marked phaseable (**pack**) | PhaseDash | field of view +10, back in 0.2 s |
| Slide | crouch while sprinting | start at 24-36 studs/s, 0.4-1 s, slows late not early (`1 - progress^2.8`), cooldown ~1-3 s | SlideStart then SlideLoop | drops with him, tilt ~5 |
| Roll | crouch within 0.4 s of a hard landing | 0.4 s, replaces the landing slow-down. A reward for timing | Roll | none, let the body turn |
| Dodge | double-tap a direction inside 0.25 s, or a key | ~20 studs in 0.2-0.3 s, about 0.1 s of no damage, costs stamina | DodgeLeft/Right/Back | hold still, the body moves in frame |
| Vault | fast (28+), low ray hits, head-height ray is clear | short push forward and up, 0.1 s | Vault | dips and comes back |
| Ledge climb | body ray hits a wall, ray 2 studs above the head is clear | snap to the edge in 0.08 s, hold, climb on Space | LedgeClimb | look up, then over |

## What makes it feel good
- **Momentum:** speed builds over a second or two and is lost by stopping, not by turning. Example: 8 to 45, gaining 25 per second, losing 20.
- **Forgiveness:** accept Space 0.1 s before landing and 0.1 s after leaving an edge.
- **Air control** around 0.3 of the ground value: steerable, not floaty.
- **Blend walk and run by weight** instead of switching clips: no pop.
- **Chain rule:** every move should end in a pose another move can start from. Slide into jump, wall jump into dash, dash into slash.

## Building a new move into the scripts
Slide, roll, dodge, vault and ledge climb have clips but **no script in the pack yet**. When you add one:
- Tell other scripts through attributes on the character, like the pack does: `SpeedOverride` (a number the speed script obeys), `Dashing`, `WallRunning`, `CanWallJump`. Don't write WalkSpeed yourself.
- Move the body with `LinearVelocity` for a short, fixed time and remove it afterwards, also when the character dies.
- Anything that gives an advantage (no damage, passing through walls, cooldown) is decided on the server.
