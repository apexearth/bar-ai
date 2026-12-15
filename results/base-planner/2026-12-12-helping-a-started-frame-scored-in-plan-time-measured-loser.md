<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "helping a started frame scored in plan time (measured loser)", "games": 8, "W": 0, "L": 3, "w": 1, "l": 4, "inc20": 0.78, "verdict": "Worse: 3 losses (minutes 8, 12, 23) against 1; lab still never finished in 3 of 8; own losses by minute 12 2,407 metal per game (pn24 2,463, old 1,443). Reverted. The deep read of these games found the cause elsewhere: 8 to 18 frames open at once owing 2,600-3,900 metal, so the factory built 380 metal of army against a 1,500 target while constructors (2.4-3.2 per game by minute 12, old 0.4) and extractors died to raiders."} -->
# helping a started frame scored in plan time (measured loser)

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** A help on an economy frame scored as the seconds it takes off the plan's time, weighted by the share of the hand's trip that is building; a started frame's forecast less the part already built. Aim: the T2 lab finished by T1 hands once started. Seeds 901, against pn24-tree-901.
- **Result:** 8 games: won 0, lost 3, timeouts ahead 1, behind 4; income at 20 min x0.78 ours/theirs
- **Verdict:** Worse: 3 losses (minutes 8, 12, 23) against 1; lab still never finished in 3 of 8; own losses by minute 12 2,407 metal per game (pn24 2,463, old 1,443). Reverted. The deep read of these games found the cause elsewhere: 8 to 18 frames open at once owing 2,600-3,900 metal, so the factory built 380 metal of army against a 1,500 target while constructors (2.4-3.2 per game by minute 12, old 0.4) and extractors died to raiders.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+dea2482ada28` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-083302-pn26-help-901
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Glacier Pass 1.2 --minutes 25 --seed 901 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-083302-pn26-help-901\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-48368 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 901 | 0 | l | 25.0 | x0.69 | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 901 | 1 | L | 12.42 | - | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t001-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 902 | 0 | w | 25.0 | x3.72 | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 902 | 1 | L | 7.6 | - | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t003-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1901 | 0 | l | 25.0 | x0.26 | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t004-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1901 | 1 | L | 23.03 | x0.46 | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1902 | 0 | l | 25.0 | x0.50 | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t006-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1902 | 1 | l | 25.0 | x1.49 | 7f1d6f0942+dea2482ada28, ? | `tournaments/20261212-083302-pn26-help-901/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.78 | 9.09 | - | ok |
| t2->4th moho (min) | 5.45 | 9.09 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 35.00 | - | 0.00 | n/a |
| oldest plant order min | 2.19 | - | - | n/a |
| no t2 by minute 20 | 0.33 | 0.17 | - | worse, within noise (62% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 2.56 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| com lost on their half | 0.25 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| mex lost to ticks by 10 min | 1.12 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| raider repeat kills /10min | 11.17 | 3.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.97 | -13.76 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.16 | - | - | n/a |
| lost per killed | 2.62 | 0.59 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.52 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.25 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.39 | 0.23 | - | FAIL (worse than release, 92% of resamples) |
| army joins fights late | 0.27 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.60 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| buildings killed unanswered | 0.23 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.30 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -420.00 | -4595.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.34 | -12.98 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.28 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.27 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.25 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 21.53 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.52 | - | - | n/a |
| air kills worth less than the plane | 0.80 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.14 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.30 | -1.30 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.67 | - | ok |
| army share (neg) | 0.52 | 0.40 | - | ok |
| share of the game stalled on energy | 0.45 | 0.57 | - | ok |
| share of the game stalled on metal | 0.36 | 0.47 | - | ok |
| -log income at 20 | -3.86 | -4.09 | - | worse, within noise (65% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.31 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.98 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.08 | -4.44 | - | worse, within noise (81% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1035.61 | 642.71 | 0.00 | worse, within noise (52% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (10)** over 8 games (8 of our seats, 8 release seats); 10 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
