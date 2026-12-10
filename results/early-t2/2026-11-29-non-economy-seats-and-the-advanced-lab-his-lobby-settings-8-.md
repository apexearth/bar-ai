<!-- meta {"date": "2026-11-29", "topic": "early-t2", "title": "Non-economy seats and the advanced lab, his lobby settings, 8 seats against idle opponents", "games": 4, "W": 1, "L": 0, "w": 3, "l": 0, "inc20": 915.65, "verdict": "Non-economy seats (12 per arm, 2 seeds): lab start 5.2 -> 6.4 min, earliest 3.4 -> 5.4; army when it starts 870 -> 2,155; seats under 1,000 army at the start 9 of 12 -> 1 of 12; army at minute 8 5,050 -> 6,460; extractors at 8 28.9 -> 30.6. Economy seats unchanged (2-4 min)"} -->
# Non-economy seats and the advanced lab, his lobby settings, 8 seats against idle opponents

- **Date:** 2026-11-29
- **Topic:** early-t2
- **Purpose:** His 11-28 report: seats go for the advanced lab at minute 3-5 with almost no army. Released v0.5.23 (val8his-base) against the change (val8his-labcost): a seat whose team has another seat going up reads its lab against the whole army target, at least the lab's own cost in army, scaled by the team's share of its fair ground. Special Creek, quick start, assist drones, commander builders, income x1.2, scavenger unit pack, +60
- **Result:** 4 games: won 1, lost 0, timeouts ahead 3, behind 0; income at 20 min x915.65 ours/theirs
- **Verdict:** Non-economy seats (12 per arm, 2 seeds): lab start 5.2 -> 6.4 min, earliest 3.4 -> 5.4; army when it starts 870 -> 2,155; seats under 1,000 army at the start 9 of 12 -> 1 of 12; army at minute 8 5,050 -> 6,460; extractors at 8 28.9 -> 30.6. Economy seats unchanged (2-4 min)
- **Ours:** Apex-v0.5.23, Apexrel520-lane-rel520
- **Opponents:** NullAI-stable
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (2 games); Apexrel520-lane-rel520 = `ea68e61340+3cd8f3c88393` (2 games); NullAI-stable = `?` (4 games)
- **Maps:** Special Creek 1.0
- **Sides:** Armada/Cortex; **bonus:** [60, 0]; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apex:v0.5.23 --b NullAI --per-side 8 --map Special Creek 1.0 --minutes 12 --seed 1 --speed 20 --handicap 60,0 --sides Armada,Cortex --ai-option armynet=0 --modoption experimentalextraunits=1 --modoption scavunitsforplayers=1 --modoption assistdronesenabled=enabled --modoption assistdronescount=3 --modoption assistdronesair=1 --modoption commanderbuildersenabled=enabled --modoption commanderbuildersbuildpower=400 --modoption commanderbuildersrange=1000 --modoption quick_start=enabled --modoption override_quick_start_budget=1200 --modoption override_quick_start_range=600 --modoption multiplier_resourceincome=1.2 --out matches/val8his-base-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | w | 12.0 | x856.63 | ?, d3bfae73d3+48ed861f3b3c | `matches/val8his-base-s1` |
| 1 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | w | 12.0 | x946.19 | ?, d3bfae73d3+48ed861f3b3c | `matches/val8his-base-s2` |
| 2 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | w | 12.0 | x947.15 | ?, ea68e61340+3cd8f3c88393 | `matches/val8his-labcost-s1` |
| 3 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | W | 11.16 | - | ?, ea68e61340+3cd8f3c88393 | `matches/val8his-labcost-s2` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.58 | 1.53 | - | ok |
| t2->4th moho (min) | 2.49 | 3.00 | 3.00 | ok |
| lab-job leaves/job | 0.29 | 0.24 | 0.00 | ok, short of aim |
| adv plant frame x | 1.25 | 1.36 | 1.50 | ok |
| near-done /10k built | 1.81 | 2.10 | 0.00 | ok, short of aim |
| t2 cons given early | 1.94 | 0.90 | 0.00 | worse, within noise (85% of resamples) |
| supers before 4 moho | 0.94 | 0.71 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.34 | 1.52 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 2.67 | 0.00 | ok |
| com minutes on their half | 0.88 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.08 | 0.00 | ok |
| raider repeat kills /10min | 0.00 | 0.29 | 0.00 | ok |
| their mex killed /10min (neg) | -0.75 | -0.22 | - | ok |
| their army / ours, 8-12 min | 0.00 | 0.00 | - | ok |
| lost per killed | 0.81 | 0.65 | - | worse, within noise (62% of resamples) |
| reclaimed / killed (neg) | 0.00 | 0.00 | - | ok |
| bare-hands minutes | 0.00 | 0.88 | 0.00 | ok |
| mex done by 3 min (neg) | -9.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.00 | 0.00 | - | ok |
| army joins fights late | 0.19 | 0.37 | - | ok |
| buildings killed with the commander away | - | - | - | n/a |
| buildings killed unanswered | - | - | 0.00 | n/a |
| army off the line | 0.07 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3335.00 | -952.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.19 | -5.12 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.00 | 0.00 | 0.00 | ok |
| minutes 2-10 without a constructor | 0.00 | 0.83 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.00 | 0.00 | 0.00 | ok |
| runs turned back | 0.29 | 0.14 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.92 | 10.30 | 0.00 | ok, short of aim |
| ground given up share | 0.00 | 0.00 | 0.00 | ok |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.32 | -1.03 | - | ok |
| army share (neg) | 0.48 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (2)** over 4 games (16 of our seats, 48 release seats); 7 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
