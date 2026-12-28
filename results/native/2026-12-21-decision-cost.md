# Decision cost against the number of tokens (12-21)

ONNX Runtime on the CPU, one thread, the v2 check model, one real held-out example tiled to each size. The
machine was busy (4 recorder engines and training), so the absolute times are high; the shape is what counts.

| tokens | encode | one heads run |
|---|---|---|
| 300 | 14 ms | 3.4 ms |
| 500 | 27 ms | 4.3 ms |
| 800 | 63 ms | 6.9 ms |
| 1100 | 116 ms | 8.6 ms |
| 1400 | 185 ms | 11.0 ms |

A decision is one encode plus about 6 heads runs. Encoding is most of it and grows close to the square of the token
count: every token attends to every other. Early in a game there are about 500 tokens. By minute 10 of a duel
there are about 1,100-1,300, and an 8v8 can reach the cap, about 1,300.

## Tried and rejected
8-bit weights in the encoder (ONNX Runtime dynamic quantization): 34.6 against 30.2 ms at 500 tokens, 110 against
117 at 1,100, 160 against 195 at 1,400. The chances moved: unit choice by 0.046 in the median (total variation),
up to 0.49; map cell 0.080, up to 0.81. Not worth it.

Caching what the heads compute from the encoded tokens alone would save at most about half of the heads time, a
small share. Not done.

## The context model (`opening_net.py --ctx`, needs its own training)
The map context (cells, metal spots, features) is read by the other tokens in every layer but is not updated
itself: one small feed-forward on it, then keys and values only. The tokens go in a fixed order (units, history
and queue first, then the context), done the same way in Python (`ctx_order`) and C++ (`Net::prepare`).

Checks on an untrained context model:
- The same logits for an example alone or in a batch: worst difference 5e-6.
- Torch against ONNX on real examples whose split point differs from the traced one: 8e-6.
- C++ against Python, 60 real cases: 0 differ. The full v2 model still passes too: 0 differ.

Encode time on ONNX Runtime, the same machine and load as above:

| tokens (before the context) | full model | context model |
|---|---|---|
| 500 (160) | 22.8 ms | 9.5 ms |
| 1100 (370) | 101.9 ms | 29.0 ms |
| 1400 (380) | 165.3 ms | 43.7 ms |

On the 60 real cases in C++: encode 11.6 ms against 29.4 ms. Whether it predicts as well as v2 is the next test:
the same 10 hours of training on the same games, then the same evaluation.
