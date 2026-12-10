# Army gets about a third of spending; players give it about half

Found 11-30 while logging the army model's economy outputs beside our build rules. Not reported by him as such,
but it lines up with what he has said of massed basic armies, of WR's AI, and with the unspent banks and early
metal float in the 11-29 8v8 games.

## Measure

Army spend share = metal going into armed mobile units (no commander, no constructors), finished at cost and
building at cost x progress, over metal spent in the same window. Counted identically for players (replay
sidecars) and for our AI (the bridge's economy line); `tools/armynet/spend_definition.py` checked the two and the
two possible divisors (metal pull, metal spent) agree.

| Game minute | Players (60 replays) | Ours, Battle Blitz (8 games) | Ours, Comet Catcher 1v1 +50 (4 games) |
|---|---|---|---|
| 0-5 | 0.37 (3-5) | 0.24-0.31 | 0.15-0.16 |
| 5-10 | 0.44 | 0.29-0.31 | 0.24-0.26 |
| 10-15 | 0.57 | 0.29-0.31 | 0.31-0.33 |
| 15-25 | 0.54 | 0.20-0.21 | 0.30-0.32 |
| 25+ | 0.54 | 0.38-0.42 | 0.35-0.37 |

Files: `runtime/armynet/e2-vs-rules-e2log-g2.txt`, `runtime/armynet/e2-vs-rules-e2log-normal.txt`.

## Also seen (Comet Catcher, minutes 5-10, first build started within 120 s)

Ours against what players start: metal 0.35 / 0.29, energy 0.20 / 0.20, defence 0.25 / 0.08, lab 0.02 / 0.00,
other (build power, radar, storage and the like) 0.16 / 0.43. Our AI starts defence about three times as often.

## Not yet done

- The same measure in his 8-seat lobby settings, and per seat (economy seat apart).
- Where the other two thirds goes, by class, against players: economy, defence, build power, banked.
- No change of behaviour. The army target is a share of spend by his 11-10 ruling; this says the share played is
  far under what players play, not what it should be.
