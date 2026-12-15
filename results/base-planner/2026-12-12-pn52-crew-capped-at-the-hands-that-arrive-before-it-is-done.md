<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "pn52 crew capped at the hands that arrive before it is done", "games": 24, "W": 8, "L": 4, "w": 4, "l": 8, "inc20": 1.21, "verdict": "Even with v0.5.23: decided 8-4 (Cortex 3-0, Armada 5-4), timeouts 4 ahead 8 behind, so 12 won-or-ahead vs 12 lost-or-behind. Aim met only in the first 8 minutes: pull/income 1.14 vs the release's 1.08 and the bank never full. From minute 12 the bank sat full 35-51% of samples with pull/income 0.70-0.80 (release 1.11-1.84). Cause found: energy, not hands. Our energy bank was empty 29-34% of samples from minute 6 (release 2-14%), and we had as many constructors as the release or more. The planner sent no constructor to a generator in the game read (t005). The ladder counts metal income as power even when energy cannot spend it, so extractors always came first. Extractor guard cover 37-45% vs the release's 76-89%; T2 lab never started in the lost games. Kept; next, power counted as what energy can spend (pn53)."} -->
# pn52 crew capped at the hands that arrive before it is done

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** A project's crew is no more build power than reaches it before the build ends (build time over the fleet's order-to-frame latency). Aim: spend at least the income and keep the bank from sitting full, which the earlier crew rule missed by sending every hand to a few cheap builds.
- **Result:** 24 games: won 8, lost 4, timeouts ahead 4, behind 8; income at 20 min x1.21 ours/theirs
- **Verdict:** Even with v0.5.23: decided 8-4 (Cortex 3-0, Armada 5-4), timeouts 4 ahead 8 behind, so 12 won-or-ahead vs 12 lost-or-behind. Aim met only in the first 8 minutes: pull/income 1.14 vs the release's 1.08 and the bank never full. From minute 12 the bank sat full 35-51% of samples with pull/income 0.70-0.80 (release 1.11-1.84). Cause found: energy, not hands. Our energy bank was empty 29-34% of samples from minute 6 (release 2-14%), and we had as many constructors as the release or more. The planner sent no constructor to a generator in the game read (t005). The ladder counts metal income as power even when energy cannot spend it, so extractors always came first. Extractor guard cover 37-45% vs the release's 76-89%; T2 lab never started in the lost games. Kept; next, power counted as what energy can spend (pn53).
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+d862dca8abe3` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-191016-pn52-arrive-0523-Cortex, tournaments\20261212-194737-pn52-arrive-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-191016-pn52-arrive-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-13384 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | l | 25.0 | x0.28 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 25.0 | x4.58 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | w | 25.0 | x1.24 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 25.0 | x0.42 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | w | 25.0 | x3.10 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x1.12 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | l | 25.0 | x0.63 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | w | 25.0 | x0.73 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 25.0 | x3.51 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | W | 12.36 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 22.02 | x90.51 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | W | 20.25 | x74.44 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-191016-pn52-arrive-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 9.85 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 15.79 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | l | 25.0 | x1.26 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 13.31 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | l | 25.0 | x1.00 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | W | 17.22 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | L | 23.93 | x0.12 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x0.60 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | L | 18.97 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 23.57 | x0.21 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 18.83 | - | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 20.88 | x0.06 | 7f1d6f0942+d862dca8abe3, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-194737-pn52-arrive-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.21 | 2.98 | - | ok |
| t2->4th moho (min) | 2.21 | 6.30 | 3.00 | ok |
| lab-job leaves/job | 0.17 | 0.31 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.50 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.19 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.17 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.17 | 0.00 | ok |
| base lost /covered min | 0.00 | 75.00 | 0.00 | ok |
| oldest plant order min | 2.51 | 2.29 | - | ok |
| no t2 by minute 20 | 0.88 | 0.41 | - | FAIL (worse than release, 99% of resamples) |
| frozen minutes | 0.00 | 0.67 | 0.00 | ok |
| com minutes on their half | 1.88 | 2.58 | - | ok |
| com lost on their half | 0.00 | 0.04 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.62 | 0.67 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.43 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.23 | 0.19 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.47 | - | ok |
| raider repeat kills /10min | 11.63 | 6.92 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.50 | -12.72 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.76 | 3.60 | - | ok |
| lost per killed | 1.85 | 1.25 | - | worse, within noise (75% of resamples) |
| reclaimed / killed (neg) | -0.31 | -0.27 | - | ok |
| bare-hands minutes | 0.08 | 1.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.17 | 0.57 | - | ok |
| army joins fights late | 0.20 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.38 | 9.48 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.50 | 3.03 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.69 | 0.65 | - | ok |
| buildings killed unanswered | 0.12 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.19 | - | ok |
| minutes without a land lab | 0.13 | 1.09 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1970.00 | -910.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.41 | -12.56 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.33 | 0.18 | 0.00 | worse, within noise (84% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.25 | 0.00 | ok |
| minutes without a converter | 1.83 | 1.68 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.42 | 0.33 | 0.00 | ok, short of aim |
| runs turned back | 0.14 | 0.07 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.12 | 13.41 | 0.00 | worse, within noise (85% of resamples) |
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
| air metal lost, share of air trade | 0.40 | 0.61 | - | ok |
| air kills worth less than the plane | 0.68 | 0.48 | - | FAIL (worse than release, 93% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.07 | 0.00 | worse, within noise (69% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.06 | 0.19 | 0.00 | ok, short of aim |
| ground given up share | 0.24 | 0.17 | 0.00 | worse, within noise (72% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.15 | -1.11 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.10 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.66 | - | ok |
| army share (neg) | 0.53 | 0.45 | - | ok |
| share of the game stalled on energy | 0.28 | 0.43 | - | ok |
| share of the game stalled on metal | 0.16 | 0.31 | - | ok |
| -log income at 20 | -3.46 | -3.71 | - | worse, within noise (59% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.21 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.33 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.42 | 33.52 | - | ok |
| same costly building started again unpaid /10min | 0.56 | 0.65 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.12 | -3.30 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 431.25 | 395.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (6)** over 12 games (24 of our seats, 24 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
