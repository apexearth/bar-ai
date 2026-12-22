<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Army job census: where each seat's army is, by job", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 1.51, "verdict": "Defend groups hold 50-70% of army metal and follow the orders, arriving late over a 2,900-elmo walk from the left bases; raiders (9-12 per seat by minute 8) and escorts (3-6) are stock-moved and stand in our left half. Income m4 70/102, m8 93/139, m10 297/153; army m10 28.1k/21.9k"} -->
# Army job census: where each seat's army is, by job

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** He doubts the army follows the line; 022733 showed the two left seats 70-95% away from post and breach
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x1.51 ours/theirs
- **Verdict:** Defend groups hold 50-70% of army metal and follow the orders, arriving late over a 2,900-elmo walk from the left bases; raiders (9-12 per seat by minute 8) and escorts (3-6) are stock-moved and stand in our left half. Income m4 70/102, m8 93/139, m10 297/153; army m10 28.1k/21.9k
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `2ac78ede1f+f79d13bfd6c7` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 10 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 10 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 10.0 | x1.51 | 2ac78ede1f+f79d13bfd6c7, ? | `matches/20261222-024712-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -18.27 | -25.38 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 0.86 | - | 1.50 | n/a |
| near-done /10k built | - | 0.00 | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | 25.00 | - | 0.00 | n/a |
| oldest plant order min | 1.35 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.25 | 4.00 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.07 | 0.11 | - | ok |
| minute the commander first stood a quarter of the way out | 8.83 | 4.08 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.75 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 473.81 | 612.54 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 465.00 | - | ok |
| their gun-minutes on our ground by 20 | 8.00 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 1.00 | 0.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 9.75 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.27 | 0.25 | - | ok |
| outlying extractors with no turret | 0.67 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 185.22 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 5.00 | 2.25 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 528.75 | 202.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.25 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -200.00 | -703.75 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.33 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 230.00 | 230.00 | - | ok |
| extractors short of the opponent at minute 5 | 3.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 12.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.28 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.32 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.32 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.66 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.13 | 0.25 | - | ok |
| gun metal guarding less than its cost | 0.24 | 0.47 | - | ok |
| raider repeat kills /10min | 2.44 | 1.56 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.88 | -12.19 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.80 | - | - | n/a |
| lost per killed | 1.70 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.55 | - | ok |
| army joins fights late | 0.28 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 13.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.72 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.00 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.84 | 0.48 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 0.53 | -0.06 | - | ok |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.05 | 0.34 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.08 | - | ok |
| army metal standing far from every building of our side | 0.12 | 0.31 | - | ok |
| army metal standing in the middle of the map | 0.03 | 0.10 | - | ok |
| minute the army first reached the enemy start nearest its own | 4.67 | 6.04 | - | ok |
| army idle in our base while their army is in it | 0.13 | 0.55 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -0.31 | -0.31 | - | ok |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | 0.00 | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.50 | 17.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 79.18 | 78.03 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.75 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -545.00 | -482.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.96 | -7.81 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.25 | 0.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | -0.42 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.13 | - | 0.00 | n/a |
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
| air metal lost, share of air trade | 1.00 | 1.00 | - | ok |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -0.89 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.55 | 0.53 | - | ok |
| share of the game stalled on energy | 0.82 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.05 | 0.04 | - | ok |
| share of the game stalled on metal | 0.80 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.25 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.37 | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.34 | 0.00 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | 0.00 | - | - | n/a |
| largest unit type, share of army metal | 0.41 | 0.54 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 243.75 | 512.50 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 0.00 | 84.38 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (32)** over 1 games (4 of our seats, 4 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
