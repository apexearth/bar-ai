<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "A bare extractor's death priced as a rebuy", "games": 8, "W": 0, "L": 1, "w": 3, "l": 4, "inc20": 0.61, "verdict": "nw: income at minute 8 mean 32 (nk 28.5, nf 21), extractors 7-19 (nf 6-13); extractors with no turret 0.44 (nk 0.57, nf 0.39); lost to ticks by 10 min 1.25 (nf 2.25); metal at minute 20 mean 146 (nf 132). Minute 5 unchanged (3-7). One Comet game collapsed as in every build. nk dropped guard towers (def by minute 10 0-570) and lost a game to a pawn rush; nw kept."} -->
# A bare extractor's death priced as a rebuy

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Opening on Comet Catcher vs BARb hard: 4-6 extractors at minute 5 to v0.5.28's 12-13. PnBareKeep read a death as the stream lost for the whole 900 s horizon (home spots kept 0.28 of 3.44 m/s). Now each expected death (spaced by life + downtime) costs the extractor's metal, its energy at the conversion rate, the hand's walk out, build and walk back at the walk price, and the yield missed while down. The guard's separate rebuy term folded in; the pair's gun-first test reads the bare life. nk = without the hand's time; nw = with it. Compare nf (guard-tower fix only) and nc.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 3, behind 4; income at 20 min x0.61 ours/theirs
- **Verdict:** nw: income at minute 8 mean 32 (nk 28.5, nf 21), extractors 7-19 (nf 6-13); extractors with no turret 0.44 (nk 0.57, nf 0.39); lost to ticks by 10 min 1.25 (nf 2.25); metal at minute 20 mean 146 (nf 132). Minute 5 unchanged (3-7). One Comet game collapsed as in every build. nk dropped guard towers (def by minute 10 0-570) and lost a game to a pawn rush; nw kept.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `914a5e6f9a+1ba2c29a8d92` (4 games); Apexplant-lane-plant-standard = `914a5e6f9a+dde335d6ceae` (4 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Tangerine_Remake 1.0
- **Sides:** Cortex/Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 50 --speed 20 --sides Cortex,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | w | 20.0 | x1.83 | 914a5e6f9a+dde335d6ceae, ? | `matches/20261219-045405-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.17 | 914a5e6f9a+dde335d6ceae, ? | `matches/20261219-045609-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.02 | 914a5e6f9a+dde335d6ceae, ? | `matches/20261219-045827-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.72 | 914a5e6f9a+dde335d6ceae, ? | `matches/20261219-050026-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | L | 19.08 | - | 914a5e6f9a+1ba2c29a8d92, ? | `matches/20261219-050424-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.85 | 914a5e6f9a+1ba2c29a8d92, ? | `matches/20261219-050554-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.79 | 914a5e6f9a+1ba2c29a8d92, ? | `matches/20261219-050753-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.83 | 914a5e6f9a+1ba2c29a8d92, ? | `matches/20261219-050948-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.02 | 6.57 | - | ok |
| t2->4th moho (min) | 7.01 | 6.57 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -42.02 | -45.90 | - | worse, within noise (63% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.30 | - | - | n/a |
| no t2 by minute 20 | 0.29 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| commander about-turns, minutes 0-10 | 8.50 | 5.00 | - | FAIL (worse than release, 97% of resamples) |
| mex lost to ticks by 10 min | 1.38 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.50 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.60 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.01 | - | worse, within noise (56% of resamples) |
| mean metal banked, minutes 2 to 15 | 549.15 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.88 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 78.75 | 106.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -135.00 | -492.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 1.50 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 397.50 | 532.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 44.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 3.62 | 0.00 | - | worse, within noise (88% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.80 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.50 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.50 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 4.75 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| nano turrets started beside two open nano frames | 3.25 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.73 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.67 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 251.25 | 25.00 | - | worse, within noise (89% of resamples) |
| constructors owed an escort that hold one (neg) | -0.43 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 151.03 | - | - | n/a |
| economy metal with no gun reaching it | 0.41 | 0.14 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.52 | 0.48 | - | ok |
| raider repeat kills /10min | 13.46 | 1.81 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.70 | -18.19 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.02 | - | - | n/a |
| lost per killed | 3.19 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.40 | -0.07 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.41 | - | ok |
| army joins fights late | 0.28 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 254.53 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.76 | - | - | n/a |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.13 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.12 | 0.00 | worse, within noise (75% of resamples) |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.02 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.52 | 2.20 | - | FAIL (worse than release, 97% of resamples) |
| advanced constructor elections to repair or reclaim | 0.34 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.24 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.32 | 0.57 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| minutes without a land lab | 0.68 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.62 | 13.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 76.44 | 112.31 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -5.88 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1495.00 | -4165.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.09 | -9.31 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.88 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.09 | 0.01 | 0.00 | worse, within noise (84% of resamples) |
| minutes at 200+ metal income with no gantry | 1.25 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.62 | 1.12 | - | ok |
| defence under half its target while buildings die | 0.46 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.42 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.14 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.23 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.54 | - | - | n/a |
| air kills worth less than the plane | 1.00 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.07 | - | 0.00 | n/a |
| ground given up share | 0.29 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.28 | -1.76 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.78 | - | ok |
| army share (neg) | 0.49 | 0.34 | - | ok |
| share of the game stalled on energy | 0.42 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.23 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.32 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.23 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.25 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.62 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.52 | - | worse, within noise (50% of resamples) |
| enemy buildings on our half, min 5-20 | 1.09 | 0.91 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.50 | -4.51 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1221.50 | 1458.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (34)** over 8 games (8 of our seats, 8 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
