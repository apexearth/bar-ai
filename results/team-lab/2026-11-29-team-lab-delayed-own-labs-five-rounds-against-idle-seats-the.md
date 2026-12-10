<!-- meta {"date": "2026-11-29", "topic": "team-lab", "title": "Team lab: delayed own labs, five rounds against idle seats, then against v0.5.23", "games": 13, "W": 10, "L": 0, "w": 1, "l": 2, "inc20": 1.49, "verdict": "Against idle seats the last round moved the lab from 6.1-6.4 min with about 2k army to 8.1-9.0 min with 6.9-8.5k. Against v0.5.23 the changed team LOST the 8v8: army 84.6k vs 185k at minute 16, extractors 250 vs 318, income 1,757 vs 2,092. Cause read from the log: handed-over constructors arrived at minute 4.4-5.9 but took jobs where they were handed over, three seats chasing the same extractors by the giver's base; four of seven receiving seats had no advanced extractor at minute 10. The no-bonus 4v4 went to the same starting side both times: no reading. Not for release."} -->
# Team lab: delayed own labs, five rounds against idle seats, then against v0.5.23

- **Date:** 2026-11-29
- **Topic:** team-lab
- **Purpose:** Does holding a seat's own advanced lab back while a team lab stands or is coming give it a larger army at lab time, and does the team then beat v0.5.23? Rounds lab24 to lab28 changed lab assist pricing, the basic-plant rules, pad-throughput ranking, copy valuation and finally the own-lab price while a team lab exists; lab29 put the result against v0.5.23 in an 8v8 with the lobby settings and a no-bonus 4v4 on both seatings.
- **Result:** 13 games: won 10, lost 0, timeouts ahead 1, behind 2; income at 20 min x1.49 ours/theirs
- **Verdict:** Against idle seats the last round moved the lab from 6.1-6.4 min with about 2k army to 8.1-9.0 min with 6.9-8.5k. Against v0.5.23 the changed team LOST the 8v8: army 84.6k vs 185k at minute 16, extractors 250 vs 318, income 1,757 vs 2,092. Cause read from the log: handed-over constructors arrived at minute 4.4-5.9 but took jobs where they were handed over, three seats chasing the same extractors by the giver's base; four of seven receiving seats had no advanced extractor at minute 10. The no-bonus 4v4 went to the same starting side both times: no reading. Not for release.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23, NullAI-stable
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (3 games); Apexrel520-lane-rel520 = `ea68e61340+27db0f20f1f9` (5 games); Apexrel520-lane-rel520 = `ea68e61340+3efa24e4d9ff` (2 games); Apexrel520-lane-rel520 = `ea68e61340+8666f3718715` (2 games); Apexrel520-lane-rel520 = `ea68e61340+eb424713f361` (2 games); Apexrel520-lane-rel520 = `ea68e61340+fed51657e2b0` (2 games); NullAI-stable = `?` (10 games)
- **Maps:** Comet Catcher Remake 1.8, Special Creek 1.0
- **Sides:** Armada/Cortex; **bonus:** [0, 0], [60, 0], [60, 60]; **time cap:** 14, 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b NullAI --per-side 8 --map Special Creek 1.0 --minutes 14 --seed 1 --speed 20 --handicap 60,0 --sides Armada,Cortex --ai-option armynet=0 --modoption experimentalextraunits=1 --modoption scavunitsforplayers=1 --modoption assistdronesenabled=enabled --modoption assistdronescount=3 --modoption assistdronesair=1 --modoption commanderbuildersenabled=enabled --modoption commanderbuildersbuildpower=400 --modoption commanderbuildersrange=1000 --modoption quick_start=enabled --modoption override_quick_start_budget=1200 --modoption override_quick_start_range=600 --modoption multiplier_resourceincome=1.2 --out matches/lab24-null-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 11.69 | - | ?, ea68e61340+fed51657e2b0 | `matches/lab24-null-s1` |
| 1 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | W | 9.98 | - | ?, ea68e61340+fed51657e2b0 | `matches/lab24-null-s2` |
| 2 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 11.43 | - | ?, ea68e61340+8666f3718715 | `matches/lab25-null-s1` |
| 3 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | W | 12.98 | - | ?, ea68e61340+8666f3718715 | `matches/lab25-null-s2` |
| 4 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 11.2 | - | ?, ea68e61340+eb424713f361 | `matches/lab26-null-s1` |
| 5 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | W | 10.56 | - | ?, ea68e61340+eb424713f361 | `matches/lab26-null-s2` |
| 6 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 11.82 | - | ?, ea68e61340+3efa24e4d9ff | `matches/lab27-null-s1` |
| 7 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | W | 11.41 | - | ?, ea68e61340+3efa24e4d9ff | `matches/lab27-null-s2` |
| 8 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | W | 10.54 | - | ?, ea68e61340+27db0f20f1f9 | `matches/lab28-null-s1` |
| 9 | Special Creek 1.0 | Armada/Cortex | 2 | 0 | W | 12.08 | - | ?, ea68e61340+27db0f20f1f9 | `matches/lab28-null-s2` |
| 10 | Special Creek 1.0 | Armada/Cortex | 1 | 0 | l | 20.0 | x0.99 | d3bfae73d3+48ed861f3b3c, ea68e61340+27db0f20f1f9 | `matches/lab29-8v8-new-vs-0523` |
| 11 | Comet Catcher Remake 1.8 | Armada/Cortex | 5 | 0 | l | 20.0 | x0.31 | d3bfae73d3+48ed861f3b3c, ea68e61340+27db0f20f1f9 | `matches/lab29-poor4v4-a` |
| 12 | Comet Catcher Remake 1.8 | Armada/Cortex | 6 | 1 | w | 20.0 | x10.83 | d3bfae73d3+48ed861f3b3c, ea68e61340+27db0f20f1f9 | `matches/lab29-poor4v4-b` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.54 | 3.45 | - | ok |
| t2->4th moho (min) | 2.87 | 7.82 | 3.00 | ok |
| lab-job leaves/job | 0.32 | 0.35 | 0.00 | ok, short of aim |
| adv plant frame x | 1.54 | 1.54 | 1.50 | ok, short of aim |
| near-done /10k built | 1.24 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 3.44 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.99 | 1.71 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.15 | 0.29 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 5.00 | 0.00 | ok |
| oldest plant order min | 1.53 | 2.56 | - | ok |
| no t2 by minute 20 | 0.50 | 1.00 | - | ok |
| frozen minutes | 0.10 | 3.71 | 0.00 | ok, short of aim |
| com minutes on their half | 0.63 | 0.06 | - | worse, within noise (72% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.08 | 0.52 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 0.55 | 0.99 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -2.36 | -1.38 | - | ok |
| their army / ours, 8-12 min | 0.26 | 1.02 | - | ok |
| lost per killed | 1.24 | 4.53 | - | ok |
| reclaimed / killed (neg) | -0.01 | -0.24 | - | FAIL (worse than release, 94% of resamples) |
| bare-hands minutes | 0.12 | 1.60 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -8.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.12 | 0.68 | - | ok |
| army joins fights late | 0.28 | 0.18 | - | worse, within noise (80% of resamples) |
| buildings killed with the commander away | 0.75 | 0.73 | - | ok |
| buildings killed unanswered | 0.21 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.18 | - | ok |
| minutes without a land lab | 0.04 | 0.99 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2460.00 | -1015.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.88 | -5.79 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.03 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.06 | 1.12 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | 0.50 | 0.00 | ok |
| wiped bomber runs | 0.33 | 0.32 | 0.00 | ok, short of aim |
| runs turned back | 0.14 | 0.20 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.28 | 4.15 | 0.00 | worse, within noise (78% of resamples) |
| ground given up share | 0.02 | 0.12 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -0.90 | - | ok |
| army share (neg) | 0.46 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.25 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.23 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.31 | - | - | n/a |
| games won or ahead | 0.85 | 0.50 | - | ok |

Contract: **FAIL (6)** over 13 games (96 of our seats, 96 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
