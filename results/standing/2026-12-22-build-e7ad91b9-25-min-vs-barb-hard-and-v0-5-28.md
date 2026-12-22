<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Build e7ad91b9, 25 min vs BARb hard and v0.5.28", "games": 2, "W": 0, "L": 0, "w": 1, "l": 1, "inc20": 0.83, "verdict": "No winner either game. vs BARb: income m8 179/108, m12 198/160, m16 201/241, m20 274/388, m24 365/473; army even (85.2k/86.3k at m24); extractors 90/92, upgraded 16/30; build power metal 55.4k/40.2k at m24. vs v0.5.28: income m8 170/141, m12 184/236, m16 302/270, m24 486/504; army 100.8k/102.6k; extractors 80/99. Even to minute 16, then BARb pulls ahead on extractor upgrades while we hold 15k more metal in build power."} -->
# Build e7ad91b9, 25 min vs BARb hard and v0.5.28

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** See whether either side breaks past 15 minutes
- **Result:** 2 games: won 0, lost 0, timeouts ahead 1, behind 1; income at 20 min x0.83 ours/theirs
- **Verdict:** No winner either game. vs BARb: income m8 179/108, m12 198/160, m16 201/241, m20 274/388, m24 365/473; army even (85.2k/86.3k at m24); extractors 90/92, upgraded 16/30; build power metal 55.4k/40.2k at m24. vs v0.5.28: income m8 170/141, m12 184/236, m16 302/270, m24 486/504; army 100.8k/102.6k; extractors 80/99. Even to minute 16, then BARb pulls ahead on extractor upgrades while we hold 15k more metal in build power.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32317-cc6cdd6
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `bf749e4ef0+67aba58e0c74` (2 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 25 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.71 | ?, bf749e4ef0+67aba58e0c74 | `matches/20261222-045359-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x0.98 | 3808f5663a+9d4856ba76ea, bf749e4ef0+67aba58e0c74 | `matches/20261222-045419-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.29 | 4.13 | - | ok |
| t2->4th moho (min) | 6.64 | 8.35 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.57 | 0.00 | ok |
| -income at T2 start | -23.66 | -44.93 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 2.94 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.03 | 0.00 | ok |
| t2 cons given early | 0.88 | 0.50 | 0.00 | worse, within noise (72% of resamples) |
| supers before 4 moho | 0.00 | 0.71 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 72.50 | 65.93 | 0.00 | ok, short of aim |
| oldest plant order min | 3.43 | 3.80 | - | ok |
| no t2 by minute 20 | 0.38 | 0.25 | - | worse, within noise (76% of resamples) |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 0.19 | 0.88 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| commander lost anywhere | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 6.00 | 3.12 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.20 | 0.07 | - | ok |
| minute the commander first stood a quarter of the way out | 5.19 | 7.40 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.88 | 6.25 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 646.06 | 476.96 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.75 | 0.50 | - | ok |
| seconds the start stood with no gun after the commander left | 0.00 | 190.00 | - | ok |
| their gun-minutes on our ground by 20 | 11.00 | 17.00 | - | ok |
| their extractors on our ground at minute 10 | 0.50 | 1.50 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 8.75 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.11 | 0.08 | - | ok |
| outlying extractors with no turret | 0.16 | 0.23 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 100.61 | 655.89 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.25 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.38 | 0.12 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.75 | 3.12 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 480.00 | 307.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.12 | 1.12 | 0.00 | worse, within noise (80% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -247.50 | -350.00 | - | worse, within noise (72% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.75 | 4.25 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 345.00 | 178.75 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 2.50 | 2.12 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 4.38 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 14.88 | 51.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.62 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 6.94 | 1.20 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -3.60 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.60 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 3.00 | 1.50 | - | worse, within noise (75% of resamples) |
| nano turrets started beside two open nano frames | 14.75 | 6.25 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 6.24 | 2.40 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.50 | - | worse, within noise (75% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 163.75 | 360.62 | - | ok |
| constructors owed an escort that hold one (neg) | -0.61 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 153.81 | 191.62 | - | ok |
| economy metal with no gun reaching it | 0.02 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.14 | 0.39 | - | ok |
| raider repeat kills /10min | 3.75 | 3.39 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -6.15 | -6.25 | - | ok |
| their army / ours, 8-12 min | 0.80 | 1.52 | - | ok |
| lost per killed | 1.92 | 1.56 | - | worse, within noise (72% of resamples) |
| reclaimed / killed (neg) | -0.31 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.25 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -1.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.54 | 0.62 | - | ok |
| army joins fights late | 0.24 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 22.86 | 10.42 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 3.54 | 0.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 2.19 | 0.89 | 0.00 | worse, within noise (75% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.71 | 0.56 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.35 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 1.00 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.62 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.62 | 0.75 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 552.50 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.10 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.57 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.99 | 5.45 | - | ok |
| advanced constructor elections to repair or reclaim | 0.93 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.08 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.30 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.15 | - | ok |
| army metal standing far from every building of our side | 0.05 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.13 | 0.20 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.46 | 3.35 | - | ok |
| army idle in our base while their army is in it | 0.16 | 0.12 | - | ok |
| planner offers of buildings we cannot build | 0.12 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.40 | 0.12 | - | ok |
| -scouts and radar planes built /10min | -0.57 | -0.26 | - | ok |
| -army share in attack groups, min 10-20 | 0.02 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.08 | 0.00 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 15.12 | 10.29 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 70.59 | 95.59 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -5.12 | - | ok |
| army when the advanced lab starts (neg) | -482.50 | -2040.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.60 | -10.47 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.88 | 7.12 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.50 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.50 | 1.14 | - | ok |
| defence under half its target while buildings die | 0.19 | 0.14 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.82 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wiped bomber runs | 0.58 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.21 | 1.48 | 0.00 | worse, within noise (74% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.79 | 0.82 | - | ok |
| air kills worth less than the plane | 0.59 | 0.68 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.50 | - | worse, within noise (49% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.37 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.40 | 0.42 | 0.00 | ok, short of aim |
| ground given up share | 0.11 | 0.06 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.07 | -1.42 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.58 | - | ok |
| army share (neg) | 0.35 | 0.37 | - | ok |
| share of the game stalled on energy | 0.74 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.12 | 0.13 | - | ok |
| share of the game stalled on metal | 0.64 | 0.42 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.04 | -4.78 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 2.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 30.61 | - | ok |
| same costly building started again unpaid /10min | 3.28 | 1.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.48 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 0.71 | 0.53 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.65 | -5.68 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 506.25 | 845.83 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 303.12 | 363.54 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.45 | 0.61 | - | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (32)** over 2 games (8 of our seats, 8 release seats); 43 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
