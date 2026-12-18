# Economy builds that shorten nothing still rank near the best (12-18)

**Since:** found 2026-12-18 reading his 12-17 8v8 reports (wind and advanced solars never reclaimed; fusions bought
while energy spilled).

## What is wrong

The planner ranks an economy project by the best plan's time over its own plan time (`PnScaleOne`: `rowM x
PnEtaRef / eta`, and the same ratio in the hand score). A build that adds nothing lands on the plan as it stands, so
whenever no move shortens the plan much it scores close to the best move. In a 40-minute Supreme Isthmus game vs
BARb hard (12-18, lane plant) the seat started five wind and six advanced solars after minute 32 at sv 0.76-0.93 with
market value 0.02, while 8,000-9,500 E/s spilled. Late small generators then hold ground: 70-90 wind and solars stand
past minute 25 beside fusions in our 1v1s against 21-26 for BARb (`tools/contract.py`, his 12-17 check).

## Tried, both reverted

- Score by the improvement over the plan with no start (`(base - eta) / (base - best)`): the first lab's plan is
  slower than the base at minute 0, so it scored zero and the commander built no plant in 15 of 16 games (0/16 vs
  BARb). The 12-12 attempt at the same idea failed the same way. A fix must credit what a move unlocks later (the lab
  makes the constructors the later rungs need) before it can charge "no faster than nothing".
- A generator worth only the energy it adds past the bank's smoothed excess: early, a small bank tops out between
  builds, and generator starts before minute 15 fell 21.1 -> 17.7, geothermals 1.6 -> 0.7, income at minute 14
  105 -> 84 m/s over 24 games. Durable spill needs a measure that a full 1,000 E bank in the opening does not trip.

Pages: `results/late-eco/2026-12-17-*`, `results/late-eco/2026-12-18-generators-*`.
