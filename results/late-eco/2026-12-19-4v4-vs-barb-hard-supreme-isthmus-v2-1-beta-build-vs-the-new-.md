<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "4v4 vs BARb hard, Supreme Isthmus v2.1: beta build vs the new build", "games": 3, "W": 0, "L": 0, "w": 0, "l": 3, "inc20": 0.73, "verdict": "Both lose on economy to BARb hard 4v4 (time limit, behind). Metal spent ours/theirs: beta 0.61, new 0.77 and 0.69; losses ~2:1 against us in all. Attack-group share ~0 on every seat: the armies sit in RAID tasks, which the C++ bar does not touch -- the next cause to fix. Deployed the new build to lane-beta."} -->
# 4v4 vs BARb hard, Supreme Isthmus v2.1: beta build vs the new build

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** His asks: concentrated attacks, T3 defences, bombers with fighters. The new build (attack bar, line-gun reach, bomber cover, opening fixes) against the beta build he plays, same setup.
- **Result:** 3 games: won 0, lost 0, timeouts ahead 0, behind 3; income at 20 min x0.73 ours/theirs
- **Verdict:** Both lose on economy to BARb hard 4v4 (time limit, behind). Metal spent ours/theirs: beta 0.61, new 0.77 and 0.69; losses ~2:1 against us in all. Attack-group share ~0 on every seat: the armies sit in RAID tasks, which the C++ bar does not touch -- the next cause to fix. Deployed the new build to lane-beta.
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexbeta-lane-beta-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexbeta-lane-beta-standard = `94c5839f0c+843bc3d2077b` (1 games); Apexunlock-lane-unlock-standard = `b839db6ad0+fbc784a0eaf0` (2 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexbeta:lane-beta:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --boxes lr --minutes 30 --handicap 0 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 30.0 | x0.79 | 94c5839f0c+843bc3d2077b, ? | `matches/20261219-084952-Apexbeta-lane-beta-standard_vs_BARb-stable-hard` |
| 1 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 30.0 | x0.57 | ?, b839db6ad0+fbc784a0eaf0 | `matches/20261219-085052-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 30.0 | x0.86 | ?, b839db6ad0+fbc784a0eaf0 | `matches/20261219-084030-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.34 | 9.87 | - | ok |
| t2->4th moho (min) | 7.00 | 9.87 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -20.11 | -27.20 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 1.12 | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.18 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 4.40 | - | - | n/a |
| no t2 by minute 20 | 0.08 | 0.25 | - | ok |
| frozen minutes | 0.17 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.83 | 3.42 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.25 | 0.08 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.32 | 0.24 | - | ok |
| outlying extractors with no turret | 0.59 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 115.42 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.92 | 0.33 | 0.00 | worse, within noise (87% of resamples) |
| ground guns at home by minute 5 | 1.50 | 1.75 | - | ok |
| metal in ground guns at home by minute 5 | 127.50 | 157.50 | - | ok |
| radars and ground guns standing by minute 2 | 1.00 | 0.33 | 0.00 | FAIL (worse than release, 98% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -29.17 | -250.42 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.67 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 57.50 | 191.67 | - | ok |
| extractors short of the opponent at minute 5 | 2.08 | 0.25 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 2.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 50.08 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.10 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.67 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.67 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.83 | 0.00 | - | worse, within noise (88% of resamples) |
| nano turrets started beside two open nano frames | 0.67 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.86 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.42 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 64.17 | 0.00 | - | worse, within noise (73% of resamples) |
| constructors owed an escort that hold one (neg) | -0.29 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 129.50 | - | - | n/a |
| economy metal with no gun reaching it | 0.28 | 0.12 | - | worse, within noise (86% of resamples) |
| gun metal guarding less than its cost | 0.41 | 0.54 | - | ok |
| raider repeat kills /10min | 4.56 | 1.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.32 | -8.07 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.81 | - | - | n/a |
| lost per killed | 2.62 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.52 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.69 | 0.59 | - | worse, within noise (86% of resamples) |
| army joins fights late | 0.20 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 180.91 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.87 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.58 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.90 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.60 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.08 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 30.22 | 26.21 | 0.00 | worse, within noise (77% of resamples) |
| fusions standing at the first advanced fusion | 1.33 | - | - | n/a |
| minutes with fighters owed and no air plant | 2.42 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.58 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 8.45 | 5.09 | - | worse, within noise (86% of resamples) |
| advanced constructor elections to repair or reclaim | 0.61 | - | - | n/a |
| buildings killed unanswered | 0.22 | 0.46 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.40 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.03 | - | ok |
| army idle in our base while their army is in it | 0.52 | 0.58 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -14.06 | -1.31 | - | ok |
| -army share in attack groups, min 10-20 | 0.04 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.14 | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 6.67 | 19.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 103.44 | 144.12 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.58 | -4.42 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1577.50 | -4737.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.16 | -15.26 | - | worse, within noise (73% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.17 | 4.75 | 0.00 | worse, within noise (72% of resamples) |
| share of started buildings dropped | 0.13 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.17 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.17 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.38 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.33 | 0.00 | ok |
| minutes without a converter | 0.40 | - | 0.00 | n/a |
| wiped bomber runs | 0.49 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 6.16 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.86 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.77 | 0.89 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.44 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.08 | 0.00 | ok, short of aim |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.57 | -1.30 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.69 | - | ok |
| army share (neg) | 0.47 | 0.41 | - | ok |
| share of the game stalled on energy | 0.62 | 0.56 | - | worse, within noise (65% of resamples) |
| share of the first 4 minutes stalled on energy | 0.36 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.57 | 0.54 | - | ok |
| -log income at 20 | -3.55 | -3.82 | - | worse, within noise (73% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | 0.02 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 9.07 | 13.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.17 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.08 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.14 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.38 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.47 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 2.17 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -0.41 | -4.52 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 582.14 | 626.79 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (33)** over 3 games (12 of our seats, 12 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
