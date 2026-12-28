# One order to several units (12-21)

About 5.5% of the opening orders in the data go to more than one unit; in the army stage most will. Until now the
model gave every order to one unit, and in training it conditioned the order on the mean of the whole group while in
play it saw only the one unit drawn.

## The change

- Training draws one unit of the group at random as the pick; every part of the order is conditioned on it, as in
  play. The selection target is still the whole group (any member is a right first pick).
- A new output, `with`: for every other own unit, a yes or no on joining, given the pick and the finished order
  (kind, mode, what, cell). Loss: binary cross-entropy summed over the units that could join.
- In play it comes last: each own unit joins by its own chance. The draw uses one more uniform per decision
  (12 now); each token's own uniform comes from it by splitmix64, the same in Python and C++.
- Models without the head (all before this) load and play as before: one unit per order.
- Eval: a `with` row, against one chance for every unit (the share that joined on those games).
- The AI's log line now says how many units got each order and how many took it.

## Checks

| model | what | result |
|---|---|---|
| small group model, 6 CPU steps (full and ctx) | torch vs ONNX | worst logit difference 1.1e-5 / 5.7e-6 |
| same | C++ vs Python, 60 decisions each | 0 differ (5 and 1 units joined) |
| untrained group model (about half the units join) | C++ vs Python, 60 decisions | 0 differ, 1,061 units joined |
| v2smoke (no group head), old cases | C++ vs Python | 0 differ, nobody joins |

The AI library builds. Not yet trained or played: the next training run carries the head.
