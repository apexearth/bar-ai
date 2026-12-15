<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "pn53 economic power counts only metal our energy can spend", "games": 24, "W": 8, "L": 1, "w": 6, "l": 9, "inc20": 1.42, "verdict": "Best decided record yet vs v0.5.23: 8-1 (Cortex 4-0, Armada 4-1), timeouts 7 ahead 8 behind, 15 won-or-ahead vs 9. Aim only partly met: the locked metal read 0 most of the game, because energy demand is cut back during a stall, so the ratio reads low. Energy still empty 14-46% of samples from minute 6 (release 5-19%), metal bank full 38-50% from minute 12. The T2 lab now gets hands (11 helps in the game read), but no generator was started by the planner: its first move was still priced as a whole batch of 35-113 turbines (pn48), against one extractor. Kept; pn48's batch reverted next (pn54)."} -->
# pn53 economic power counts only metal our energy can spend

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** The ladder's power counts metal income only up to what our energy can spend with it, at the energy per metal our spending draws (energy demand peak over metal demand peak). An extractor that outruns energy adds only what can be spent; a generator adds the metal it frees as well as its conversion. Aim: generators and the T2 lab come up when energy binds, the bank stops filling.
- **Result:** 24 games: won 8, lost 1, timeouts ahead 6, behind 9; income at 20 min x1.42 ours/theirs
- **Verdict:** Best decided record yet vs v0.5.23: 8-1 (Cortex 4-0, Armada 4-1), timeouts 7 ahead 8 behind, 15 won-or-ahead vs 9. Aim only partly met: the locked metal read 0 most of the game, because energy demand is cut back during a stall, so the ratio reads low. Energy still empty 14-46% of samples from minute 6 (release 5-19%), metal bank full 38-50% from minute 12. The T2 lab now gets hands (11 helps in the game read), but no generator was started by the planner: its first move was still priced as a whole batch of 35-113 turbines (pn48), against one extractor. Kept; pn48's batch reverted next (pn54).
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+3a46cad085c5` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-202512-pn53-spendable-0523-Cortex, tournaments\20261212-204303-pn53-spendable-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-202512-pn53-spendable-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-48344 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | l | 25.0 | x0.15 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 25.0 | x6.33 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 19.89 | - | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | W | 21.73 | x25.31 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | w | 25.0 | x2.64 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | W | 21.92 | x2.57 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | w | 25.0 | x4.39 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x2.08 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 18.13 | - | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 25.0 | x1.60 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | w | 25.0 | x3.18 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | l | 25.0 | x1.25 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-202512-pn53-spendable-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | l | 25.0 | x0.60 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 20.97 | x0.03 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 7.54 | - | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | l | 25.0 | x0.80 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | w | 25.0 | x1.92 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | w | 25.0 | x1.81 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 22.49 | x2.81 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x1.53 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | l | 25.0 | x0.24 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | W | 10.89 | - | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 14.2 | - | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | l | 25.0 | x1.63 | 7f1d6f0942+3a46cad085c5, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-204303-pn53-spendable-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.48 | 2.70 | - | ok |
| t2->4th moho (min) | 3.05 | 7.14 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.40 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.37 | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.14 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.18 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.09 | 0.00 | ok |
| base lost /covered min | 12.50 | 50.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.71 | 2.18 | - | ok |
| no t2 by minute 20 | 0.84 | 0.42 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.17 | 0.75 | 0.00 | ok, short of aim |
| com minutes on their half | 3.10 | 1.77 | - | worse, within noise (87% of resamples) |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.62 | 1.08 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.43 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.23 | 0.15 | - | ok |
| gun metal guarding less than its cost | 0.37 | 0.39 | - | ok |
| raider repeat kills /10min | 11.74 | 8.88 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -8.90 | -13.87 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.61 | 3.35 | - | ok |
| lost per killed | 1.42 | 1.56 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.27 | - | worse, within noise (76% of resamples) |
| bare-hands minutes | 0.25 | 1.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (74% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.22 | 0.56 | - | ok |
| army joins fights late | 0.25 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.45 | 10.12 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.52 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.66 | - | ok |
| buildings killed unanswered | 0.10 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.18 | 0.17 | - | ok |
| minutes without a land lab | 0.30 | 2.01 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -3605.00 | -810.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -16.27 | -9.97 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.27 | 0.26 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.08 | 0.17 | 0.00 | ok, short of aim |
| minutes without a converter | 0.97 | 1.92 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.19 | 0.34 | 0.00 | ok, short of aim |
| runs turned back | 0.10 | 0.07 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.59 | 13.55 | 0.00 | worse, within noise (81% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.59 | 0.56 | - | ok |
| air kills worth less than the plane | 0.75 | 0.56 | - | FAIL (worse than release, 91% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.10 | 0.00 | worse, within noise (70% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.15 | 0.17 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.17 | 0.00 | worse, within noise (89% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.03 | -1.20 | - | worse, within noise (71% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.14 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.63 | - | ok |
| army share (neg) | 0.54 | 0.44 | - | ok |
| share of the game stalled on energy | 0.25 | 0.47 | - | ok |
| share of the game stalled on metal | 0.13 | 0.32 | - | ok |
| -log income at 20 | -3.92 | -3.50 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.04 | 0.35 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.29 | 0.38 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.55 | 30.65 | - | ok |
| same costly building started again unpaid /10min | 0.28 | 0.64 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.76 | -2.99 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 563.33 | 381.25 | 0.00 | ok, short of aim |
| games won or ahead | 0.58 | 0.50 | - | ok |

Contract: **FAIL (5)** over 12 games (24 of our seats, 24 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
