# Does the network over-queue? (12-21)

The first duel (12-20, t3h model) looked like over-queuing: one side queued about 25 wind generators. Measured against
players instead of against expectation.

What ran: from the Q lines (each builder's queue when it changed), at minutes 2, 4, 6, 8 and 10, the placed
buildings waiting in all of a player's builders' queues, and the deepest single builder's queue. Players: 60 sides of
the 30 newest 1v1 recordings with queue lines. The network's two sides are worked back from the median and maximum the
script printed, so each may be off by one. Network: both sides of the first duel (Supreme Isthmus,
native-smoke/20261220-221912). Script: scratchpad queue_depth.py (not kept; the method is above). The recorder keeps
at most 40 items per queue, so the deepest-builder column stops at 40.

| minute | players: queued, median / p90 / max | players: deepest builder, median / p90 | network: queued, both sides | network: deepest |
|---|---|---|---|---|
| 2 | 9 / 40 / 94 | 6 / 33 | 0, 12 | 0, 12 |
| 4 | 22 / 70 / 597 | 11 / 40 | 2, 2 | 2, 2 |
| 6 | 31 / 92 / 1007 | 16 / 40 | 3, 11 | 3, 9 |
| 8 | 44 / 133 / 1539 | 18 / 40 | 4, 14 | 3, 5 |
| 10 | 50 / 168 / 1519 | 18 / 40 | 9, 15 | 3, 5 |

Shown: players queue deep. By minute 10 half of them have 50 or more buildings waiting, and a tenth over 168. The
network queues less than most players, not more. Over-queuing is off the list; one game is thin, so the next duels
get the same measure.
