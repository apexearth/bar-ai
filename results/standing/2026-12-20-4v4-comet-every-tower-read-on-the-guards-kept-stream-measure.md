<!-- meta {"date": "2026-12-20", "topic": "standing", "title": "4v4 Comet: every tower read on the guards' kept-stream measure (kept, 8 games)", "games": 8, "W": 0, "L": 0, "w": 1, "l": 7, "inc20": 0.44, "verdict": "Income ours/theirs at minute 10 1.12, 1.02, 0.67, 1.18, 1.23, 1.07, 0.96, 0.67 (mean 0.99; 0.77 in the 16 games before); at minute 20 1.50, 0.24, 0.19, 0.37, 0.98, 0.95, 0.60, 0.19 (mean 0.63; 0.68 and 0.56 before). Heavy lasers 2.8 a game (0.5), gun mix otherwise unchanged (light towers 65%), front 0.25-0.46, buildings lost min 6-20 57.8k (57.6k). Kept: the opening rose to parity and minute 20 is unchanged; half the games still collapse in minutes 10-20."} -->
# 4v4 Comet: every tower read on the guards' kept-stream measure (kept, 8 games)

- **Date:** 2026-12-20
- **Topic:** standing
- **Purpose:** Market towers (wall, keep, front slots: where v0.5.28 stood its Punishers, wall slots at 0.55 across) entered the planner keeping nothing and scored 0.17-0.44 to a guard's 1.09. Each now carries what it keeps standing on the guards' measure: streams and buildings in its reach, at the raid rate there, times the share of the raid its fire stops (PnGunKeptAt).
- **Result:** 8 games: won 0, lost 0, timeouts ahead 1, behind 7; income at 20 min x0.44 ours/theirs
- **Verdict:** Income ours/theirs at minute 10 1.12, 1.02, 0.67, 1.18, 1.23, 1.07, 0.96, 0.67 (mean 0.99; 0.77 in the 16 games before); at minute 20 1.50, 0.24, 0.19, 0.37, 0.98, 0.95, 0.60, 0.19 (mean 0.63; 0.68 and 0.56 before). Heavy lasers 2.8 a game (0.5), gun mix otherwise unchanged (light towers 65%), front 0.25-0.46, buildings lost min 6-20 57.8k (57.6k). Kept: the opening rose to parity and minute 20 is unchanged; half the games still collapse in minutes 10-20.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `b9d5a354e8+561a70793fad` (2 games); Apexperf-lane-perf-standard = `b9d5a354e8+561a70793fad` (2 games); Apexplant-lane-plant-standard = `b9d5a354e8+561a70793fad` (2 games); Apexunlock-lane-unlock-standard = `b9d5a354e8+561a70793fad` (2 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.22 | ?, b9d5a354e8+561a70793fad | `matches/20261221-050920-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.18 | ?, b9d5a354e8+561a70793fad | `matches/20261221-050928-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.32 | ?, b9d5a354e8+561a70793fad | `matches/20261221-050936-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.31 | ?, b9d5a354e8+561a70793fad | `matches/20261221-050944-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.91 | ?, b9d5a354e8+561a70793fad | `matches/20261221-052306-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.55 | ?, b9d5a354e8+561a70793fad | `matches/20261221-052314-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.19 | ?, b9d5a354e8+561a70793fad | `matches/20261221-052322-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.88 | ?, b9d5a354e8+561a70793fad | `matches/20261221-052330-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.90 | 6.46 | - | ok |
| t2->4th moho (min) | 7.13 | 6.46 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -23.48 | -33.80 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.44 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.26 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 8.33 | - | 0.00 | n/a |
| oldest plant order min | 2.28 | - | - | n/a |
| no t2 by minute 20 | 0.50 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.19 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.06 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| commander about-turns, minutes 0-10 | 6.53 | 4.69 | - | FAIL (worse than release, 93% of resamples) |
| -commander forward share, min 4-10 | 0.02 | 0.09 | - | worse, within noise (81% of resamples) |
| their gun-minutes on our ground by 20 | 44.25 | 24.25 | - | worse, within noise (68% of resamples) |
| their extractors on our ground at minute 10 | 1.88 | 1.12 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 41.06 | - | - | n/a |
| mex lost to ticks by 10 min | 0.09 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.18 | 0.14 | - | ok |
| outlying extractors with no turret | 0.30 | 0.18 | 0.00 | worse, within noise (60% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 242.55 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.84 | 0.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 6.12 | 2.00 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 593.28 | 193.12 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 3.22 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -116.88 | -459.06 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.53 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 224.38 | 300.62 | - | ok |
| extractors short of the opponent at minute 5 | 3.03 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.03 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 56.47 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.41 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.40 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.40 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.09 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 2.12 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.09 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.54 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 788.44 | 27.34 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.48 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.34 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 247.04 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.43 | 0.38 | - | ok |
| raider repeat kills /10min | 5.94 | 1.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.15 | -8.70 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.05 | - | - | n/a |
| lost per killed | 4.32 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.56 | -0.04 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.70 | 0.46 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.24 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 25.99 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.13 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.76 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.26 | 0.26 | 0.00 | FAIL (worse than release, 99% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.77 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.74 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.22 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.75 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.16 | 0.17 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.66 | 4.03 | - | ok |
| advanced constructor elections to repair or reclaim | 0.70 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.26 | 0.17 | - | FAIL (worse than release, 99% of resamples) |
| army idle in our base while their army is in it | 0.28 | 0.34 | - | ok |
| planner offers of buildings we cannot build | 0.06 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.12 | - | - | n/a |
| -scouts and radar planes built /10min | -0.46 | -1.01 | - | ok |
| -army share in attack groups, min 10-20 | 0.02 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.12 | - | - | n/a |
| minutes without a land lab | 0.19 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.28 | 17.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 73.46 | 112.11 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.59 | -5.47 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -747.50 | -1322.50 | - | worse, within noise (85% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.26 | -9.68 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.66 | 4.09 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.05 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.15 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.23 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.02 | - | 0.00 | n/a |
| wiped bomber runs | 0.60 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.71 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.81 | 0.67 | - | worse, within noise (86% of resamples) |
| air kills worth less than the plane | 0.68 | 0.94 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.32 | 0.25 | 0.00 | worse, within noise (58% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| ground given up share | 0.08 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.05 | -1.49 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.72 | - | ok |
| army share (neg) | 0.43 | 0.34 | - | ok |
| share of the game stalled on energy | 0.52 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.08 | 0.05 | - | ok |
| share of the game stalled on metal | 0.39 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -2.79 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.17 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | 0.06 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.03 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.16 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.51 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.75 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.51 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.53 | - | FAIL (worse than release, 96% of resamples) |
| enemy buildings on our half, min 5-20 | 1.57 | 1.25 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.40 | -7.53 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 419.44 | 541.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (41)** over 8 games (32 of our seats, 32 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
