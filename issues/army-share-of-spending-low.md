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

## 12-17: the budget's own targets are missed the same way, vs BARb hard at +0

18 games, six maps, 3b65388e. Cumulative spend share at minute 10 against `Brain::TargetShare` (`apex: budget`):
army 0.24 against 0.26-0.32, defence 0.13 against 0.21 (about 60% of its target in every game), economy 0.40
against 0.33, build power 0.23 against 0.15. BARb in the same games, per 2-min bucket (`story.py`): at minute 12
it stands 3,039 metal of army to our 2,436 and spends 460 on defence to our 206, while we out-earn it (36 to 28
m/s). Two of the three losses were bases overrun at minutes 15-17.

Where the miss comes from: `PnRowMultFor` (planner.as) returns 1 for the economy row and for every loss-priced
row, so defence spending is set by the risk model alone and its share lag never reaches it; constructors count
as build power but are bought by the lab's constructor need (`prod-split`), not the share. The army-cover fix
(home army and the commander's trips counted as tower cover, dead under the stock army until 12-17) moves the
same defence pricing and is measured first.
