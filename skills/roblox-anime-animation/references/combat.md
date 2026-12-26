# Combat

## A hit is a small table
Keep every attack as data and one script that plays it, so a new attack is a new row, not new code.

| Attack | Wind-up | Hit window | Recovery | Damage | Reach | Stun | Knockback | Arc |
|---|---|---|---|---|---|---|---|---|
| Slash1 | 0.15 | 0.10 | 0.17 | 10 | 8 | 0.3 | 8 | 110 |
| Slash2 | 0.13 | 0.10 | 0.19 | 10 | 8 | 0.3 | 8 | 110 |
| Slash3Thrust | 0.14 | 0.12 | 0.20 | 12 | 9 | 0.35 | 5 | 60 |
| Slash4Finisher | 0.50 | 0.15 | 0.35 | 25 | 10 | 0.8 | 45 | 150 |

Times match the clips' `Hit` and `CanCancel` markers. Damage values are a starting point for 100 health.

## Rules of the fight
- **Combo:** the next press counts from `CanCancel` until 0.8 s later, then it starts again at Slash1. After the finisher, 1 s of rest.
- **Lunge:** push 18 studs/s for 0.15-0.2 s on the last hits, so a hit that looks good also connects.
- **Give each attack a number.** If he is stunned or dodges, the number changes and a late hit from the old attack is dropped.
- **Block:** only from the front (within about 75 degrees). Half damage, drains a guard bar: about 10 of 100 per hit, refills 10 per second. Empty bar = 2 s Stunned.
- **Parry:** a block pressed at most 0.25 s before the hit. No damage, attacker Stunned 1 s. It must look different at once: Parry clip, brighter spark, higher sound.
- **Slow the attacker:** about 16 walking, 12 attacking, 8 blocking.
- **Dodge:** about 0.1 s without damage, costs stamina.
- **Finisher can't be interrupted** once it is in the air, but its long wind-up can be punished.

## Server and client
Client: plays the clip at once, asks "I attack". Server: checks alive, not stunned, cooldown over, target within reach and angle, **then** damages.
Never trust a damage number or target sent by a client, and limit how often it may ask. Some public combat kits skip that limit; add it.
Find targets with one overlap check in front of him on the server (box about 5 x 5 x reach) and hit each target once per attack.

## Power kits
Give a character 3-4 powers with one idea behind them and one job each: get close, hit, break a guard, last resort.
Show a power in four beats: **sign** (glow, stance, 0.2-0.4 s), **release**, **impact**, **aftermath** (smoke, cooldown pose).
One colour per character, so viewers know whose power it is in one frame. Invent names and shapes; don't rebuild a known anime attack.

**Cannon:** CannonAim, then CannonFire at the `Fire` marker: flash 2 frames, body thrown back, camera kick that halves about every third of a second.
Charge for 0.3-0.6 s with a light growing in the barrel; the shot is only as strong as the wait.

## Staging a fight for video
Wide shot to show both and the distance; attacks at chest height; close only for parry, faces and the last hit.
Alternate who is winning every 5-8 seconds. Every hit gets an answer: block, stagger, or a step back. No blood needed: sparks, dust, cloth, light.
