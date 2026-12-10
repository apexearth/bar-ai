# The zone helper forgets enemy buildings it saw between building samples

Since 12-09. Installed build unchanged on purpose: the 192 model learned on this memory.

## What is wrong

The bridge sends buildings only on the 300-frame grid (every 10 s); mobile rows every step. The helper's enemy memory
drops a remembered building when one of our units had its spot in sight (x0.7) at a whole-second frame and the
building was not in that frame's rows. Between grid frames no building is ever in the rows, so a building in our sight
between two samples is marked gone at once. If it is still in sight at the next sample it comes back; if it has left
our sight by then, the model never sees it again until something looks again.

Training data had the same rule until the Mac's M48 rebuild (12-09). It now marks absence only on building-sample
frames. Every model trained on the live2g sets (f2, r1, c1 and after) expects that memory.

## Evidence

His 12-09 Seven Rivers 8v8 (v0.5.25, recorded on 32189), the AI side's memory of enemy buildings, same code with
and without the grid condition:

| minute | installed rule | grid rule | forgotten |
|---|---|---|---|
| 5 | 3 | 4 | 1 |
| 10 | 46 | 50 | 4 |
| 15 | 74 | 88 | 14 (16%) |

On the cm5 parity game (Ditched) the grid rule moves planes 4, 5, 6 and 14 and the cm5 logits by up to 2.19.

## State

Built: helper flag `--absent-grid` (default off; installed path byte-identical on the cm5 parity files). The f2 and r1
test lanes play with it. The installed 192 lane keeps the old rule; it goes when a model trained on the grid rule
replaces 192.
