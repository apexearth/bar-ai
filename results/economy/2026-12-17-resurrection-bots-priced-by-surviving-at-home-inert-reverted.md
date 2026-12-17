<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Resurrection bots priced by surviving at home: inert, reverted", "games": 7, "W": 0, "L": 0, "w": 2, "l": 5, "inc20": 0.66, "verdict": "Inert and reverted: the discount read 0.94-0.99 in every game and 0.96 in the rush_home scenario while the base was razed; TechHomeRisk does not rise during an overrun."} -->
# Resurrection bots priced by surviving at home: inert, reverted

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** Valley 12-17: 29% of unit metal went to resurrection bots while the base was overrun. Rez demand was discounted by home survival over the bot's payback horizon (1/(1+risk*120s)). 4v4 Archsimkats Valley vs BARb hard x4, Red Comet 1v1 vs BARb hard x3.
- **Result:** 7 games: won 0, lost 0, timeouts ahead 2, behind 5; income at 20 min x0.66 ours/theirs
- **Verdict:** Inert and reverted: the discount read 0.94-0.99 in every game and 0.96 in the rush_home scenario while the base was razed; TechHomeRisk does not rise during an overrun.
- **Game build tested:** test-32189-2da8472 (7 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `48670d5a72+597ab447d8e3` (3 games); Apexnano-lane-nano-standard = `48670d5a72+ca0602d17bdc` (4 games); BARb-stable-hard = `?` (7 games)
- **Maps:** Archsimkats_Valley_V1, Red Comet Remake 1.8
- **Sides:** Armada, Legion/Cortex; **bonus:** 0; **time cap:** 18, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Archsimkats_Valley_V1 --minutes 18 --handicap 0 --speed 20 --sides Armada,Armada --per-side 4 --sides Legion,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Archsimkats_Valley_V1 | Legion/Cortex | None | 0 | l | 18.0 | x0.77 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180245-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Archsimkats_Valley_V1 | Legion/Cortex | None | 0 | w | 18.0 | x1.05 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180615-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Archsimkats_Valley_V1 | Legion/Cortex | None | 0 | l | 18.0 | x0.89 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180941-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Archsimkats_Valley_V1 | Legion/Cortex | None | 0 | w | 18.0 | x1.52 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-181325-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.28 | 48670d5a72+597ab447d8e3, ? | `matches/20261217-183254-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.23 | 48670d5a72+597ab447d8e3, ? | `matches/20261217-183451-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.74 | 48670d5a72+597ab447d8e3, ? | `matches/20261217-183646-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.87 | 5.84 | - | ok |
| t2->4th moho (min) | 3.99 | 5.84 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -22.79 | -23.47 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.73 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 16.67 | - | 0.00 | n/a |
| oldest plant order min | 2.28 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.11 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.24 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.89 | 3.84 | - | worse, within noise (82% of resamples) |
| mex lost to ticks by 10 min | 0.32 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.86 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.87 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 116.69 | - | - | n/a |
| second advanced plant framed before the first stood | 0.06 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.42 | 2.26 | - | ok |
| metal in ground guns at home by minute 5 | 35.79 | 202.11 | - | ok |
| radars and ground guns standing by minute 2 | 0.16 | 0.47 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -36.84 | -386.32 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.95 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 157.37 | 96.84 | - | worse, within noise (63% of resamples) |
| extractors short of the opponent at minute 5 | 1.16 | 1.58 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 8.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 69.58 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.53 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.47 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.25 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.25 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.05 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.21 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.36 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.40 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.33 | 0.00 | 0.00 | worse, within noise (80% of resamples) |
| seconds a fusion takes to build | 200.50 | - | - | n/a |
| economy metal with no gun reaching it | 0.85 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.59 | - | ok |
| raider repeat kills /10min | 4.93 | 1.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.79 | -7.23 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.49 | - | - | n/a |
| lost per killed | 1.24 | 2.19 | - | ok |
| reclaimed / killed (neg) | -0.45 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.09 | 0.00 | ok, short of aim |
| army lost outgunned | 0.60 | 0.53 | - | worse, within noise (65% of resamples) |
| army joins fights late | 0.25 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 151.92 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.12 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.02 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| armed units priced with no power | 0.11 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.87 | - | - | n/a |
| building metal killed beside an idle escort | 0.16 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.79 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.24 | 0.00 | 0.00 | worse, within noise (51% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.95 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.21 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.02 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.17 | 0.17 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.61 | 0.00 | worse, within noise (83% of resamples) |
| minutes until a lost extractor spot is retaken | 4.00 | 2.65 | - | worse, within noise (81% of resamples) |
| advanced constructor elections to repair or reclaim | 0.83 | - | - | n/a |
| buildings killed unanswered | 0.19 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.08 | - | worse, within noise (67% of resamples) |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.95 | 12.54 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 87.09 | 113.28 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.79 | -4.68 | - | ok |
| army when the advanced lab starts (neg) | -1832.50 | -1400.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.51 | -11.51 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.21 | 2.26 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.06 | 0.08 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.06 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.11 | 0.00 | ok |
| minutes without a converter | 0.12 | - | 0.00 | n/a |
| wiped bomber runs | 0.47 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 27.26 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.86 | 0.99 | - | ok |
| air kills worth less than the plane | 0.76 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.02 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.06 | 0.00 | 0.00 | worse, within noise (55% of resamples) |
| ground given up share | 0.09 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.29 | -1.07 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 16.00 | 16.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.73 | - | worse, within noise (73% of resamples) |
| army share (neg) | 0.61 | 0.60 | - | ok |
| share of the game stalled on energy | 0.37 | 0.48 | - | ok |
| share of the first 4 minutes stalled on energy | 0.17 | 0.08 | - | FAIL (worse than release, 90% of resamples) |
| share of the game stalled on metal | 0.36 | 0.44 | - | ok |
| -log income at 20 | -3.41 | -4.63 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.11 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.05 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.05 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.22 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.16 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.47 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.51 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 0.97 | 0.42 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.98 | -4.77 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.43 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.14 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 7 games (19 of our seats, 19 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
