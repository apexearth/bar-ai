<!-- meta {"date": "2026-12-17", "topic": "late-eco", "title": "Economy rows scored by improvement over no start: no first lab, 0/16 vs BARb hard", "games": 16, "W": 0, "L": 16, "w": 0, "l": 0, "inc20": 0.06, "verdict": "Reverted: the first lab's plan is slower than the base at minute 0, so it scored zero and the commander built no plant in 15 of 16 games; income at minute 20 was 0.07 of BARb's against 1.21 for the old code (eo, 8 games)"} -->
# Economy rows scored by improvement over no start: no first lab, 0/16 vs BARb hard

- **Date:** 2026-12-17
- **Topic:** late-eco
- **Purpose:** Score an economy build by what it takes off the plan with no start (base - eta over the best move's), so builds that shorten nothing (late wind and solars with 9k E/s spilled) score zero; carried with the spill-priced generators, the rising-lab lift, the fighter-owed air plant and the measured nuke rate
- **Result:** 16 games: won 0, lost 16, timeouts ahead 0, behind 0; income at 20 min x0.06 ours/theirs
- **Verdict:** Reverted: the first lab's plan is slower than the base at minute 0, so it scored zero and the commander built no plant in 15 of 16 games; income at minute 20 was 0.07 of BARb's against 1.21 for the old code (eo, 8 games)
- **Game build tested:** test-32279-1d0dc3b (16 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `42efa1a1cb+8a34c730ac24` (8 games); Apexunlock-lane-unlock-standard = `42efa1a1cb+8a34c730ac24` (8 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 28.81 | x0.19 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-063813-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 32.69 | x0.04 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064054-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 25.68 | x0.01 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064335-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | L | 12.97 | - | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064527-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 27.34 | x0.05 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064637-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | L | 38.17 | x0.23 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064850-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 37.56 | x0.01 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-065204-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 26.97 | x0.27 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-065431-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 14.04 | - | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-063813-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Tangerine_Remake 1.0 | Cortex | None | 0 | L | 24.07 | x0.13 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-063941-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 10.18 | - | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064149-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 34.57 | x0.01 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064247-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 24.35 | x0.06 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064522-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 32.7 | x0.10 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-064723-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 18.34 | - | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-065026-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Armada | None | 0 | L | 28.88 | x0.07 | 42efa1a1cb+8a34c730ac24, ? | `matches/20261218-065152-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.55 | 14.54 | - | ok |
| t2->4th moho (min) | 14.25 | 14.54 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -16.14 | -50.57 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| base lost /covered min | 54.58 | - | 0.00 | n/a |
| oldest plant order min | 2.03 | - | - | n/a |
| no t2 by minute 20 | 0.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 10.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| com minutes on their half | 1.41 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| com lost on their half | 0.19 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| commander lost anywhere | 0.81 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.00 | 3.94 | - | worse, within noise (50% of resamples) |
| mex lost to ticks by 10 min | 2.06 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.67 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.75 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.56 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| mean metal banked, minutes 2 to 15 | 968.79 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.50 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| ground guns at home by minute 5 | 0.81 | 0.62 | - | ok |
| metal in ground guns at home by minute 5 | 70.62 | 55.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.19 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -15.62 | -318.75 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 6.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 7.94 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 0.00 | 540.00 | - | ok |
| extractors short of the opponent at minute 5 | 2.19 | 0.50 | 0.00 | worse, within noise (85% of resamples) |
| extractor trips dropped by minute 5 | 0.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 3.88 | 0.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.00 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.06 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.76 | 0.00 | - | ok |
| basic plants framed by minute 6 | 0.06 | 0.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.79 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.16 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.61 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.57 | 0.51 | - | ok |
| raider repeat kills /10min | 3.63 | 1.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.12 | -5.64 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 3.27 | - | - | n/a |
| lost per killed | 2.44 | 1.20 | - | worse, within noise (62% of resamples) |
| reclaimed / killed (neg) | -0.08 | -0.31 | - | FAIL (worse than release, 91% of resamples) |
| bare-hands minutes | 11.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| mex done by 3 min (neg) | -6.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.23 | 0.10 | - | worse, within noise (88% of resamples) |
| army joins fights late | 0.11 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.17 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.55 | - | - | n/a |
| building metal killed beside an idle escort | 0.11 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.02 | 0.26 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.93 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.24 | 0.03 | 0.00 | FAIL (worse than release, 95% of resamples) |
| half-built frames left with nobody building | 2.56 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.67 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.50 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | 28.56 | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | 2.67 | - | n/a |
| minutes with fighters owed and no air plant | 3.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.12 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | 170.00 | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.92 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 9.77 | 4.12 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.39 | 0.50 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.24 | 0.50 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.10 | - | ok |
| minutes without a land lab | 1.73 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | - | 14.50 | - | n/a |
| mean metal per army unit from T1 labs by minute 8 | - | 94.77 | - | n/a |
| basic extractors standing at minute 4 (neg) | -4.00 | -5.69 | - | FAIL (worse than release, 94% of resamples) |
| army when the advanced lab starts (neg) | -1685.00 | -4207.50 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -16.98 | -9.65 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 12.50 | 0.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.26 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 1.38 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.67 | 1.19 | - | ok |
| defence under half its target while buildings die | 0.26 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 6.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes without a converter | 0.18 | - | 0.00 | n/a |
| wiped bomber runs | 0.67 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 8.03 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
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
| air metal lost, share of air trade | 0.59 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.90 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -3.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | 0.59 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.59 | -2.23 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | 0.72 | - | n/a |
| army share (neg) | 0.78 | 0.39 | - | ok |
| share of the game stalled on energy | 0.13 | 0.08 | - | ok |
| share of the first 4 minutes stalled on energy | 0.01 | 0.05 | - | ok |
| share of the game stalled on metal | 0.08 | 0.08 | - | ok |
| -log income at 20 | -2.80 | -5.53 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.02 | 0.06 | - | worse, within noise (57% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 10.71 | 23.00 | - | ok |
| heaviest units standing idle, longest min | - | 2.52 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | -4.00 | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.39 | 0.61 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 4.34 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -0.14 | -3.28 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.39 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (40)** over 16 games (16 of our seats, 16 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
