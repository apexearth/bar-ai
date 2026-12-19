<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Generators credited with the unstarted plant score their feed unlocks (PnFeedDeps)", "games": 8, "W": 0, "L": 1, "w": 0, "l": 7, "inc20": 0.36, "verdict": "Rejected, reverted: 0 ahead, 1 lost, 7 behind, income at 20 min x0.36 (today's build x1.00, 3 ahead / 5 behind). Energy at 2 min rose (70-117 vs 49-97) but income at 10 min fell (mean 31 vs their 47; before 34 vs 42) and extractors at 6 min did not rise (6-16 vs their 14-28). The opening energy gap is real but not what holds extractors back. Losses turned in the opening: behind on extractors from minute 4-6 in every game."} -->
# Generators credited with the unstarted plant score their feed unlocks (PnFeedDeps)

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** Opening: the plant went before any generator and its line stalled every build; credit each unstarted generator with the rise in each unstarted plant's start score from the share of its feed it brings. vs v0.5.28, four maps, +0, 20 min.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 0, behind 7; income at 20 min x0.36 ours/theirs
- **Verdict:** Rejected, reverted: 0 ahead, 1 lost, 7 behind, income at 20 min x0.36 (today's build x1.00, 3 ahead / 5 behind). Energy at 2 min rose (70-117 vs 49-97) but income at 10 min fell (mean 31 vs their 47; before 34 vs 42) and extractors at 6 min did not rise (6-16 vs their 14-28). The opening energy gap is real but not what holds extractors back. Losses turned in the opening: behind on extractors from minute 4-6 in every game.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `02d38f8407+3810f9ede90e` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.64 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-194507-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.79 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-194637-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.66 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-194807-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 19.58 | - | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-194937-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.02 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-195107-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.18 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-195237-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.84 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-195408-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.79 | 02d38f8407+3810f9ede90e, 3808f5663a+9d4856ba76ea | `matches/20261219-195538-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.91 | 3.67 | - | ok |
| t2->4th moho (min) | 3.19 | 4.60 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -36.71 | -33.84 | - | ok |
| adv plant frame x | - | 1.82 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.55 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.57 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.29 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 3.09 | 2.92 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 3.38 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander about-turns, minutes 0-10 | 6.50 | 3.50 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 1.00 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| extractors with no turret reaching them | 0.45 | 0.28 | - | worse, within noise (89% of resamples) |
| outlying extractors with no turret | 0.57 | 0.31 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.01 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 183.57 | 621.71 | - | ok |
| second advanced plant framed before the first stood | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| no anti-air standing when enemy air came | 0.25 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.88 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 78.75 | 138.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -466.25 | -468.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.12 | 3.25 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 132.50 | 138.75 | - | ok |
| extractors short of the opponent at minute 5 | 4.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.38 | 0.00 | - | worse, within noise (75% of resamples) |
| walkers called back before reaching their site by minute 15 | 26.38 | 63.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.88 | 0.62 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.20 | 2.65 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.62 | 5.38 | - | ok |
| nano turrets started beside two open nano frames | 0.50 | 2.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.84 | 4.47 | - | worse, within noise (55% of resamples) |
| basic plants framed by minute 6 | 1.50 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.36 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.25 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 51.25 | 256.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.41 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.38 | 0.12 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 100.00 | 224.67 | - | ok |
| economy metal with no gun reaching it | 0.34 | 0.15 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.59 | 0.52 | - | ok |
| raider repeat kills /10min | 9.85 | 6.25 | 0.00 | worse, within noise (86% of resamples) |
| their mex killed /10min (neg) | -9.61 | -10.90 | - | ok |
| their army / ours, 8-12 min | 0.53 | 0.69 | - | ok |
| lost per killed | 1.73 | 1.37 | - | worse, within noise (72% of resamples) |
| reclaimed / killed (neg) | -0.30 | -0.21 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.39 | - | ok |
| army joins fights late | 0.22 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 166.15 | 14.51 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.58 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.85 | - | ok |
| building metal killed beside an idle escort | 0.28 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.00 | 0.56 | 0.00 | worse, within noise (72% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.76 | 0.76 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.69 | 0.00 | FAIL (worse than release, 98% of resamples) |
| tower frames started and never finished | 0.22 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | 1.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.00 | 0.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.24 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.70 | 0.40 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 3.94 | 2.65 | - | worse, within noise (74% of resamples) |
| advanced constructor elections to repair or reclaim | - | 0.00 | - | n/a |
| buildings killed unanswered | 0.11 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.32 | 0.44 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.10 | - | worse, within noise (66% of resamples) |
| -scouts and radar planes built /10min | -3.00 | -7.22 | - | FAIL (worse than release, 96% of resamples) |
| -army share in attack groups, min 10-20 | 0.09 | 0.20 | - | worse, within noise (80% of resamples) |
| -fighters guarding per bomber sortie | -0.14 | -0.44 | - | worse, within noise (62% of resamples) |
| minutes without a land lab | 0.84 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 5.38 | 8.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 100.22 | 117.49 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.75 | -9.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2400.00 | -1272.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.28 | -10.40 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.62 | 6.25 | 0.00 | worse, within noise (60% of resamples) |
| share of started buildings dropped | 0.12 | 0.06 | 0.00 | worse, within noise (82% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.50 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.71 | 1.25 | - | ok |
| defence under half its target while buildings die | 0.34 | 0.28 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.38 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.49 | 13.13 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.63 | 0.33 | - | worse, within noise (87% of resamples) |
| air kills worth less than the plane | 0.62 | 0.54 | - | worse, within noise (62% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.03 | 0.17 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.08 | 0.00 | worse, within noise (60% of resamples) |
| ground given up share | 0.19 | 0.16 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.27 | -1.21 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.25 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.57 | 0.68 | - | worse, within noise (78% of resamples) |
| army share (neg) | 0.39 | 0.31 | - | ok |
| share of the game stalled on energy | 0.54 | 0.43 | - | worse, within noise (79% of resamples) |
| share of the first 4 minutes stalled on energy | 0.23 | 0.09 | - | FAIL (worse than release, 93% of resamples) |
| share of the game stalled on metal | 0.49 | 0.33 | - | FAIL (worse than release, 93% of resamples) |
| -log income at 20 | -3.93 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.06 | - | worse, within noise (76% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.88 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.62 | 41.10 | - | ok |
| same costly building started again unpaid /10min | 0.07 | 0.76 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.37 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.34 | 0.43 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.53 | -2.64 | - | ok |
| largest unit type, share of army metal | 0.39 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 173.25 | 529.17 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 8 games (8 of our seats, 8 release seats); 40 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
