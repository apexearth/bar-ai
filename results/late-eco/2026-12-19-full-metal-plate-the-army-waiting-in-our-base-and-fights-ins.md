<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Full Metal Plate: the army waiting in our base, and fights inside it", "games": 6, "W": 0, "L": 0, "w": 3, "l": 3, "inc20": 0.95, "verdict": "sv: the new term fired (9 atk-unlock saved>0); in the one game they entered our base 35-70 of ours stood within 700 of them. One game had the whole army (358 units) parked behind our start for 5 minutes: the anchor pulled behind our guns at 5.8 min. ng: army median 0.1-0.3 forward instead of -0.06; idle-in-base check 0.42 vs 0.57. Army at minute 20 still behind (0.70 of theirs): the economy, not the stance. Pull-back kept on for now (normal maps unmeasured off)."} -->
# Full Metal Plate: the army waiting in our base, and fights inside it

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** His 12-19 watch game: army idle in the middle of our base, jamming the lanes. sv = C++ cost of buildings a refused group destroys (UnlockPays); ng = sv + the behind-our-guns anchor pull-back off. 20 min vs v0.5.28 at +50.
- **Result:** 6 games: won 0, lost 0, timeouts ahead 3, behind 3; income at 20 min x0.95 ours/theirs
- **Verdict:** sv: the new term fired (9 atk-unlock saved>0); in the one game they entered our base 35-70 of ours stood within 700 of them. One game had the whole army (358 units) parked behind our start for 5 minutes: the anchor pulled behind our guns at 5.8 min. ng: army median 0.1-0.3 forward instead of -0.06; idle-in-base check 0.42 vs 0.57. Army at minute 20 still behind (0.70 of theirs): the economy, not the stance. Pull-back kept on for now (normal maps unmeasured off).
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexunlock-lane-unlock-standard = `65c713bba6+39b4a8aeb189` (3 games); Apexunlock-lane-unlock-standard = `65c713bba6+cde09de47a1a` (3 games)
- **Maps:** Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | l | 20.0 | x0.96 | 3808f5663a+9d4856ba76ea, 65c713bba6+cde09de47a1a | `matches/20261219-021317-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.68 | 3808f5663a+9d4856ba76ea, 65c713bba6+cde09de47a1a | `matches/20261219-021402-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | w | 20.0 | x1.14 | 3808f5663a+9d4856ba76ea, 65c713bba6+cde09de47a1a | `matches/20261219-021448-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.03 | 3808f5663a+9d4856ba76ea, 65c713bba6+39b4a8aeb189 | `matches/20261219-022222-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.94 | 3808f5663a+9d4856ba76ea, 65c713bba6+39b4a8aeb189 | `matches/20261219-022307-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | w | 20.0 | x1.02 | 3808f5663a+9d4856ba76ea, 65c713bba6+39b4a8aeb189 | `matches/20261219-022453-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.90 | 2.44 | - | worse, within noise (60% of resamples) |
| t2->4th moho (min) | 9.52 | 5.73 | 3.00 | FAIL (worse than release, 93% of resamples) |
| lab-job leaves/job | - | 0.86 | 0.00 | n/a |
| -income at T2 start | -87.62 | -206.30 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 5.72 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.36 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 2.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 2.26 | 1.97 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.17 | 6.83 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.77 | 0.67 | - | ok |
| outlying extractors with no turret | 0.67 | 0.67 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.34 | 0.14 | - | FAIL (worse than release, 99% of resamples) |
| mean metal banked, minutes 2 to 15 | 3564.71 | 3611.11 | - | ok |
| second advanced plant framed before the first stood | 0.67 | 0.67 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.17 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 14.17 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.17 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -200.00 | -322.50 | - | worse, within noise (67% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 1.67 | 2.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 345.00 | 816.67 | - | ok |
| extractors short of the opponent at minute 5 | 7.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.00 | 13.83 | - | ok |
| walkers called back before reaching their site by minute 15 | 2.67 | 1.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 9.17 | 6.83 | - | worse, within noise (71% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.98 | 9.25 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 1.00 | - | ok |
| nano turrets started beside two open nano frames | 10.33 | 57.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 11.08 | 18.82 | - | ok |
| basic plants framed by minute 6 | 3.83 | 4.33 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.32 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 1.17 | 2.50 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 214.17 | 24.17 | - | worse, within noise (80% of resamples) |
| constructors owed an escort that hold one (neg) | -0.38 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.00 | 2.17 | 0.00 | ok |
| seconds a fusion takes to build | 101.83 | 122.35 | - | ok |
| economy metal with no gun reaching it | 0.79 | 0.67 | - | worse, within noise (55% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.22 | - | worse, within noise (70% of resamples) |
| raider repeat kills /10min | 0.92 | 0.19 | 0.00 | worse, within noise (72% of resamples) |
| their mex killed /10min (neg) | -0.58 | -2.31 | - | ok |
| their army / ours, 8-12 min | 0.34 | 0.09 | - | ok |
| lost per killed | 1.40 | 1.37 | - | ok |
| reclaimed / killed (neg) | -0.06 | -0.04 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -10.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.21 | - | worse, within noise (81% of resamples) |
| army joins fights late | 0.29 | 0.43 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 64.92 | 7.04 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.17 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.89 | 0.94 | - | ok |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.25 | 0.37 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.33 | 0.46 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.98 | 0.98 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.49 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 8.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.10 | 0.04 | 0.00 | worse, within noise (64% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.67 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 13.83 | 20.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.84 | 0.72 | 0.00 | worse, within noise (56% of resamples) |
| minutes until a lost extractor spot is retaken | 1.06 | -1.90 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.15 | 0.05 | - | worse, within noise (55% of resamples) |
| buildings killed unanswered | 0.09 | 0.00 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.02 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.19 | - | ok |
| army idle in our base while their army is in it | 0.50 | 0.33 | - | worse, within noise (67% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 28.33 | 66.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 118.45 | 134.48 | - | ok |
| basic extractors standing at minute 4 (neg) | -8.83 | -16.33 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3942.50 | -15322.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.71 | -10.02 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 23.00 | 15.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.15 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 10.00 | 10.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.50 | 5.00 | - | ok |
| defence under half its target while buildings die | 0.07 | 0.01 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.50 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.61 | 5.70 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.61 | 0.70 | - | ok |
| air kills worth less than the plane | 0.93 | 0.92 | - | ok |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.50 | 0.50 | 0.00 | ok, short of aim |
| ground given up share | 0.42 | 0.52 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.69 | -1.62 | - | ok |
| advanced lab copies before the gantry | 0.00 | 4.83 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.67 | 0.67 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.85 | 0.90 | - | worse, within noise (60% of resamples) |
| army share (neg) | 0.72 | 0.69 | - | ok |
| share of the game stalled on energy | 0.25 | 0.09 | - | FAIL (worse than release, 97% of resamples) |
| share of the first 4 minutes stalled on energy | 0.10 | 0.06 | - | ok |
| share of the game stalled on metal | 0.03 | 0.04 | - | ok |
| -log income at 20 | -6.44 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.10 | 12.34 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.28 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 96% of resamples) |
| enemy buildings on our half, min 5-20 | 0.07 | 0.07 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.17 | -0.65 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 12661.25 | 10298.61 | 0.00 | worse, within noise (88% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (19)** over 6 games (6 of our seats, 6 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
