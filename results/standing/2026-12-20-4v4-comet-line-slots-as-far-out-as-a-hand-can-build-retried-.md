<!-- meta {"date": "2026-12-20", "topic": "standing", "title": "4v4 Comet: line slots as far out as a hand can build, retried on guard pricing (rejected, 8 games)", "games": 8, "W": 0, "L": 0, "w": 1, "l": 7, "inc20": 0.44, "verdict": "Line slots read as pulled fell to ~15% (40-45%), line guns started 46-50 a game (18), but line sites lose the hand's election to light-tower guards at our own extractors (best job for the hand: corllt 105-173 of 284-378 samples). Front 0.22-0.40 (unchanged), line covered 0-10 of ~140 rounds. Income ours/theirs at 20 min 0.60, 0.21, 0.46, 0.21, 1.34, 0.51, 0.72, 0.40 (mean 0.56; 0.68 before). Reverted."} -->
# 4v4 Comet: line slots as far out as a hand can build, retried on guard pricing (rejected, 8 games)

- **Date:** 2026-12-20
- **Topic:** standing
- **Purpose:** His 12-20: build the line as far out as you can, closer where you cannot, and work toward it. Each line slot inside their reach walks back toward our side until a constructor can build it; recomputed every round so it walks out as their reach recedes. Retried because the first rejection compared against a 0.86 baseline while unchanged builds read 0.53-0.74.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 1, behind 7; income at 20 min x0.44 ours/theirs
- **Verdict:** Line slots read as pulled fell to ~15% (40-45%), line guns started 46-50 a game (18), but line sites lose the hand's election to light-tower guards at our own extractors (best job for the hand: corllt 105-173 of 284-378 samples). Front 0.22-0.40 (unchanged), line covered 0-10 of ~140 rounds. Income ours/theirs at 20 min 0.60, 0.21, 0.46, 0.21, 1.34, 0.51, 0.72, 0.40 (mean 0.56; 0.68 before). Reverted.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `03cd78af08+917f5c596a69` (2 games); Apexperf-lane-perf-standard = `03cd78af08+917f5c596a69` (2 games); Apexplant-lane-plant-standard = `03cd78af08+917f5c596a69` (2 games); Apexunlock-lane-unlock-standard = `03cd78af08+917f5c596a69` (2 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.21 | 03cd78af08+917f5c596a69, ? | `matches/20261221-013956-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.43 | 03cd78af08+917f5c596a69, ? | `matches/20261221-014003-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.20 | 03cd78af08+917f5c596a69, ? | `matches/20261221-014012-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.57 | 03cd78af08+917f5c596a69, ? | `matches/20261221-014020-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.45 | 03cd78af08+917f5c596a69, ? | `matches/20261221-015220-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.70 | 03cd78af08+917f5c596a69, ? | `matches/20261221-015228-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.38 | 03cd78af08+917f5c596a69, ? | `matches/20261221-015236-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.15 | 03cd78af08+917f5c596a69, ? | `matches/20261221-015244-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.67 | 7.22 | - | ok |
| t2->4th moho (min) | 7.49 | 7.22 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.55 | - | 0.00 | n/a |
| -income at T2 start | -23.66 | -33.98 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.91 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.45 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 49.00 | - | 0.00 | n/a |
| oldest plant order min | 2.07 | - | - | n/a |
| no t2 by minute 20 | 0.62 | - | - | n/a |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.22 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.09 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| commander about-turns, minutes 0-10 | 6.19 | 4.44 | - | FAIL (worse than release, 96% of resamples) |
| -commander forward share, min 4-10 | 0.03 | 0.09 | - | worse, within noise (65% of resamples) |
| their gun-minutes on our ground by 20 | 89.00 | 12.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 3.12 | 1.25 | 0.00 | worse, within noise (73% of resamples) |
| constructor trips over a minute, min 0-10 | 42.16 | - | - | n/a |
| mex lost to ticks by 10 min | 0.22 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.21 | 0.14 | - | ok |
| outlying extractors with no turret | 0.33 | 0.23 | 0.00 | worse, within noise (55% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 272.12 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.84 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 6.03 | 1.78 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 555.94 | 175.78 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 3.09 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -145.47 | -469.69 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.16 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 212.81 | 254.69 | - | ok |
| extractors short of the opponent at minute 5 | 3.22 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.59 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| walkers called back before reaching their site by minute 15 | 54.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.28 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.98 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.73 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.82 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.03 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 1.47 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.01 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.03 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.53 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 552.81 | 63.28 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.43 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.78 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 270.72 | - | - | n/a |
| economy metal with no gun reaching it | 0.08 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.31 | 0.38 | - | ok |
| raider repeat kills /10min | 6.34 | 1.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.02 | -8.32 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.30 | - | - | n/a |
| lost per killed | 3.20 | 0.59 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.54 | -0.04 | - | ok |
| bare-hands minutes | 0.06 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.67 | 0.47 | - | FAIL (worse than release, 98% of resamples) |
| army joins fights late | 0.22 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 32.57 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.70 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.77 | 0.14 | 0.00 | FAIL (worse than release, 99% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.72 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.74 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.13 | 0.00 | worse, within noise (74% of resamples) |
| half-built frames left with nobody building | 0.22 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.02 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.69 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.78 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.18 | - | worse, within noise (64% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.04 | 3.17 | - | FAIL (worse than release, 91% of resamples) |
| advanced constructor elections to repair or reclaim | 0.88 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.29 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.29 | 0.23 | - | ok |
| planner offers of buildings we cannot build | 0.06 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.28 | - | - | n/a |
| -scouts and radar planes built /10min | -0.47 | -1.35 | - | ok |
| -army share in attack groups, min 10-20 | 0.01 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.23 | - | - | n/a |
| minutes without a land lab | 0.83 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.50 | 16.45 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.26 | 122.33 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.28 | -5.47 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -1672.50 | - | worse, within noise (89% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.38 | -9.19 | - | FAIL (worse than release, 98% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.75 | 3.69 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.28 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.29 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.06 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 1.35 | - | 0.00 | n/a |
| wiped bomber runs | 0.54 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.56 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.89 | 0.66 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.58 | 0.87 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.24 | 0.23 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.07 | 0.00 | FAIL (worse than release, 90% of resamples) |
| ground given up share | 0.09 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.96 | -1.37 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.53 | - | ok |
| army share (neg) | 0.42 | 0.32 | - | ok |
| share of the game stalled on energy | 0.49 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.11 | 0.06 | - | worse, within noise (51% of resamples) |
| share of the game stalled on metal | 0.35 | 0.27 | - | worse, within noise (88% of resamples) |
| -log income at 20 | -2.82 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.08 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.03 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.22 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.52 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.39 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 96% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 2.35 | 0.60 | 0.00 | worse, within noise (88% of resamples) |
| their basic towers killed /10min (neg) | -1.24 | -8.19 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.38 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 355.56 | 509.72 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (44)** over 8 games (32 of our seats, 32 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
