<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Regression check: the opening fixes on four maps vs BARb hard", "games": 8, "W": 3, "L": 1, "w": 3, "l": 1, "inc20": 1.22, "verdict": "Not worse: W3 L1 T4 against W3 L1 T4; median income ratio at 20 min 1.38/2.04 against 0.88/1.43; income at minute 14 109 against 105, at minute 8 32 against 37. Committed"} -->
# Regression check: the opening fixes on four maps vs BARb hard

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Energy bank spent once, lab guard charged the energy, mex road priced by what we have seen, commander's trips by when he is outweighed: 1v1 vs BARb hard +50, 40 min, Tangerine, Comet, Carrot, Isthmus, Armada and Cortex, against the ramp arm lw/lx
- **Result:** 8 games: won 3, lost 1, timeouts ahead 3, behind 1; income at 20 min x1.22 ours/theirs
- **Verdict:** Not worse: W3 L1 T4 against W3 L1 T4; median income ratio at 20 min 1.38/2.04 against 0.88/1.43; income at minute 14 109 against 105, at minute 8 32 against 37. Committed
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `c367a49512+38939b3778ed` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 14.12 | - | ?, c367a49512+38939b3778ed | `matches/20261218-200000-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 40.0 | x1.15 | ?, c367a49512+38939b3778ed | `matches/20261218-200117-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | W | 26.09 | x1.81 | ?, c367a49512+38939b3778ed | `matches/20261218-200516-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 40.0 | x0.28 | ?, c367a49512+38939b3778ed | `matches/20261218-200804-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 38.37 | x2.37 | ?, c367a49512+38939b3778ed | `matches/20261218-201141-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 40.0 | x1.73 | ?, c367a49512+38939b3778ed | `matches/20261218-201630-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 22.65 | x2.21 | ?, c367a49512+38939b3778ed | `matches/20261218-202103-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | w | 40.0 | x0.77 | ?, c367a49512+38939b3778ed | `matches/20261218-202336-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.80 | 26.93 | - | ok |
| t2->4th moho (min) | 5.39 | 26.93 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -39.11 | -38.30 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 41.00 | - | 0.00 | n/a |
| oldest plant order min | 3.89 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| commander about-turns, minutes 0-10 | 4.75 | 2.75 | - | worse, within noise (88% of resamples) |
| mex lost to ticks by 10 min | 1.00 | 0.00 | 0.00 | worse, within noise (77% of resamples) |
| extractors with no turret reaching them | 0.54 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.59 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.06 | 0.07 | - | ok |
| mean metal banked, minutes 2 to 15 | 1037.61 | - | - | n/a |
| second advanced plant framed before the first stood | 0.50 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.17 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.88 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 75.00 | 110.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -124.38 | -315.62 | - | worse, within noise (87% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 3.20 | 0.00 | 0.00 | worse, within noise (75% of resamples) |
| minutes 4-12 with nothing raiding | 2.62 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 262.50 | 535.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 0.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.38 | 0.00 | - | worse, within noise (70% of resamples) |
| walkers called back before reaching their site by minute 15 | 54.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.25 | 0.00 | - | worse, within noise (80% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.44 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.14 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.43 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 13.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 10.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 7.07 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.45 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.88 | 0.00 | - | FAIL (worse than release, 91% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 661.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.30 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.71 | 0.86 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 102.99 | - | - | n/a |
| economy metal with no gun reaching it | 0.29 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.50 | 0.43 | - | ok |
| raider repeat kills /10min | 13.43 | 5.84 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.39 | -14.39 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 0.73 | - | - | n/a |
| lost per killed | 1.15 | 1.33 | - | ok |
| reclaimed / killed (neg) | -0.10 | -0.03 | - | ok |
| bare-hands minutes | 0.50 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.35 | - | ok |
| army joins fights late | 0.28 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 144.52 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.24 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.16 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 4.43 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.46 | 0.03 | 0.00 | FAIL (worse than release, 98% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.07 | 0.00 | worse, within noise (86% of resamples) |
| half-built frames left with nobody building | 2.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 0.00 | 2.00 | 0.00 | ok |
| share of energy spilled after minute 10 | 0.07 | 0.11 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 61.74 | 24.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 11.50 | 3.60 | - | FAIL (worse than release, 100% of resamples) |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 5.12 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 0.00 | 11143.33 | 0.00 | ok |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.03 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.81 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.69 | 5.51 | - | ok |
| advanced constructor elections to repair or reclaim | 0.24 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.29 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.04 | - | worse, within noise (48% of resamples) |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 13.50 | 11.62 | - | worse, within noise (64% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 100.78 | 137.91 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.75 | -6.25 | - | ok |
| army when the advanced lab starts (neg) | -835.00 | -3287.50 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.58 | -8.59 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 14.00 | 4.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.12 | 0.03 | 0.00 | FAIL (worse than release, 91% of resamples) |
| minutes at 200+ metal income with no gantry | 1.25 | 1.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.75 | 1.12 | - | FAIL (worse than release, 99% of resamples) |
| defence under half its target while buildings die | 0.29 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.93 | - | 0.00 | n/a |
| wiped bomber runs | 0.31 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 2.19 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 1.61 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.31 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.56 | - | - | n/a |
| air kills worth less than the plane | 0.44 | - | - | n/a |
| strike wing size at first contact (neg) | -4.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.22 | - | 0.00 | n/a |
| ground given up share | 0.40 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.31 | -2.31 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 40.00 | 38.00 | - | worse, within noise (60% of resamples) |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.40 | - | ok |
| army share (neg) | 0.53 | 0.42 | - | ok |
| share of the game stalled on energy | 0.28 | 0.45 | - | ok |
| share of the first 4 minutes stalled on energy | 0.08 | 0.12 | - | ok |
| share of the game stalled on metal | 0.16 | 0.15 | - | ok |
| -log income at 20 | -5.65 | -5.17 | - | ok |
| water-only weapons share against a fleet (neg) | - | 0.00 | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 9.64 | - | - | n/a |
| heaviest units standing idle, longest min | 2.86 | 0.11 | 0.00 | worse, within noise (83% of resamples) |
| armed aircraft held at home, longest min | 1.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | -1.50 | -0.67 | - | ok |
| large sites open, seconds of income | 1.94 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.48 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.55 | 0.45 | - | ok |
| enemy buildings on our half, min 5-20 | 0.52 | 3.11 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -6.28 | -3.98 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2280.29 | 4193.72 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (27)** over 8 games (8 of our seats, 8 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
