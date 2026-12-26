# Putting it into Roblox Studio

Work in a **copy** of the place. The avatar must be R6 for the bundled animations: Studio > Avatar settings (older versions: Game Settings > Avatar) > R6.

## Install
Right-click the folder in Explorer > Insert > Insert from File:

| File in `assets/studio/` | Into |
|---|---|
| `1 - Insert into StarterCharacterScripts.rbxmx` | StarterPlayer > StarterCharacterScripts |
| `2 - Insert into ServerScriptService.rbxmx` | ServerScriptService |
| `3 - Insert into ReplicatedStorage.rbxmx` | ReplicatedStorage |
| `4 - Insert into ReplicatedStorage (AnimePack).rbxmx` | ReplicatedStorage |

Each file adds its contents straight into that folder. **AnimationLibrary must sit directly in StarterCharacterScripts**, next to MovementController.
If the user installed an older version of these scripts, delete it first: two copies fight over the speed.

Keys: Left Ctrl run, Left Shift sprint, Space jump, Space again double jump, W beside a wall in the air wall run, Space on the wall wall jump, Q phase dash.
Change them in `Config` and at the top of `PhaseDash`. **Turn off Shift Lock** (StarterPlayer > EnableMouseLockOption), it uses Left Shift.

## Test without uploading
With AnimePack in ReplicatedStorage and an R6 character, `AnimationLibrary` plays the clips directly **in Studio playtests only**. No IDs needed.
Phase dash only goes through parts whose CollisionGroup is `PhaseableWalls`. Give that to a test wall.

## Publish
A live game needs real animation IDs:
1. Open the Animation Editor (Avatar tab) on an R6 rig. Put a clip from AnimePack where the editor can load it: a Model or Folder called `AnimSaves` inside the rig.
2. Load it in the editor, then Publish to Roblox. **Publish under the same owner as the game** (the user, or the group), or it will not play.
3. Put the ID in the R6 row in `AnimationLibrary`.
4. Delete AnimePack from ReplicatedStorage; it is only for testing.

The user does the publishing. Don't upload to their account unless they ask for it.

## Use a clip from your own script
```lua
local track = animator:LoadAnimation(animation) -- humanoid:WaitForChild("Animator")
track.Priority = Enum.AnimationPriority.Action2
track:GetMarkerReachedSignal("Hit"):Connect(function() --[[ hitbox, sound, spark ]] end)
track:Play(0.05)
```
Fade in 0.05 s or less for attacks, 0.1-0.2 s for runs. Stop tracks when the character dies.

## If something is wrong
| You see | Likely reason |
|---|---|
| He moves but doesn't animate | R15 character, no ID, AnimePack missing, or the animation belongs to another owner |
| Speed jumps between values | another script sets WalkSpeed (an old sprint script, a parkour kit) |
| Default walk shows through | priority too low; the default Animate script uses Core and up |
| Dash stops at the wall | the wall isn't in `PhaseableWalls`, or the server script is missing |
| Limbs in wrong places | clip built for another rig, or custom joint offsets (C0/C1) |
| Edits to a script do nothing | edited the copy in the running game instead of StarterCharacterScripts |

Changing scripts: `assets/studio/scripts/` has the same code as text. Edit there, or in Studio; they are not linked.

Newer Roblox character controllers (the CCL beta, ground/air controllers) replace Humanoid movement. The pack is written for the normal Humanoid. Don't mix them.
