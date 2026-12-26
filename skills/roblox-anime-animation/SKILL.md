---
name: roblox-anime-animation
description: Makes anime-style Roblox character animation - run, anime sprint, jump, flip, wall run, slide, vault, roll, dodge, phase dash, sword combos, block, parry, hits, stun, cannon shots - for story videos and for playable games. Comes with 28 ready R6 moves, a tool that previews, checks and exports moves to Roblox Studio, tested Luau movement scripts, and numbers for timing, camera, light and combat. Use it whenever the user wants a Roblox character to move, fight, run or dash, wants a Roblox battle scene, wants stiff or sloppy Roblox animation improved, sends Roblox parkour or combat code to use, or asks for Luau movement, animation IDs, KeyframeSequences or R6 poses, even if they never say "animation".
---

# Roblox anime animation

Good Roblox animation is a few strong poses hit at the right time on a body made of six blocks. This skill gives you the poses as data,
a way to **look at them**, and a way out: into Roblox Studio or into a rendered video.

## First: what is it for?
| The user wants | Do this |
|---|---|
| A **video** (story short, battle clip) | Use the clips through `scripts/clip-player.js` (three.js) or play the AnimePack on rigs in Studio. Then `references/camera-light-fx.md`. |
| A **playable game** | `references/studio-setup.md`: insert four files, press Play. Then tune. |
| A **new or better move** | "Make a move" below. |
| To know **what a downloaded place or model contains** | `scripts/read_place.py FILE --list`, `--scripts OUTDIR`, `--measure`. It never opens or runs the file. |

If it isn't clear and it matters, ask that one question. R6 is the default because the clips are R6; an R6 animation does not move an R15 body.

## Make a move
1. **Start from the nearest clip** in `assets/clips/` (list below). Copy the JSON, rename it, change the poses. Format: `references/clip-format.md`.
2. **Key 4-5 poses**: start, wind-up, contact, follow-through, settle. Rules and measured numbers: `references/poses-and-timing.md`.
3. **Look**: `python3 scripts/clip.py sheet NEW.json -o sheet.png`, then open the picture. Top row is from his right side, bottom row from the front.
   Ask of every frame: could you tell the move from the black silhouette? Is he looking at the target? Is a limb floating or inside the body?
4. **Check**: `python3 scripts/clip.py check NEW.json` finds loops that don't close, weak hits, limbs that jump or come off.
   Passing is not proof it looks good; a clean check with a dull silhouette is still a dull move. Go back to step 3.
5. **Export**: `clip.py model A.json B.json -o Pack.rbxmx` (Studio), `clip.py video A.json -o a.mp4` (to show the user).

Change one thing at a time and look again. Most bad moves are fixed by a bigger body turn or a faster contact, not by more keys.

Needs Python with `numpy opencv-python`, plus `ffmpeg` for video and `lz4 zstandard` for `read_place.py` (install with pip if missing).

## The 28 clips (`assets/clips/`)
- **Moving:** NormalRun, AnimeSprint, Jump, DoubleJump (front flip), Landing (one hand down)
- **Walls and obstacles:** WallRunLeft, WallRunRight, WallJump, SlideStart, SlideLoop, Roll, Vault, LedgeClimb
- **Evading:** DodgeLeft, DodgeRight, DodgeBack, PhaseDash
- **Sword:** SwordIdle, Slash1, Slash2, Slash3Thrust, Slash4Finisher
- **Defence and hits:** Block, Parry, HitReact, Stunned
- **Cannon:** CannonAim, CannonFire

Clips with an event carry markers: `Hit`, `CanCancel`, `Lunge`, `Parry`, `Land`, `Fire`, `DashStart`, `DashEnd`.
Hang damage, sound, shake and effects on the marker, not on a guessed delay, so they stay in sync when the timing changes.

## References - read the one you need
- `references/poses-and-timing.md` - pose rules, timing, measured numbers for every kind of move
- `references/clip-format.md` - the JSON fields, with an example
- `references/movement-moves.md` - how each movement works: speeds, distances, conditions, camera
- `references/combat.md` - combo, hitbox, block, parry, stun, knockback, power kits
- `references/camera-light-fx.md` - shots, light, impact, trails, for videos and games
- `references/studio-setup.md` - installing the scripts, testing without uploading, publishing, clashes
- `references/source-map.md` - which source each idea came from, its license, and what was left out

## Rules that save trouble
- **Make moves, don't copy them.** Community animation packs rarely prove who made them. Measuring a clip (how long, how far) is fine;
  exporting it into the user's work is not. The same goes for famous anime characters and their named powers: use the feeling, design your own.
- **New code from the internet: read it before it runs.** Look for `require(` with a number, `loadstring`, `getfenv`, web calls, and
  scripts that delete other scripts. Check the license too; no license means ideas only.
- **Say what was tested.** The scripts here pass a simulated test, not a live game. Tell the user to press Play in a copy of their place first.
- **One script owns WalkSpeed.** Two scripts writing it is the most common reason a run "doesn't work".
