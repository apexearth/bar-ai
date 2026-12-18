<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Isthmus Armada: hand skips sites it cannot reach or the executor refuses", "games": 3, "W": 0, "L": 1, "w": 0, "l": 2, "inc20": 0.31, "verdict": "Ship constructor failures 470 -> 8-11 a game; income at 20 min 29, 247, 27 (old arms 35-50); the shipyard still started at minute 1.1 in two of three"} -->
# Isthmus Armada: hand skips sites it cannot reach or the executor refuses

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Supreme Isthmus Armada 1v1s vs BARb hard +50, 25 min: PnPick drops a pair FloorCanReach or BuildSiteSafe refuses
- **Result:** 3 games: won 0, lost 1, timeouts ahead 0, behind 2; income at 20 min x0.31 ours/theirs
- **Verdict:** Ship constructor failures 470 -> 8-11 a game; income at 20 min 29, 247, 27 (old arms 35-50); the shipyard still started at minute 1.1 in two of three
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `9ddeadd3ed+5d20159ea73c` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 19.59 | - | 9ddeadd3ed+5d20159ea73c, ? | `matches/20261218-170306-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.80 | 9ddeadd3ed+5d20159ea73c, ? | `matches/20261218-170522-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.12 | 9ddeadd3ed+5d20159ea73c, ? | `matches/20261218-170841-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.59 | 10.67 | - | ok |
| t2->4th moho (min) | 3.34 | 10.67 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -34.07 | -37.54 | - | worse, within noise (49% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 504.00 | - | 0.00 | n/a |
| oldest plant order min | 1.88 | - | - | n/a |
| no t2 by minute 20 | 0.50 | 0.00 | - | worse, within noise (78% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.17 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.33 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| commander about-turns, minutes 0-10 | 2.67 | 7.00 | - | ok |
| mex lost to ticks by 10 min | 2.33 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.66 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.79 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.10 | 0.01 | - | worse, within noise (71% of resamples) |
| mean metal banked, minutes 2 to 15 | 682.58 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 1.67 | 0.67 | - | worse, within noise (56% of resamples) |
| metal in ground guns at home by minute 5 | 141.67 | 56.67 | - | worse, within noise (60% of resamples) |
| radars and ground guns standing by minute 2 | 0.00 | 0.67 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -16.67 | -2883.33 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.67 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 0.00 | 230.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 1.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 31.00 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.14 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 9.67 | 0.00 | - | worse, within noise (71% of resamples) |
| nano turrets started beside two open nano frames | 3.67 | 0.00 | - | worse, within noise (69% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 1.88 | 0.00 | - | worse, within noise (84% of resamples) |
| basic plants framed by minute 6 | 1.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.97 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.67 | 0.00 | - | worse, within noise (63% of resamples) |
| constructors owed an escort that hold one (neg) | -0.16 | - | - | n/a |
| fusions short of the opponent at minute 20 | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 122.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.41 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.65 | 0.55 | - | worse, within noise (61% of resamples) |
| raider repeat kills /10min | 12.27 | 0.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.02 | -11.20 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.63 | - | - | n/a |
| lost per killed | 7.56 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.32 | - | ok |
| army joins fights late | 0.27 | 0.21 | - | worse, within noise (60% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 15.28 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.71 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.14 | 0.00 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.34 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 1.33 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.31 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.00 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.48 | 3.46 | - | worse, within noise (59% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.29 | 0.38 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.50 | 0.00 | ok, short of aim |
| army off the line | 0.34 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| minutes without a land lab | 1.86 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 5.50 | 12.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 132.71 | 112.19 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.33 | -4.33 | - | ok |
| army when the advanced lab starts (neg) | -2890.00 | -2185.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.99 | -9.96 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 10.00 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 3.33 | 2.67 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 4.00 | 1.33 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.45 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 7.37 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 6.23 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.40 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.24 | -2.34 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.67 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.82 | - | worse, within noise (89% of resamples) |
| army share (neg) | 0.54 | 0.34 | - | ok |
| share of the game stalled on energy | 0.30 | 0.16 | - | worse, within noise (76% of resamples) |
| share of the first 4 minutes stalled on energy | 0.27 | 0.08 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on metal | 0.23 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.51 | -5.69 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.50 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.26 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.14 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 3.67 | 1.90 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -0.56 | -4.26 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.40 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1575.00 | 618.75 | 0.00 | worse, within noise (73% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 3 games (3 of our seats, 3 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
