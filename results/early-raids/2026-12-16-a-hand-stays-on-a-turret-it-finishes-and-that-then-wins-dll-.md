<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "A hand stays on a turret it finishes and that then wins (DLL builder guard)", "games": 20, "W": 0, "L": 0, "w": 4, "l": 16, "inc20": 0.41, "verdict": "Inert: the stay fired once in 20 games. Tower drops by the guard are mostly unframed or early frames, where a lone hand cannot finish before a raider kills it, so the ruling's own arithmetic says leave. Economy differences vs twe are within batch spread."} -->
# A hand stays on a turret it finishes and that then wins (DLL builder guard)

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** His 12-16 ruling: a constructor the enemy can reach keeps building a turret when it finishes before the attackers reach and kill it and the finished gun then kills them; otherwise it leaves. C++ only (skirmish AI DLL). 20 games +0 vs BARb hard, Red Comet, 20 min; baseline twe.
- **Result:** 20 games: won 0, lost 0, timeouts ahead 4, behind 16; income at 20 min x0.41 ours/theirs
- **Verdict:** Inert: the stay fired once in 20 games. Tower drops by the guard are mostly unframed or early frames, where a lone hand cannot finish before a raider kills it, so the ruling's own arithmetic says leave. Economy differences vs twe are within batch spread.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+e1ae1665802e` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+e1ae1665802e` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.17 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-213730-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-213730-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.47 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-213905-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.10 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-213907-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.13 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214042-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x3.92 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214046-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.17 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214216-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.32 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214221-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.37 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214351-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.45 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214356-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.42 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214529-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.39 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214532-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214705-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.45 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214707-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.26 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214841-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.39 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-214842-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.45 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-215015-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.53 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-215017-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.30 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-215149-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.14 | ?, ec4a34cf6b+e1ae1665802e | `matches/20261216-215156-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.36 | 4.41 | - | ok |
| t2->4th moho (min) | 3.36 | 4.41 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -29.54 | -37.73 | - | FAIL (worse than release, 94% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 23.75 | - | 0.00 | n/a |
| oldest plant order min | 1.87 | - | - | n/a |
| no t2 by minute 20 | 0.55 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.72 | 0.00 | - | worse, within noise (79% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.70 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.12 | 0.09 | - | ok |
| outlying extractors with no turret | 0.23 | 0.11 | 0.00 | worse, within noise (84% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 187.96 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.50 | 2.70 | - | FAIL (worse than release, 99% of resamples) |
| metal in ground guns at home by minute 5 | 393.00 | 229.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.35 | 0.50 | 0.00 | FAIL (worse than release, 98% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -75.50 | -506.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.70 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 54.65 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.08 | 0.00 | - | worse, within noise (62% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.15 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.20 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.35 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.43 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.50 | 0.05 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 46.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.07 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.43 | 0.55 | - | ok |
| raider repeat kills /10min | 9.80 | 2.89 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.70 | -13.89 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.72 | - | - | n/a |
| lost per killed | 2.47 | 0.92 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.48 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.28 | - | FAIL (worse than release, 95% of resamples) |
| army joins fights late | 0.21 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 87.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.02 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.81 | - | - | n/a |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.32 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.20 | 0.03 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.60 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.13 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 3.51 | 1.84 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.88 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.08 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.01 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.85 | 11.60 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.00 | 92.93 | - | worse, within noise (54% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.00 | -6.20 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2460.00 | -2947.50 | - | worse, within noise (73% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -14.39 | -12.15 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.85 | 2.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.10 | 0.05 | 0.00 | worse, within noise (84% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.08 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.28 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.34 | - | 0.00 | n/a |
| wiped bomber runs | 0.14 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.61 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.59 | - | - | n/a |
| air kills worth less than the plane | 0.71 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.02 | - | 0.00 | n/a |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.06 | -1.35 | - | FAIL (worse than release, 95% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.70 | - | ok |
| army share (neg) | 0.64 | 0.40 | - | ok |
| share of the game stalled on energy | 0.34 | 0.37 | - | ok |
| share of the first 4 minutes stalled on energy | 0.24 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.22 | 0.26 | - | ok |
| -log income at 20 | -3.32 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.07 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.03 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.90 | -7.81 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 790.00 | 841.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.20 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 20 games (20 of our seats, 20 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
