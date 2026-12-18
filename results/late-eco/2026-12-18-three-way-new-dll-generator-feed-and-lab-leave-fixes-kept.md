<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Three-way, new DLL: generator feed and lab-leave fixes (kept)", "games": 8, "W": 0, "L": 1, "w": 3, "l": 4, "inc20": 0.87, "verdict": "Kept for Full Metal Plate (lab on time for Armada and Legion). Normal maps within noise of the baseline: minute 14 mean 79 vs 90, minute 20 169 vs 183, one collapse (Isthmus Cortex 25). W0 L1 T7"} -->
# Three-way, new DLL: generator feed and lab-leave fixes (kept)

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Constructor need counts the plan's own generators coming up; the stay-or-leave test pays a frame's own debt from the bank (energy and metal). Same maps and DLL as the baseline
- **Result:** 8 games: won 0, lost 1, timeouts ahead 3, behind 4; income at 20 min x0.87 ours/theirs
- **Verdict:** Kept for Full Metal Plate (lab on time for Armada and Legion). Normal maps within noise of the baseline: minute 14 mean 79 vs 90, minute 20 169 vs 183, one collapse (Isthmus Cortex 25). W0 L1 T7
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `159f2a8983+8fac21b8e681` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | l | 25.0 | x0.41 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-215801-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.57 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-220033-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | w | 25.0 | x0.90 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-220249-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x1.26 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-220537-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 25.0 | x1.36 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-220817-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.46 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-221057-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x2.18 | 159f2a8983+8fac21b8e681, ? | `matches/20261218-221307-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 16.27 | - | 159f2a8983+8fac21b8e681, ? | `matches/20261218-221540-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.24 | 13.00 | - | ok |
| t2->4th moho (min) | 6.35 | 13.00 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -29.74 | -45.38 | - | FAIL (worse than release, 99% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 3.01 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| commander about-turns, minutes 0-10 | 3.75 | 4.12 | - | ok |
| mex lost to ticks by 10 min | 0.62 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| extractors with no turret reaching them | 0.49 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.59 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.09 | 0.03 | - | worse, within noise (56% of resamples) |
| mean metal banked, minutes 2 to 15 | 967.46 | - | - | n/a |
| second advanced plant framed before the first stood | 0.38 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.12 | 0.62 | - | ok |
| metal in ground guns at home by minute 5 | 96.88 | 55.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.38 | 0.12 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -56.25 | -446.25 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 293.75 | 475.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 1.12 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.38 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 22.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.00 | - | worse, within noise (82% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.17 | 0.00 | - | worse, within noise (70% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -8.33 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -9.67 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 20.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 4.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.38 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.12 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 59.38 | 58.75 | - | ok |
| constructors owed an escort that hold one (neg) | -0.35 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.57 | 0.43 | 0.00 | worse, within noise (79% of resamples) |
| seconds a fusion takes to build | 119.48 | - | - | n/a |
| economy metal with no gun reaching it | 0.33 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.44 | - | ok |
| raider repeat kills /10min | 14.04 | 2.63 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.96 | -15.36 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.73 | - | - | n/a |
| lost per killed | 2.78 | 0.58 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.04 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.30 | - | worse, within noise (86% of resamples) |
| army joins fights late | 0.22 | 0.33 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 144.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.84 | - | - | n/a |
| building metal killed beside an idle escort | 0.15 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.30 | 0.05 | 0.00 | FAIL (worse than release, 99% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.56 | 0.05 | 0.00 | worse, within noise (88% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.17 | 0.04 | 0.00 | worse, within noise (83% of resamples) |
| half-built frames left with nobody building | 0.62 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.11 | 0.05 | 0.00 | worse, within noise (63% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | 4.00 | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.12 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| building metal killed by long-range guns with no shield standing | 720.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.02 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.01 | 2.87 | - | worse, within noise (57% of resamples) |
| advanced constructor elections to repair or reclaim | 0.29 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.03 | - | ok |
| minutes without a land lab | 0.21 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.88 | 14.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 113.23 | 118.87 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.62 | -5.50 | - | ok |
| army when the advanced lab starts (neg) | -1572.50 | -4125.00 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.35 | -9.75 | - | worse, within noise (64% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 8.12 | 1.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.10 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.50 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| advanced plants standing before the first gantry | 1.86 | 1.00 | - | worse, within noise (82% of resamples) |
| defence under half its target while buildings die | 0.46 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.43 | - | 0.00 | n/a |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 4.55 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.79 | - | - | n/a |
| air kills worth less than the plane | 0.86 | - | - | n/a |
| strike wing size at first contact (neg) | -2.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.05 | - | 0.00 | n/a |
| ground given up share | 0.35 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.51 | -2.06 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.38 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.48 | - | ok |
| army share (neg) | 0.42 | 0.35 | - | ok |
| share of the game stalled on energy | 0.36 | 0.28 | - | worse, within noise (65% of resamples) |
| share of the first 4 minutes stalled on energy | 0.12 | 0.06 | - | worse, within noise (57% of resamples) |
| share of the game stalled on metal | 0.24 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.11 | -5.41 | - | worse, within noise (56% of resamples) |
| water-only weapons share against a fleet (neg) | 0.01 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.44 | 0.17 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.96 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.78 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 0.68 | 0.83 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.73 | -4.14 | - | worse, within noise (76% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 627.08 | 1613.12 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (25)** over 8 games (8 of our seats, 8 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
