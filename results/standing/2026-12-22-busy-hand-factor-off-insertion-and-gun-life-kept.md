<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Busy-hand factor off (insertion and gun-life kept)", "games": 3, "W": 0, "L": 0, "w": 0, "l": 3, "inc20": 0.54, "verdict": "First out 7.3 (with it 8.5), extractors short at m5 3.2 (4.0), m12 income 153/138, 129/242, 114/215. Factor removed: it did not buy what it was for. About-turns 7.8 vs 4.6 still FAIL."} -->
# Busy-hand factor off (insertion and gun-life kept)

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Separate which change made commanders late: the start-score factor for a busy hand coming free sooner
- **Result:** 3 games: won 0, lost 0, timeouts ahead 0, behind 3; income at 20 min x0.54 ours/theirs
- **Verdict:** First out 7.3 (with it 8.5), extractors short at m5 3.2 (4.0), m12 income 153/138, 129/242, 114/215. Factor removed: it did not buy what it was for. About-turns 7.8 vs 4.6 still FAIL.
- **Game build tested:** test-32305-b6ea122 (3 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `2ac78ede1f+cb7d6e94c642` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 15 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.82 | 2ac78ede1f+cb7d6e94c642, ? | `matches/20261222-000232-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.39 | 2ac78ede1f+cb7d6e94c642, ? | `matches/20261222-000251-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.50 | 2ac78ede1f+cb7d6e94c642, ? | `matches/20261222-000312-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.09 | 3.39 | - | ok |
| t2->4th moho (min) | 1.87 | 3.39 | 3.00 | ok |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -30.32 | -36.88 | - | worse, within noise (77% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.12 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.46 | 0.00 | - | worse, within noise (69% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander about-turns, minutes 0-10 | 7.83 | 4.58 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.11 | 0.05 | - | ok |
| minute the commander first stood a quarter of the way out | 7.29 | 5.81 | - | worse, within noise (72% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.50 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 459.40 | 486.22 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.58 | - | worse, within noise (78% of resamples) |
| seconds the start stood with no gun after the commander left | 44.73 | 440.00 | - | ok |
| their gun-minutes on our ground by 20 | 24.67 | 0.67 | - | worse, within noise (71% of resamples) |
| their extractors on our ground at minute 10 | 3.33 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| constructor trips over a minute, min 0-10 | 7.08 | - | - | n/a |
| mex lost to ticks by 10 min | 0.08 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.29 | 0.23 | - | ok |
| outlying extractors with no turret | 0.46 | 0.35 | 0.00 | worse, within noise (55% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 262.82 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.92 | 0.33 | 0.00 | worse, within noise (84% of resamples) |
| ground guns at home by minute 5 | 3.67 | 2.50 | - | worse, within noise (63% of resamples) |
| metal in ground guns at home by minute 5 | 391.25 | 275.00 | - | FAIL (worse than release, 98% of resamples) |
| radars and ground guns standing by minute 2 | 0.67 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -170.00 | -326.67 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.08 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 268.33 | 222.50 | - | ok |
| extractors short of the opponent at minute 5 | 3.17 | 0.25 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| walkers called back before reaching their site by minute 15 | 18.08 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.33 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.08 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.58 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.18 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.56 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 52.08 | 45.83 | - | ok |
| constructors owed an escort that hold one (neg) | -0.74 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.16 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.26 | 0.41 | - | ok |
| raider repeat kills /10min | 2.68 | 0.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.35 | -6.67 | - | worse, within noise (62% of resamples) |
| their army / ours, 8-12 min | 1.11 | - | - | n/a |
| lost per killed | 3.28 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.37 | -0.06 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.67 | 0.45 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.26 | 0.20 | - | worse, within noise (74% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 11.73 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.58 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.89 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.06 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.28 | 0.17 | 0.00 | worse, within noise (66% of resamples) |
| half-built frames left with nobody building | 0.33 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.83 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.67 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.10 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.25 | 2.12 | - | worse, within noise (63% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.29 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.24 | 0.17 | - | worse, within noise (85% of resamples) |
| army metal standing far from every building of our side | 0.14 | 0.11 | - | ok |
| army idle in our base while their army is in it | 0.26 | 0.32 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.18 | -0.48 | - | ok |
| -army share in attack groups, min 10-20 | 0.07 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.25 | - | - | n/a |
| minutes without a land lab | 0.59 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 13.25 | 10.12 | - | worse, within noise (82% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 74.69 | 115.05 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.17 | -5.50 | - | FAIL (worse than release, 98% of resamples) |
| army when the advanced lab starts (neg) | -965.00 | -1245.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.34 | -8.34 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.33 | 2.75 | 0.00 | worse, within noise (61% of resamples) |
| share of started buildings dropped | 0.13 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.18 | - | ok |
| defence under half its target while buildings die | 0.26 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.50 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 24.22 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.78 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.70 | 0.99 | - | ok |
| strike wing size at first contact (neg) | -1.75 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.14 | 0.15 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.04 | 0.00 | 0.00 | ok, short of aim |
| ground given up share | 0.05 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.00 | -1.31 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.80 | - | ok |
| army share (neg) | 0.49 | 0.39 | - | ok |
| share of the game stalled on energy | 0.60 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.01 | 0.09 | - | ok |
| share of the game stalled on metal | 0.53 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.42 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.77 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.46 | 0.52 | - | worse, within noise (62% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.52 | - | worse, within noise (60% of resamples) |
| enemy buildings on our half, min 5-20 | 2.40 | 0.23 | 0.00 | worse, within noise (77% of resamples) |
| their basic towers killed /10min (neg) | -1.55 | -4.88 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.41 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 446.43 | 583.93 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 103.57 | 26.79 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.66 | 0.65 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 3 games (12 of our seats, 12 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
