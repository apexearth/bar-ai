<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Extractor counted at its bare keep in the plan, vs BARb hard, Red Comet +0, 20 min", "games": 10, "W": 0, "L": 1, "w": 1, "l": 8, "inc20": 0.34, "verdict": "Mechanism moved, result did not. Forward extractors (fwd 0.2-0.5) with a gun within 60 s 36% -> 44% (BARb 71%), deaths 7.4 -> 6.2 a game, guard elections lost to another extractor 28% -> 15%. Extractors at 20 min 9.9 vs 19.0, income x0.36 (baselines x0.37-0.79), 1 lost. Kept for the combined batch with the home-prior fix."} -->
# Extractor counted at its bare keep in the plan, vs BARb hard, Red Comet +0, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** The plan read a new bare extractor's full yield as permanent and credited its guard only the raided share, so the next extractor outranked every guard. PlanPowerOf now multiplies a bare extractor's yield by PnBareKeep.
- **Result:** 10 games: won 0, lost 1, timeouts ahead 1, behind 8; income at 20 min x0.34 ours/theirs
- **Verdict:** Mechanism moved, result did not. Forward extractors (fwd 0.2-0.5) with a gun within 60 s 36% -> 44% (BARb 71%), deaths 7.4 -> 6.2 a game, guard elections lost to another extractor 28% -> 15%. Extractors at 20 min 9.9 vs 19.0, income x0.36 (baselines x0.37-0.79), 1 lost. Kept for the combined batch with the home-prior fix.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `44c4f27531+5f97f1a17e11` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-030822-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-031015-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.19 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-031200-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.22 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-031347-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.48 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-031540-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.06 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-031745-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.51 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-031952-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.94 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-032202-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.41 | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-032418-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.64 | - | 44c4f27531+5f97f1a17e11, ? | `matches/20261217-032641-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.89 | 4.44 | - | ok |
| t2->4th moho (min) | 4.12 | 4.44 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -26.59 | -40.11 | - | FAIL (worse than release, 92% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.57 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 6.25 | - | 0.00 | n/a |
| oldest plant order min | 2.03 | - | - | n/a |
| no t2 by minute 20 | 0.33 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.10 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander about-turns, minutes 0-10 | 6.50 | 3.20 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 2.00 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.10 | 0.07 | - | ok |
| outlying extractors with no turret | 0.19 | 0.07 | 0.00 | worse, within noise (80% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| minutes spilling before a gantry, from 15 | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 127.26 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.70 | 3.00 | - | worse, within noise (88% of resamples) |
| metal in ground guns at home by minute 5 | 431.00 | 255.00 | - | FAIL (worse than release, 97% of resamples) |
| radars and ground guns standing by minute 2 | 2.00 | 0.70 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -67.00 | -418.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.40 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 45.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.48 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.20 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.54 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.35 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.70 | 0.10 | 0.00 | worse, within noise (62% of resamples) |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.15 | 0.03 | - | worse, within noise (65% of resamples) |
| gun metal guarding less than its cost | 0.43 | 0.52 | - | ok |
| raider repeat kills /10min | 8.34 | 2.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.47 | -11.28 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.74 | - | - | n/a |
| lost per killed | 2.10 | 0.73 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.51 | -0.19 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.26 | - | worse, within noise (62% of resamples) |
| army joins fights late | 0.24 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 103.70 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.77 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.84 | - | - | n/a |
| building metal killed beside an idle escort | 0.25 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.71 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.62 | 0.11 | 0.00 | FAIL (worse than release, 95% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.52 | 0.31 | 0.00 | worse, within noise (90% of resamples) |
| tower frames started and never finished | 0.21 | 0.11 | 0.00 | worse, within noise (48% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.31 | - | worse, within noise (61% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.68 | 1.85 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.97 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.10 | 13.20 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.69 | 77.45 | - | FAIL (worse than release, 93% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.20 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1670.00 | -2295.00 | - | worse, within noise (60% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -13.78 | -12.14 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.30 | 1.70 | 0.00 | worse, within noise (74% of resamples) |
| share of started buildings dropped | 0.07 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.21 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.43 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.37 | - | - | n/a |
| air kills worth less than the plane | 0.79 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.08 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.79 | -1.54 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.74 | - | ok |
| army share (neg) | 0.55 | 0.35 | - | ok |
| share of the game stalled on energy | 0.38 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.28 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.29 | 0.30 | - | ok |
| -log income at 20 | -3.46 | - | - | n/a |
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
| their basic towers killed /10min (neg) | -2.20 | -7.28 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1037.50 | 837.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.10 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 10 games (10 of our seats, 10 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
