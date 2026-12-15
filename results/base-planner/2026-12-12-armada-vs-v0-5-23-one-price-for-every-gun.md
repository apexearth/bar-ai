<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.23: one price for every gun", "games": 12, "W": 6, "L": 2, "w": 1, "l": 3, "inc20": 1.07, "verdict": "Both releases 25 won-or-ahead vs 23 (pn43 24 vs 23). Missed its aim: half the guns went to wall slots (was a quarter), extractor guards 11% of guns (was 24%), extractor coverage 0.43 unguarded vs release 0.22. Wall slots still staked by all team metal behind the gap; that goes next."} -->
# Armada vs v0.5.23: one price for every gun

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn43: the gate depth floor, the full wave at walkable gaps and keep-out pieces, the per-depth extractor gun count, and the demand pull removed; the bare-ground raid rate applies to every site with no gun.
- **Result:** 12 games: won 6, lost 2, timeouts ahead 1, behind 3; income at 20 min x1.07 ours/theirs
- **Verdict:** Both releases 25 won-or-ahead vs 23 (pn43 24 vs 23). Missed its aim: half the guns went to wall slots (was a quarter), extractor guards 11% of guns (was 24%), extractor coverage 0.43 unguarded vs release 0.22. Wall slots still staked by all team metal behind the gap; that goes next.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+4fe19ed1d679` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-150017-pn44-oneprice-0523-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-150017-pn44-oneprice-0523-Armada\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-49884 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | l | 25.0 | x1.05 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 21.55 | x17.27 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 19.3 | - | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | L | 13.51 | - | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | l | 25.0 | x0.17 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | W | 20.8 | x3.78 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 23.05 | x5.97 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x0.68 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 17.56 | - | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | w | 25.0 | x2.88 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 16.16 | - | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 20.18 | x0.01 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-150017-pn44-oneprice-0523-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.84 | 4.09 | - | ok |
| t2->4th moho (min) | 2.07 | 6.35 | 3.00 | ok |
| lab-job leaves/job | 0.33 | 0.29 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.53 | 1.50 | n/a |
| near-done /10k built | 0.13 | 0.36 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.57 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 48.33 | 0.00 | ok |
| oldest plant order min | 1.73 | 1.96 | - | ok |
| no t2 by minute 20 | 0.88 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 1.50 | 0.00 | ok |
| com minutes on their half | 2.92 | 1.62 | - | worse, within noise (83% of resamples) |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| mex lost to ticks by 10 min | 0.92 | 1.75 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.42 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.21 | 0.19 | - | ok |
| gun metal guarding less than its cost | 0.37 | 0.55 | - | ok |
| raider repeat kills /10min | 9.70 | 7.98 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -8.99 | -11.22 | - | worse, within noise (57% of resamples) |
| their army / ours, 8-12 min | 0.92 | 2.68 | - | ok |
| lost per killed | 1.02 | 1.90 | - | ok |
| reclaimed / killed (neg) | -0.19 | -0.24 | - | worse, within noise (57% of resamples) |
| bare-hands minutes | 0.33 | 2.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -5.00 | - | FAIL (worse than release, 95% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.45 | - | ok |
| army joins fights late | 0.26 | 0.20 | - | worse, within noise (69% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.16 | 11.43 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 1.50 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.63 | - | ok |
| buildings killed unanswered | 0.14 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.19 | - | ok |
| minutes without a land lab | 0.16 | 2.41 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -3962.50 | -780.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -14.81 | -8.95 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.22 | 0.30 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.17 | 0.00 | ok |
| minutes without a converter | 0.75 | 1.83 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.33 | 0.43 | 0.00 | ok, short of aim |
| runs turned back | 0.25 | 0.11 | 0.00 | ok, short of aim |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 16.64 | 13.18 | 0.00 | worse, within noise (85% of resamples) |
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
| air metal lost, share of air trade | 0.66 | 0.42 | - | worse, within noise (80% of resamples) |
| air kills worth less than the plane | 0.68 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.38 | 0.31 | 0.00 | worse, within noise (47% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.07 | 0.00 | ok |
| ground given up share | 0.26 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.01 | -1.02 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.09 | 0.00 | ok |
| first gantry order minute | 20.00 | 20.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.08 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.66 | - | ok |
| army share (neg) | 0.60 | 0.42 | - | ok |
| share of the game stalled on energy | 0.24 | 0.48 | - | ok |
| share of the game stalled on metal | 0.15 | 0.36 | - | ok |
| -log income at 20 | -3.63 | -3.90 | - | worse, within noise (53% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.25 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | 0.58 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.77 | 40.38 | - | ok |
| same costly building started again unpaid /10min | 0.26 | 0.73 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.03 | -2.49 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 480.00 | 380.62 | 0.00 | ok, short of aim |
| games won or ahead | 0.58 | 0.50 | - | ok |

Contract: **FAIL (3)** over 12 games (12 of our seats, 12 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
