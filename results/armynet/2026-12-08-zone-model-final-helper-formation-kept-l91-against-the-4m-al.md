<!-- meta {"date": "2026-12-08", "topic": "armynet", "title": "Zone model final helper (formation kept, L91) against the 4M alone, Flats 4v4", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 2.85, "verdict": "Zone side far ahead at the cap; waves keep their spread (3% collapse, was 76%); idle far below the 4M seats. One seed."} -->
# Zone model final helper (formation kept, L91) against the 4M alone, Flats 4v4

- **Date:** 2026-12-08
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** The v0.5.25 candidate's helper: offsets kept as formed, a unit's zone order ends at its own place; the three order checks
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x2.85 ours/theirs
- **Verdict:** Zone side far ahead at the cap; waves keep their spread (3% collapse, was 76%); idle far below the 4M seats. One seed.
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** Apexh4m-lane-h4m-standard
- **Code:** Apexh4m-lane-h4m-standard = `ea68e61340+a478b89fdd21` (1 games); Apexhist-lane-hist-standard = `ea68e61340+a478b89fdd21` (1 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b Apexh4m:lane-h4m:standard --map Flats and Forests v2.2 --per-side 4 --minutes 25 --seed 1 --sides Armada,Armada --handicap 50,50 --ai-option armynet_scout_attr=0 --ai-option-b armynet_scout_attr=0 --replay --out matches/z84v4-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada | 1 | 0 | w | 25.0 | x2.85 | ea68e61340+a478b89fdd21 | `matches/z84v4-a` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## What was played

Helper `runtime/armynet/native-zone8` (md5 7d75369e) on Apexhist:lane-hist, DLL 79f54165, zone model m3-step3
(192); the opponent Apexh4m:lane-h4m runs the per-unit model alone. Against the zone6 helper of z64v4-a: offsets from
the wave's centre are kept as formed (no longer squeezed into the zone) and clamped to the map; a unit's zone order
ends when it reaches its own place in the formation (within one state's travel), contact, or expiry, not when it
enters the zone; `--zone-period` exists, at 300. The candidate's helper (335be64f) differs only by one log line.

## From our side, at 25 min (seats 0-3 summed against 4-7)

| | zone side | 4M side |
|---|---|---|
| standing army metal | 142,680 | 21,960 |
| metal income | 970 | 240 |

Never behind for good on army, income or enemy buildings killed (`tools/armynet/loss_turn.py`).

## The three order checks (`tools/armynet/army_orders.py`, recording `runtime/armynet/own-games/stageb/z84v4-a`)

| | zone seats | 4M seats | z34v4-a zone seats |
|---|---|---|---|
| waves collapsed on arrival | 3% (10 of 354 arrived) | - | 76% |
| median spread when ordered / on arrival | 522-881 / 533-695 | - | 248-957 / 58-127 |
| armed unit-s idle over 10 s (contract line) | 0.06 | 0.45 | - |
| army metal-s idle, no enemy in reach | 0.03 | 0.38 | - |

Zone lines sent to 7,413 of 8,759 units taken (85%; z64v4-a 64%, z34v4-a 18-50%). Enemy blast radius 210; metal
lost bunched to blasts 0. The contract over this one game flags 16 lines against the 4M seats of the same game,
mostly economy lines that follow who was winning; four seats a side cannot separate them.

## Installed as v0.5.25 (12-08)

The candidate (DLL 34f5381f, helper 335be64f, launch e33e112f, zone model f0483a06) was installed as Apex v0.5.25 on
his word, overriding the rule that a release needs a recorded contract PASS over 12+ games. This page's one game, two
clean netmatches and the 8v8 smoke are all the evidence the release has; the 12-game contract is owed.
