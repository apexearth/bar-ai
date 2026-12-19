<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Planner skips the executor's danger test for extractors and guns, as the executor does", "games": 16, "W": 1, "L": 0, "w": 1, "l": 14, "inc20": 0.46, "verdict": "Rejected, reverted: income at 10 min 27.7 vs 43.6 (baseline 32 vs 42). The commander still started 2-10 jobs of his own in minutes 4-10 and reached at most 0-43% of the way across; the refused offers were not what kept him home."} -->
# Planner skips the executor's danger test for extractors and guns, as the executor does

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** The planner refused any site BuildSiteSafe failed; the executor skips that test for fixed sites and defences. vs v0.5.28, four maps, +0, 20 min, 16 games (lanes unlock and perf).
- **Result:** 16 games: won 1, lost 0, timeouts ahead 1, behind 14; income at 20 min x0.46 ours/theirs
- **Verdict:** Rejected, reverted: income at 10 min 27.7 vs 43.6 (baseline 32 vs 42). The commander still started 2-10 jobs of his own in minutes 4-10 and reached at most 0-43% of the way across; the refused offers were not what kept him home.
- **Game build tested:** test-32279-1d0dc3b (16 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard, Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (16 games); Apexperf-lane-perf-standard = `9abdb6d391+de2ccee763f8` (8 games); Apexunlock-lane-unlock-standard = `9abdb6d391+de2ccee763f8` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.29 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212126-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.48 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212257-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.80 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212427-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.73 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212557-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 12.73 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212729-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.13 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212858-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.40 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213029-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.22 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213201-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.79 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212126-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 9 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.39 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212257-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 10 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.50 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212427-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 11 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.10 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212557-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 12 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.18 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212729-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 13 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x1.00 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212858-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 14 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.62 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213029-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 15 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.54 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213201-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.46 | 3.43 | - | worse, within noise (77% of resamples) |
| t2->4th moho (min) | 5.57 | 6.11 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.21 | 0.00 | worse, within noise (59% of resamples) |
| -income at T2 start | -28.89 | -30.68 | - | ok |
| adv plant frame x | - | 1.61 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.36 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.60 | 0.00 | ok |
| lone t2 con minutes | 0.15 | 0.27 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | 41.67 | 0.00 | ok, short of aim |
| oldest plant order min | 2.31 | 2.38 | - | ok |
| no t2 by minute 20 | 0.13 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.03 | 1.91 | - | ok |
| com lost on their half | 0.00 | 0.06 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.06 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.56 | 3.06 | - | FAIL (worse than release, 99% of resamples) |
| mex lost to ticks by 10 min | 0.38 | 0.19 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.42 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.56 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 150.81 | 543.09 | - | ok |
| second advanced plant framed before the first stood | 0.31 | 0.06 | 0.00 | FAIL (worse than release, 94% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.57 | 0.00 | ok |
| ground guns at home by minute 5 | 1.38 | 2.06 | - | ok |
| metal in ground guns at home by minute 5 | 123.75 | 225.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.62 | 0.56 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -430.00 | -358.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.88 | 4.12 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 43.12 | 222.50 | - | ok |
| extractors short of the opponent at minute 5 | 3.44 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.56 | 0.19 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.12 | 69.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.81 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.61 | 2.56 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.80 | - | worse, within noise (63% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -2.00 | - | worse, within noise (67% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.00 | 6.25 | - | ok |
| nano turrets started beside two open nano frames | 0.50 | 4.88 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.14 | 4.63 | - | worse, within noise (71% of resamples) |
| basic plants framed by minute 6 | 1.25 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.45 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.06 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 180.31 | 202.81 | - | ok |
| constructors owed an escort that hold one (neg) | -0.47 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.33 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 157.50 | 153.19 | - | ok |
| economy metal with no gun reaching it | 0.36 | 0.15 | - | FAIL (worse than release, 98% of resamples) |
| gun metal guarding less than its cost | 0.60 | 0.62 | - | ok |
| raider repeat kills /10min | 8.20 | 7.74 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.62 | -9.57 | - | ok |
| their army / ours, 8-12 min | 0.66 | 0.65 | - | ok |
| lost per killed | 1.35 | 1.32 | - | ok |
| reclaimed / killed (neg) | -0.24 | -0.18 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.49 | - | ok |
| army joins fights late | 0.22 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 99.92 | 14.46 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.31 | 1.10 | 0.00 | worse, within noise (83% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.86 | 0.81 | - | ok |
| building metal killed beside an idle escort | 0.26 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.31 | 0.59 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.75 | 1.01 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.67 | 0.00 | FAIL (worse than release, 99% of resamples) |
| tower frames started and never finished | 0.23 | 0.18 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.06 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.27 | 1.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.69 | 0.25 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.24 | - | worse, within noise (80% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.49 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes until a lost extractor spot is retaken | 3.75 | 2.38 | - | worse, within noise (83% of resamples) |
| advanced constructor elections to repair or reclaim | 0.25 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.35 | 0.35 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.04 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -3.53 | -10.35 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | 0.11 | 0.13 | - | ok |
| -fighters guarding per bomber sortie | -0.23 | -0.41 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.44 | 7.31 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 96.23 | 123.98 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.88 | -8.31 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1340.00 | -785.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.55 | -9.59 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.94 | 4.81 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.10 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.12 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.25 | 1.12 | - | ok |
| defence under half its target while buildings die | 0.31 | 0.26 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.10 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.44 | 0.17 | 0.00 | worse, within noise (82% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 16.48 | 10.12 | 0.00 | worse, within noise (83% of resamples) |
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
| air metal lost, share of air trade | 0.67 | 0.56 | - | worse, within noise (72% of resamples) |
| air kills worth less than the plane | 0.71 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.11 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.15 | 0.27 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.16 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.65 | -1.03 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.06 | 0.06 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.65 | 0.69 | - | ok |
| army share (neg) | 0.40 | 0.33 | - | ok |
| share of the game stalled on energy | 0.59 | 0.45 | - | FAIL (worse than release, 97% of resamples) |
| share of the first 4 minutes stalled on energy | 0.28 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.53 | 0.35 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | -3.92 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.69 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.30 | 37.89 | - | ok |
| same costly building started again unpaid /10min | 0.09 | 0.92 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 2.37 | 0.21 | 0.00 | FAIL (worse than release, 94% of resamples) |
| their basic towers killed /10min (neg) | -2.68 | -3.45 | - | worse, within noise (69% of resamples) |
| largest unit type, share of army metal | 0.42 | 0.31 | - | FAIL (worse than release, 99% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 252.50 | 466.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (23)** over 16 games (16 of our seats, 16 release seats); 41 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
