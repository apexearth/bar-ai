<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "constructor count from the work the income can feed (mixed)", "games": 8, "W": 1, "L": 2, "w": 0, "l": 5, "inc20": 0.44, "verdict": "Mixed, likely worse: 1 won, 2 lost, 5 timeouts (pn29: 2-1-5). Metal at 20 min 21.5k over 6 running (pn29 30.8k); losses by 12 min 875 metal per game (pn29 3,125). Lab started in all 8, finished in 6. Constructors built by 20 min 28.6 (pn29 32.6): most orders came from the first-hand rule, which fires when every T1 constructor is dead. Full-game constructor deaths per game: this 20.5, pn29 23.2, old election 19.5 -- 13-15 of them past a quarter of the way to the enemy, 1.5-2 to LLTs."} -->
# constructor count from the work the income can feed (mixed)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** With the planner on, the factory's constructor count comes from the planner: the constructors' share of income spent on the open frames needs so many seconds of lathe (at a constructor's build power) and walk per second; nanos take lathe, bodies take the walk and the rest. Replaces the floor's income guess times the con net's 4-7x. Seeds 901, against pn29-holdprice-901.
- **Result:** 8 games: won 1, lost 2, timeouts ahead 0, behind 5; income at 20 min x0.44 ours/theirs
- **Verdict:** Mixed, likely worse: 1 won, 2 lost, 5 timeouts (pn29: 2-1-5). Metal at 20 min 21.5k over 6 running (pn29 30.8k); losses by 12 min 875 metal per game (pn29 3,125). Lab started in all 8, finished in 6. Constructors built by 20 min 28.6 (pn29 32.6): most orders came from the first-hand rule, which fires when every T1 constructor is dead. Full-game constructor deaths per game: this 20.5, pn29 23.2, old election 19.5 -- 13-15 of them past a quarter of the way to the enemy, 1.5-2 to LLTs.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+8a9284e41410` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-090549-pn30-hands-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 901 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-090549-pn30-hands-901\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-45212 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x1.42 | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 901 | 1 | l | 25.0 | x0.31 | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t001-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 902 | 0 | l | 25.0 | x0.50 | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x0.48 | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | L | 15.95 | - | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | W | 19.77 | - | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | L | 22.31 | x1.32 | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t006-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x0.06 | 7f1d6f0942+8a9284e41410, ? | `tournaments/20261212-090549-pn30-hands-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.42 | 8.18 | - | ok |
| t2->4th moho (min) | 6.58 | 8.18 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 2.33 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| base lost /covered min | 22.31 | - | 0.00 | n/a |
| oldest plant order min | 2.46 | - | - | n/a |
| no t2 by minute 20 | 0.33 | 0.50 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.88 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.38 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 9.28 | 2.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.31 | -13.01 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.37 | - | - | n/a |
| lost per killed | 2.49 | 0.91 | - | worse, within noise (88% of resamples) |
| reclaimed / killed (neg) | -0.49 | -0.20 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.29 | - | worse, within noise (72% of resamples) |
| army joins fights late | 0.20 | 0.32 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 4.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.90 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.72 | - | - | n/a |
| buildings killed unanswered | 0.17 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.18 | 0.39 | - | ok |
| minutes without a land lab | 0.06 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -490.00 | -3850.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.64 | -13.96 | - | FAIL (worse than release, 92% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.28 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 30.05 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.61 | - | - | n/a |
| air kills worth less than the plane | 0.81 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.04 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.14 | -1.42 | - | worse, within noise (68% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.69 | - | ok |
| army share (neg) | 0.51 | 0.39 | - | ok |
| share of the game stalled on energy | 0.46 | 0.54 | - | ok |
| share of the game stalled on metal | 0.40 | 0.45 | - | ok |
| -log income at 20 | -3.20 | -3.90 | - | worse, within noise (86% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.53 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.45 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.87 | -2.84 | - | worse, within noise (77% of resamples) |
| largest unit type, share of army metal | 0.38 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 705.65 | 360.07 | 0.00 | worse, within noise (85% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (8)** over 8 games (8 of our seats, 8 release seats); 9 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
