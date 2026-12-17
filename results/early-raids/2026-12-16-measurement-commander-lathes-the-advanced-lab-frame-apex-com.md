<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Measurement: commander lathes the advanced-lab frame (apex_com_t2frame=1) vs BARb hard, Red Comet +0", "games": 10, "W": 0, "L": 0, "w": 3, "l": 7, "inc20": 0.79, "verdict": "Promising, being re-run with a clean baseline (ct2b vs base). x0.79 at 20 min (army-return batches x0.51), constructors lost by 14 2.4 vs 3.0-3.9. Where a frame stood he built 34-61% of it and it finished in 51-103 s (BARb 77-146 s); but in 4 of 10 games the lab made nothing by 20: frames dropped at 0% or killed at 44-68% (Rockos, Bulldogs, Samsons) before he reached them. The lab still makes mostly advanced constructors: T2 combat metal by 20 738 vs BARb 3,054."} -->
# Measurement: commander lathes the advanced-lab frame (apex_com_t2frame=1) vs BARb hard, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Upside check for the help price: when an advanced-plant frame stands the commander assists it (forced, off by default). Same code as the army-return batches otherwise (army row reverted afterwards).
- **Result:** 10 games: won 0, lost 0, timeouts ahead 3, behind 7; income at 20 min x0.79 ours/theirs
- **Verdict:** Promising, being re-run with a clean baseline (ct2b vs base). x0.79 at 20 min (army-return batches x0.51), constructors lost by 14 2.4 vs 3.0-3.9. Where a frame stood he built 34-61% of it and it finished in 51-103 s (BARb 77-146 s); but in 4 of 10 games the lab made nothing by 20: frames dropped at 0% or killed at 44-68% (Rockos, Bulldogs, Samsons) before he reached them. The lab still makes mostly advanced constructors: T2 combat metal by 20 738 vs BARb 3,054.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7573e8fcc0+2c02174aec2d` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada --ai-option apex_com_t2frame=1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-015121-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.71 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-015302-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.99 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-015443-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.80 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-015625-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.46 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-015807-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-015949-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.89 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-020128-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.47 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-020310-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.52 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-020455-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.46 | 7573e8fcc0+2c02174aec2d, ? | `matches/20261217-020640-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.78 | 3.42 | - | ok |
| t2->4th moho (min) | 2.78 | 3.42 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -31.83 | -39.03 | - | worse, within noise (84% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 16.00 | - | 0.00 | n/a |
| oldest plant order min | 1.72 | - | - | n/a |
| no t2 by minute 20 | 0.40 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.90 | 0.00 | - | worse, within noise (82% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.30 | 4.20 | - | worse, within noise (47% of resamples) |
| mex lost to ticks by 10 min | 1.90 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.11 | 0.08 | - | ok |
| outlying extractors with no turret | 0.18 | 0.10 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 174.99 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.20 | 3.10 | - | worse, within noise (54% of resamples) |
| metal in ground guns at home by minute 5 | 357.00 | 263.50 | - | worse, within noise (83% of resamples) |
| radars and ground guns standing by minute 2 | 1.60 | 0.70 | 0.00 | FAIL (worse than release, 92% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -30.00 | -368.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.60 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| walkers called back before reaching their site by minute 15 | 41.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.10 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.03 | 0.00 | - | worse, within noise (54% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.30 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.04 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.32 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.40 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 181.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.02 | - | ok |
| gun metal guarding less than its cost | 0.49 | 0.51 | - | ok |
| raider repeat kills /10min | 6.70 | 3.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -6.65 | -10.33 | - | worse, within noise (90% of resamples) |
| their army / ours, 8-12 min | 0.78 | - | - | n/a |
| lost per killed | 1.80 | 1.05 | - | worse, within noise (88% of resamples) |
| reclaimed / killed (neg) | -0.51 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.31 | - | ok |
| army joins fights late | 0.23 | 0.19 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 107.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.64 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.29 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.05 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.60 | 0.11 | 0.00 | FAIL (worse than release, 94% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.58 | 0.38 | 0.00 | worse, within noise (84% of resamples) |
| tower frames started and never finished | 0.17 | 0.13 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.23 | 0.23 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.48 | 1.48 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.06 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.20 | 10.40 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.29 | 100.03 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.30 | -6.30 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2190.00 | -3112.50 | - | worse, within noise (71% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.25 | -13.23 | - | worse, within noise (49% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.80 | 1.90 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.06 | 0.04 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.14 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.24 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.38 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.22 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air kills worth less than the plane | 0.65 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.03 | - | 0.00 | n/a |
| ground given up share | 0.15 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.90 | -1.29 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.73 | - | ok |
| army share (neg) | 0.59 | 0.39 | - | ok |
| share of the game stalled on energy | 0.36 | 0.39 | - | ok |
| share of the first 4 minutes stalled on energy | 0.25 | 0.09 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on metal | 0.25 | 0.29 | - | ok |
| -log income at 20 | -3.73 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.23 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.15 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.65 | -6.83 | - | FAIL (worse than release, 99% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 672.50 | 870.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.20 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 10 games (10 of our seats, 10 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
