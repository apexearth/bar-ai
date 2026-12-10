<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "A group busy shooting a building is a better fight than the same group in the open", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "In the defend grid at even size, the exchange when we arrive while they are on the lab is 1.28-1.88x the exchange when we meet them first (no interval overlap at any attacker size); at 2:1 the gain is 1.12-1.45x. The fight guards' commit and arrive pricing do not know this."} -->
# A group busy on a building is a better fight

- **Date:** 2026-11-30. `tools/armynet/busy_exchange.py` on the 48-cell defend grid (s6_defend), the scripted sent arm,
  real attacks. Exchange = their metal killed over ours lost, summed over tries, 90% bootstrap over tries. Meet first:
  we arrive 30 s before them; busy: we arrive at 0 or +30 s, with them on the lab. No games: no loss-turn table.

| ours | attacker / lab | meet first | busy | busy / first |
|---|---|---|---|---|
| 1x | 0.5 | 1.04 [0.80, 1.30] | 1.93 [1.40, 2.92] | 1.85 |
| 1x | 1 | 1.00 [0.86, 1.17] | 1.28 [1.11, 1.48] | 1.28 |
| 1x | 2 | 0.69 [0.60, 0.80] | 1.29 [1.17, 1.44] | 1.88 |
| 1x | 3 | 0.84 [0.72, 0.97] | 1.15 [1.08, 1.22] | 1.37 |
| 2x | 0.5 | 2.83 | 3.24 | 1.14 |
| 2x | 1 | 1.75 | 2.54 | 1.45 |
| 2x | 2 | 1.73 | 1.94 | 1.12 |
| 2x | 3 | 1.22 | 1.56 | 1.27 |

## For the fight guards

Commit (break off under 0.6x the visible enemy metal within 800), arrive and gather (1.0x the believed enemy metal
near the target) and breach (1.2x) all compare metals and none looks at what the enemy is shooting, so a group busy on
a building is priced like the same group in the open. A factor of about 1.3-1.5 on enemy metal that is firing on a
building is what this grid supports, behind a flag, after the defend arms are read (Fable). Caveat: one unit type both
sides (Warriors) and a building with no weapon; a building that shoots back changes it.
