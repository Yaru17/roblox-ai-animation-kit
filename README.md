# Roblox AI Animation Kit

Skills and tools for making Roblox-style animation with Claude: story shorts, fights, jumps, crowds, cameras and playable moves.
Collected in one place, with credit to everyone who made them.

![A duel made with this kit](docs/preview.jpg)

## Install

You need [Claude Code](https://claude.com/claude-code).

- **Windows:** right-click `install.ps1` and choose **Run with PowerShell**
- **Mac or Linux:** run `bash install.sh`

Then restart Claude Code and ask for what you want, for example *"make a 10 second Roblox sword fight"*.

You can also copy just one folder from `skills/` into `~/.claude/skills/`.

## What is inside

| Skill | What it does | Made by |
|---|---|---|
| `roblox-ai-animation` | **Start here.** Picks the right skill and turns written moves into motion | this kit |
| `roblox-anime-animation` | 28 ready R6 moves, a preview tool, movement scripts for games | this kit |
| `bang-animation-roblox` | "In this town..." shorts made fully in code | Bang Tutorial |
| `roblox-in-this-town` | The same kind of short, built in Roblox Studio | laSenu |
| `roblox` | Quick blocky clips with one-word captions | Artem Novitckii |
| `roblox-animation` | R6 and R15 moves made in Blender | SyphoDev |
| `roblox-cutscene` | Cinematic scenes inside a Roblox game | SyphoDev |
| `roblox-vfx`, `roblox-sfx` | Effects and sounds | SyphoDev |
| `roblox-skills-setup` | One-time setup for the four SyphoDev skills | SyphoDev |

`libraries/` holds code for people building games: **Flipper** (springy movement), **Fusion** (menus and buttons) and the camera scripts from **Roblox Core-Scripts** (an old 2018 copy, good for learning).

## The motion engine (one extra step)

The best fight movement comes from [animation-mcp](https://github.com/ThatGuyTHD/animation-mcp) by ThatGuyTHD. Its license does not let other people hand out copies, so it is not in this kit. This downloads it from its own page:

```bash
bash tools/get-animation-mcp.sh        # Windows: tools\get-animation-mcp.ps1
```

To see the example fight, run this in the kit folder and open `http://localhost:8000/examples/demo.html`:

```bash
python -m http.server 8000 -d skills/roblox-ai-animation
```

## Sharing rules

- **Share it for free.** Do not sell this kit or put it in a paid bundle: the SyphoDev skills do not allow it.
- Keep the license files, `CREDITS.md` and the link to the [SyphoDev YouTube channel](https://www.youtube.com/@SyphoDev).
- Videos and games you make with it are yours, including ones that earn money.
- Make your own characters. This kit has no connection with Roblox Corporation.

## Something missing?

I know this kit may still be missing something. Let me know in the [Issues](https://github.com/yarugaming69-creator/roblox-ai-animation-kit/issues) tab and I will update it.
