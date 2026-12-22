<!-- meta {"date": "2026-12-21", "topic": "standing", "title": "Commander takes extractors on his way (insertion), with busy-hand and gun-life", "games": 3, "W": 0, "L": 0, "w": 0, "l": 3, "inc20": 0.43, "verdict": "Inserts fire (10 in an 8-min game). Call-backs 13 (from 70), their gun-minutes on our ground 23 (busy batch 53). First out 8.5 vs release 4.5 FAIL, extractors short at m5 4.0 FAIL, about-turns 7.5 vs 5.25 noise. m14 income 137/172, 112/353, 151/281."} -->
# Commander takes extractors on his way (insertion), with busy-hand and gun-life

- **Date:** 2026-12-21
- **Topic:** standing
- **Purpose:** Walking commander was never offered the spots he passed; price an extractor near his road as an insertion: its income brought forward vs his job delayed
- **Result:** 3 games: won 0, lost 0, timeouts ahead 0, behind 3; income at 20 min x0.43 ours/theirs
- **Verdict:** Inserts fire (10 in an 8-min game). Call-backs 13 (from 70), their gun-minutes on our ground 23 (busy batch 53). First out 8.5 vs release 4.5 FAIL, extractors short at m5 4.0 FAIL, about-turns 7.5 vs 5.25 noise. m14 income 137/172, 112/353, 151/281.
- **Game build tested:** test-32305-b6ea122 (3 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `2ac78ede1f+e743a290d032` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 15 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.49 | 2ac78ede1f+e743a290d032, ? | `matches/20261221-235415-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.42 | 2ac78ede1f+e743a290d032, ? | `matches/20261221-235434-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.38 | 2ac78ede1f+e743a290d032, ? | `matches/20261221-235454-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.62 | 3.91 | - | ok |
| t2->4th moho (min) | 2.62 | 3.91 | 3.00 | ok |
| lab-job leaves/job | 0.25 | - | 0.00 | n/a |
| -income at T2 start | -20.21 | -38.66 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.97 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.58 | 0.00 | - | worse, within noise (56% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.50 | 5.25 | - | worse, within noise (83% of resamples) |
| -commander forward share, min 4-10 | 0.07 | 0.12 | - | ok |
| minute the commander first stood a quarter of the way out | 8.51 | 4.53 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.58 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 505.78 | 596.19 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.75 | - | FAIL (worse than release, 99% of resamples) |
| seconds the start stood with no gun after the commander left | 14.15 | 445.00 | - | ok |
| their gun-minutes on our ground by 20 | 22.67 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 2.33 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| constructor trips over a minute, min 0-10 | 2.00 | - | - | n/a |
| mex lost to ticks by 10 min | 0.08 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.23 | 0.17 | - | ok |
| outlying extractors with no turret | 0.49 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 269.51 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| ground guns at home by minute 5 | 4.58 | 2.17 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 482.50 | 203.75 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.00 | 0.25 | 0.00 | FAIL (worse than release, 96% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -190.42 | -362.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.08 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 421.67 | 291.67 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 4.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 13.17 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.33 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.02 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.08 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.65 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.49 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 50.00 | 56.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.66 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.05 | 0.14 | - | ok |
| gun metal guarding less than its cost | 0.16 | 0.38 | - | ok |
| raider repeat kills /10min | 2.62 | 0.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.52 | -6.90 | - | worse, within noise (78% of resamples) |
| their army / ours, 8-12 min | 1.37 | - | - | n/a |
| lost per killed | 3.04 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.03 | - | ok |
| bare-hands minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.66 | 0.43 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.27 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.46 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.62 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.65 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.06 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.08 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.08 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.58 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.15 | - | worse, within noise (63% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.81 | 2.46 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.04 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.31 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| army metal standing far from every building of our side | 0.09 | 0.13 | - | ok |
| army idle in our base while their army is in it | 0.24 | 0.31 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.24 | -0.71 | - | ok |
| -army share in attack groups, min 10-20 | 0.07 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.19 | - | - | n/a |
| minutes without a land lab | 0.38 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.67 | 19.22 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 70.60 | 110.36 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.00 | -5.92 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -280.00 | -1620.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.78 | -8.98 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.92 | 2.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.09 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.12 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.33 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.67 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 25.47 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.83 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.74 | 0.96 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.12 | 0.33 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.08 | 0.00 | worse, within noise (83% of resamples) |
| ground given up share | 0.06 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.06 | -1.16 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.62 | - | ok |
| army share (neg) | 0.43 | 0.36 | - | ok |
| share of the game stalled on energy | 0.71 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.05 | - | ok |
| share of the game stalled on metal | 0.62 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.77 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.45 | 0.53 | - | FAIL (worse than release, 96% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.03 | 0.06 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.77 | -4.23 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.52 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 285.71 | 217.86 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 60.71 | 27.68 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.45 | 0.60 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (41)** over 3 games (12 of our seats, 12 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
