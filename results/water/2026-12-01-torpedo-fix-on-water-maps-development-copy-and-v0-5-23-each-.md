<!-- meta {"date": "2026-12-01", "topic": "water", "title": "Torpedo fix on water maps: development copy and v0.5.23, each vs BARb hard", "games": 8, "W": 1, "L": 1, "w": 4, "l": 2, "inc20": 1.4, "verdict": "Small sample, direction only. With the fix: 1 win, 0 losses, 3 at the cap; submarines 7,540 and 5,800 metal on Tundra Continents. v0.5.23: 0 wins, 1 loss, 3 at the cap; submarines 0 and 580 there. Shallow Straits shows no clear difference. No torpedo bomber was built or scored in either arm (no advanced air plant draw offered one), so the bomber half of the fix is unshown."} -->
# Torpedo fix on water maps: development copy and v0.5.23, each vs BARb hard

- **Date:** 2026-12-01
- **Topic:** water
- **Purpose:** Item 128: units whose weapons fire only into water were never priced or ordered. 1v1 at +50 on Tundra Continents and Shallow Straits, seeds 41 and 1041, both seatings, 30-minute cap, 4 games per arm.
- **Result:** 8 games: won 1, lost 1, timeouts ahead 4, behind 2; income at 20 min x1.40 ours/theirs
- **Verdict:** Small sample, direction only. With the fix: 1 win, 0 losses, 3 at the cap; submarines 7,540 and 5,800 metal on Tundra Continents. v0.5.23: 0 wins, 1 loss, 3 at the cap; submarines 0 and 580 there. Shallow Straits shows no clear difference. No torpedo bomber was built or scored in either arm (no advanced air plant draw offered one), so the bomber half of the fix is unshown.
- **Ours:** Apex-v0.5.23-standard, Apexrel520-lane-rel520-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (4 games); Apexrel520-lane-rel520-standard = `ea68e61340+73afb506d40c` (4 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Shallow Straits v1.0.1, Tundra Continents v2.3.1
- **Sides:** Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261201-043022-water-torp-new, tournaments\20261201-043023-water-torp-old
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520:standard --b BARb:stable:hard --map Tundra Continents --minutes 30 --seed 41 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261201-043022-water-torp-new\matches\t000-Apexrel520_lane-rel520_standard_vs_BARb_stable_hard-Tundra_Continents --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-28912 --per-side 1 --replay --boxes lr --handicap 50 --sides Cortex,Cortex --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tundra Continents v2.3.1 | Cortex | 41 | 0 | l | 30.0 | x1.28 | ?, ea68e61340+73afb506d40c | `tournaments/20261201-043022-water-torp-new/matches/t000-Apexrel520_lane-rel520_standard_vs_BARb_stable_hard-Tundra_Continents` |
| 1 | Tundra Continents v2.3.1 | Cortex | 41 | 1 | W | 18.79 | - | ?, ea68e61340+73afb506d40c | `tournaments/20261201-043022-water-torp-new/matches/t001-BARb_stable_hard_vs_Apexrel520_lane-rel520_standard-Tundra_Continents` |
| 2 | Shallow Straits v1.0.1 | Cortex | 1041 | 0 | w | 30.0 | x4.08 | ?, ea68e61340+73afb506d40c | `tournaments/20261201-043022-water-torp-new/matches/t002-Apexrel520_lane-rel520_standard_vs_BARb_stable_hard-Shallow_Straits` |
| 3 | Shallow Straits v1.0.1 | Cortex | 1041 | 1 | w | 30.0 | x1.40 | ?, ea68e61340+73afb506d40c | `tournaments/20261201-043022-water-torp-new/matches/t003-BARb_stable_hard_vs_Apexrel520_lane-rel520_standard-Shallow_Straits` |
| 4 | Tundra Continents v2.3.1 | Cortex | 41 | 0 | L | 16.05 | - | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261201-043023-water-torp-old/matches/t000-Apex_v0.5.23_standard_vs_BARb_stable_hard-Tundra_Continents` |
| 5 | Tundra Continents v2.3.1 | Cortex | 41 | 1 | w | 30.0 | x1.35 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261201-043023-water-torp-old/matches/t001-BARb_stable_hard_vs_Apex_v0.5.23_standard-Tundra_Continents` |
| 6 | Shallow Straits v1.0.1 | Cortex | 1041 | 0 | w | 30.0 | x1.26 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261201-043023-water-torp-old/matches/t002-Apex_v0.5.23_standard_vs_BARb_stable_hard-Shallow_Straits` |
| 7 | Shallow Straits v1.0.1 | Cortex | 1041 | 1 | l | 30.0 | x0.61 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261201-043023-water-torp-old/matches/t003-BARb_stable_hard_vs_Apex_v0.5.23_standard-Shallow_Straits` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.31 | 14.36 | - | ok |
| t2->4th moho (min) | 4.18 | 14.55 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.62 | 0.86 | 0.00 | ok, short of aim |
| adv plant frame x | 1.20 | 1.26 | 1.50 | ok |
| near-done /10k built | 0.09 | 0.03 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.50 | 0.27 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.50 | 0.36 | 0.00 | ok, short of aim |
| base lost /covered min | 271.67 | 639.25 | 0.00 | ok, short of aim |
| oldest plant order min | 3.67 | 3.29 | - | ok |
| no t2 by minute 20 | 0.33 | 0.11 | - | worse, within noise (57% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.62 | 0.54 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.08 | 0.00 | ok |
| raider repeat kills /10min | 9.61 | 7.89 | 0.00 | worse, within noise (75% of resamples) |
| their mex killed /10min (neg) | -5.23 | -7.01 | - | ok |
| their army / ours, 8-12 min | 0.70 | 0.87 | - | ok |
| lost per killed | 2.06 | 1.11 | - | worse, within noise (86% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.36 | - | ok |
| army joins fights late | 0.20 | 0.26 | - | ok |
| buildings killed with the commander away | 0.88 | 0.71 | - | worse, within noise (76% of resamples) |
| buildings killed unanswered | 0.27 | 0.16 | 0.00 | worse, within noise (46% of resamples) |
| costly building metal lost with the army away | 0.27 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.22 | 0.28 | - | ok |
| minutes without a land lab | 0.00 | 1.20 | 0.00 | ok |
| army when the advanced lab starts (neg) | -12000.00 | -5650.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.95 | -11.16 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.15 | 0.10 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.20 | 0.71 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.02 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.36 | 0.21 | 0.00 | FAIL (worse than release, 90% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.26 | -1.67 | - | FAIL (worse than release, 92% of resamples) |
| army share (neg) | 0.41 | 0.48 | - | worse, within noise (60% of resamples) |
| share of the game stalled on energy | 0.32 | 0.44 | - | ok |
| share of the game stalled on metal | 0.27 | 0.35 | - | ok |
| -log income at 20 | -4.86 | -4.61 | - | ok |
| water-only weapons share against a fleet (neg) | 0.10 | 0.06 | - | ok |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (4)** over 8 games (4 of our seats, 12 release seats); 14 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
