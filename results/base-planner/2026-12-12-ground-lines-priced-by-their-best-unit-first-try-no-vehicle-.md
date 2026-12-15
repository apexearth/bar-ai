<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "ground lines priced by their best unit (first try: no vehicle plant)", "games": 8, "W": 0, "L": 1, "w": 2, "l": 5, "inc20": 0.85, "verdict": "No vehicle plant in 8 games. The first-lab yardstick was the hover lab's Halberd (2.05 against Thud 0.24, Leveler 0.38), shrinking every army half; the second line was compared with our best owned unit (T2 and air included, worth read 0.03-0.05) and needed spare metal the base never has (plant-skip s2060). Both fixed in pn35."} -->
# ground lines priced by their best unit (first try: no vehicle plant)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** First lab: army half scaled by its best unit's worth (LineUnitWorth) over the best line on offer. Second land line of another kind: priced as one more pad fed by spare metal, at its best unit over our best owned unit.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 2, behind 5; income at 20 min x0.85 ours/theirs
- **Verdict:** No vehicle plant in 8 games. The first-lab yardstick was the hover lab's Halberd (2.05 against Thud 0.24, Leveler 0.38), shrinking every army half; the second line was compared with our best owned unit (T2 and air included, worth read 0.03-0.05) and needed spare metal the base never has (plant-skip s2060). Both fixed in pn35.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+cc2bc14f7143` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-104059-pn34-linepick-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 901 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-104059-pn34-linepick-901\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-27984 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x0.83 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 901 | 1 | w | 25.0 | x2.96 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t001-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 902 | 0 | L | 10.51 | - | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 902 | 1 | l | 25.0 | x1.10 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | w | 25.0 | x2.36 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | l | 25.0 | x0.70 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | l | 25.0 | x0.15 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t006-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x0.48 | 7f1d6f0942+cc2bc14f7143, ? | `tournaments/20261212-104059-pn34-linepick-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.14 | 6.98 | - | ok |
| t2->4th moho (min) | 5.72 | 6.98 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.12 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.20 | - | - | n/a |
| no t2 by minute 20 | 0.71 | 0.29 | - | worse, within noise (85% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.69 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| mex lost to ticks by 10 min | 0.88 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| raider repeat kills /10min | 11.41 | 4.74 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.51 | -13.55 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.08 | - | - | n/a |
| lost per killed | 1.62 | 0.78 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.46 | -0.19 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.35 | - | ok |
| army joins fights late | 0.21 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.47 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.73 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.71 | - | - | n/a |
| buildings killed unanswered | 0.15 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.36 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -420.00 | -1540.00 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.66 | -14.77 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.35 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.25 | 0.00 | ok |
| minutes without a converter | 0.21 | - | 0.00 | n/a |
| wiped bomber runs | 0.67 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 30.13 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.64 | - | - | n/a |
| air kills worth less than the plane | 0.85 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.39 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.95 | -1.28 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.71 | - | ok |
| army share (neg) | 0.55 | 0.42 | - | ok |
| share of the game stalled on energy | 0.46 | 0.56 | - | ok |
| share of the game stalled on metal | 0.37 | 0.44 | - | ok |
| -log income at 20 | -3.46 | -3.41 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.62 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 12.33 | 0.00 | - | worse, within noise (63% of resamples) |
| same costly building started again unpaid /10min | 0.26 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.04 | -4.74 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.38 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 499.58 | 289.58 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 8 games (8 of our seats, 8 release seats); 9 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
