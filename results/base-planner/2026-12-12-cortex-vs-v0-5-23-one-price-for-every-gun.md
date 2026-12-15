<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Cortex vs v0.5.23: one price for every gun", "games": 12, "W": 3, "L": 3, "w": 4, "l": 2, "inc20": 1.28, "verdict": "Both releases 25 won-or-ahead vs 23 (pn43 24 vs 23). Missed its aim: half the guns went to wall slots (was a quarter), extractor guards 11% of guns (was 24%), extractor coverage 0.43 unguarded vs release 0.22. Wall slots still staked by all team metal behind the gap; that goes next."} -->
# Cortex vs v0.5.23: one price for every gun

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** On pn43: the gate depth floor, the full wave at walkable gaps and keep-out pieces, the per-depth extractor gun count, and the demand pull removed; the bare-ground raid rate applies to every site with no gun.
- **Result:** 12 games: won 3, lost 3, timeouts ahead 4, behind 2; income at 20 min x1.28 ours/theirs
- **Verdict:** Both releases 25 won-or-ahead vs 23 (pn43 24 vs 23). Missed its aim: half the guns went to wall slots (was a quarter), extractor guards 11% of guns (was 24%), extractor coverage 0.43 unguarded vs release 0.22. Wall slots still staked by all team metal behind the gap; that goes next.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexnano-lane-nano-standard = `7f1d6f0942+4fe19ed1d679` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-143940-pn44-oneprice-0523-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-143940-pn44-oneprice-0523-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-19232 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | w | 25.0 | x0.74 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 18.92 | - | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | w | 25.0 | x1.01 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | w | 25.0 | x0.81 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 21.24 | x1.49 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x0.73 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 20.87 | x45.73 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | l | 25.0 | x1.82 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | w | 25.0 | x1.45 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 23.55 | x0.52 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | L | 23.8 | x0.29 | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 17.85 | - | 7f1d6f0942+4fe19ed1d679, d3bfae73d3+48ed861f3b3c | `tournaments/20261212-143940-pn44-oneprice-0523-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.03 | 2.36 | - | worse, within noise (53% of resamples) |
| t2->4th moho (min) | 7.76 | 5.89 | 3.00 | worse, within noise (59% of resamples) |
| lab-job leaves/job | 0.00 | 0.29 | 0.00 | ok |
| adv plant frame x | - | 1.64 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.18 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.57 | 0.00 | ok |
| lone t2 con minutes | 2.00 | 0.57 | 0.00 | worse, within noise (77% of resamples) |
| base lost /covered min | - | 49.33 | 0.00 | n/a |
| oldest plant order min | 2.89 | 2.27 | - | ok |
| no t2 by minute 20 | 0.90 | 0.50 | - | FAIL (worse than release, 92% of resamples) |
| frozen minutes | 0.00 | 0.67 | 0.00 | ok |
| com minutes on their half | 3.21 | 1.58 | - | worse, within noise (88% of resamples) |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.43 | 0.21 | - | FAIL (worse than release, 99% of resamples) |
| economy metal with no gun reaching it | 0.26 | 0.14 | - | worse, within noise (69% of resamples) |
| gun metal guarding less than its cost | 0.41 | 0.33 | - | ok |
| raider repeat kills /10min | 15.54 | 10.61 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -11.20 | -16.04 | - | worse, within noise (88% of resamples) |
| their army / ours, 8-12 min | 0.68 | 2.25 | - | ok |
| lost per killed | 1.50 | 1.32 | - | worse, within noise (58% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.31 | - | ok |
| bare-hands minutes | 0.00 | 1.17 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.23 | 0.45 | - | ok |
| army joins fights late | 0.23 | 0.19 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.36 | 11.50 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 5.48 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.71 | - | ok |
| buildings killed unanswered | 0.15 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.22 | 0.20 | - | ok |
| minutes without a land lab | 0.12 | 1.36 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -3765.00 | -290.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -16.48 | -11.66 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.45 | 0.24 | 0.00 | FAIL (worse than release, 92% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.67 | 0.00 | ok |
| minutes without a converter | 0.58 | 0.75 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.25 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.04 | 25.76 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.60 | 0.51 | - | worse, within noise (64% of resamples) |
| air kills worth less than the plane | 0.71 | 0.55 | - | worse, within noise (87% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.18 | 0.10 | 0.00 | worse, within noise (61% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.20 | 0.08 | 0.00 | worse, within noise (57% of resamples) |
| ground given up share | 0.22 | 0.15 | 0.00 | worse, within noise (73% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.93 | -1.10 | - | worse, within noise (68% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.08 | 0.00 | ok |
| first gantry order minute | 23.00 | 23.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.64 | - | ok |
| army share (neg) | 0.52 | 0.41 | - | ok |
| share of the game stalled on energy | 0.31 | 0.51 | - | ok |
| share of the game stalled on metal | 0.16 | 0.41 | - | ok |
| -log income at 20 | -3.60 | -3.45 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.08 | 0.08 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.67 | 0.58 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.94 | 29.17 | - | ok |
| same costly building started again unpaid /10min | 0.80 | 0.49 | 0.00 | worse, within noise (50% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.54 | -4.89 | - | ok |
| largest unit type, share of army metal | 0.33 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 680.90 | 202.08 | 0.00 | worse, within noise (78% of resamples) |
| games won or ahead | 0.58 | 0.50 | - | ok |

Contract: **FAIL (4)** over 12 games (12 of our seats, 12 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
