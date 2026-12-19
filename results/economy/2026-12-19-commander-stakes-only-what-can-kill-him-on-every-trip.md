<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Commander stakes only what can kill him on every trip", "games": 16, "W": 0, "L": 0, "w": 4, "l": 12, "inc20": 0.57, "verdict": "Rejected, reverted: 4 ahead / 12 behind, x0.57, income at 10 min 30 vs 46 (baseline 32 vs 42). The commander's forward share in minutes 4-10 stayed 0.04 against v0.5.28's 0.25 (contract check): his trip's stake was not what kept him home. One game raised a pre-existing script exception (PnReleaseOne, a hand list changed under its loop), fixed separately."} -->
# Commander stakes only what can kill him on every trip

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** His trips were charged a constructor's road risk times the whole game, so our own half's extractors and towers read below zero for him from minute 7. Now his stake is scaled by the share of what is there that beats him (ComRaidF), as metal claims already were. vs v0.5.28, four maps, +0, 20 min, 16 games.
- **Result:** 16 games: won 0, lost 0, timeouts ahead 4, behind 12; income at 20 min x0.57 ours/theirs
- **Verdict:** Rejected, reverted: 4 ahead / 12 behind, x0.57, income at 10 min 30 vs 46 (baseline 32 vs 42). The commander's forward share in minutes 4-10 stayed 0.04 against v0.5.28's 0.25 (contract check): his trip's stake was not what kept him home. One game raised a pre-existing script exception (PnReleaseOne, a hand list changed under its loop), fixed separately.
- **Game build tested:** test-32279-1d0dc3b (16 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard, Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (16 games); Apexperf-lane-perf-standard = `9abdb6d391+ceb22375b604` (8 games); Apexunlock-lane-unlock-standard = `9abdb6d391+ceb22375b604` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.08 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215047-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.24 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215047-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.81 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215218-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.94 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215218-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.31 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215348-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.53 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215348-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.33 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215518-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.51 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215518-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.89 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215648-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.42 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215648-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 10 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.11 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215822-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.96 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215822-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 12 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.49 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215952-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.23 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-215952-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.35 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220122-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.06 | 3808f5663a+9d4856ba76ea, 9abdb6d391+ceb22375b604 | `matches/20261219-220122-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.26 | 2.38 | - | worse, within noise (76% of resamples) |
| t2->4th moho (min) | 4.31 | 4.45 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.67 | 0.30 | 0.00 | worse, within noise (66% of resamples) |
| -income at T2 start | -33.50 | -34.77 | - | ok |
| adv plant frame x | - | 1.57 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.27 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.60 | 0.00 | ok |
| lone t2 con minutes | 0.13 | 0.27 | 0.00 | ok, short of aim |
| base lost /covered min | 4.17 | 75.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.64 | 2.73 | - | ok |
| no t2 by minute 20 | 0.06 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.03 | 2.50 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.62 | 3.56 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.04 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.46 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.61 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 258.99 | 629.55 | - | ok |
| second advanced plant framed before the first stood | 0.12 | 0.12 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.17 | 0.64 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.31 | 1.38 | - | ok |
| metal in ground guns at home by minute 5 | 124.69 | 284.06 | - | ok |
| radars and ground guns standing by minute 2 | 0.62 | 0.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -384.38 | -254.69 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.38 | 3.94 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 23.12 | 231.25 | - | ok |
| extractors short of the opponent at minute 5 | 4.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.94 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 16.94 | 66.56 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 0.81 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.13 | 2.11 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.06 | 6.44 | - | ok |
| nano turrets started beside two open nano frames | 0.69 | 4.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.71 | 4.09 | - | ok |
| basic plants framed by minute 6 | 1.12 | 1.06 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.49 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.56 | 0.38 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 184.69 | 403.12 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 182.67 | 153.33 | - | ok |
| economy metal with no gun reaching it | 0.31 | 0.15 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.52 | 0.60 | - | ok |
| raider repeat kills /10min | 7.19 | 6.84 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.66 | -9.17 | - | ok |
| their army / ours, 8-12 min | 0.52 | 0.80 | - | ok |
| lost per killed | 1.41 | 1.20 | - | worse, within noise (57% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.25 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.42 | - | ok |
| army joins fights late | 0.25 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 95.34 | 11.39 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.49 | 1.59 | 0.00 | FAIL (worse than release, 98% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.82 | 0.79 | - | ok |
| building metal killed beside an idle escort | 0.32 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.53 | 0.52 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.03 | 0.76 | 0.00 | worse, within noise (55% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.70 | 0.00 | FAIL (worse than release, 91% of resamples) |
| tower frames started and never finished | 0.22 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.50 | 1.44 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.06 | 0.31 | 0.00 | worse, within noise (76% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.17 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.81 | 2.63 | - | worse, within noise (69% of resamples) |
| advanced constructor elections to repair or reclaim | 0.64 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.37 | 0.31 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.02 | 0.04 | - | ok |
| -scouts and radar planes built /10min | -3.84 | -7.26 | - | worse, within noise (80% of resamples) |
| -army share in attack groups, min 10-20 | 0.11 | 0.19 | - | worse, within noise (77% of resamples) |
| -fighters guarding per bomber sortie | -0.05 | -0.15 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.50 | 9.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.56 | 115.92 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.25 | -8.75 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1840.00 | -1110.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.01 | -10.04 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.12 | 5.12 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.07 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.25 | 1.31 | - | ok |
| defence under half its target while buildings die | 0.26 | 0.17 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.35 | 0.01 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.25 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.62 | 11.07 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.68 | 0.48 | - | FAIL (worse than release, 93% of resamples) |
| air kills worth less than the plane | 0.85 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.16 | 0.00 | worse, within noise (66% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.31 | 0.05 | 0.00 | FAIL (worse than release, 98% of resamples) |
| ground given up share | 0.20 | 0.19 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.49 | -1.15 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.60 | - | ok |
| army share (neg) | 0.39 | 0.30 | - | ok |
| share of the game stalled on energy | 0.53 | 0.42 | - | FAIL (worse than release, 95% of resamples) |
| share of the first 4 minutes stalled on energy | 0.30 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.48 | 0.32 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | -4.11 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 1.38 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.75 | 38.02 | - | ok |
| same costly building started again unpaid /10min | 0.19 | 0.52 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.88 | 0.69 | 0.00 | worse, within noise (64% of resamples) |
| their basic towers killed /10min (neg) | -2.16 | -2.60 | - | ok |
| largest unit type, share of army metal | 0.38 | 0.32 | - | worse, within noise (64% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 273.25 | 700.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (23)** over 16 games (16 of our seats, 16 release seats); 41 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
