<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Plant assist charged the walk back out to the work it leaves", "games": 8, "W": 1, "L": 1, "w": 2, "l": 4, "inc20": 0.61, "verdict": "Rejected, reverted: 1 won / 1 lost / 2 ahead / 4 behind, x0.61; income at 10 min 23 vs 48 (seven games; one read 0). The commander still started 2-7 jobs of his own in minutes 4-10: the walk was not what kept him home. In minutes 7-10 the planner offered him nothing positive, and its unsafe count (offers refused by the executor's danger test) ran to 280 by minute 7.7 in one game."} -->
# Plant assist charged the walk back out to the work it leaves

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** The commander walked home to help the vehicle plant between extractors: the assist priced his walk to the plant, not the walk back out to his next job. Now it charges both. vs v0.5.28, four maps, +0, 20 min.
- **Result:** 8 games: won 1, lost 1, timeouts ahead 2, behind 4; income at 20 min x0.61 ours/theirs
- **Verdict:** Rejected, reverted: 1 won / 1 lost / 2 ahead / 4 behind, x0.61; income at 10 min 23 vs 48 (seven games; one read 0). The commander still started 2-7 jobs of his own in minutes 4-10: the walk was not what kept him home. In minutes 7-10 the planner offered him nothing positive, and its unsafe count (offers refused by the executor's danger test) ran to 280 by minute 7.7 in one game.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7bf49adf6d+aca6cf176c9f` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 8.08 | - | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-205405-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.74 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-205535-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.13 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-205705-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.86 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-205835-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.48 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-210006-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.03 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-210136-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | L | 18.71 | - | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-210306-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.28 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+aca6cf176c9f | `matches/20261219-210437-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.08 | 2.95 | - | worse, within noise (88% of resamples) |
| t2->4th moho (min) | 4.58 | 5.04 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.25 | 0.00 | n/a |
| -income at T2 start | -18.02 | -33.56 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.25 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.13 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 12.50 | 0.00 | n/a |
| oldest plant order min | 1.98 | 2.45 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.19 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.12 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.25 | 2.38 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.50 | 0.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.46 | 0.29 | - | FAIL (worse than release, 92% of resamples) |
| outlying extractors with no turret | 0.58 | 0.38 | 0.00 | FAIL (worse than release, 96% of resamples) |
| metal spilled from a full bank | 0.02 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 248.52 | 411.53 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.25 | 0.33 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.75 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 67.50 | 213.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.62 | 0.88 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -301.25 | -230.62 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.12 | 4.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 57.50 | 213.75 | - | ok |
| extractors short of the opponent at minute 5 | 3.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.62 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.00 | 72.88 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.38 | 0.75 | - | worse, within noise (51% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.03 | 1.88 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 7.62 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 4.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.88 | 2.75 | - | worse, within noise (57% of resamples) |
| basic plants framed by minute 6 | 1.38 | 1.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.70 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.88 | 0.00 | - | worse, within noise (72% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 156.25 | 353.12 | - | ok |
| constructors owed an escort that hold one (neg) | -0.48 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.29 | 0.29 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 163.00 | 131.00 | - | worse, within noise (49% of resamples) |
| economy metal with no gun reaching it | 0.29 | 0.16 | - | worse, within noise (68% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.55 | - | ok |
| raider repeat kills /10min | 7.33 | 9.38 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.10 | -9.91 | - | ok |
| their army / ours, 8-12 min | 0.62 | 0.64 | - | ok |
| lost per killed | 1.35 | 1.88 | - | ok |
| reclaimed / killed (neg) | -0.19 | -0.28 | - | worse, within noise (62% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | worse, within noise (88% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.49 | - | ok |
| army joins fights late | 0.23 | 0.15 | - | worse, within noise (68% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 111.87 | 11.51 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.07 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.78 | 0.84 | - | ok |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.19 | 0.21 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.94 | 0.62 | 0.00 | worse, within noise (60% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.70 | 0.00 | worse, within noise (89% of resamples) |
| tower frames started and never finished | 0.26 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.67 | 0.50 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.62 | 0.75 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.22 | - | worse, within noise (61% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.87 | 0.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.02 | 2.45 | - | ok |
| advanced constructor elections to repair or reclaim | 0.57 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.39 | 0.39 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.06 | 0.20 | - | worse, within noise (56% of resamples) |
| -scouts and radar planes built /10min | -3.38 | -10.90 | - | FAIL (worse than release, 97% of resamples) |
| -army share in attack groups, min 10-20 | 0.14 | 0.23 | - | worse, within noise (89% of resamples) |
| -fighters guarding per bomber sortie | -0.22 | -0.12 | - | ok |
| minutes without a land lab | 0.21 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 6.86 | 8.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 92.54 | 118.70 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.75 | -8.38 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -695.00 | -1100.00 | - | worse, within noise (59% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.62 | -8.86 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.88 | 4.75 | 0.00 | worse, within noise (84% of resamples) |
| share of started buildings dropped | 0.20 | 0.11 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.50 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.57 | 1.00 | - | worse, within noise (60% of resamples) |
| defence under half its target while buildings die | 0.34 | 0.13 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes 2-10 without a constructor | 0.50 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.25 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.32 | 8.45 | 0.00 | worse, within noise (51% of resamples) |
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
| air metal lost, share of air trade | 0.41 | 0.17 | - | worse, within noise (79% of resamples) |
| air kills worth less than the plane | 0.71 | 0.55 | - | worse, within noise (68% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.50 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| ground given up share | 0.21 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.74 | -1.39 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 0.25 | 0.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.63 | 0.67 | - | ok |
| army share (neg) | 0.39 | 0.34 | - | ok |
| share of the game stalled on energy | 0.53 | 0.43 | - | worse, within noise (65% of resamples) |
| share of the first 4 minutes stalled on energy | 0.28 | 0.12 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on metal | 0.46 | 0.38 | - | worse, within noise (64% of resamples) |
| -log income at 20 | -4.17 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.22 | 33.27 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.83 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.37 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.16 | 0.50 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.00 | -2.70 | - | ok |
| largest unit type, share of army metal | 0.38 | 0.33 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 302.50 | 494.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (19)** over 8 games (8 of our seats, 8 release seats); 36 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
