<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "4v4 vs BARb hard: bare-extractor deaths counted when the killer is unseen", "games": 3, "W": 0, "L": 0, "w": 0, "l": 3, "inc20": 0.4, "verdict": "Count now 2-14 a seat; misses left are guarded extractors whose lone light tower was overrun. Income at 20 min ours/theirs 0.43, 0.34, 0.44 (before 0.31-0.79): no outcome change yet. Next: the guard's raid wave reads seen raiders only."} -->
# 4v4 vs BARb hard: bare-extractor deaths counted when the killer is unseen

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Our extractors die 6:1 against BARb hard in 4v4 and the guard price read them safe: the bare-extractor hazard counted 2-7 of 16-20 deaths a seat (unseen killers dropped, ordered-only guns read as cover, unsampled new extractors missed).
- **Result:** 3 games: won 0, lost 0, timeouts ahead 0, behind 3; income at 20 min x0.40 ours/theirs
- **Verdict:** Count now 2-14 a seat; misses left are guarded extractors whose lone light tower was overrun. Income at 20 min ours/theirs 0.43, 0.34, 0.44 (before 0.31-0.79): no outcome change yet. Next: the guard's raid wave reads seen raiders only.
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `a95abed131+b384c8e72fba` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --boxes lr --minutes 30 --handicap 0 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 30.0 | x0.43 | ?, a95abed131+b384c8e72fba | `matches/20261219-094400-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 30.0 | x0.34 | ?, a95abed131+b384c8e72fba | `matches/20261219-094500-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 30.0 | x0.43 | ?, a95abed131+b384c8e72fba | `matches/20261219-094600-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.48 | 12.11 | - | ok |
| t2->4th moho (min) | 6.94 | 12.11 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.46 | - | 0.00 | n/a |
| -income at T2 start | -19.96 | -28.21 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 1.22 | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 1.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.44 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 5.34 | - | - | n/a |
| no t2 by minute 20 | 0.58 | 0.33 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.67 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 0.08 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.08 | 4.00 | - | worse, within noise (61% of resamples) |
| mex lost to ticks by 10 min | 0.08 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.36 | 0.25 | - | worse, within noise (76% of resamples) |
| outlying extractors with no turret | 0.82 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 207.99 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.67 | 0.33 | 0.00 | worse, within noise (71% of resamples) |
| ground guns at home by minute 5 | 1.08 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 92.08 | 135.00 | - | ok |
| radars and ground guns standing by minute 2 | 1.00 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -48.75 | -293.75 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.50 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 0.00 | 134.17 | - | ok |
| extractors short of the opponent at minute 5 | 2.42 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 64.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.21 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.67 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.67 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.92 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.25 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.02 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.08 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.44 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 80.83 | 10.00 | - | worse, within noise (68% of resamples) |
| constructors owed an escort that hold one (neg) | -0.33 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 248.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.28 | 0.12 | - | FAIL (worse than release, 96% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.57 | - | ok |
| raider repeat kills /10min | 5.57 | 1.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.49 | -8.15 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.67 | - | - | n/a |
| lost per killed | 2.75 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.54 | -0.12 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.74 | 0.50 | - | FAIL (worse than release, 95% of resamples) |
| army joins fights late | 0.20 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 120.39 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.62 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.86 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.43 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.61 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.00 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 22.50 | 25.50 | 0.00 | ok, short of aim |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.67 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.04 | 0.40 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 9.29 | 4.51 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.69 | - | - | n/a |
| buildings killed unanswered | 0.23 | 0.27 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.03 | - | worse, within noise (73% of resamples) |
| army idle in our base while their army is in it | 0.46 | 0.74 | - | ok |
| planner offers of buildings we cannot build | 0.08 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -9.54 | -1.46 | - | ok |
| -army share in attack groups, min 10-20 | 0.07 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.06 | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.00 | 12.89 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 109.21 | 136.92 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.58 | -4.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2172.50 | -5035.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -13.90 | -13.54 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.00 | 4.25 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.02 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.25 | 1.08 | - | ok |
| defence under half its target while buildings die | 0.34 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.33 | 0.00 | ok |
| minutes without a converter | 0.41 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.09 | - | 0.00 | n/a |
| army stuck /10min/1k army | 7.02 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.89 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.72 | 0.95 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.23 | 0.00 | worse, within noise (72% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.01 | 0.00 | ok |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.32 | -1.38 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.08 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.74 | - | worse, within noise (86% of resamples) |
| army share (neg) | 0.59 | 0.43 | - | ok |
| share of the game stalled on energy | 0.58 | 0.59 | - | ok |
| share of the first 4 minutes stalled on energy | 0.36 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.55 | 0.56 | - | ok |
| -log income at 20 | -3.16 | -4.15 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 6.54 | 13.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.25 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.08 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.03 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.26 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.47 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.49 | - | ok |
| enemy buildings on our half, min 5-20 | 1.59 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -0.56 | -3.54 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 451.31 | 565.18 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (35)** over 3 games (12 of our seats, 12 release seats); 32 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
