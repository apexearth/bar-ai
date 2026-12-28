<!-- meta {"date": "2026-12-28", "topic": "eco-drill", "title": "One-seat Isthmus economy game, the plant chain in the ladder (567e7339)", "games": 8, "W": 0, "L": 0, "w": 0, "l": 0, "inc20": null, "verdict": "8 games of 567e7339 at +50: 191, 710, 165, 338, 418, 348, 361, 357 metal/s at minute 20, a land or air plant first in all, no hover platform; the build before (4 games): 142, 59, 142, 151 with the floating hover platform first in three. Still far from the 750 aim in seven of eight; the first plant's minute (0.6 to 3.9) is the spread."} -->
# One-seat Isthmus economy game, the plant chain in the ladder (567e7339)

- **Date:** 2026-12-28
- **Topic:** eco-drill
- **Purpose:** Whether a lone seat on four extractors stands a land plant early and grows, after the hover platform stopped being priced as an advanced lab
- **Result:** 8 games: won 0, lost 0, timeouts ahead 0, behind 0
- **Verdict:** 8 games of 567e7339 at +50: 191, 710, 165, 338, 418, 348, 361, 357 metal/s at minute 20, a land or air plant first in all, no hover platform; the build before (4 games): 142, 59, 142, 151 with the floating hover platform first in three. Still far from the 750 aim in seven of eight; the first plant's minute (0.6 to 3.9) is the spread.
- **Game build tested:** test-32305-b6ea122 (8 games) | **his lobby's build:** test-32368-452d1d6
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** NullAI-0.1
- **Code:** Apexunlock-lane-unlock-standard = `567e7339f2+f1949f33f9cb` (4 games); Apexunlock-lane-unlock-standard = `bc9b7718e9+b06944119605` (4 games); NullAI-0.1 = `?` (8 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada; **bonus:** [50, 0]; **time cap:** 21 min
- **Runs:** matches/eco/isth-plan-h24s1, matches/eco/isth-plan-h24s2, matches/eco/isth-plan-h24s3, matches/eco/isth-plan-h24s4, matches/eco/isth-plan-h25s1, matches/eco/isth-plan-h25s2, matches/eco/isth-plan-h25s3, matches/eco/isth-plan-h25s4
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b NullAI:0.1 --extra-ai NullAI:0.1@0 --map Supreme Isthmus v2.1 --minutes 21 --sides Armada,Armada --handicap 50,0 --speed 5 --max-speed 10 --seed 1 --mem-game-gb 5 --mem-reserve-gb 10 --ai-option apex_verbose=1 --out matches/eco/isth-plan-h24s1 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-unlock --modoption dev_scenario=eco_four_mex_isthmus --modoption dev_scenario_units=0:armmex:4:s0:0:0:48:keepspots|0:armmoho:400:s0:0:0:48:allyspots --modoption dev_scenario_spawn=90 --modoption dev_scenario_len=1200 --modoption dev_scenario_coms=own --modoption dev_scenario_los=global --modoption dev_scenario_topup=0 --modoption dev_maxgameminutes=20.0833 --modoption deathmode=neverend --modoption dev_stats=1 --modoption apex_eco_only=1 --modoption apex_threat_mul=0`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | 1 | 0 | - | 20.08 | - | ?, bc9b7718e9+b06944119605 | `matches/eco/isth-plan-h24s1` |
| 1 | Supreme Isthmus v2.1 | Armada | 2 | 0 | - | 20.08 | - | ?, bc9b7718e9+b06944119605 | `matches/eco/isth-plan-h24s2` |
| 2 | Supreme Isthmus v2.1 | Armada | 3 | 0 | - | 20.08 | - | ?, bc9b7718e9+b06944119605 | `matches/eco/isth-plan-h24s3` |
| 3 | Supreme Isthmus v2.1 | Armada | 4 | 0 | - | 20.08 | - | ?, bc9b7718e9+b06944119605 | `matches/eco/isth-plan-h24s4` |
| 4 | Supreme Isthmus v2.1 | Armada | 1 | 0 | - | 20.08 | - | 567e7339f2+f1949f33f9cb, ? | `matches/eco/isth-plan-h25s1` |
| 5 | Supreme Isthmus v2.1 | Armada | 2 | 0 | - | 20.08 | - | 567e7339f2+f1949f33f9cb, ? | `matches/eco/isth-plan-h25s2` |
| 6 | Supreme Isthmus v2.1 | Armada | 3 | 0 | - | 20.08 | - | 567e7339f2+f1949f33f9cb, ? | `matches/eco/isth-plan-h25s3` |
| 7 | Supreme Isthmus v2.1 | Armada | 4 | 0 | - | 20.08 | - | 567e7339f2+f1949f33f9cb, ? | `matches/eco/isth-plan-h25s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.86 | - | - | n/a |
| t2->4th moho (min) | 3.88 | - | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -21.26 | - | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | - | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | - | 0.00 | n/a |
| lone t2 con minutes | 0.25 | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.18 | - | - | n/a |
| no t2 by minute 20 | 0.50 | 1.00 | - | ok |
| frozen minutes | 7.00 | 14.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.88 | - | - | n/a |
| -commander forward share, min 4-10 | - | - | - | n/a |
| minute the commander first stood a quarter of the way out | - | - | - | n/a |
| free extractor spots the commander walked past, minutes 1-8 | 3.62 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | - | - | - | n/a |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | - | - | - | n/a |
| seconds the start stood with no gun after the commander left | 100.00 | - | - | n/a |
| their gun-minutes on our ground by 20 | - | - | - | n/a |
| their extractors on our ground at minute 10 | - | - | 0.00 | n/a |
| constructor trips over a minute, min 0-10 | 0.00 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 1.00 | - | - | n/a |
| outlying extractors with no turret | - | - | 0.00 | n/a |
| metal spilled from a full bank | 0.00 | - | - | n/a |
| mean metal banked, minutes 2 to 15 | 959.16 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | - | - | n/a |
| metal in ground guns at home by minute 5 | 0.00 | - | - | n/a |
| radars and ground guns standing by minute 2 | 0.00 | 0.00 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | 0.00 | 0.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 8.00 | - | 0.00 | n/a |
| share of metal in plants by minute 10 | 0.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| kinds of plant built by minute 10 | 0.81 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| share of metal in build power by minute 20 | 0.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 57.50 | 0.00 | - | worse, within noise (66% of resamples) |
| extractors short of the opponent at minute 5 | - | - | 0.00 | n/a |
| extractor trips dropped by minute 5 | 0.31 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.00 | 0.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.38 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.60 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.88 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 12.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 1.06 | 0.00 | - | worse, within noise (75% of resamples) |
| basic plants framed by minute 6 | 0.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| seats whose first plant is a hover platform | 0.00 | - | - | n/a |
| minutes with no radar standing (share of 3-25) | 1.00 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.81 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| buildings reclaimed and started again within 5 minutes | 4.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | 0.00 | - | - | n/a |
| basic solars started after our first fusion | 0.12 | - | - | n/a |
| metal overflowed by minute 20, share of metal made | 0.00 | 501.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.06 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | - | - | - | n/a |
| constructors and resurrection bots lost by minute 20, share of those made | 0.01 | - | - | n/a |
| resurrection bots lost by minute 20, share of those made | - | - | - | n/a |
| resurrection bots, share of plant metal by minute 20 | 0.00 | - | - | n/a |
| constructors owed an escort that hold one (neg) | 0.00 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 92.54 | - | - | n/a |
| economy metal with no gun reaching it | 1.00 | - | - | n/a |
| gun metal guarding less than its cost | - | - | - | n/a |
| raider repeat kills /10min | 0.00 | 0.00 | 0.00 | ok |
| their mex killed /10min (neg) | 0.00 | 0.00 | - | ok |
| their army / ours, 8-12 min | 0.00 | - | - | n/a |
| lost per killed | 5.88 | 5.40 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 7.00 | 14.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | - | - | 0.00 | n/a |
| army lost outgunned | - | - | - | n/a |
| army joins fights late | - | - | - | n/a |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 0.00 | 0.00 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | - | - | 0.00 | n/a |
| armed units priced with no power | - | - | 0.00 | n/a |
| buildings killed with the commander away | - | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.34 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| converters reclaimed with no advanced one started /10min | 9.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | - | 0.00 | n/a |
| tower frames started and never finished | - | - | 0.00 | n/a |
| half-built frames left with nobody building | 0.88 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.00 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | 3.57 | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.31 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.88 | - | 0.00 | n/a |
| minutes until a lost extractor spot is retaken | - | - | - | n/a |
| advanced constructor elections to repair or reclaim | 0.62 | - | - | n/a |
| buildings killed unanswered | - | - | 0.00 | n/a |
| costly building metal lost with the army away | - | - | 0.00 | n/a |
| army off the line | - | - | - | n/a |
| army metal standing far from every building of our side | - | - | - | n/a |
| army metal standing in the middle of the map | - | - | - | n/a |
| minute the army first reached the enemy start nearest its own | - | - | - | n/a |
| share of army metal lost to enemy towers by minute 20 | - | - | - | n/a |
| army idle in our base while their army is in it | - | - | - | n/a |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | 0.00 | 0.00 | - | ok |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.20 | - | - | n/a |
| mean metal per army unit from T1 labs by minute 8 | - | - | - | n/a |
| basic extractors standing at minute 4 (neg) | -2.00 | - | - | n/a |
| army when the advanced lab starts (neg) | -0.00 | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | -6.94 | - | - | n/a |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.06 | - | 0.00 | n/a |
| minutes at 200+ metal income with no gantry | 3.25 | - | 0.00 | n/a |
| advanced plants standing before the first gantry | 1.25 | - | - | n/a |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | 2.00 | - | - | n/a |
| enemy metal killed by missile silos (share) | - | - | - | n/a |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.00 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 5.75 | 10.00 | 0.00 | ok, short of aim |
| old generators beside a fusion | 66.38 | - | 0.00 | n/a |
| nano turrets idle, minute 15 on | 0.09 | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.12 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | - | - | 0.00 | n/a |
| army stuck /10min/1k army | - | - | 0.00 | n/a |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.00 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | 28.38 | - | 10.00 | n/a |
| log peak cons per income | -2.65 | - | - | n/a |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 20.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.00 | - | - | n/a |
| army share (neg) | 0.05 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.54 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.49 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.07 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| -log income at 20 | -5.94 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | - | - | n/a |
| same costly building started again unpaid /10min | 0.94 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 1.00 | 0.00 | - | ok |
| enemy buildings on our half, min 5-20 | - | - | 0.00 | n/a |
| their basic towers killed /10min (neg) | 0.00 | 0.00 | - | ok |
| largest unit type, share of army metal | - | - | - | n/a |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 0.00 | 0.00 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (16)** over 8 games (16 of our seats, 8 release seats); 8 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
