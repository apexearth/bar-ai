<!-- meta {"date": "2026-11-28", "topic": "battle-blitz", "title": "v0.5.23 script in regular games vs BARb", "games": 12, "W": 8, "L": 2, "w": 2, "l": 0, "inc20": 1.08, "verdict": "8-2 with 2 at the time cap, no compile errors, no minute 2-10 without a constructor. No control arm on the same seeds, so this shows the code plays normally, not that it is equal to v0.5.22. Contract FAIL rows compare against BARb seats, not a release of ours."} -->
# v0.5.23 script in regular games vs BARb

- **Date:** 2026-11-28
- **Topic:** battle-blitz
- **Purpose:** Check that the Battle Blitz changes (catalog reach cut, first constructor that opens a building, builder repair, sight-post range test, idle-converter term) leave regular games sane: Comet Catcher 1v1, both +50, speed 20, 40-minute cap, army model off.
- **Result:** 12 games: won 8, lost 2, timeouts ahead 2, behind 0; income at 20 min x1.08 ours/theirs
- **Verdict:** 8-2 with 2 at the time cap, no compile errors, no minute 2-10 without a constructor. No control arm on the same seeds, so this shows the code plays normally, not that it is equal to v0.5.22. Contract FAIL rows compare against BARb seats, not a release of ours.
- **Ours:** Apexrel521-lane-rel521
- **Opponents:** BARb-stable-hard
- **Code:** Apexrel521-lane-rel521 = `b94d5d490f+9ee67a16b835` (12 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** tournaments\20261128-021932-normal-v0523-check
- **Command (first game):** `run_match.py --a Apexrel521:lane-rel521 --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 40 --seed 293825387 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261128-021932-normal-v0523-check\matches\t000-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-37716 --per-side 1 --replay --boxes lr --handicap 50,50 --sides Cortex,Cortex --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 293825387 | 0 | W | 23.03 | x4.42 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t000-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 293825387 | 1 | W | 36.27 | x1.22 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t001-BARb_stable_hard_vs_Apexrel521_lane-rel521-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 293825388 | 0 | W | 26.52 | x2.16 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t002-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 293825388 | 1 | W | 17.21 | - | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t003-BARb_stable_hard_vs_Apexrel521_lane-rel521-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 293825389 | 0 | w | 40.0 | x0.83 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t004-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 293825389 | 1 | W | 14.17 | - | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t005-BARb_stable_hard_vs_Apexrel521_lane-rel521-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 293825390 | 0 | W | 33.69 | x1.12 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t006-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 293825390 | 1 | L | 23.12 | x0.11 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t007-BARb_stable_hard_vs_Apexrel521_lane-rel521-Comet_Catcher_Remake_1.8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 293825391 | 0 | W | 30.29 | x1.60 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t008-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 293825391 | 1 | L | 11.34 | - | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t009-BARb_stable_hard_vs_Apexrel521_lane-rel521-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 293825392 | 0 | W | 33.79 | x1.30 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t010-Apexrel521_lane-rel521_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 293825392 | 1 | w | 40.0 | x0.79 | ?, b94d5d490f+9ee67a16b835 | `tournaments/20261128-021932-normal-v0523-check/matches/t011-BARb_stable_hard_vs_Apexrel521_lane-rel521-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.86 | 18.56 | - | ok |
| t2->4th moho (min) | 7.78 | 18.56 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.20 | - | 0.00 | n/a |
| adv plant frame x | 2.64 | - | 1.50 | n/a |
| near-done /10k built | 0.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 2.82 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 0.36 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 87.50 | - | 0.00 | n/a |
| oldest plant order min | 2.68 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.21 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| mex lost to ticks by 10 min | 0.25 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 12.42 | 9.53 | 0.00 | worse, within noise (77% of resamples) |
| their mex killed /10min (neg) | -11.76 | -17.21 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 1.87 | - | - | n/a |
| lost per killed | 1.36 | 1.51 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.25 | - | ok |
| army joins fights late | 0.23 | 0.24 | - | ok |
| army off the line | 0.29 | 0.18 | - | FAIL (worse than release, 92% of resamples) |
| minutes without a land lab | 0.06 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.55 | - | 0.00 | n/a |
| runs turned back | 0.10 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 2.82 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.19 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.56 | -1.79 | - | worse, within noise (76% of resamples) |
| army share (neg) | 0.41 | 0.35 | - | ok |
| -log income at 20 | -5.09 | -4.80 | - | ok |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (6)** over 12 games (12 of our seats, 12 release seats); 10 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.22 (run `python tools/anomaly.py build`)
```
