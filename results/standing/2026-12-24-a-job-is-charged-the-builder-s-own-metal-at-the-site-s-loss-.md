<!-- meta {"date": "2026-12-24", "topic": "standing", "title": "A job is charged the builder's own metal at the site's loss rate", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.82, "verdict": "One 16-minute game: no commander lost, none of his jobs past the middle, risk read above zero on his jobs up to 6.4 per thousand a second. Income at minute 12 146 against 254, extractors alive 31 against 41, 51% of lost army metal to towers: the economy gap is not closed. One game cannot say the jobs moved because of the charge."} -->
# A job is charged the builder's own metal at the site's loss rate

- **Date:** 2026-12-24
- **Topic:** standing
- **Purpose:** Two of the last three games against v0.5.28 lost a commander by minute 8, one at an extractor job 1,000 past his start on their half. Each job's price now carries the builder's own metal at the loss rate the site runs, for the walk and the build.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.82 ours/theirs
- **Verdict:** One 16-minute game: no commander lost, none of his jobs past the middle, risk read above zero on his jobs up to 6.4 per thousand a second. Income at minute 12 146 against 254, extractors alive 31 against 41, 51% of lost army metal to towers: the economy gap is not closed. One game cannot say the jobs moved because of the charge.
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `8f5bb7c112+e9288f22c9c7` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 16 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 16 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.82 | 3808f5663a+9d4856ba76ea, 8f5bb7c112+e9288f22c9c7 | `matches/20261225-093159-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.91 | 2.94 | - | ok |
| t2->4th moho (min) | 1.91 | 6.26 | 3.00 | ok |
| lab-job leaves/job | 1.00 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -23.96 | -33.98 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.25 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok |
| t2 cons given early | 0.25 | 0.00 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.67 | 2.36 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.75 | 1.25 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.25 | 4.75 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.07 | 0.11 | - | ok |
| minute the commander first stood a quarter of the way out | 7.96 | 4.12 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.25 | 8.25 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 749.66 | 715.00 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.50 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 0.00 | - | ok |
| their gun-minutes on our ground by 20 | 20.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 0.00 | 1.00 | 0.00 | ok |
| constructor trips over a minute, min 0-10 | 23.00 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.17 | 0.08 | - | ok |
| outlying extractors with no turret | 0.45 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 69.49 | 530.02 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.25 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.75 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 3.25 | 3.75 | - | ok |
| metal in ground guns at home by minute 5 | 397.50 | 752.50 | - | ok |
| radars and ground guns standing by minute 2 | 2.25 | 1.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -527.50 | -327.50 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.25 | 4.75 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 402.50 | 335.00 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 1.75 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 7.50 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 46.25 | 122.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.50 | 1.25 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.92 | 1.22 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.50 | 1.00 | - | ok |
| nano turrets started beside two open nano frames | 1.00 | 2.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.82 | 9.72 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.17 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 150.00 | 150.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.73 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 78.50 | 306.00 | - | ok |
| economy metal with no gun reaching it | 0.03 | 0.02 | - | ok |
| gun metal guarding less than its cost | 0.09 | 0.43 | - | ok |
| raider repeat kills /10min | 1.18 | 3.04 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.48 | -6.61 | - | ok |
| their army / ours, 8-12 min | 1.61 | 1.69 | - | ok |
| lost per killed | 2.36 | 0.99 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.17 | -0.21 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.11 | 0.09 | 0.00 | ok, short of aim |
| army lost outgunned | 0.58 | 0.55 | - | ok |
| army joins fights late | 0.21 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.21 | 17.68 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.69 | 0.89 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.36 | 0.54 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.73 | 0.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.29 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.50 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.25 | 0.75 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.85 | 2.22 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.34 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.39 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| army metal standing far from every building of our side | 0.05 | 0.06 | - | ok |
| army metal standing in the middle of the map | 0.06 | 0.48 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.33 | 4.29 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.51 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.21 | 0.15 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | 0.00 | 0.00 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | - | 0.00 | - | n/a |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 11.00 | 12.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 73.31 | 79.30 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.25 | -4.75 | - | ok |
| army when the advanced lab starts (neg) | -210.00 | -1120.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.32 | -12.89 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 2.50 | 3.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.33 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.20 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 29.24 | 28.88 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.00 | 0.18 | - | ok |
| air kills worth less than the plane | - | 0.36 | - | n/a |
| strike wing size at first contact (neg) | - | -1.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.00 | 0.00 | n/a |
| ground given up share | 0.07 | 0.06 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.78 | -0.90 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | - | 0.00 | n/a |
| first gantry order minute | 16.00 | - | - | n/a |
| ground cleared then not built on | 0.00 | 1.25 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.63 | - | ok |
| army share (neg) | 0.39 | 0.35 | - | ok |
| share of the game stalled on energy | 0.72 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.19 | - | ok |
| share of the game stalled on metal | 0.70 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 37.40 | - | ok |
| same costly building started again unpaid /10min | 1.94 | 1.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.45 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.65 | 0.06 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.64 | -1.79 | - | ok |
| largest unit type, share of army metal | 0.40 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 267.86 | 625.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 14.06 | 133.93 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.54 | 0.83 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 1 games (4 of our seats, 4 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
