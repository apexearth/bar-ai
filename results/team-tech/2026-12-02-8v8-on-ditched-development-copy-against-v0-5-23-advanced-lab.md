<!-- meta {"date": "2026-12-02", "topic": "team-tech", "title": "8v8 on Ditched: development copy against v0.5.23, advanced lab timing", "games": 2, "W": 0, "L": 0, "w": 1, "l": 1, "inc20": 1.2, "verdict": "Two games, no winner at the 20 min cap. Seats ordering their own advanced lab before minute 8: 0.69 against 1.00; lab start 8.5 min against 3.8; more army at minutes 8-12. Kills even over the two games. Median seat income at 20 is half the release's (61 against 124) while the team sum is level or higher. Moved, not shown better."} -->
# 8v8 on Ditched: development copy against v0.5.23, advanced lab timing

- **Date:** 2026-12-02
- **Topic:** team-tech
- **Purpose:** Do fewer seats buy their own advanced lab early with the unreleased team-lab change, and what does it cost
- **Result:** 2 games: won 0, lost 0, timeouts ahead 1, behind 1; income at 20 min x1.20 ours/theirs
- **Verdict:** Two games, no winner at the 20 min cap. Seats ordering their own advanced lab before minute 8: 0.69 against 1.00; lab start 8.5 min against 3.8; more army at minutes 8-12. Kills even over the two games. Median seat income at 20 is half the release's (61 against 124) while the team sum is level or higher. Moved, not shown better.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (2 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (2 games)
- **Maps:** Ditched_V1
- **Sides:** Armada/Cortex, Cortex/Armada; **bonus:** [60, 60]; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --per-side 8 --map Ditched_V1 --minutes 20 --seed 1 --speed 20 --handicap 60,60 --sides Armada,Cortex --ai-option armynet=0 --ai-option-b armynet=0 --out matches/tech131-8v8-new-vs-0523 --modoption experimentalextraunits=1 --modoption scavunitsforplayers=1 --modoption assistdronesenabled=enabled --modoption assistdronescount=3 --modoption assistdronesair=1 --modoption commanderbuildersenabled=enabled --modoption commanderbuildersbuildpower=400 --modoption commanderbuildersrange=1000 --modoption quick_start=enabled --modoption override_quick_start_budget=1200 --modoption override_quick_start_range=600 --modoption multiplier_resourceincome=1.2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Ditched_V1 | Armada/Cortex | 1 | 0 | w | 20.0 | x1.71 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/tech131-8v8-new-vs-0523` |
| 1 | Ditched_V1 | Cortex/Armada | 1 | 1 | l | 20.0 | x0.84 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `matches/tech131-8v8-0523-vs-new` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.31 | 2.92 | - | ok |
| t2->4th moho (min) | 8.31 | 10.50 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.58 | 0.59 | 0.00 | ok, short of aim |
| adv plant frame x | 1.02 | 0.78 | 1.50 | ok |
| near-done /10k built | 0.73 | 0.50 | 0.00 | worse, within noise (76% of resamples) |
| t2 cons given early | 2.38 | 1.56 | 0.00 | worse, within noise (72% of resamples) |
| supers before 4 moho | 1.88 | 1.60 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.38 | 0.27 | 0.00 | ok, short of aim |
| base lost /covered min | 62.50 | 46.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.17 | 2.78 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.03 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.50 | 0.00 | ok |
| raider repeat kills /10min | 1.14 | 1.82 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -12.06 | -10.26 | - | ok |
| their army / ours, 8-12 min | 1.00 | 1.51 | - | ok |
| lost per killed | 2.08 | 2.07 | - | ok |
| reclaimed / killed (neg) | -0.09 | -0.12 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -3.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.07 | 0.04 | 0.00 | worse, within noise (76% of resamples) |
| army lost outgunned | 0.65 | 0.77 | - | ok |
| army joins fights late | 0.27 | 0.26 | - | ok |
| buildings killed with the commander away | 0.82 | 0.94 | - | ok |
| buildings killed unanswered | 0.11 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.03 | - | ok |
| minutes without a land lab | -0.07 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2350.00 | -1175.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.46 | -3.83 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.12 | 0.18 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.56 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.38 | 5.33 | 0.00 | worse, within noise (75% of resamples) |
| ground given up share | 0.04 | 0.04 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.30 | -1.20 | - | ok |
| army share (neg) | 0.42 | 0.39 | - | ok |
| share of the game stalled on energy | 0.47 | 0.54 | - | ok |
| share of the game stalled on metal | 0.31 | 0.33 | - | ok |
| -log income at 20 | -4.11 | -4.82 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.69 | 1.00 | - | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (1)** over 2 games (16 of our seats, 16 release seats); 15 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
