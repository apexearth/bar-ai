<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "How often is a closing enemy group a real attack on a costly building?", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Players' replays: a group closing on a costly building hits it within 60 s in 25% of moments at 1,000-1,500, 45% at 600-1,000 and 56% under 600; larger groups are more often real. 1v1 runs lower than team games."} -->
# How often is a closing enemy group a real attack?

- **Date:** 2026-11-30. `tools/armynet/feint_rate.py`; `runtime/armynet/feint-rate.txt` / `.json` (the json is what
  `defend.py`'s grid rules read as P(real)).
- **Moments:** every 10 s from minute 3, per side: a building of ours costing 60 s of income and 300 metal or more, with
  enemy armed mobile metal within 1,500 of at least 300 and up by a quarter or more on 20 s earlier (as `at_risk.py`).
  One per building per minute. Real = an enemy hits that building within the next 60 s. Ground truth throughout
  (a label, never an input). Players: all 1,652 recordings; our games: own-games sets (G2 seat, rules army).
- No games played: no loss-turn table, no reader memory setting.

## P(real) (share real, n), all players

| distance | under 1x the building | 1-3x | over 3x | all sizes |
|---|---|---|---|---|
| under 600 | 0.51 (203) | 0.66 (59) | 0.59 (90) | 0.56 (352) |
| 600-1,000 | 0.37 (1,042) | 0.42 (566) | 0.55 (919) | 0.45 (2,527) |
| 1,000-1,500 | 0.19 (6,237) | 0.23 (3,133) | 0.35 (3,799) | 0.25 (13,169) |

1v1, all sizes: 0.45 / 0.36 / 0.16; team games 0.57 / 0.46 / 0.25. Our games are thin (G2 n 38, rules army 212).
