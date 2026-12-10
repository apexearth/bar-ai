# Armed units under the army model stand without a command for long stretches

**Since:** 2026-12-08, from his Flats 4v4 watch game and the recordings of the zone tests. It is in what he hosts
today (v0.5.24, per-unit army model), not only in the zone layer.

## What is wrong

An armed ground unit handed to the army model can sit with an empty command for minutes: after its attack target
dies, after its order completes, or when its group draws "keep" while it has nothing to keep. Some sit inside enemy
range. A body of units can stay where an enemy base used to be until an enemy shows up nearby, then leave one by one.

A player stops giving orders because attention runs out. The model learned that from player recordings (a group not
ordered for a long time is likely to stay unordered), and nothing in our serving tells it that an empty command is
not a standing order.

## Size

`tools/armynet/army_orders.py` on z34v4-a (Flats 4v4, 25 min, zone seats 0-3 against per-unit-model seats 4-7):

| | zone seats | per-unit-model seats |
|---|---|---|
| armed unit-seconds with no command, stretches over 10 s | 47-58% | 51-67% (one seat 75%) |
| of those, under threat (an enemy could hit the unit) | 1.9-6.1k unit-s per seat | 0.9-4.3k unit-s per seat |
| metal lost while idle, per seat | 382-2,586 | 270-3,864 |

The longest stretches are Pawns and Rocko-type units standing 10-13 minutes.

## Checks

`tools/contract.py`: "armed unit-s idle over 10 s" (aim 0) and "waves collapsed on arrival" (aim 0); both need the
game's recording.

## What is being done

In the zone5 helper (test lanes only): a ground group whose units have empty commands cannot draw keep in the zone
model, and takes its best destination, pooled with nearby groups; a zone order whose unit stands idle is sent again on
the next state. For the per-unit model, the same masking of keep for idle forces behind a launch-file switch
(`--no-idle`), measured on paired games before anything hosted changes.
