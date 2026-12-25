<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Build a252c2f1, 60-minute game vs BARb hard (Cortex vs Armada): wiped out near minute 26", "games": 1, "W": 0, "L": 1, "w": 0, "l": 0, "inc20": 0.35, "verdict": "Lost before the late game: income 119/175 at minute 12, 103/385 at 16, 88/702 at 24; live extractors fell from 25 at minute 8 to 5 at 24; no gantry of ours stood, so the new late-game checks read n/a"} -->
# Build a252c2f1, 60-minute game vs BARb hard (Cortex vs Armada): wiped out near minute 26

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** Reproduce the late-game problems from the long replay (cheap gantry units, outdated labs, few heavy guns) on the pre-merge planner build
- **Result:** 1 games: won 0, lost 1, timeouts ahead 0, behind 0; income at 20 min x0.35 ours/theirs
- **Verdict:** Lost before the late game: income 119/175 at minute 12, 103/385 at 16, 88/702 at 24; live extractors fell from 25 at minute 8 to 5 at 24; no gantry of ours stood, so the new late-game checks read n/a
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `e69e20db27+5b83c61a5266` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex/Armada; **bonus:** 50; **time cap:** 60 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Armada --handicap 50 --minutes 60 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | L | 26.94 | x0.35 | ?, e69e20db27+5b83c61a5266 | `matches/20261225-202812-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.78 | 14.66 | - | ok |
| t2->4th moho (min) | 9.90 | 14.66 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.80 | - | 0.00 | n/a |
| -income at T2 start | -25.55 | -30.84 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 223.50 | - | 0.00 | n/a |
| oldest plant order min | 3.39 | - | - | n/a |
| no t2 by minute 20 | 0.25 | 0.25 | - | ok |
| frozen minutes | 4.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 6.75 | 3.75 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.17 | 0.08 | - | ok |
| minute the commander first stood a quarter of the way out | 6.12 | 7.12 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.25 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 482.20 | 509.00 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.50 | 0.50 | - | ok |
| seconds the start stood with no gun after the commander left | 0.00 | 400.00 | - | ok |
| their gun-minutes on our ground by 20 | 98.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 1.00 | 1.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 7.00 | - | - | n/a |
| mex lost to ticks by 10 min | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.25 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.74 | 0.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 94.45 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 5.50 | 2.50 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 573.75 | 301.25 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -260.00 | -482.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 8.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 172.50 | 490.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 1.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 44.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.99 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -3.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.50 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.19 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.40 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 60.00 | 27.50 | - | ok |
| constructors owed an escort that hold one (neg) | -0.40 | - | - | n/a |
| fusions short of the opponent at minute 20 | 3.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 264.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.03 | 0.06 | - | ok |
| gun metal guarding less than its cost | 0.16 | 0.35 | - | ok |
| raider repeat kills /10min | 10.58 | 0.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.12 | -8.37 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 2.30 | - | - | n/a |
| lost per killed | 7.70 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.44 | -0.05 | - | ok |
| bare-hands minutes | 3.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.73 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.20 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.59 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.19 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.72 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.29 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.16 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 22.50 | 21.00 | 0.00 | ok, short of aim |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 4.25 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 3020.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.39 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 9.97 | 7.05 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.75 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| costly building metal lost with the army away | 0.08 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.17 | - | ok |
| army metal standing far from every building of our side | 0.09 | 0.16 | - | ok |
| army metal standing in the middle of the map | 0.05 | 0.11 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.96 | 3.42 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.08 | 0.37 | - | ok |
| army idle in our base while their army is in it | 0.12 | 0.04 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.09 | - | - | n/a |
| -scouts and radar planes built /10min | -0.77 | -1.73 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | 0.00 | - | - | n/a |
| minutes without a land lab | 0.31 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 6.25 | 12.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 66.12 | 99.45 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -5.00 | - | ok |
| army when the advanced lab starts (neg) | -427.50 | -1115.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.41 | -10.14 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.00 | 3.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.15 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 1.50 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.67 | 1.25 | - | ok |
| gantry metal in units under 30 s of income | - | 0.51 | - | n/a |
| ground army metal from advanced labs after the gantry | - | 0.15 | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | 0.00 | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | 1.00 | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | 8.50 | 22.00 | - | ok |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | 15167.50 | - | - | n/a |
| defence under half its target while buildings die | 0.21 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.42 | - | 0.00 | n/a |
| wiped bomber runs | 0.78 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 4.92 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.94 | 0.82 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.75 | 0.91 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.14 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.57 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.35 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -1.68 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.25 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 26.00 | 26.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.68 | - | ok |
| army share (neg) | 0.40 | 0.38 | - | ok |
| share of the game stalled on energy | 0.72 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.66 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.36 | -4.98 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 6.91 | 11.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.50 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.25 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.06 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.42 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 4.63 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -1.15 | -8.08 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 852.69 | 843.27 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 673.08 | 24.52 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.42 | 0.64 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (55)** over 1 games (4 of our seats, 4 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
