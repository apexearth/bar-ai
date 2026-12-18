<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Opening probe: the commander's extractor trips priced against when their army outweighs him", "games": 6, "W": 0, "L": 3, "w": 3, "l": 0, "inc20": 1.69, "verdict": "Commander road now positive (0.17-1.0 vs -3 to -6), but Full Metal Plate still lost 3 of 3 (extractor starts by minute 4 2-7; the planner owes ~50 constructors and holds 4-6 from one lab). Comet 2 of 3 ahead at minute 20 (2.96, 1.42; the third 0.60); over the four energy-bank probes 7 of 12 ahead against c367a495's 0 of 6"} -->
# Opening probe: the commander's extractor trips priced against when their army outweighs him

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** As the previous probe, with the commander's depth prior dropped for trips that end before their army can outweigh him (HeavyNeedShare's time, now PnComOutweighedAt), not their first raider
- **Result:** 6 games: won 0, lost 3, timeouts ahead 3, behind 0; income at 20 min x1.69 ours/theirs
- **Verdict:** Commander road now positive (0.17-1.0 vs -3 to -6), but Full Metal Plate still lost 3 of 3 (extractor starts by minute 4 2-7; the planner owes ~50 constructors and holds 4-6 from one lab). Comet 2 of 3 ahead at minute 20 (2.96, 1.42; the third 0.60); over the four energy-bank probes 7 of 12 ahead against c367a495's 0 of 6
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexunlock-lane-unlock-standard = `c367a49512+38939b3778ed` (6 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8, Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.42 | ?, c367a49512+38939b3778ed | `matches/20261218-194800-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Full Metal Plate 1.7 | Armada | None | 0 | L | 16.39 | - | 3808f5663a+9d4856ba76ea, c367a49512+38939b3778ed | `matches/20261218-194930-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.92 | ?, c367a49512+38939b3778ed | `matches/20261218-195100-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 17.2 | - | 3808f5663a+9d4856ba76ea, c367a49512+38939b3778ed | `matches/20261218-195230-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.16 | ?, c367a49512+38939b3778ed | `matches/20261218-195401-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | L | 17.82 | - | 3808f5663a+9d4856ba76ea, c367a49512+38939b3778ed | `matches/20261218-195531-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.37 | 5.18 | - | ok |
| t2->4th moho (min) | 6.05 | 5.18 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.67 | 0.00 | n/a |
| -income at T2 start | -20.55 | -104.52 | - | FAIL (worse than release, 96% of resamples) |
| adv plant frame x | - | 4.64 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.02 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.80 | 0.00 | ok |
| lone t2 con minutes | 1.33 | 0.00 | 0.00 | worse, within noise (51% of resamples) |
| base lost /covered min | 0.00 | 0.00 | 0.00 | ok |
| oldest plant order min | 2.72 | 2.13 | - | ok |
| no t2 by minute 20 | 0.00 | 0.33 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| commander about-turns, minutes 0-10 | 6.17 | 5.33 | - | ok |
| mex lost to ticks by 10 min | 0.83 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| extractors with no turret reaching them | 0.82 | 0.52 | - | FAIL (worse than release, 98% of resamples) |
| outlying extractors with no turret | 0.86 | 0.44 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.04 | 0.11 | - | ok |
| mean metal banked, minutes 2 to 15 | 1004.20 | 4373.06 | - | ok |
| second advanced plant framed before the first stood | 0.17 | 0.33 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 1.00 | 0.50 | 0.00 | worse, within noise (69% of resamples) |
| ground guns at home by minute 5 | 0.83 | 0.67 | - | ok |
| metal in ground guns at home by minute 5 | 71.67 | 58.33 | - | ok |
| radars and ground guns standing by minute 2 | 0.17 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -48.33 | -246.67 | - | FAIL (worse than release, 97% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 4.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 268.33 | 815.83 | - | ok |
| extractors short of the opponent at minute 5 | 8.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.17 | 4.67 | - | ok |
| walkers called back before reaching their site by minute 15 | 59.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 4.00 | 3.17 | - | worse, within noise (58% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.07 | 4.24 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -0.33 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 5.50 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| nano turrets started beside two open nano frames | 5.00 | 20.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.13 | 6.76 | - | ok |
| basic plants framed by minute 6 | 2.50 | 1.50 | - | worse, within noise (85% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.35 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| plants of ours sent for reclaim | 1.33 | 0.17 | - | worse, within noise (66% of resamples) |
| constructors owed an escort that hold one (neg) | -0.38 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.33 | 0.67 | 0.00 | worse, within noise (59% of resamples) |
| seconds a fusion takes to build | 208.67 | 191.00 | - | ok |
| economy metal with no gun reaching it | 0.78 | 0.53 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.67 | 0.16 | - | FAIL (worse than release, 97% of resamples) |
| raider repeat kills /10min | 20.62 | 3.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.31 | -26.63 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.53 | 0.02 | - | FAIL (worse than release, 99% of resamples) |
| lost per killed | 3.18 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.12 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | worse, within noise (62% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.53 | 0.23 | - | FAIL (worse than release, 94% of resamples) |
| army joins fights late | 0.25 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 223.68 | 1.15 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.13 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.75 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.04 | 0.10 | 0.00 | worse, within noise (83% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.14 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.96 | 0.75 | 0.00 | worse, within noise (88% of resamples) |
| tower frames started and never finished | 0.24 | 0.15 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.67 | 0.00 | 0.00 | worse, within noise (58% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.08 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.33 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 3.50 | 6.67 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.79 | 0.44 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes until a lost extractor spot is retaken | 3.22 | 3.14 | - | ok |
| advanced constructor elections to repair or reclaim | 0.90 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.04 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.10 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 11.00 | 11.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 80.21 | 105.80 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.67 | -12.83 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -762.50 | -4395.00 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -5.42 | -9.59 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.50 | 9.83 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.21 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 4.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.33 | 1.83 | - | worse, within noise (53% of resamples) |
| defence under half its target while buildings die | 0.35 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.67 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.42 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.33 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.25 | 1.56 | 0.00 | FAIL (worse than release, 99% of resamples) |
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
| air metal lost, share of air trade | 0.47 | - | - | n/a |
| air kills worth less than the plane | 0.46 | - | - | n/a |
| strike wing size at first contact (neg) | -3.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.21 | - | 0.00 | n/a |
| ground given up share | 0.33 | 0.61 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.31 | -1.33 | - | ok |
| advanced lab copies before the gantry | 0.00 | 1.33 | 0.00 | ok |
| first gantry order minute | 20.00 | 20.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.33 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.69 | - | ok |
| army share (neg) | 0.61 | 0.54 | - | ok |
| share of the game stalled on energy | 0.25 | 0.23 | - | ok |
| share of the first 4 minutes stalled on energy | 0.07 | 0.03 | - | ok |
| share of the game stalled on metal | 0.14 | 0.10 | - | ok |
| -log income at 20 | -5.43 | -5.08 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.42 | 5.21 | - | ok |
| same costly building started again unpaid /10min | 0.14 | 0.00 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.40 | 0.60 | - | worse, within noise (90% of resamples) |
| enemy buildings on our half, min 5-20 | 0.03 | 3.17 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.54 | -3.30 | - | ok |
| largest unit type, share of army metal | 0.18 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1609.38 | 1716.46 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 6 games (6 of our seats, 6 release seats); 38 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
