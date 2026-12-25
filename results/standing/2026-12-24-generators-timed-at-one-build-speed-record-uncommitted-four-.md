<!-- meta {"date": "2026-12-24", "topic": "standing", "title": "Generators timed at one build-speed record (uncommitted); four 25-min games and one 12-min trace game", "games": 5, "W": 0, "L": 0, "w": 0, "l": 5, "inc20": 0.74, "verdict": "Decision moved a little, result not. Try 1 (small generators share a record; advanced solar is filed with reactors so it missed): m24 solar 131 and 96, advsol 30 and 40, income 412/581 vs BARb, 291/544 vs v0.5.28. Try 2 (every generator reads the larger record): m24 solar 116 and 116, advsol 54 and 42, energy 9183/13893 and 9665/15843, income 294/631 vs BARb, 271/647 vs v0.5.28. Plain solars still rise 63 to 116 after minute 16, and extractors fall behind from minute 12 (46/57 vs v0.5.28), so energy is not the whole gap. No winners."} -->
# Generators timed at one build-speed record (uncommitted); four 25-min games and one 12-min trace game

- **Date:** 2026-12-24
- **Topic:** standing
- **Purpose:** v0.5.28 holds twice our energy from minute 16 at equal extractors; we stood 158 plain solars to its 50 because the plan timed an advanced solar at its own one-builder record (85) and a plain solar at a crowd (217)
- **Result:** 5 games: won 0, lost 0, timeouts ahead 0, behind 5; income at 20 min x0.74 ours/theirs
- **Verdict:** Decision moved a little, result not. Try 1 (small generators share a record; advanced solar is filed with reactors so it missed): m24 solar 131 and 96, advsol 30 and 40, income 412/581 vs BARb, 291/544 vs v0.5.28. Try 2 (every generator reads the larger record): m24 solar 116 and 116, advsol 54 and 42, energy 9183/13893 and 9665/15843, income 294/631 vs BARb, 271/647 vs v0.5.28. Plain solars still rise 63 to 116 after minute 16, and extractors fall behind from minute 12 (46/57 vs v0.5.28), so energy is not the whole gap. No winners.
- **Game build tested:** test-32305-b6ea122 (5 games) | **his lobby's build:** test-32347-d46b6e9
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexgant-lane-gant-standard = `2c118d32ca+5ed2a7d6d71c` (2 games); Apexgant-lane-gant-standard = `2c118d32ca+751f4e934bf5` (2 games); Apexgant-lane-gant-standard = `2c118d32ca+bd6d7a866ac3` (1 games); BARb-stable-hard = `?` (2 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 12, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 25 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.69 | 2c118d32ca+5ed2a7d6d71c, ? | `matches/20261225-011953-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.29 | 2c118d32ca+5ed2a7d6d71c, 3808f5663a+9d4856ba76ea | `matches/20261225-012014-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.65 | 2c118d32ca+bd6d7a866ac3, 3808f5663a+9d4856ba76ea | `matches/20261225-014116-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.60 | 2c118d32ca+751f4e934bf5, ? | `matches/20261225-014848-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.63 | 2c118d32ca+751f4e934bf5, 3808f5663a+9d4856ba76ea | `matches/20261225-014908-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.88 | 4.88 | - | ok |
| t2->4th moho (min) | 9.43 | 8.09 | 3.00 | worse, within noise (53% of resamples) |
| lab-job leaves/job | 0.50 | 0.46 | 0.00 | ok, short of aim |
| -income at T2 start | -27.10 | -29.22 | - | ok |
| adv plant frame x | - | 1.85 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.23 | 0.00 | ok |
| t2 cons given early | 0.35 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| supers before 4 moho | 0.00 | 0.65 | 0.00 | ok |
| lone t2 con minutes | 0.93 | 0.12 | 0.00 | ok, short of aim |
| base lost /covered min | 64.00 | 13.94 | 0.00 | ok, short of aim |
| oldest plant order min | 2.66 | 2.52 | - | ok |
| no t2 by minute 20 | 0.12 | 0.12 | - | ok |
| frozen minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.53 | 0.62 | - | ok |
| com lost on their half | 0.05 | 0.05 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.15 | 0.05 | 0.00 | worse, within noise (64% of resamples) |
| commander about-turns, minutes 0-10 | 7.80 | 5.65 | - | FAIL (worse than release, 98% of resamples) |
| -commander forward share, min 4-10 | 0.11 | 0.10 | - | ok |
| minute the commander first stood a quarter of the way out | 7.58 | 5.17 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.60 | 6.58 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 572.26 | 443.98 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.35 | 0.70 | - | worse, within noise (83% of resamples) |
| seconds the start stood with no gun after the commander left | 8.02 | 174.66 | - | ok |
| their gun-minutes on our ground by 20 | 15.20 | 8.80 | - | ok |
| their extractors on our ground at minute 10 | 0.60 | 0.80 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 11.55 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.15 | 0.13 | - | ok |
| outlying extractors with no turret | 0.39 | 0.24 | 0.00 | FAIL (worse than release, 90% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 85.22 | 671.34 | - | ok |
| second advanced plant framed before the first stood | 0.05 | 0.30 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.56 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.60 | 3.55 | - | worse, within noise (52% of resamples) |
| metal in ground guns at home by minute 5 | 487.50 | 366.75 | - | FAIL (worse than release, 94% of resamples) |
| radars and ground guns standing by minute 2 | 2.15 | 1.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -367.00 | -391.50 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.15 | 4.67 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 356.50 | 339.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.60 | 0.75 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.30 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 21.55 | 42.15 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.85 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.89 | 1.06 | - | FAIL (worse than release, 98% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.56 | -4.40 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.78 | -5.20 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 2.15 | 1.90 | - | ok |
| nano turrets started beside two open nano frames | 4.85 | 6.10 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.57 | 3.13 | - | FAIL (worse than release, 91% of resamples) |
| basic plants framed by minute 6 | 1.15 | 0.60 | - | worse, within noise (79% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.21 | 0.04 | 0.00 | FAIL (worse than release, 94% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.20 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 126.00 | 204.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.62 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.25 | 0.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 225.80 | 122.38 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.03 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.11 | 0.46 | - | ok |
| raider repeat kills /10min | 5.16 | 2.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.65 | -7.18 | - | ok |
| their army / ours, 8-12 min | 0.95 | 1.24 | - | ok |
| lost per killed | 3.25 | 0.66 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.36 | -0.08 | - | ok |
| bare-hands minutes | 0.10 | 0.10 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.08 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.62 | - | ok |
| army joins fights late | 0.22 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.32 | 8.79 | - | worse, within noise (72% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.66 | 0.62 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.57 | 0.58 | 0.00 | FAIL (worse than release, 93% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.32 | 1.03 | 0.00 | worse, within noise (60% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.78 | 0.60 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.28 | 0.15 | 0.00 | worse, within noise (82% of resamples) |
| half-built frames left with nobody building | 0.10 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | 2.00 | - | n/a |
| minutes with fighters owed and no air plant | 4.50 | 0.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.35 | 0.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 1857.50 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.90 | 5.65 | - | ok |
| advanced constructor elections to repair or reclaim | 0.76 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.07 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.19 | - | ok |
| army metal standing far from every building of our side | 0.03 | 0.10 | - | ok |
| army metal standing in the middle of the map | 0.06 | 0.26 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.64 | 5.08 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.14 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.17 | 0.16 | - | ok |
| -scouts and radar planes built /10min | -1.87 | -3.23 | - | worse, within noise (59% of resamples) |
| -army share in attack groups, min 10-20 | 0.00 | 0.12 | - | worse, within noise (88% of resamples) |
| -fighters guarding per bomber sortie | -0.11 | -0.22 | - | ok |
| minutes without a land lab | 0.15 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 13.25 | 11.44 | - | worse, within noise (59% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 72.57 | 89.12 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -5.30 | - | ok |
| army when the advanced lab starts (neg) | -490.00 | -1050.00 | - | worse, within noise (63% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.57 | -10.46 | - | FAIL (worse than release, 93% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.85 | 4.65 | 0.00 | worse, within noise (65% of resamples) |
| share of started buildings dropped | 0.11 | 0.04 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes at 200+ metal income with no gantry | 0.30 | 0.30 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.47 | 1.24 | - | ok |
| defence under half its target while buildings die | 0.19 | 0.15 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.03 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.60 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.05 | 0.00 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 10.63 | 2.96 | 0.00 | worse, within noise (85% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.80 | 0.67 | - | FAIL (worse than release, 95% of resamples) |
| air kills worth less than the plane | 0.57 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -1.75 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.41 | 0.22 | 0.00 | FAIL (worse than release, 92% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.41 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.09 | 0.05 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.17 | -1.34 | - | worse, within noise (67% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.20 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.55 | - | ok |
| army share (neg) | 0.42 | 0.37 | - | ok |
| share of the game stalled on energy | 0.74 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.11 | 0.16 | - | ok |
| share of the game stalled on metal | 0.67 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.34 | -4.69 | - | worse, within noise (80% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.00 | 0.36 | 0.00 | ok |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.15 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.15 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.45 | 23.16 | - | ok |
| same costly building started again unpaid /10min | 2.03 | 0.78 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.49 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.49 | - | ok |
| enemy buildings on our half, min 5-20 | 1.36 | 0.25 | 0.00 | worse, within noise (70% of resamples) |
| their basic towers killed /10min (neg) | -2.19 | -5.14 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 667.50 | 418.75 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 346.65 | 103.42 | - | FAIL (worse than release, 99% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.45 | 0.71 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (32)** over 5 games (20 of our seats, 20 release seats); 48 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
