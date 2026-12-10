<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Watch game: r1 60k with the model flying the air (--zone-air) against installed v0.5.25, Flats and Forests 4v4", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.73, "verdict": "Zone air worse on 4 of 5 air checks; rules air also loses most of what it flies, its bombers to fighters"} -->
# Watch game: r1 60k with the model flying the air (--zone-air) against installed v0.5.25, Flats and Forests 4v4

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** Fable L123/L124: see how the zone model flies aircraft, read against the rules air on the other side
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.73 ours/theirs
- **Verdict:** Zone air worse on 4 of 5 air checks; rules air also loses most of what it flies, its bombers to fighters
- **Game build tested:** test-32189-2da8472 (1 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexr1-lane-r1air
- **Opponents:** Apexbase-lane-base
- **Code:** Apexbase-lane-base = `ea68e61340+a478b89fdd21` (1 games); Apexr1-lane-r1air = `ea68e61340+a478b89fdd21` (1 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada; **bonus:** 50; **time cap:** 60 min
- **Runs:** .
- **Command (first game):** `run_match.py --watch --speed 10 --handicap 50 --a Apexr1:lane-r1air --b Apexbase:lane-base --sides Armada,Armada --map Flats and Forests v2.2 --per-side 4 --minutes 60 --timeout 7200 --ai-option apex_verbose=1 --ai-option armynet_air_rules=0 --out matches/watch-r1air-flats`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada | None | 0 | l | 30.18 | x0.73 | ea68e61340+a478b89fdd21 | `matches/watch-r1air-flats` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## The air, both sides (tools/contract.py air checks, added 12-09)

Seats t0-t3 are ours: r1 60k with the zone model flying the aircraft (`armynet_air_rules=0`, `--zone-air`). Seats
t4-t7 are installed v0.5.25, which flies its aircraft with the rules air. The game was stopped at 30 minutes, behind
on income (x0.73), with no loss turn. Helper reply delay at 10x: median 10, p95 20, max 20 frames on both sides.

| check | zone air t0-t3 | rules air t4-t7 |
|---|---|---|
| air metal lost / enemy metal killed by air | 38.4k / 6.1k | 62.3k / 30.3k |
| share of the air trade lost (per seat) | 0.86 (0.82-0.91) | 0.78 (0.62-1.00) |
| kills worth less than the plane | 0.74 | 0.55 |
| strike wing at first contact, median (per seat) | 1 (1, 1, 1, -) | 3 (6, -, 2, 3) |
| aircraft metal lost to fighters, none of ours near | 0.27 | 0.39 |
| strike metal lost in known AA, wing outweighed | 0.37 | 0.28 |
| longest stretch of aircraft idle late | 15 min | 6.25 min |

The zone model's own air line (helper, seconds summed over its planes by frame 54000): t0 held_contact 990,
held_out 4634, ga 4254; t1 491 / 2388 / 2301; t2 607 / 1144 / 1093; t3 98 / 330 / 243. `ga_aa_dry` reads 0 on
every seat because the live table gives anti-air turrets range 0. That is a bug in the diagnostic only.

### Split by bombers and gunships, and what each killed (Fable L129b)

Rules air, t4-t7:

| | bombers | gunships |
|---|---|---|
| planes lost (metal) | 239 (37k) | 29 (7k) |
| enemy metal killed | 25.2k | 5.1k |
| share of trade lost | 0.60 | 0.57 |
| kills worth less than the plane | 0.47 of 88 | 0.73 of 26 |
| wing at first contact (median) | 6 | 1 |
| lost with an enemy fighter near, none of ours | 0.80 | 0.72 |
| lost in known AA, wing outweighed | 0.26 | 0.54 |

| target | bombers (count, metal) | gunships |
|---|---|---|
| constructor | 38, 7.4k | 12, 2.0k |
| economy/plant | 35, 7.9k | 5, 0.8k |
| defence | 2, 4.9k | 0 |
| static AA | 3, 3.3k | 0 |
| mobile >= 300 | 3, 1.2k | 2, 1.6k |
| mobile < 300 | 6, 0.4k | 7, 0.6k |
| aircraft | 1, 0.1k | 0 |

Zone air, t0-t3:

| | bombers | gunships |
|---|---|---|
| planes lost (metal) | 89 (14k) | 36 (7k) |
| enemy metal killed | 4.4k | 1.6k |
| share of trade lost | 0.76 | 0.82 |
| kills worth less than the plane | 0.73 of 30 | 0.73 of 11 |
| wing at first contact (median) | 1 | 1 |
| lost with an enemy fighter near, none of ours | 0.43 | 0.67 |
| lost in known AA, wing outweighed | 0.44 | 0.44 |

Rules-air bomber runs settled (`air run scored`, sent / home): t4 14/5, 36/19, 61/31, 61/45, 49/9; t5 8/4; t6 five
runs of 1-5 bombers, none home. Gunship runs (`gun run scored`): 17 runs, 14 lost nothing, and t6's 6-gunship run
at 21.8 min killed 19.3k for 0.8k lost. The rest killed 0-4.7k.

Reading: the rules air's bombers mass (median 6 at contact) and pay on constructors and economy. What they lose dies
to fighters, not to anti-air (0.80 of their loss had an enemy fighter near and none of ours; 0.26 inside known AA). The rule prices
fighters from a snapshot (`NaFighterAA`), and escorts were off on every seat (`escort-on ... on=0`). Its gunships go one at a time and die mostly
inside known AA. The zone model sends single planes at whatever is near and kills cheap mobiles.
