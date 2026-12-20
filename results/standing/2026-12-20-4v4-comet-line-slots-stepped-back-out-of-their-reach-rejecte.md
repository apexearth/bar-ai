<!-- meta {"date": "2026-12-20", "topic": "standing", "title": "4v4 Comet: line slots stepped back out of their reach (rejected)", "games": 4, "W": 0, "L": 0, "w": 0, "l": 4, "inc20": 0.52, "verdict": "Line slots pulled for constructors fell from 45-75% to 15-25%, but income ours/theirs at 20 min 0.42, 0.78, 0.45, 0.56 (mean 0.55 vs 0.86), defence spend unchanged (7-10%), their gun-minutes on our ground 89 (was 51): pulling the line back gave them the ground. Reverted."} -->
# 4v4 Comet: line slots stepped back out of their reach (rejected)

- **Date:** 2026-12-20
- **Topic:** standing
- **Purpose:** A front-line slot inside the enemy's reach walks back toward our side until a constructor can build it.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 0, behind 4; income at 20 min x0.52 ours/theirs
- **Verdict:** Line slots pulled for constructors fell from 45-75% to 15-25%, but income ours/theirs at 20 min 0.42, 0.78, 0.45, 0.56 (mean 0.55 vs 0.86), defence spend unchanged (7-10%), their gun-minutes on our ground 89 (was 51): pulling the line back gave them the ground. Reverted.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `f8a750ab60+3879df86673f` (1 games); Apexperf-lane-perf-standard = `f8a750ab60+3879df86673f` (1 games); Apexplant-lane-plant-standard = `f8a750ab60+3879df86673f` (1 games); Apexunlock-lane-unlock-standard = `f8a750ab60+3879df86673f` (1 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.41 | ?, f8a750ab60+3879df86673f | `matches/20261220-080818-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.76 | ?, f8a750ab60+3879df86673f | `matches/20261220-080826-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.43 | ?, f8a750ab60+3879df86673f | `matches/20261220-080834-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.53 | ?, f8a750ab60+3879df86673f | `matches/20261220-080843-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.73 | 6.83 | - | ok |
| t2->4th moho (min) | 6.59 | 6.83 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.58 | - | 0.00 | n/a |
| -income at T2 start | -23.55 | -36.54 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.50 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.36 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 16.67 | - | 0.00 | n/a |
| oldest plant order min | 2.16 | - | - | n/a |
| no t2 by minute 20 | 0.75 | - | - | n/a |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.31 | 0.00 | - | ok |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| commander lost anywhere | 0.06 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| commander about-turns, minutes 0-10 | 6.56 | 4.38 | - | FAIL (worse than release, 94% of resamples) |
| -commander forward share, min 4-10 | 0.04 | 0.08 | - | ok |
| their gun-minutes on our ground by 20 | 89.00 | 3.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 2.75 | 0.75 | 0.00 | worse, within noise (69% of resamples) |
| constructor trips over a minute, min 0-10 | 56.50 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.17 | 0.15 | - | ok |
| outlying extractors with no turret | 0.36 | 0.24 | 0.00 | worse, within noise (66% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 278.50 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.88 | 0.25 | 0.00 | FAIL (worse than release, 94% of resamples) |
| ground guns at home by minute 5 | 5.94 | 1.75 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 534.38 | 188.44 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.50 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -122.50 | -562.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.94 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 230.00 | 411.88 | - | ok |
| extractors short of the opponent at minute 5 | 3.19 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 3.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 73.69 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.19 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.01 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.12 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.12 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 2.56 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.64 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.58 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 491.25 | 146.88 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.19 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 168.29 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.13 | - | ok |
| gun metal guarding less than its cost | 0.34 | 0.45 | - | ok |
| raider repeat kills /10min | 6.14 | 0.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.35 | -8.58 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.19 | - | - | n/a |
| lost per killed | 4.63 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.56 | -0.03 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.69 | 0.52 | - | FAIL (worse than release, 94% of resamples) |
| army joins fights late | 0.20 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 48.56 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.20 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.73 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.10 | 0.10 | 0.00 | FAIL (worse than release, 94% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.66 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.69 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.24 | 0.10 | 0.00 | worse, within noise (88% of resamples) |
| half-built frames left with nobody building | 0.31 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.02 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.10 | 0.22 | - | worse, within noise (66% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.51 | 4.25 | - | worse, within noise (79% of resamples) |
| advanced constructor elections to repair or reclaim | 0.96 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.32 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.28 | 0.19 | - | ok |
| planner offers of buildings we cannot build | 0.06 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.07 | - | - | n/a |
| -scouts and radar planes built /10min | -0.07 | -1.15 | - | worse, within noise (66% of resamples) |
| -army share in attack groups, min 10-20 | 0.01 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.18 | - | - | n/a |
| minutes without a land lab | 0.65 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.06 | 15.58 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 74.66 | 119.76 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.31 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -552.50 | -1510.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.04 | -9.69 | - | worse, within noise (89% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.81 | 2.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.14 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.12 | 0.12 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.40 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.35 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.89 | - | 0.00 | n/a |
| wiped bomber runs | 0.54 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.88 | 0.65 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.50 | 0.95 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.21 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.18 | 0.16 | 0.00 | ok, short of aim |
| ground given up share | 0.06 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.94 | -1.59 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.61 | 0.77 | - | worse, within noise (85% of resamples) |
| army share (neg) | 0.44 | 0.33 | - | ok |
| share of the game stalled on energy | 0.49 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.32 | 0.27 | - | ok |
| -log income at 20 | -1.97 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.29 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.50 | 0.00 | ok |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.80 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.14 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.46 | 0.53 | - | worse, within noise (74% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 95% of resamples) |
| enemy buildings on our half, min 5-20 | 2.37 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -0.90 | -9.13 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 305.28 | 600.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (42)** over 4 games (16 of our seats, 16 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
