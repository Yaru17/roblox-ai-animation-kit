---
name: roblox-ai-animation
description: Start here for any Roblox-style animation made with AI - fight scenes, story shorts, jumps, crowds, camera moves, playable moves. Picks the right skill in this kit, and turns written move charts into motion that plays on a six-block R6 body in three.js (no Roblox Studio needed). Use it when the user asks for a Roblox animation, a Roblox fight, an "In this town" short, stiff movement fixed, or does not know which Roblox skill to use.
---

# Roblox AI animation: start here

## 1. Pick the right skill
| The user wants | Use |
|---|---|
| A story short in the "In this town..." style, made in code | `bang-animation-roblox` |
| The same kind of story, built inside Roblox Studio | `roblox-in-this-town` |
| A quick blocky clip with one-word captions | `roblox` |
| Ready-made R6 moves, or movement scripts for a playable game | `roblox-anime-animation` |
| New R15 or R6 moves made in Blender | `roblox-animation` |
| A cinematic scene inside a Roblox game | `roblox-cutscene`, with `roblox-vfx` and `roblox-sfx` |
| A fight or acting scene in three.js with real weight | section 2 below |

`roblox-animation`, `roblox-cutscene`, `roblox-vfx` and `roblox-sfx` need `roblox-skills-setup` run once.

## 2. From a written chart to a moving body
1. Get the motion engine once: `tools/get-animation-mcp.sh` (Windows: `.ps1`). It is made by ThatGuyTHD and is **not** part of this kit.
2. Write one chart per character. Copy `examples/duel.charts.json`. Times are frames, 60 a second.
3. Turn charts into motion: `python scripts/bake_moves.py examples/duel.charts.json -o duel.anim.json --engine PATH_TO_animation-mcp`
4. Play it with `scripts/play-moves.js` on any body made of six blocks. `examples/demo.html` is a working example.

The two fighters share one clock. Put the victim's reaction on the same frame as the attacker's hit, with the same `stop`.

## 3. What makes it look good
Read `references/checklist.md` before building a scene. It is one page.

## Rules
- Design your own characters, faces and stories. Do not use Roblox's logo, real players' avatars, or famous characters.
- Look at still pictures of every shot before rendering the whole video.
- Avoid bright flashes and very fast camera swings. They hurt viewers' eyes.
- Keep each project's license file when you share it. See `CREDITS.md` in the kit.
