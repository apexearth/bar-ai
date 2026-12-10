# The army model re-orders its units faster than they can turn

His 8v8 on 4M (12-03, Carrot Mountains): a group of gantry units stood in one place for minutes while every unit
in it was being ordered. The Mac's native recording of the replay (`runtime/armynet/carrot-gantry.md`,
`carrot-churn.md`; replacing orders only) shows why. Our seats compared with the human seats' units in the same game:

| | median gap between orders | median reach of an order | heading change | travel / (max speed x gap) |
|---|---|---|---|---|
| our gantry units | 0.4 s | 335 | 41 deg | 0.35 |
| their gantry units | 4.5 s | 1,250 | 22 deg | 0.88 |
| our whole army | 1.0 s | 350 | 40 deg | 0.50 |
| their whole army | 1.4 s | 776 | 21 deg | 0.87 |

The standing group (one seat, minutes 45-59) took 1,948 orders: 9-21 a unit a minute, targets a median 335 elmos
from the group's own centroid and alternating direction, travel 0.39. A slow-turning heavy unit never finishes a turn
before its next order, so the group's centroid holds still while each unit reads as ordered (the unstick nudges in
the bot logs). Each force's order goes to all its members as one target (152 batches, spread 10 elmos), so the
churn is the model's choice per force, not per unit.

Not the rules army's order volume (`army-order-volume`), not idle parking. The fix belongs in the model or its
training (an order held for a time that scales with the unit's turn rate and speed, or a cost on re-ordering), not
a rule on top. Contract: "heaviest units standing idle" reads it as a still centroid.

Not force membership changing (Fable's question, 12-04). From the recording's 772k order lines, an order's force taken
as its same-frame batch: of one unit's successive orders within 3 s, 0.00-0.03 come from a different co-ordered set,
at every hop size; 0.63-0.68 of the hops over 800 elmos are the same set re-targeted (the rest are units ordered
alone). Example: the same 12-14 units sent to (7977,5090), (8738,6231), (8738,6238), (8166,5092), (7977,5096),
(8550,6239) within 6 s. One force's place draw flips between two cells on successive decisions: the cell is
sampled afresh each decision, or the act draw re-fires on a force whose order is still live. The helper's per-force
why log or a serve replay would tell the two apart.
