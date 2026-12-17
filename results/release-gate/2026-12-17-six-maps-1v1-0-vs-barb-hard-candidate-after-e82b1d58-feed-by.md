<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Six maps 1v1 +0 vs BARb hard: candidate after e82b1d58 (feed by hands, shields, anti-nuke)", "games": 18, "W": 3, "L": 4, "w": 6, "l": 5, "inc20": 1.13, "verdict": "even with BARb hard (9 ahead, 9 behind); Great Divide 0-3, contained at home from minute 6 at 4-5 extractors"} -->
# Six maps 1v1 +0 vs BARb hard: candidate after e82b1d58 (feed by hands, shields, anti-nuke)

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Candidate after checkpoint e82b1d58: open frames book feed only for the hands left to them (energy spoken for by crewless frames had read as none spare), shields read on the guns' scale, anti-nuke priced against an assumed silo past the half of apex_nuke_assume_from and over every building a missile takes, seat-local threat (inert in 1v1). Old DLL. 1v1 +0, 3 games each on six maps, factions rotating.
- **Result:** 18 games: won 3, lost 4, timeouts ahead 6, behind 5; income at 20 min x1.13 ours/theirs
- **Verdict:** even with BARb hard (9 ahead, 9 behind); Great Divide 0-3, contained at home from minute 6 at 4-5 extractors
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `e82b1d5846+fba5ec66904a` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 15.74 | - | ?, e82b1d5846+fba5ec66904a | `matches/20261217-100737-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.13 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-100900-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.48 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-101109-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.82 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-101320-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x0.86 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-101537-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.89 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-101822-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 24.15 | x5.42 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-102053-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x0.60 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-102352-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | W | 29.95 | x2.24 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-102838-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Great Divide V1 | Cortex | None | 0 | L | 30.03 | x0.31 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-103248-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Great Divide V1 | Legion | None | 0 | L | 34.63 | x0.38 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-103513-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Great Divide V1 | Armada | None | 0 | w | 35.0 | x1.66 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-103758-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | L | 29.71 | x0.23 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-104042-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 25.46 | x6.16 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-104305-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | l | 30.0 | x2.98 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-104514-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x3.18 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-104747-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | w | 30.0 | x2.35 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-104958-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | l | 30.0 | x0.54 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-105227-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.08 | 10.12 | - | ok |
| t2->4th moho (min) | 6.34 | 10.12 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.67 | - | 0.00 | n/a |
| -income at T2 start | -29.54 | -33.81 | - | worse, within noise (40% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 16.67 | - | 0.00 | n/a |
| oldest plant order min | 2.62 | - | - | n/a |
| no t2 by minute 20 | 0.41 | 0.24 | - | worse, within noise (74% of resamples) |
| frozen minutes | 0.44 | 0.11 | 0.00 | ok, short of aim |
| com minutes on their half | 0.78 | 0.00 | - | worse, within noise (88% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| commander about-turns, minutes 0-10 | 5.00 | 3.33 | - | worse, within noise (89% of resamples) |
| mex lost to ticks by 10 min | 1.28 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractors with no turret reaching them | 0.57 | 0.42 | - | FAIL (worse than release, 93% of resamples) |
| outlying extractors with no turret | 0.68 | 0.43 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.04 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 374.65 | - | - | n/a |
| second advanced plant framed before the first stood | 0.06 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.14 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.17 | 1.33 | - | ok |
| metal in ground guns at home by minute 5 | 106.67 | 116.67 | - | ok |
| radars and ground guns standing by minute 2 | 0.56 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -116.67 | -363.33 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.61 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractor trips dropped by minute 5 | 2.06 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| walkers called back before reaching their site by minute 15 | 43.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.06 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.68 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.89 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.94 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| nano turrets started beside two open nano frames | 1.50 | 0.00 | - | worse, within noise (88% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.98 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.06 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.46 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.28 | 0.00 | - | worse, within noise (62% of resamples) |
| constructors owed an escort that hold one (neg) | -0.53 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.47 | 0.06 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 161.93 | - | - | n/a |
| economy metal with no gun reaching it | 0.49 | 0.40 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.53 | - | ok |
| raider repeat kills /10min | 9.59 | 5.53 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -6.83 | -12.32 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.81 | - | - | n/a |
| lost per killed | 1.58 | 1.01 | - | worse, within noise (86% of resamples) |
| reclaimed / killed (neg) | -0.48 | -0.15 | - | ok |
| bare-hands minutes | 0.67 | 0.22 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | worse, within noise (68% of resamples) |
| army lost outgunned | 0.35 | 0.37 | - | ok |
| army joins fights late | 0.29 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 88.57 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.07 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.11 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.73 | - | - | n/a |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.33 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.60 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.17 | 0.08 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 1.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.04 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.20 | - | worse, within noise (53% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.25 | 6.14 | - | ok |
| advanced constructor elections to repair or reclaim | 0.45 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.15 | - | ok |
| minutes without a land lab | 0.03 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 14.78 | 16.22 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 83.13 | 90.51 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.22 | -5.83 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2050.00 | -2880.00 | - | worse, within noise (63% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -13.20 | -12.51 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.44 | 3.22 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.13 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.11 | 0.22 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.50 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.30 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.22 | 0.11 | 0.00 | ok, short of aim |
| minutes without a converter | 0.17 | - | 0.00 | n/a |
| wiped bomber runs | 0.48 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.32 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air kills worth less than the plane | 0.73 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.21 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.27 | -1.51 | - | worse, within noise (75% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.11 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.71 | - | ok |
| army share (neg) | 0.62 | 0.34 | - | ok |
| share of the game stalled on energy | 0.30 | 0.39 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.09 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on metal | 0.23 | 0.26 | - | ok |
| -log income at 20 | -4.12 | -4.08 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 3.92 | - | - | n/a |
| heaviest units standing idle, longest min | 0.00 | 0.25 | 0.00 | ok |
| armed aircraft held at home, longest min | 0.44 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.11 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.48 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.20 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.04 | -5.27 | - | worse, within noise (76% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 720.24 | 528.57 | 0.00 | ok, short of aim |
| games won or ahead | 0.39 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 18 games (18 of our seats, 18 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
