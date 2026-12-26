# Camera, light, impact

## Camera
| Moment | Shot | Lens (field of view) |
|---|---|---|
| Standing off | low, wide, both in frame, slow push in | 35-45 |
| Sprint | alongside or low in front, keeps ahead of him, small shake | 60-75 |
| Dash | camera stays, he crosses the frame; or one whip to follow | 70 up to 85 |
| Combo | three-quarter behind the attacker, at chest height | 45-55 |
| Parry | close on blades and eyes, still camera | 30-35 |
| Finisher | low in front for the jump, cut or tilt down on contact | 50 |
| Power | wide enough to see how big it is | 45-60 |

- Follow with a slight delay (a spring), never glued to the character. Lead him: leave space in the direction he moves.
- Cut **on** the movement, not after it. Keep both fighters on their own side of the screen between cuts.
- Vertical video: fighters nearer to each other, bodies filling 55-75% of the height, nothing important in the bottom fifth (captions and buttons).
- Before rendering, look at stills of every shot: the camera inside a prop, cropped heads and empty foregrounds are the usual faults.
- In a game: tilt up to 6 degrees with strafing, 10-15 on walls. Give players a switch to turn shake and tilt off.

## Light
Three lights are enough: a **key** from the side or behind, a **rim** in a second colour to cut the body from the background, a weak warm or cool **fill**.
Night works with a cool key, teal or violet rim and warm windows far away. Keep the ground a little darker than the characters.
Too bright is worse than too dark: if white clothes lose their folds, lower the key.
In Studio: Lighting technology Future (or Unified), `ColorCorrectionEffect` for mood, `BloomEffect` low, `Atmosphere` for depth.

## Impact - in this order, within a quarter of a second
1. **Hit-stop:** freeze both fighters 2-4 frames (light 0.05 s, finisher 0.12 s). Effects keep moving. Strongest trick there is.
2. **Flash and spark** at the contact point, 2-3 frames. Soft and small; no full-screen white strobing, and never more than three flashes a second.
3. **Shake:** 0.15-0.3 stud, fading out in 0.2 s. Only for hits that matter. A shake on every hit means none counts.
4. **Reaction:** HitReact, knockback, dust from the feet.
5. **Sound:** a short sharp hit plus a low thump, on the frame of contact.

An **impact frame** (one or two frames of strong two-colour picture) belongs to the single biggest hit of a scene.

## Speed
- **Sword trail:** ribbon from hilt to tip over the last 0.08-0.12 s, in the character's colour, thin at the old end. Game: a `Trail` with two attachments, on only from wind-up to follow-through.
- **Smear:** stretch the blade or limb on the one fastest frame only.
- **After-images:** 3-5 see-through copies, 0.03 s apart, gone in 0.25 s. For dashes only.
- **Motion blur in a render:** draw 3 moments inside each frame and average them. Costs three times the work; also smooths edges.
- **Ground:** dust on push-off and landing, a ring for a double jump. Contact with the ground sells speed better than lines in the air.
