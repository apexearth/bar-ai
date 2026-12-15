<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "same build as pn33, same seeds (noise check)", "games": 8, "W": 0, "L": 0, "w": 4, "l": 4, "inc20": 1.64, "verdict": "Metal at 20 min 32.1k (pn33: 23.4k); time-limit games ahead 5 of 8 (pn33: 0 of 6). BARb's lab is not fixed by the seed: here it went vehicles (71% of its ground metal), in pn33 bots (83%). Across pn29-pn33b we are won-or-ahead in 11 of 27 games where BARb went vehicles and 2 of 21 where it went bots. Batch differences of this size between pn29-pn33 are mostly BARb's lab choice, not our change."} -->
# same build as pn33, same seeds (noise check)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Identical code and seeds to pn33-safewreck-901, run again to measure the batch noise.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 4, behind 4; income at 20 min x1.64 ours/theirs
- **Verdict:** Metal at 20 min 32.1k (pn33: 23.4k); time-limit games ahead 5 of 8 (pn33: 0 of 6). BARb's lab is not fixed by the seed: here it went vehicles (71% of its ground metal), in pn33 bots (83%). Across pn29-pn33b we are won-or-ahead in 11 of 27 games where BARb went vehicles and 2 of 21 where it went bots. Batch differences of this size between pn29-pn33 are mostly BARb's lab choice, not our change.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+01cca7e6aa60` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-101147-pn33b-safewreck-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 901 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-101147-pn33b-safewreck-901\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-22344 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 901 | 0 | w | 25.0 | x1.64 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 901 | 1 | w | 25.0 | x2.77 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t001-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 902 | 0 | l | 25.0 | x1.39 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x1.40 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | w | 25.0 | x2.50 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | l | 25.0 | x1.19 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | w | 25.0 | x4.25 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t006-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x0.48 | 7f1d6f0942+01cca7e6aa60, ? | `tournaments/20261212-101147-pn33b-safewreck-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.05 | 2.88 | - | ok |
| t2->4th moho (min) | 4.72 | 2.88 | 3.00 | worse, within noise (67% of resamples) |
| lab-job leaves/job | 0.33 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | - | 0.00 | n/a |
| oldest plant order min | 2.32 | - | - | n/a |
| no t2 by minute 20 | 0.50 | 0.88 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 9.11 | 3.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.42 | -12.19 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.99 | - | - | n/a |
| lost per killed | 1.54 | 1.07 | - | worse, within noise (64% of resamples) |
| reclaimed / killed (neg) | -0.37 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.47 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.20 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.33 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.06 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.37 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -560.00 | -3122.50 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.54 | -17.12 | - | FAIL (worse than release, 98% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.23 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.25 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 25.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.70 | - | - | n/a |
| air kills worth less than the plane | 0.76 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.01 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.21 | -1.15 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.81 | - | worse, within noise (73% of resamples) |
| army share (neg) | 0.47 | 0.50 | - | ok |
| share of the game stalled on energy | 0.36 | 0.54 | - | ok |
| share of the game stalled on metal | 0.21 | 0.40 | - | ok |
| -log income at 20 | -3.85 | -3.18 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.14 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.73 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.55 | -3.80 | - | worse, within noise (74% of resamples) |
| largest unit type, share of army metal | 0.36 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 745.83 | 1042.71 | 0.00 | ok, short of aim |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (8)** over 8 games (8 of our seats, 8 release seats); 10 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
