<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Rez demand off ground in enemy reach (inert, reverted); four 25-min games", "games": 4, "W": 0, "L": 0, "w": 1, "l": 3, "inc20": 0.77, "verdict": "Inert: wreck stream still 27-29 m/s (cell centres are not in reach where the wrecks are), rez bots 88-111 at m24 (before 118). v0.5.28 stands 157-241 itself, so rez bots are not its edge. Games, m24 income ours/theirs: vs BARb 768/191 (army 111k/50k) and 124/775 (army 61k/115k); vs v0.5.28 338/406 and 457/1118. Even to minute 12-16 in all four, then one side runs away."} -->
# Rez demand off ground in enemy reach (inert, reverted); four 25-min games

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** 118 rez bots on our side by minute 24 reclaimed about 0.2 m/s each; the bots refuse 236 of 239 sites while the demand counted front wrecks
- **Result:** 4 games: won 0, lost 0, timeouts ahead 1, behind 3; income at 20 min x0.77 ours/theirs
- **Verdict:** Inert: wreck stream still 27-29 m/s (cell centres are not in reach where the wrecks are), rez bots 88-111 at m24 (before 118). v0.5.28 stands 157-241 itself, so rez bots are not its edge. Games, m24 income ours/theirs: vs BARb 768/191 (army 111k/50k) and 124/775 (army 61k/115k); vs v0.5.28 338/406 and 457/1118. Even to minute 12-16 in all four, then one side runs away.
- **Game build tested:** test-32305-b6ea122 (4 games) | **his lobby's build:** test-32317-cc6cdd6
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexgant-lane-gant-standard = `f0c9b5aff1+78b239632f8c` (4 games); BARb-stable-hard = `?` (2 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 25 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.23 | ?, f0c9b5aff1+78b239632f8c | `matches/20261222-050650-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.87 | 3808f5663a+9d4856ba76ea, f0c9b5aff1+78b239632f8c | `matches/20261222-050710-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.34 | ?, f0c9b5aff1+78b239632f8c | `matches/20261222-050730-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.52 | 3808f5663a+9d4856ba76ea, f0c9b5aff1+78b239632f8c | `matches/20261222-050750-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.47 | 4.58 | - | ok |
| t2->4th moho (min) | 8.12 | 6.70 | 3.00 | worse, within noise (48% of resamples) |
| lab-job leaves/job | 0.50 | 0.52 | 0.00 | ok, short of aim |
| -income at T2 start | -28.57 | -37.43 | - | worse, within noise (64% of resamples) |
| adv plant frame x | - | 1.23 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.06 | 0.00 | ok |
| t2 cons given early | 0.25 | 0.12 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.31 | 0.14 | 0.00 | ok, short of aim |
| base lost /covered min | 377.75 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.79 | 3.38 | - | ok |
| no t2 by minute 20 | 0.25 | 0.12 | - | worse, within noise (61% of resamples) |
| frozen minutes | 0.00 | 0.12 | 0.00 | ok |
| com minutes on their half | 1.03 | 0.62 | - | ok |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| commander lost anywhere | 0.19 | 0.06 | 0.00 | worse, within noise (66% of resamples) |
| commander about-turns, minutes 0-10 | 7.69 | 5.44 | - | worse, within noise (81% of resamples) |
| -commander forward share, min 4-10 | 0.13 | 0.09 | - | ok |
| minute the commander first stood a quarter of the way out | 6.14 | 5.50 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.75 | 7.62 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 614.20 | 457.78 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.56 | 0.62 | - | ok |
| seconds the start stood with no gun after the commander left | 8.03 | 204.00 | - | ok |
| their gun-minutes on our ground by 20 | 41.50 | 18.00 | - | worse, within noise (76% of resamples) |
| their extractors on our ground at minute 10 | 1.00 | 2.25 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 10.69 | - | - | n/a |
| mex lost to ticks by 10 min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.16 | 0.09 | - | ok |
| outlying extractors with no turret | 0.32 | 0.22 | 0.00 | worse, within noise (46% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 100.59 | 600.27 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.25 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.69 | 0.56 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 5.25 | 3.25 | - | FAIL (worse than release, 97% of resamples) |
| metal in ground guns at home by minute 5 | 570.94 | 351.56 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.00 | 1.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -289.69 | -360.00 | - | worse, within noise (71% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 4.38 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 310.62 | 305.62 | - | ok |
| extractors short of the opponent at minute 5 | 1.50 | 1.25 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 3.19 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 23.25 | 58.88 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.75 | 0.38 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 4.49 | 0.80 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.33 | -3.00 | - | worse, within noise (74% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.33 | -3.75 | - | worse, within noise (75% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.25 | 2.06 | - | worse, within noise (52% of resamples) |
| nano turrets started beside two open nano frames | 10.00 | 8.00 | - | worse, within noise (54% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.56 | 2.42 | - | FAIL (worse than release, 94% of resamples) |
| basic plants framed by minute 6 | 1.12 | 0.50 | - | FAIL (worse than release, 95% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.29 | 0.12 | 0.00 | worse, within noise (68% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.19 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 120.00 | 201.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.64 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.12 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 229.39 | 149.62 | - | FAIL (worse than release, 92% of resamples) |
| economy metal with no gun reaching it | 0.03 | 0.09 | - | ok |
| gun metal guarding less than its cost | 0.13 | 0.50 | - | ok |
| raider repeat kills /10min | 4.69 | 2.45 | 0.00 | worse, within noise (69% of resamples) |
| their mex killed /10min (neg) | -7.03 | -7.66 | - | ok |
| their army / ours, 8-12 min | 0.97 | 1.59 | - | ok |
| lost per killed | 1.77 | 1.41 | - | worse, within noise (62% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.18 | - | ok |
| bare-hands minutes | 0.50 | 0.12 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -1.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.67 | 0.58 | - | FAIL (worse than release, 94% of resamples) |
| army joins fights late | 0.25 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 16.82 | 8.05 | - | FAIL (worse than release, 94% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.10 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.82 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.35 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.38 | 0.89 | 0.00 | worse, within noise (60% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.73 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.31 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.81 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.94 | 0.25 | 0.00 | worse, within noise (71% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.25 | - | FAIL (worse than release, 91% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.61 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.44 | 5.52 | - | ok |
| advanced constructor elections to repair or reclaim | 0.89 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.12 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.18 | - | ok |
| army metal standing far from every building of our side | 0.07 | 0.09 | - | ok |
| army metal standing in the middle of the map | 0.07 | 0.21 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.69 | 4.40 | - | ok |
| army idle in our base while their army is in it | 0.24 | 0.24 | - | ok |
| planner offers of buildings we cannot build | 0.12 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.26 | 0.19 | - | ok |
| -scouts and radar planes built /10min | -0.44 | -2.45 | - | worse, within noise (67% of resamples) |
| -army share in attack groups, min 10-20 | 0.05 | 0.15 | - | FAIL (worse than release, 98% of resamples) |
| -fighters guarding per bomber sortie | -0.10 | -0.18 | - | ok |
| minutes without a land lab | 0.57 | 0.27 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 17.12 | 9.93 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 70.94 | 96.61 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.25 | -5.31 | - | ok |
| army when the advanced lab starts (neg) | -832.50 | -2375.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.60 | -13.07 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.19 | 6.06 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.50 | 0.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.56 | 1.33 | - | ok |
| defence under half its target while buildings die | 0.18 | 0.12 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.14 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| wiped bomber runs | 0.61 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.12 | 0.00 | ok |
| army stuck /10min/1k army | 8.66 | 2.14 | 0.00 | worse, within noise (87% of resamples) |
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
| air metal lost, share of air trade | 0.79 | 0.68 | - | worse, within noise (59% of resamples) |
| air kills worth less than the plane | 0.67 | 0.61 | - | worse, within noise (54% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -3.75 | - | worse, within noise (61% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.35 | 0.31 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.54 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.10 | 0.06 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.28 | -1.31 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.31 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.64 | - | ok |
| army share (neg) | 0.37 | 0.38 | - | ok |
| share of the game stalled on energy | 0.75 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.09 | - | ok |
| share of the game stalled on metal | 0.65 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.08 | -4.40 | - | worse, within noise (63% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.08 | 0.00 | ok |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.19 | 1.38 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.24 | 22.08 | - | ok |
| same costly building started again unpaid /10min | 1.90 | 1.56 | 0.00 | worse, within noise (73% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.49 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.49 | - | ok |
| enemy buildings on our half, min 5-20 | 1.78 | 0.41 | 0.00 | worse, within noise (73% of resamples) |
| their basic towers killed /10min (neg) | -2.79 | -5.91 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 560.42 | 752.08 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 394.79 | 205.99 | - | worse, within noise (71% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.48 | 0.76 | - | ok |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (25)** over 4 games (16 of our seats, 16 release seats); 48 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
