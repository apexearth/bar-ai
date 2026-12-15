<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "unit worth carries affordability and coverage of our area", "games": 8, "W": 0, "L": 2, "w": 1, "l": 5, "inc20": 0.24, "verdict": "No vehicle plant (pn35 had one): affordability at opening income discounts the 220-metal Leveler harder than the 140-metal Thud. Metal at 20 min 20.3k; 0 won, 2 lost, time-limit games 1 ahead 5 behind; BARb went vehicles in 5."} -->
# unit worth carries affordability and coverage of our area

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** LineUnitWorth held to fillM/(fillM+cost) (fillM = one army fill at our income); speed credit up to the speed our area of responsibility needs (map split by sides and mates, crossed in the raid warning), one SpeedWorthMul for unit worth, factory and plant pricing.
- **Result:** 8 games: won 0, lost 2, timeouts ahead 1, behind 5; income at 20 min x0.24 ours/theirs
- **Verdict:** No vehicle plant (pn35 had one): affordability at opening income discounts the 220-metal Leveler harder than the 140-metal Thud. Metal at 20 min 20.3k; 0 won, 2 lost, time-limit games 1 ahead 5 behind; BARb went vehicles in 5.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+6c6925e55a34` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-110255-pn36-afford-cover-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 901 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-110255-pn36-afford-cover-901\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-31168 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 901 | 0 | L | 23.8 | x0.12 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 901 | 1 | l | 25.0 | x0.52 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t001-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 902 | 0 | l | 25.0 | x0.41 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 902 | 1 | w | 25.0 | x1.47 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | l | 25.0 | x0.16 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | L | 23.59 | x0.01 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | l | 25.0 | x0.38 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t006-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x0.35 | 7f1d6f0942+6c6925e55a34, ? | `tournaments/20261212-110255-pn36-afford-cover-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.46 | 7.27 | - | ok |
| t2->4th moho (min) | 8.34 | 7.27 | 3.00 | worse, within noise (39% of resamples) |
| lab-job leaves/job | 0.42 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.33 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| base lost /covered min | 62.50 | - | 0.00 | n/a |
| oldest plant order min | 3.42 | - | - | n/a |
| no t2 by minute 20 | 0.62 | 0.12 | - | FAIL (worse than release, 93% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 2.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.00 | 0.00 | 0.00 | worse, within noise (81% of resamples) |
| raider repeat kills /10min | 11.25 | 3.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.58 | -11.89 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.22 | - | - | n/a |
| lost per killed | 1.88 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.39 | -0.11 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.20 | - | FAIL (worse than release, 96% of resamples) |
| army joins fights late | 0.18 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.68 | - | - | n/a |
| buildings killed unanswered | 0.22 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.33 | - | ok |
| minutes without a land lab | 1.07 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1010.00 | -3085.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.12 | -13.79 | - | worse, within noise (67% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.31 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.99 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 22.70 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.83 | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.67 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.33 | -1.34 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.65 | - | ok |
| army share (neg) | 0.54 | 0.36 | - | ok |
| share of the game stalled on energy | 0.47 | 0.48 | - | ok |
| share of the game stalled on metal | 0.34 | 0.39 | - | ok |
| -log income at 20 | -2.89 | -3.86 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.50 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.80 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.50 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.43 | -5.75 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.36 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 715.34 | 604.07 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 8 games (8 of our seats, 8 release seats); 11 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
