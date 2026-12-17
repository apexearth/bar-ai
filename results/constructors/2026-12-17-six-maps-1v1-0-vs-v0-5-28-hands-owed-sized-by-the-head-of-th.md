<!-- meta {"date": "2026-12-17", "topic": "constructors", "title": "Six maps 1v1 +0 vs v0.5.28: hands owed sized by the head of the plan", "games": 18, "W": 4, "L": 4, "w": 6, "l": 3, "inc20": 1.17, "verdict": "kept: extractors built by minute 5 5.6 -> 6.7 against last night's 18 games, the minute-5 contract check no longer fails; outcome 10 ahead 7 behind (was 11/7), within noise"} -->
# Six maps 1v1 +0 vs v0.5.28: hands owed sized by the head of the plan

- **Date:** 2026-12-17
- **Topic:** constructors
- **Purpose:** Hands owed sized by the head of the plan: the most any leading stretch of the planned work needs to finish when its metal and energy arrive (no sooner than its longest single job), instead of the average over the whole ETA window. On top of last night's candidate (e82b1d58 + feed by hands, shields, anti-nuke, seat-local threat). Old DLL. 1v1 +0, 3 games each on six maps.
- **Result:** 18 games: won 4, lost 4, timeouts ahead 6, behind 3; income at 20 min x1.17 ours/theirs
- **Verdict:** kept: extractors built by minute 5 5.6 -> 6.7 against last night's 18 games, the minute-5 contract check no longer fails; outcome 10 ahead 7 behind (was 11/7), within noise
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexnano-lane-nano-standard = `e82b1d5846+a6adb9bf38ee` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 22.16 | x0.28 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-110701-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.55 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-110914-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.50 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-111149-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.11 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-111401-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x1.24 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-111625-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 22.42 | x0.08 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-111858-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 35.0 | x0.96 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-112107-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.07 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-112608-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | w | 35.0 | x1.59 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-113147-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Great Divide V1 | Cortex | None | 0 | - | 35.0 | x2.65 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-113652-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Great Divide V1 | Legion | None | 0 | W | 9.18 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-113933-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Great Divide V1 | Armada | None | 0 | L | 26.38 | x0.73 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-114035-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 23.34 | x3.23 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-114243-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 17.72 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-114442-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 26.38 | x6.89 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-114621-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | w | 30.0 | x7.00 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-114834-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | l | 30.0 | x0.93 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-115049-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | L | 13.99 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-115308-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.44 | 3.70 | - | worse, within noise (59% of resamples) |
| t2->4th moho (min) | 7.56 | 9.38 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.50 | 0.00 | ok, short of aim |
| -income at T2 start | -29.54 | -29.82 | - | ok |
| adv plant frame x | - | 1.46 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.23 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.56 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.62 | 0.00 | ok |
| base lost /covered min | 0.00 | 56.39 | 0.00 | ok |
| oldest plant order min | 3.04 | 2.97 | - | ok |
| no t2 by minute 20 | 0.07 | 0.13 | - | ok |
| frozen minutes | 0.00 | 0.11 | 0.00 | ok |
| com minutes on their half | 0.83 | 1.58 | - | ok |
| com lost on their half | 0.06 | 0.11 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.22 | 0.11 | 0.00 | worse, within noise (76% of resamples) |
| commander about-turns, minutes 0-10 | 4.89 | 3.89 | - | ok |
| mex lost to ticks by 10 min | 0.56 | 0.00 | 0.00 | worse, within noise (50% of resamples) |
| extractors with no turret reaching them | 0.58 | 0.40 | - | FAIL (worse than release, 97% of resamples) |
| outlying extractors with no turret | 0.64 | 0.51 | 0.00 | worse, within noise (65% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 465.16 | 448.71 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.11 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.25 | 0.75 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.61 | 1.72 | - | ok |
| metal in ground guns at home by minute 5 | 52.50 | 232.22 | - | ok |
| radars and ground guns standing by minute 2 | 0.56 | 1.11 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -386.11 | -327.22 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.06 | 0.44 | 0.00 | worse, within noise (80% of resamples) |
| extractor trips dropped by minute 5 | 1.83 | 0.22 | - | FAIL (worse than release, 94% of resamples) |
| walkers called back before reaching their site by minute 15 | 63.89 | 60.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.56 | 1.39 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.05 | 2.47 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.44 | -2.62 | - | worse, within noise (82% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.67 | -3.12 | - | worse, within noise (83% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 5.56 | 4.22 | - | worse, within noise (55% of resamples) |
| nano turrets started beside two open nano frames | 5.00 | 5.78 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.55 | 5.36 | - | ok |
| basic plants framed by minute 6 | 1.11 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.26 | 0.06 | 0.00 | worse, within noise (88% of resamples) |
| plants of ours sent for reclaim | 0.50 | 0.00 | - | worse, within noise (85% of resamples) |
| constructors owed an escort that hold one (neg) | -0.51 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.33 | 0.33 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 198.21 | 240.44 | - | ok |
| economy metal with no gun reaching it | 0.51 | 0.39 | - | worse, within noise (71% of resamples) |
| gun metal guarding less than its cost | 0.56 | 0.47 | - | ok |
| raider repeat kills /10min | 8.85 | 8.76 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.96 | -10.54 | - | ok |
| their army / ours, 8-12 min | 0.45 | 1.45 | - | ok |
| lost per killed | 1.16 | 1.52 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.23 | - | ok |
| bare-hands minutes | 0.22 | 0.11 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (74% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.39 | - | ok |
| army joins fights late | 0.28 | 0.23 | - | worse, within noise (53% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 98.19 | 14.51 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.18 | 3.93 | 0.00 | worse, within noise (63% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | 0.06 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.68 | - | ok |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.53 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.04 | 0.29 | 0.00 | FAIL (worse than release, 97% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.68 | 0.00 | FAIL (worse than release, 96% of resamples) |
| tower frames started and never finished | 0.15 | 0.25 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.67 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 8.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.08 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.30 | 0.17 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.27 | 4.49 | - | ok |
| advanced constructor elections to repair or reclaim | 0.64 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.14 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.04 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 11.22 | 7.28 | - | FAIL (worse than release, 99% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 79.65 | 96.79 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.44 | -7.06 | - | FAIL (worse than release, 94% of resamples) |
| army when the advanced lab starts (neg) | -1250.00 | -945.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.17 | -9.29 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.17 | 11.06 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.14 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.78 | 1.11 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.38 | 1.78 | - | ok |
| defence under half its target while buildings die | 0.24 | 0.15 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.02 | 1.01 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.37 | 0.44 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.50 | 6.48 | 0.00 | worse, within noise (81% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.65 | 0.67 | - | ok |
| air kills worth less than the plane | 0.77 | 0.56 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.18 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.17 | 0.00 | ok, short of aim |
| ground given up share | 0.22 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.06 | -1.02 | - | ok |
| advanced lab copies before the gantry | 0.12 | 0.62 | 0.00 | ok, short of aim |
| first gantry order minute | 25.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.06 | 0.11 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.70 | - | ok |
| army share (neg) | 0.51 | 0.43 | - | ok |
| share of the game stalled on energy | 0.40 | 0.60 | - | ok |
| share of the first 4 minutes stalled on energy | 0.17 | 0.17 | - | ok |
| share of the game stalled on metal | 0.29 | 0.43 | - | ok |
| -log income at 20 | -4.13 | -4.29 | - | worse, within noise (36% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.56 | 4.31 | - | ok |
| heaviest units standing idle, longest min | 0.83 | 2.83 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.22 | 1.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.89 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.24 | 58.32 | - | ok |
| same costly building started again unpaid /10min | 0.43 | 1.28 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.78 | -4.66 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 273.28 | 528.16 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (11)** over 18 games (18 of our seats, 18 release seats); 43 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
