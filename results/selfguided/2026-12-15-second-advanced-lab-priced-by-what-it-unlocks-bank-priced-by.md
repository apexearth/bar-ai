<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "Second advanced lab priced by what it unlocks, bank priced by the upgrade it waits for", "games": 12, "W": 3, "L": 6, "w": 2, "l": 1, "inc20": 0.64, "verdict": "score 0.38 (se 0.13) vs the build before 0.32; income at 20 1.7x the build before (log2 +0.79, n=10), 0.64x the release. Kept; T1-lab, ladder constructor and guard fixes follow."} -->
# Second advanced lab priced by what it unlocks, bank priced by the upgrade it waits for

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** PnUnlockOwned: an advanced lab whose economy we already reach is valued by its army only; the filling bank's spare is what is lost before advanced constructors can spend it. 12 Red Comet +0 games vs v0.5.23, both seats.
- **Result:** 12 games: won 3, lost 6, timeouts ahead 2, behind 1; income at 20 min x0.64 ours/theirs
- **Verdict:** score 0.38 (se 0.13) vs the build before 0.32; income at 20 1.7x the build before (log2 +0.79, n=10), 0.64x the release. Kept; T1-lab, ladder constructor and guard fixes follow.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexplant-lane-plant-standard = `ec4a34cf6b+8961c85ebba6` (12 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9631 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9631 | 0 | W | 16.16 | - | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-042611-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 1 | Red Comet Remake 1.8 | Armada | 9631 | 1 | W | 17.04 | - | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-042739-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9632 | 0 | w | 30.0 | x1.47 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-042917-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 3 | Red Comet Remake 1.8 | Armada | 9632 | 1 | L | 27.61 | x0.30 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-043206-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 4 | Red Comet Remake 1.8 | Armada | 9633 | 0 | L | 27.81 | x0.58 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-043443-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 5 | Red Comet Remake 1.8 | Armada | 9633 | 1 | L | 25.08 | x0.20 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-043715-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 6 | Red Comet Remake 1.8 | Armada | 9634 | 0 | W | 27.66 | x2.41 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-043932-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 7 | Red Comet Remake 1.8 | Armada | 9634 | 1 | w | 30.0 | x1.76 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-044202-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 8 | Red Comet Remake 1.8 | Armada | 9635 | 0 | L | 12.51 | - | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-044435-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 9 | Red Comet Remake 1.8 | Armada | 9635 | 1 | L | 14.09 | - | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-044549-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 10 | Red Comet Remake 1.8 | Armada | 9636 | 0 | L | 21.34 | x0.23 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-044707-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 11 | Red Comet Remake 1.8 | Armada | 9636 | 1 | l | 30.0 | x0.57 | d3bfae73d3+48ed861f3b3c, ec4a34cf6b+8961c85ebba6 | `matches/20261216-044904-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.39 | 4.18 | - | ok |
| t2->4th moho (min) | 7.75 | 7.13 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -20.49 | -24.95 | - | worse, within noise (72% of resamples) |
| adv plant frame x | - | 1.70 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.09 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 0.40 | 0.00 | ok, short of aim |
| base lost /covered min | 13.50 | 33.33 | 0.00 | ok, short of aim |
| oldest plant order min | 3.21 | 2.58 | - | ok |
| no t2 by minute 20 | 0.00 | 0.12 | - | ok |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 0.46 | 1.88 | - | ok |
| com lost on their half | 0.17 | 0.08 | 0.00 | worse, within noise (59% of resamples) |
| commander lost anywhere | 0.42 | 0.08 | 0.00 | FAIL (worse than release, 94% of resamples) |
| mex lost to ticks by 10 min | 1.75 | 2.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.39 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.51 | 0.26 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 141.30 | 226.56 | - | ok |
| second advanced plant framed before the first stood | 0.08 | 0.00 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.12 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.33 | 3.00 | - | ok |
| metal in ground guns at home by minute 5 | 113.33 | 281.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.58 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -611.67 | -545.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.17 | 0.58 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.17 | 0.58 | - | worse, within noise (75% of resamples) |
| walkers called back before reaching their site by minute 15 | 50.00 | 45.58 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.25 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.46 | 0.95 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 3.50 | 3.33 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 9.08 | 4.04 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 1.00 | - | FAIL (worse than release, 93% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.55 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.17 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.43 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.62 | 0.38 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 218.25 | 202.47 | - | ok |
| economy metal with no gun reaching it | 0.26 | 0.17 | - | ok |
| gun metal guarding less than its cost | 0.51 | 0.46 | - | ok |
| raider repeat kills /10min | 9.01 | 7.27 | 0.00 | worse, within noise (67% of resamples) |
| their mex killed /10min (neg) | -8.45 | -10.94 | - | worse, within noise (62% of resamples) |
| their army / ours, 8-12 min | 0.45 | 1.62 | - | ok |
| lost per killed | 3.37 | 0.88 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.15 | -0.13 | - | ok |
| bare-hands minutes | 0.17 | 0.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.47 | - | ok |
| army joins fights late | 0.18 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.08 | 11.47 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.30 | 7.47 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.74 | - | ok |
| buildings killed unanswered | 0.11 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.53 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.33 | 9.75 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.92 | -6.50 | - | worse, within noise (51% of resamples) |
| army when the advanced lab starts (neg) | -1420.00 | -1180.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.65 | -7.67 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 10.25 | 9.33 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.25 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.83 | 1.00 | - | worse, within noise (90% of resamples) |
| defence under half its target while buildings die | 0.33 | 0.21 | 0.00 | worse, within noise (62% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.11 | 0.05 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.65 | 0.40 | 0.00 | worse, within noise (84% of resamples) |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.97 | 8.80 | 0.00 | worse, within noise (55% of resamples) |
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
| air metal lost, share of air trade | 0.66 | 0.67 | - | ok |
| air kills worth less than the plane | 0.68 | 0.61 | - | worse, within noise (54% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.33 | 0.16 | 0.00 | FAIL (worse than release, 97% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.17 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.17 | 0.00 | worse, within noise (64% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.18 | -0.94 | - | ok |
| advanced lab copies before the gantry | 0.10 | 0.10 | 0.00 | ok, short of aim |
| first gantry order minute | 26.00 | 26.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.57 | - | ok |
| army share (neg) | 0.45 | 0.37 | - | ok |
| share of the game stalled on energy | 0.60 | 0.51 | - | worse, within noise (78% of resamples) |
| share of the first 4 minutes stalled on energy | 0.26 | 0.16 | - | worse, within noise (88% of resamples) |
| share of the game stalled on metal | 0.54 | 0.41 | - | FAIL (worse than release, 96% of resamples) |
| -log income at 20 | -3.47 | -3.97 | - | worse, within noise (76% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 6.45 | 4.38 | - | worse, within noise (51% of resamples) |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.25 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.67 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.94 | 54.74 | - | ok |
| same costly building started again unpaid /10min | 0.47 | 1.18 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.02 | -3.87 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 329.59 | 352.18 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 12 games (12 of our seats, 12 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
