<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Opening probe: extractor trips finished before their first raider arrives carry only seen risk", "games": 6, "W": 0, "L": 3, "w": 1, "l": 2, "inc20": 1.41, "verdict": "Comet 1 of 3 ahead (1.24, 1.03, 0.65); Full Metal Plate lost 3 of 3 (income at 10 54-74 vs 163-214, mex starts by minute 4 5-7). The road change fired in one game of three: their first raider reaches the spot by minute 1.8 there, and the commander's road read -3 to -6 again; next: his trips priced against when their army outweighs him"} -->
# Opening probe: extractor trips finished before their first raider arrives carry only seen risk

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Energy bank spent once, lab guard charged its energy, and PnMexRoad's depth prior dropped for a trip that ends before their first plant's first unit can walk to the spot
- **Result:** 6 games: won 0, lost 3, timeouts ahead 1, behind 2; income at 20 min x1.41 ours/theirs
- **Verdict:** Comet 1 of 3 ahead (1.24, 1.03, 0.65); Full Metal Plate lost 3 of 3 (income at 10 54-74 vs 163-214, mex starts by minute 4 5-7). The road change fired in one game of three: their first raider reaches the spot by minute 1.8 there, and the commander's road read -3 to -6 again; next: his trips priced against when their army outweighs him
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexunlock-lane-unlock-standard = `c367a49512+fb6279e373b0` (6 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8, Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.33 | ?, c367a49512+fb6279e373b0 | `matches/20261218-193541-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Full Metal Plate 1.7 | Armada | None | 0 | L | 16.13 | - | 3808f5663a+9d4856ba76ea, c367a49512+fb6279e373b0 | `matches/20261218-193711-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.23 | ?, c367a49512+fb6279e373b0 | `matches/20261218-193841-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 14.28 | - | 3808f5663a+9d4856ba76ea, c367a49512+fb6279e373b0 | `matches/20261218-194011-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x1.72 | ?, c367a49512+fb6279e373b0 | `matches/20261218-194141-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | L | 19.14 | - | 3808f5663a+9d4856ba76ea, c367a49512+fb6279e373b0 | `matches/20261218-194311-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.45 | 6.45 | - | ok |
| t2->4th moho (min) | 5.11 | 7.06 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.75 | 0.74 | 0.00 | ok, short of aim |
| -income at T2 start | -26.47 | -118.64 | - | FAIL (worse than release, 92% of resamples) |
| adv plant frame x | - | 3.13 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.17 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 0.33 | 0.00 | ok, short of aim |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 2.37 | 2.15 | - | ok |
| no t2 by minute 20 | 0.33 | 0.00 | - | worse, within noise (69% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| commander about-turns, minutes 0-10 | 5.67 | 5.83 | - | ok |
| mex lost to ticks by 10 min | 0.50 | 0.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.80 | 0.59 | - | worse, within noise (88% of resamples) |
| outlying extractors with no turret | 0.84 | 0.51 | 0.00 | FAIL (worse than release, 91% of resamples) |
| metal spilled from a full bank | 0.07 | 0.07 | - | ok |
| mean metal banked, minutes 2 to 15 | 1123.72 | 3352.87 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.33 | 0.00 | ok |
| no anti-air standing when enemy air came | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.67 | 0.83 | - | ok |
| metal in ground guns at home by minute 5 | 58.33 | 72.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.17 | 0.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -16.67 | -385.00 | - | FAIL (worse than release, 99% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.83 | 3.33 | 0.00 | worse, within noise (69% of resamples) |
| advanced solar and nano metal started by minute 5 | 115.00 | 738.33 | - | ok |
| extractors short of the opponent at minute 5 | 5.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.17 | 2.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 56.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.83 | 7.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.66 | 4.81 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 3.50 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| nano turrets started beside two open nano frames | 3.83 | 17.17 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.71 | 7.33 | - | ok |
| basic plants framed by minute 6 | 1.83 | 2.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.41 | 0.05 | 0.00 | FAIL (worse than release, 95% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.83 | - | ok |
| constructors owed an escort that hold one (neg) | -0.39 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.00 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| seconds a fusion takes to build | 175.95 | 125.00 | - | worse, within noise (72% of resamples) |
| economy metal with no gun reaching it | 0.70 | 0.60 | - | worse, within noise (45% of resamples) |
| gun metal guarding less than its cost | 0.82 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 20.61 | 1.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.12 | -23.59 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.72 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 3.69 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.03 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | worse, within noise (62% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.23 | - | worse, within noise (84% of resamples) |
| army joins fights late | 0.26 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 178.51 | 3.12 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 12.07 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | - | - | n/a |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.39 | 0.07 | 0.00 | FAIL (worse than release, 92% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.76 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.95 | 0.75 | 0.00 | worse, within noise (88% of resamples) |
| tower frames started and never finished | 0.24 | 0.10 | 0.00 | worse, within noise (76% of resamples) |
| half-built frames left with nobody building | 1.50 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.12 | 0.02 | 0.00 | worse, within noise (86% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.50 | 6.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.86 | 0.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.29 | 4.41 | - | ok |
| advanced constructor elections to repair or reclaim | 0.46 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.10 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 13.00 | 43.17 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 94.23 | 125.07 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.67 | -10.17 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1625.00 | -5272.50 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.78 | -10.29 | - | worse, within noise (87% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.33 | 6.33 | 0.00 | worse, within noise (64% of resamples) |
| share of started buildings dropped | 0.14 | 0.02 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 1.67 | 3.67 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.83 | 1.83 | - | ok |
| defence under half its target while buildings die | 0.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.67 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| minutes without a converter | 0.57 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.73 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.95 | 2.35 | 0.00 | worse, within noise (83% of resamples) |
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
| air metal lost, share of air trade | 0.76 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.83 | 0.90 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.25 | 0.50 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -1.70 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.20 | 0.60 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.17 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.77 | - | ok |
| army share (neg) | 0.61 | 0.53 | - | ok |
| share of the game stalled on energy | 0.15 | 0.22 | - | ok |
| share of the first 4 minutes stalled on energy | 0.14 | 0.05 | - | worse, within noise (70% of resamples) |
| share of the game stalled on metal | 0.05 | 0.07 | - | ok |
| -log income at 20 | -5.36 | -4.90 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 2.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.42 | 4.95 | - | ok |
| same costly building started again unpaid /10min | 0.49 | 0.56 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 97% of resamples) |
| enemy buildings on our half, min 5-20 | 0.04 | 2.17 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.64 | -4.02 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1055.06 | 983.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 6 games (6 of our seats, 6 release seats); 39 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
