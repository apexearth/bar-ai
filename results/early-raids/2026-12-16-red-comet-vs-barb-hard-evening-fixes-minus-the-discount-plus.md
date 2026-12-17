<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Red Comet vs BARb hard: evening fixes minus the discount, plus the stay-on-frame energy and arrival price", "games": 10, "W": 0, "L": 0, "w": 2, "l": 8, "inc20": 0.52, "verdict": "Unchanged weakness, not a regression: 0 lost, x0.52 (42 vs 81); extractors flat at ~10 from minute 10 while BARb reaches 19, as in every Red Comet batch tonight (x0.48-0.56)."} -->
# Red Comet vs BARb hard: evening fixes minus the discount, plus the stay-on-frame energy and arrival price

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Same build on the small map where we trail BARb.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 2, behind 8; income at 20 min x0.52 ours/theirs
- **Verdict:** Unchanged weakness, not a regression: 0 lost, x0.52 (42 vs 81); extractors flat at ~10 from minute 10 while BARb reaches 19, as in every Red Comet batch tonight (x0.48-0.56).
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `44c4f27531+895591dd3ed1` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.53 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060027-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.63 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060210-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.27 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060401-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.41 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060552-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.17 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060748-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.08 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060932-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.52 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061119-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.56 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061305-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.85 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061503-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.09 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061714-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.70 | 3.30 | - | ok |
| t2->4th moho (min) | 5.22 | 3.30 | 3.00 | worse, within noise (83% of resamples) |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -31.27 | -37.81 | - | worse, within noise (79% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.44 | - | - | n/a |
| no t2 by minute 20 | 0.20 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.15 | 0.00 | - | FAIL (worse than release, 93% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.40 | 4.70 | - | ok |
| mex lost to ticks by 10 min | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.18 | 0.08 | - | worse, within noise (57% of resamples) |
| outlying extractors with no turret | 0.32 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 150.34 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.80 | 2.90 | - | ok |
| metal in ground guns at home by minute 5 | 153.00 | 246.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.60 | 0.80 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -68.50 | -380.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.70 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| extractor trips dropped by minute 5 | 1.70 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| walkers called back before reaching their site by minute 15 | 43.90 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.30 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.15 | 0.00 | - | worse, within noise (59% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.20 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.50 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.48 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.20 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.20 | 0.10 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 193.75 | - | - | n/a |
| economy metal with no gun reaching it | 0.20 | 0.03 | - | FAIL (worse than release, 91% of resamples) |
| gun metal guarding less than its cost | 0.55 | 0.54 | - | ok |
| raider repeat kills /10min | 7.35 | 2.94 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -5.95 | -10.61 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.62 | - | - | n/a |
| lost per killed | 2.39 | 0.77 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.30 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.24 | - | worse, within noise (88% of resamples) |
| army joins fights late | 0.23 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 93.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.24 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.80 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.80 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.50 | 0.06 | 0.00 | FAIL (worse than release, 96% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.60 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.10 | 0.00 | FAIL (worse than release, 94% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.21 | 0.29 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.56 | 1.84 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.83 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.08 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.02 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.40 | 9.90 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 103.53 | 103.35 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.60 | -6.30 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1865.00 | -3265.00 | - | FAIL (worse than release, 90% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.18 | -12.15 | - | worse, within noise (76% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.10 | 2.10 | 0.00 | FAIL (worse than release, 95% of resamples) |
| share of started buildings dropped | 0.06 | 0.02 | 0.00 | worse, within noise (75% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.32 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.03 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.62 | - | - | n/a |
| air kills worth less than the plane | 0.63 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.07 | - | 0.00 | n/a |
| ground given up share | 0.15 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.18 | -1.41 | - | worse, within noise (76% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.77 | - | ok |
| army share (neg) | 0.54 | 0.36 | - | ok |
| share of the game stalled on energy | 0.43 | 0.36 | - | worse, within noise (64% of resamples) |
| share of the first 4 minutes stalled on energy | 0.13 | 0.13 | - | ok |
| share of the game stalled on metal | 0.31 | 0.24 | - | worse, within noise (64% of resamples) |
| -log income at 20 | -3.58 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.05 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.80 | -8.39 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 687.50 | 655.56 | 0.00 | ok, short of aim |
| games won or ahead | 0.30 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 10 games (10 of our seats, 10 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
