# The lag ladder's floor: what it cannot see (12-04)

`perf.as` `BehindS` calls a host behind when the measured order lag passes its floor by more than the floor and a
second. The floor is the lowest reading of the game, clamped to the probe's 1 s cadence, and is used from the 31st
reading (fixed 12-04 for rc11: it used to start at reading 31 and could take one early low sample).

Left as is, from the rc11 review:

- A host that is behind from the first reading is never detected: the floor is its own lag, so nothing reads as past
  it.
- With the floor clamped to 1 s, the smallest lag that reads as behind is just over 3 s (lag - floor > floor + 1).

Neither is measured in a game yet. A fix would need a floor that does not come from this game alone (the probe's
cadence, or what an unloaded host reads), and is a design question, not a patch.
