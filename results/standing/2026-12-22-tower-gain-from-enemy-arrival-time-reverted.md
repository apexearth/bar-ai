<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Tower gain from enemy arrival time (reverted)", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.91, "verdict": "No change to what got built: back-left seat 6 home towers at m4, tower metal m4 1,530 (before 1,635). The arrival estimate (their lab from ours, fastest armed unit, straight line) put their first raider at 1.9 min; discount bit only before 1.5 min. Driver found: the plan's defence row weight (behind its 22% spend share vs economy ahead) lifts every tower 1.3-1.5x over extractors from minute 1. Income m4 69/84, m10 119/108; extractors m4 17/23."} -->
# Tower gain from enemy arrival time (reverted)

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** His 12-22: four towers at home very early keep us poor; towers priced as if the enemy stood there already
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.91 ours/theirs
- **Verdict:** No change to what got built: back-left seat 6 home towers at m4, tower metal m4 1,530 (before 1,635). The arrival estimate (their lab from ours, fastest armed unit, straight line) put their first raider at 1.9 min; discount bit only before 1.5 min. Driver found: the plan's defence row weight (behind its 22% spend share vs economy ahead) lifts every tower 1.3-1.5x over extractors from minute 1. Income m4 69/84, m10 119/108; extractors m4 17/23.
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `312125b1f0+93b0f038bdc3` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 10 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 10 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 10.0 | x0.91 | 312125b1f0+93b0f038bdc3, ? | `matches/20261222-032006-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -23.66 | - | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | - | 0.00 | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 1.07 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 8.25 | 5.75 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.10 | - | ok |
| minute the commander first stood a quarter of the way out | 7.38 | 4.79 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.25 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 427.70 | 444.26 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 450.00 | - | ok |
| their gun-minutes on our ground by 20 | 2.00 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 0.00 | 1.00 | 0.00 | ok |
| constructor trips over a minute, min 0-10 | 16.25 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.29 | 0.33 | - | ok |
| outlying extractors with no turret | 0.75 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 311.53 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.25 | 1.50 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 382.50 | 161.25 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.50 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -241.25 | -550.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 287.50 | 207.50 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 3.00 | 0.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 16.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.45 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.32 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 30.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.73 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.28 | 0.32 | - | ok |
| gun metal guarding less than its cost | 0.22 | 0.29 | - | ok |
| raider repeat kills /10min | 2.12 | 4.06 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -5.00 | -10.00 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.75 | - | - | n/a |
| lost per killed | 0.75 | 1.29 | - | ok |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.50 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.11 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.58 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.18 | 0.15 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.55 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.31 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.31 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.00 | 0.00 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 1.00 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 0.28 | 0.17 | - | ok |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.02 | 0.47 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.49 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.04 | - | ok |
| army metal standing far from every building of our side | 0.15 | 0.21 | - | ok |
| army metal standing in the middle of the map | 0.11 | 0.10 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.67 | 5.46 | - | ok |
| army idle in our base while their army is in it | 0.44 | 0.53 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -0.25 | -3.44 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | -0.50 | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.75 | 20.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 65.51 | 108.03 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -545.00 | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | -6.71 | - | - | n/a |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.25 | 1.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.20 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | - | - | n/a |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | -0.03 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.07 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.46 | 0.97 | - | ok |
| air kills worth less than the plane | 0.56 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.15 | 0.50 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.63 | -1.40 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.59 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.50 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.08 | 0.05 | - | ok |
| share of the game stalled on metal | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.51 | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.51 | - | ok |
| enemy buildings on our half, min 5-20 | 0.12 | 0.06 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | 0.00 | - | - | n/a |
| largest unit type, share of army metal | 0.40 | 0.46 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 350.00 | 0.00 | ok |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 56.25 | 140.62 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (28)** over 1 games (4 of our seats, 4 release seats); 16 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
