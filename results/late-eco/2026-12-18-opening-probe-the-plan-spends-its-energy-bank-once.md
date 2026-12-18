<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Opening probe: the plan spends its energy bank once", "games": 6, "W": 0, "L": 4, "w": 2, "l": 0, "inc20": 0.56, "verdict": "Comet 1 of 3 ahead at 20 (0.92, 0.33, 1.16; c367a495 0 of 6), first generator at 0.3-0.5 min in two of three (was 1.6 in gb-1); Full Metal Plate unchanged, crushed 0 of 3 (income at 10 about 60 vs 190-270): energy is full there at 1.5, the lab came at 1.7 after a tower and four extractors and only the commander built until 3.0"} -->
# Opening probe: the plan spends its energy bank once

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** The ETA walk carried the energy bank as bank/lookahead beside every step, so several extractors and a lab each drew the same 1,000 E; now each step's energy bill comes out of a bank the flow refills
- **Result:** 6 games: won 0, lost 4, timeouts ahead 2, behind 0; income at 20 min x0.56 ours/theirs
- **Verdict:** Comet 1 of 3 ahead at 20 (0.92, 0.33, 1.16; c367a495 0 of 6), first generator at 0.3-0.5 min in two of three (was 1.6 in gb-1); Full Metal Plate unchanged, crushed 0 of 3 (income at 10 about 60 vs 190-270): energy is full there at 1.5, the lab came at 1.7 after a tower and four extractors and only the commander built until 3.0
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexunlock-lane-unlock-standard = `c367a49512+be787b17c8ee` (6 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8, Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.86 | ?, c367a49512+be787b17c8ee | `matches/20261218-191856-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Full Metal Plate 1.7 | Armada | None | 0 | L | 15.95 | - | 3808f5663a+9d4856ba76ea, c367a49512+be787b17c8ee | `matches/20261218-192026-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 24.0 | x0.18 | ?, c367a49512+be787b17c8ee | `matches/20261218-192157-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 14.86 | - | 3808f5663a+9d4856ba76ea, c367a49512+be787b17c8ee | `matches/20261218-192327-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.14 | ?, c367a49512+be787b17c8ee | `matches/20261218-192457-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | L | 17.8 | - | 3808f5663a+9d4856ba76ea, c367a49512+be787b17c8ee | `matches/20261218-192627-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.04 | 3.81 | - | ok |
| t2->4th moho (min) | 4.74 | 3.81 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.64 | 0.00 | n/a |
| -income at T2 start | -39.30 | -124.25 | - | FAIL (worse than release, 96% of resamples) |
| adv plant frame x | - | 8.22 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.14 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.83 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 58.89 | - | 0.00 | n/a |
| oldest plant order min | 2.03 | 1.93 | - | ok |
| no t2 by minute 20 | 0.33 | 0.33 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.42 | 0.00 | - | ok |
| com lost on their half | 0.17 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander lost anywhere | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 6.50 | 4.00 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.83 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| extractors with no turret reaching them | 0.81 | 0.55 | - | FAIL (worse than release, 94% of resamples) |
| outlying extractors with no turret | 0.88 | 0.39 | 0.00 | FAIL (worse than release, 91% of resamples) |
| metal spilled from a full bank | 0.09 | 0.12 | - | ok |
| mean metal banked, minutes 2 to 15 | 1165.59 | 4175.49 | - | ok |
| second advanced plant framed before the first stood | 0.17 | 0.67 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.83 | 0.33 | - | ok |
| metal in ground guns at home by minute 5 | 73.33 | 28.33 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 0.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -113.33 | -355.00 | - | FAIL (worse than release, 92% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.17 | 2.67 | 0.00 | worse, within noise (64% of resamples) |
| advanced solar and nano metal started by minute 5 | 115.00 | 520.00 | - | ok |
| extractors short of the opponent at minute 5 | 7.00 | 0.33 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractor trips dropped by minute 5 | 0.17 | 5.17 | - | ok |
| walkers called back before reaching their site by minute 15 | 41.00 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.67 | 2.67 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.55 | 2.36 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 3.67 | 0.00 | - | FAIL (worse than release, 91% of resamples) |
| nano turrets started beside two open nano frames | 3.00 | 23.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.05 | 10.01 | - | ok |
| basic plants framed by minute 6 | 2.00 | 1.83 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.56 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.83 | 1.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.36 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.67 | 0.67 | 0.00 | worse, within noise (62% of resamples) |
| seconds a fusion takes to build | 168.25 | 112.83 | - | worse, within noise (66% of resamples) |
| economy metal with no gun reaching it | 0.65 | 0.51 | - | worse, within noise (67% of resamples) |
| gun metal guarding less than its cost | 0.53 | 0.29 | - | worse, within noise (84% of resamples) |
| raider repeat kills /10min | 19.05 | 3.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.17 | -24.78 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.84 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 3.34 | 0.82 | - | FAIL (worse than release, 91% of resamples) |
| reclaimed / killed (neg) | -0.29 | -0.06 | - | ok |
| bare-hands minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (55% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.53 | 0.25 | - | worse, within noise (88% of resamples) |
| army joins fights late | 0.23 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 167.71 | 1.09 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.20 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.67 | - | - | n/a |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.01 | 0.21 | 0.00 | FAIL (worse than release, 94% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.33 | 0.12 | 0.00 | worse, within noise (55% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.95 | 0.74 | 0.00 | worse, within noise (88% of resamples) |
| tower frames started and never finished | 0.56 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.50 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 3.17 | 6.67 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.03 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.79 | 0.46 | 0.00 | FAIL (worse than release, 91% of resamples) |
| minutes until a lost extractor spot is retaken | 2.59 | 3.50 | - | ok |
| advanced constructor elections to repair or reclaim | 0.53 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.18 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 11.33 | 50.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 89.89 | 132.65 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -11.67 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1550.00 | -6900.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.95 | -9.54 | - | worse, within noise (74% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.83 | 9.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.67 | 3.33 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.83 | 2.17 | - | ok |
| defence under half its target while buildings die | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.67 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.67 | 2.21 | 0.00 | FAIL (worse than release, 96% of resamples) |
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
| air metal lost, share of air trade | 0.70 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.60 | 0.90 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | 0.28 | 0.50 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.90 | -1.58 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.25 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.82 | 0.57 | - | ok |
| army share (neg) | 0.65 | 0.49 | - | ok |
| share of the game stalled on energy | 0.20 | 0.19 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.05 | - | FAIL (worse than release, 94% of resamples) |
| share of the game stalled on metal | 0.11 | 0.11 | - | ok |
| -log income at 20 | -4.76 | -5.09 | - | worse, within noise (70% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.25 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.33 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.76 | 5.66 | - | ok |
| same costly building started again unpaid /10min | 0.69 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.37 | 0.63 | - | FAIL (worse than release, 95% of resamples) |
| enemy buildings on our half, min 5-20 | 0.35 | 2.16 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.03 | -4.40 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1603.12 | 1566.22 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 6 games (6 of our seats, 6 release seats); 39 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
