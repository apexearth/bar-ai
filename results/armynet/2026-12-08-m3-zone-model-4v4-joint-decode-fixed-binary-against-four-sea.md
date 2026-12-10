<!-- meta {"date": "2026-12-08", "topic": "armynet", "title": "M3 zone model 4v4, joint decode, fixed binary, against four seats of the 4M alone (Flats and Forests)", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 0.96, "verdict": "Cap at 25 min with the zone side ahead on army, income and buildings killed. No seat passed 130 units, so no unit past the 160 cap got a zone order. Zone build 29-48 ms and model 10-16 ms per seat every 10 s at the largest army. Waves still small: mean 12-18% of the seat's ground army. Territory 59% of extractors at min 20"} -->
# M3 zone model 4v4, joint decode, fixed binary, against four seats of the 4M alone (Flats and Forests)

- **Date:** 2026-12-08
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L72 B: the zone model with --zone-joint on the review-1 fixed binary in a 4v4, for the cost at a large army, units past the token cap, trickle and territory
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x0.96 ours/theirs
- **Verdict:** Cap at 25 min with the zone side ahead on army, income and buildings killed. No seat passed 130 units, so no unit past the 160 cap got a zone order. Zone build 29-48 ms and model 10-16 ms per seat every 10 s at the largest army. Waves still small: mean 12-18% of the seat's ground army. Territory 59% of extractors at min 20
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** Apexh4m-lane-h4m-standard
- **Code:** Apexh4m-lane-h4m-standard = `ea68e61340+737a2f2837c4` (1 games); Apexhist-lane-hist-standard = `ea68e61340+737a2f2837c4` (1 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b Apexh4m:lane-h4m:standard --map Flats and Forests v2.2 --minutes 25 --seed 1 --sides Armada,Armada --handicap 50,50 --out matches\zj4v4-a --speed 4 --per-side 4 --replay`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada | 1 | 0 | w | 25.0 | x0.96 | ea68e61340+737a2f2837c4 | `matches/zj4v4-a` |

## Setup

Seats 0-3 Apexhist (`--zone <192> --zone-joint`, review-1 fixed helper md5 215e1990), seats 4-7 Apexh4m (same binary,
no zone flags). Armada mirror, Flats and Forests v2.2, 25-min cap, speed 4. Recording
`runtime/armynet/own-games/zone-m3j/zj4v4-a/`. **Reader: memory fix on.**

## Reads

End (min 25): army 98,020 vs 52,900, income 1,480 vs 1,004, building metal killed 42,464 vs 26,865. `loss_turn`
finds no turn against the zone side.

| seat | units/groups min 10 | min 20 | end | largest army | zone build / model ms there | p95 build / model | expired |
|---|---|---|---|---|---|---|---|
| t0 | 37/19 | 55/28 | 53/42 | 130 units, 54 groups | 31.6 / 11.1 | 40.7 / 18.2 | 47 |
| t1 | 25/15 | 51/32 | 78/56 | 80, 54 | 48.4 / 15.6 | 47.9 / 21.0 | 48 |
| t2 | 27/16 | 32/21 | 34/21 | 48, 25 | 34.6 / 15.0 | 42.2 / 19.3 | 32 |
| t3 | 37/18 | 15/15 | 22/19 | 109, 35 | 28.9 / 10.2 | 45.6 / 22.7 | 52 |

- Units past the 160-unit cap that got a zone order: 0 on every seat. No seat reached the cap (infolog capOver max 0),
  so this game does not exercise review item #1 by army size.
- The zone step runs once per 10 s per seat. The per-unit path per decision, min 20-24: zone seats native 39.9 ms
  mean, 4M seats 34.6 ms.
- Waves (the Mac's ruler, `wave_ruler.py`): mean wave 12/16/13/18% of the seat's ground army; ordered metal in waves
  under a third 100/95/100/89%.
- Metal arriving in enemy-held zones alone: t0 100% of 240, t1 0% of 390, t2 83% of 705, t3 64% of 1,430.
- Lost metal under a zone order or within 30 s of its end: 12/14/32/9%.
- Per decision: groups ordered 14-21%, decoded metal 7-13% of the army, mean p(keep) 0.76-0.83.
- Territory, side extractor share: min 10 55% vs 45%, min 20 59% vs 41%.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
