<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "The price of leaving a fight: the engaged defend grid", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "With our army (2x the attacker) in a fight at its post, leaving to defend the lab pays while that fight is small (0.25x our metal: +2,390 to +5,314), pays at 0.5x only if everything goes against a small or mid attack, and loses heavily at 1x (-860 to -5,616). Keeping 1.2x the fight at the post and sending the rest is worse than going whole at 0.5x."} -->
# The price of leaving a fight: the engaged defend grid

- **Date:** 2026-11-30. Scenario `game-patches/arena_scenarios/s6_engrid.lua`: the defend scenario with an enemy group
  fighting our army at its post from the start (0.25 / 0.5 / 1x our metal) x the attacker 0.5 / 1 / 3x the lab x our
  arrival -30 / +30 s; ours 2x the attacker; no feints. A try ends when both the lab attack and the post fight are
  decided (or 180 s), so the net counts what the post fight did to those left behind and what the leavers lost.
- **Arms (scripted, no model):** held (all stay), sent (all leave for the lab), split (the units nearest the post fight
  stay until their metal is 1.2x what fights there, the rest leave; nothing leaves when nothing is over).
- **Runs:** 30 (10 seeds x 3 arms), 360 complete triples, 20 per cell, no incomplete runs;
  `runtime/armynet/defend-table-s6_engrid.txt`. No games: no loss-turn table; no model, no reader memory setting.

## Result (net minus held [90%], sent / split)

| post fight | attacker | -30 s | +30 s |
|---|---|---|---|
| 0.25x | 0.5x | +2,390 / +2,247 | +920 / +763 |
| 0.25x | 1x | +3,348 / +2,212 | +481 / +386 |
| 0.25x | 3x | +5,314 / +4,343 | +468 / +535 |
| 0.5x | 0.5x | +1,358 / -383 | +620 / +328 |
| 0.5x | 1x | +2,180 / -608 | +278 / +68 |
| 0.5x | 3x | -1,223 / -1,328 | -176 / -135 |
| 1x | 0.5x | -860 / +297 | +122 / +338 |
| 1x | 1x | -3,834 / -1,080 | -472 / -230 |
| 1x | 3x | -5,616 / -716 | -1,418 / -14 |

At 1x, split sends nothing (1.2x the post fight is more than we have), so it is held plus noise.

## The leaving price the rules use

`tools/armynet/defend_grid.py` writes L(e, delay, size) = the idle grid's sent gain at ratio 2 minus this grid's sent
gain, e the post fight's metal over ours (0 costs 0). At size 1x, delay -30 / +30: e 0.25 357 / 2,530; e 0.5 1,525 /
2,733; e 1 7,539 / 3,484 (3x reaches 9,400 at e 1). Measured at ours 2x the attacker only: at 1x the price is
extrapolated (clamped at the ratio-2 values).
