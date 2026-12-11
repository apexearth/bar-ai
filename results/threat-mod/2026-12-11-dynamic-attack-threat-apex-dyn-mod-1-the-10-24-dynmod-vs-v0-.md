<!-- meta {"date": "2026-12-11", "topic": "threat-mod", "title": "Dynamic attack threat (apex_dyn_mod=1, the 10-24 DynMod) vs v0.5.28, +50", "games": 24, "W": 11, "L": 11, "w": 0, "l": 2, "inc20": 0.86, "verdict": "Even: PC 11-11-2 over 24 (4 maps, both factions), Mac 16-15-1 over 32 on the exact v0.5.28 tree (contract PASS, no row past noise). Stays off."} -->
# Dynamic attack threat (apex_dyn_mod=1, the 10-24 DynMod) vs v0.5.28, +50

- **Date:** 2026-12-11
- **Topic:** threat-mod
- **Purpose:** His 12-11 idea: a threat setting that follows the army balance instead of a fixed 1.0. Tested on our seats only (run_tournament --a-option) against plain v0.5.28; a second variant (1 unless we outweigh them) lost 0-4 and was removed.
- **Result:** 24 games: won 11, lost 11, timeouts ahead 0, behind 2; income at 20 min x0.86 ours/theirs
- **Verdict:** Even: PC 11-11-2 over 24 (4 maps, both factions), Mac 16-15-1 over 32 on the exact v0.5.28 tree (contract PASS, no row past noise). Stays off.
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexnano-lane-nano-standard = `a4966d033c+f5212adf448b` (24 games)
- **Maps:** Altored Divide Bar Remake 1.6.2, Ancient Vault v1.4, Comet Catcher Remake 1.8, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 45 min
- **Runs:** tournaments\20261211-090214-dynmod1-v0528, tournaments\20261211-091321-dynmod1-v0528-Cortex-401, tournaments\20261211-092542-dynmod1-v0528-Armada-501, tournaments\20261211-093338-dynmod1-v0528-Cortex-501, tournaments\20261211-094438-dynmod1-v0528-Armada-maps2, tournaments\20261211-100122-dynmod1-v0528-Cortex-maps2
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Altored --minutes 45 --seed 401 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261211-090214-dynmod1-v0528\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Altored --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-14436 --per-side 1 --replay --boxes lr --handicap 50 --sides Armada,Armada --ai-option apex_dyn_mod=1 --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Altored Divide Bar Remake 1.6.2 | Armada | 401 | 0 | W | 30.1 | x2.47 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-090214-dynmod1-v0528/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Altored` |
| 1 | Ancient Vault v1.4 | Armada | 1401 | 0 | W | 24.29 | x2.50 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-090214-dynmod1-v0528/matches/t001-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Ancient_Vault` |
| 2 | Altored Divide Bar Remake 1.6.2 | Armada | 401 | 1 | W | 41.54 | x0.94 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-090214-dynmod1-v0528/matches/t004-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Altored` |
| 3 | Ancient Vault v1.4 | Armada | 1401 | 1 | L | 22.9 | x0.12 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-090214-dynmod1-v0528/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Ancient_Vault` |
| 4 | Altored Divide Bar Remake 1.6.2 | Cortex | 401 | 0 | L | 25.18 | x0.30 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-091321-dynmod1-v0528-Cortex-401/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Altored` |
| 5 | Ancient Vault v1.4 | Cortex | 1401 | 0 | W | 17.2 | - | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-091321-dynmod1-v0528-Cortex-401/matches/t001-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Ancient_Vault` |
| 6 | Altored Divide Bar Remake 1.6.2 | Cortex | 401 | 1 | l | 45.0 | x0.95 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-091321-dynmod1-v0528-Cortex-401/matches/t002-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Altored` |
| 7 | Ancient Vault v1.4 | Cortex | 1401 | 1 | L | 27.27 | x0.84 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-091321-dynmod1-v0528-Cortex-401/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Ancient_Vault` |
| 8 | Altored Divide Bar Remake 1.6.2 | Armada | 501 | 0 | L | 30.68 | x0.37 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-092542-dynmod1-v0528-Armada-501/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Altored` |
| 9 | Ancient Vault v1.4 | Armada | 1501 | 0 | L | 27.81 | x0.38 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-092542-dynmod1-v0528-Armada-501/matches/t001-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Ancient_Vault` |
| 10 | Altored Divide Bar Remake 1.6.2 | Armada | 501 | 1 | W | 31.99 | x3.77 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-092542-dynmod1-v0528-Armada-501/matches/t002-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Altored` |
| 11 | Ancient Vault v1.4 | Armada | 1501 | 1 | L | 30.9 | x0.69 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-092542-dynmod1-v0528-Armada-501/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Ancient_Vault` |
| 12 | Altored Divide Bar Remake 1.6.2 | Cortex | 501 | 0 | W | 14.15 | - | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-093338-dynmod1-v0528-Cortex-501/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Altored` |
| 13 | Ancient Vault v1.4 | Cortex | 1501 | 0 | W | 12.39 | - | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-093338-dynmod1-v0528-Cortex-501/matches/t001-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Ancient_Vault` |
| 14 | Altored Divide Bar Remake 1.6.2 | Cortex | 501 | 1 | W | 44.71 | x1.57 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-093338-dynmod1-v0528-Cortex-501/matches/t002-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Altored` |
| 15 | Ancient Vault v1.4 | Cortex | 1501 | 1 | W | 38.12 | x0.73 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-093338-dynmod1-v0528-Cortex-501/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Ancient_Vault` |
| 16 | Comet Catcher Remake 1.8 | Armada | 401 | 0 | W | 23.39 | x2.86 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-094438-dynmod1-v0528-Armada-maps2/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 17 | Supreme Isthmus v2.1 | Armada | 1401 | 0 | L | 37.2 | x0.81 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-094438-dynmod1-v0528-Armada-maps2/matches/t001-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Supreme_Isthmus_v2.1` |
| 18 | Comet Catcher Remake 1.8 | Armada | 401 | 1 | L | 23.15 | x0.39 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-094438-dynmod1-v0528-Armada-maps2/matches/t002-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 19 | Supreme Isthmus v2.1 | Armada | 1401 | 1 | L | 42.23 | x0.80 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-094438-dynmod1-v0528-Armada-maps2/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Supreme_Isthmus_v2.1` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 401 | 0 | W | 28.0 | x2.33 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-100122-dynmod1-v0528-Cortex-maps2/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Supreme Isthmus v2.1 | Cortex | 1401 | 0 | L | 30.7 | x0.42 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-100122-dynmod1-v0528-Cortex-maps2/matches/t001-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Supreme_Isthmus_v2.1` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 401 | 1 | L | 19.61 | - | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-100122-dynmod1-v0528-Cortex-maps2/matches/t002-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 23 | Supreme Isthmus v2.1 | Cortex | 1401 | 1 | l | 45.0 | x0.89 | 3808f5663a+9d4856ba76ea, a4966d033c+f5212adf448b | `tournaments/20261211-100122-dynmod1-v0528-Cortex-maps2/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Supreme_Isthmus_v2.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.07 | 3.12 | - | ok |
| t2->4th moho (min) | 5.09 | 4.80 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.38 | 0.38 | 0.00 | ok, short of aim |
| adv plant frame x | 2.53 | 1.80 | 1.50 | worse, within noise (56% of resamples) |
| near-done /10k built | 0.38 | 0.45 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.57 | 2.05 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.19 | 0.09 | 0.00 | ok, short of aim |
| base lost /covered min | 510.71 | 70.91 | 0.00 | ok, short of aim |
| oldest plant order min | 3.32 | 2.81 | - | ok |
| no t2 by minute 20 | 0.05 | 0.05 | - | ok |
| frozen minutes | 0.25 | 0.08 | 0.00 | ok, short of aim |
| com minutes on their half | 0.77 | 1.15 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.04 | 1.33 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 17.35 | 15.10 | 0.00 | worse, within noise (72% of resamples) |
| their mex killed /10min (neg) | -15.92 | -17.14 | - | ok |
| their army / ours, 8-12 min | 0.86 | 0.73 | - | ok |
| lost per killed | 1.38 | 1.40 | - | ok |
| reclaimed / killed (neg) | -0.18 | -0.18 | - | ok |
| bare-hands minutes | 0.17 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.32 | - | worse, within noise (76% of resamples) |
| army joins fights late | 0.30 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 17.80 | 14.35 | - | worse, within noise (68% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.84 | 3.10 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.90 | - | ok |
| buildings killed unanswered | 0.20 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.25 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.12 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2077.50 | -1992.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.94 | -9.47 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.19 | 0.18 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.40 | 0.30 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.42 | 0.32 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.05 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.04 | 0.17 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 2.83 | 3.80 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 4.00 | 0.87 | 0.00 | worse, within noise (45% of resamples) |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.17 | 0.40 | - | ok |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.71 | 0.65 | - | worse, within noise (58% of resamples) |
| air kills worth less than the plane | 0.64 | 0.59 | - | worse, within noise (56% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -4.00 | - | worse, within noise (61% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.18 | 0.00 | FAIL (worse than release, 96% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.24 | 0.00 | ok, short of aim |
| ground given up share | 0.37 | 0.34 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.45 | -1.56 | - | worse, within noise (52% of resamples) |
| advanced lab copies before the gantry | 1.95 | 1.86 | 0.00 | ok, short of aim |
| first gantry order minute | 22.78 | 22.54 | - | ok |
| ground cleared then not built on | 0.38 | 0.42 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.65 | - | ok |
| army share (neg) | 0.45 | 0.47 | - | ok |
| share of the game stalled on energy | 0.46 | 0.44 | - | ok |
| share of the game stalled on metal | 0.16 | 0.19 | - | ok |
| -log income at 20 | -5.49 | -5.38 | - | ok |
| water-only weapons share against a fleet (neg) | 0.01 | 0.02 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.82 | 8.19 | - | ok |
| heaviest units standing idle, longest min | 1.59 | 1.47 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.24 | 1.64 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.21 | 1.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | -0.50 | -0.67 | - | ok |
| large sites open, seconds of income | 37.70 | 38.74 | - | ok |
| same costly building started again unpaid /10min | 2.06 | 1.87 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.94 | -7.88 | - | worse, within noise (56% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2828.84 | 3012.80 | 0.00 | ok, short of aim |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (1)** over 10 games (24 of our seats, 24 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
