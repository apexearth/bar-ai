<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Planner trace games on the PC: proportional displacement, tech-start trace, rank-ordered feed", "games": 3, "W": 0, "L": 0, "w": 0, "l": 3, "inc20": 0.76, "verdict": "Not strength tests: short games read for mechanism. 617ca7fa: first advanced lab 7.8 min, extractors 29-32 at minutes 8-10, army 30k vs 7k at minute 10, draw 1.5-1.9x income from minute 8. Full games run on the Mac (brj11)."} -->
# Planner trace games on the PC: proportional displacement, tech-start trace, rank-ordered feed

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** Three short 4v4 Comet games vs BARb hard (+50, Cortex both, speed 20) on lane unlock, one per change: fdde1452 (unfed start charged to all running work, 14 min; later reverted after 0 of 8 on the Mac), a trace of advanced-lab start scores on the 5b277415 scripts (11 min), and 617ca7fa (an open start fed by what the frames ranked above it leave, 13 min).
- **Result:** 3 games: won 0, lost 0, timeouts ahead 0, behind 3; income at 20 min x0.76 ours/theirs
- **Verdict:** Not strength tests: short games read for mechanism. 617ca7fa: first advanced lab 7.8 min, extractors 29-32 at minutes 8-10, army 30k vs 7k at minute 10, draw 1.5-1.9x income from minute 8. Full games run on the Mac (brj11).
- **Game build tested:** test-32305-b6ea122 (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `c85ee5a9ee+a9c928b82ccf` (1 games); Apexunlock-lane-unlock-standard = `e0d9f9b4d6+0d09e5d258d1` (1 games); Apexunlock-lane-unlock-standard = `e0d9f9b4d6+7e715a1163b1` (1 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 11, 13, 14 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 14 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 14.0 | x1.00 | ?, c85ee5a9ee+a9c928b82ccf | `matches/20261226-012407-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 11.0 | x0.74 | ?, e0d9f9b4d6+7e715a1163b1 | `matches/20261226-014817-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 13.0 | x0.60 | ?, e0d9f9b4d6+0d09e5d258d1 | `matches/20261226-015244-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.53 | 2.89 | - | ok |
| t2->4th moho (min) | 1.16 | 2.89 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -29.45 | -33.54 | - | worse, within noise (50% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 14.58 | - | 0.00 | n/a |
| oldest plant order min | 1.72 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.21 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.92 | 4.83 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.08 | 0.04 | - | ok |
| minute the commander first stood a quarter of the way out | 7.42 | 5.81 | - | worse, within noise (67% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 7.08 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 646.93 | 328.38 | - | worse, within noise (72% of resamples) |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.33 | 0.58 | - | worse, within noise (61% of resamples) |
| seconds the start stood with no gun after the commander left | 107.40 | 443.64 | - | ok |
| their gun-minutes on our ground by 20 | 4.67 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 0.67 | 0.67 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 8.58 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.39 | 0.20 | - | FAIL (worse than release, 97% of resamples) |
| outlying extractors with no turret | 0.51 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 238.30 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.92 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.00 | 2.25 | - | ok |
| metal in ground guns at home by minute 5 | 197.50 | 202.50 | - | ok |
| radars and ground guns standing by minute 2 | 1.67 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -226.67 | -503.33 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.29 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 268.33 | 249.17 | - | ok |
| extractors short of the opponent at minute 5 | 0.58 | 1.75 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.42 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| walkers called back before reaching their site by minute 15 | 24.92 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.67 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.84 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.17 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.25 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.08 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.46 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 52.08 | 10.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.61 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.21 | 0.20 | - | ok |
| gun metal guarding less than its cost | 0.19 | 0.42 | - | ok |
| raider repeat kills /10min | 3.64 | 1.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.83 | -9.83 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.43 | - | - | n/a |
| lost per killed | 2.36 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.64 | 0.45 | - | FAIL (worse than release, 96% of resamples) |
| army joins fights late | 0.29 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.51 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.17 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.63 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.43 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.32 | 0.13 | 0.00 | FAIL (worse than release, 95% of resamples) |
| half-built frames left with nobody building | 0.25 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.16 | - | worse, within noise (59% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.68 | 1.45 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.06 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.03 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.09 | - | ok |
| army metal standing far from every building of our side | 0.10 | 0.13 | - | ok |
| army metal standing in the middle of the map | 0.08 | 0.11 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.65 | 4.64 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.17 | 0.19 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.19 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.31 | -0.90 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.05 | - | - | n/a |
| minutes without a land lab | 0.31 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.58 | 11.40 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.75 | 120.41 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.75 | -5.25 | - | ok |
| army when the advanced lab starts (neg) | -837.50 | -2415.00 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.14 | -9.62 | - | worse, within noise (78% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.50 | 1.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.15 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.39 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.39 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.66 | 0.96 | - | ok |
| air kills worth less than the plane | 0.60 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.24 | 0.43 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.07 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| ground given up share | 0.04 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.77 | -1.14 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.62 | - | ok |
| army share (neg) | 0.51 | 0.48 | - | ok |
| share of the game stalled on energy | 0.51 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.02 | 0.06 | - | ok |
| share of the game stalled on metal | 0.44 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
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
| large sites open, seconds of income | 0.00 | - | - | n/a |
| same costly building started again unpaid /10min | 0.29 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.53 | 0.46 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.46 | - | ok |
| enemy buildings on our half, min 5-20 | 0.29 | 0.17 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.60 | -3.33 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.34 | 0.37 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 461.67 | 240.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 31.25 | 40.00 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.46 | 0.61 | - | ok |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (29)** over 3 games (12 of our seats, 12 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
