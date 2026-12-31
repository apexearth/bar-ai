# Planner builds half the defence its own budget asks for

Opened 12-26. Planner on, 4v4 Comet Catcher, Cortex both, +50, 25 minutes, Mac batches brj18-brj22.

## What is measured

Two brj18 games against v0.5.28 (seeds 6 and 8), ours / theirs:

| | by minute 12 | by minute 20 |
|---|---|---|
| gun metal built | 3.6-8.6k / 13.8-14.0k | 9.4-14.4k / 39.0-42.7k |
| gun metal lost | 0.5-1.0k / 0.4-1.2k | 6.9-9.3k / 0.6-1.2k |
| enemy metal killed by guns | 2.3k / 9.2-9.8k | 9.2-12.5k / 14.7-16.1k |
| finished extractors lost / built | 29-33 of 52-56 / 12-13 of 47-54 | |
| guns standing at minute 12 | 26-35 / 65-66 | |

- `apex: budgethold-stat` reads def=0.09/0.21 at minute 10 and 0.14/0.21 at minute 20, eco 0.43/0.34. Over 16 brj18
  games the share at minute 10 is 0.11-0.20 against a 0.18-0.21 target; v0.5.28 reads 0.19-0.24.
- 23 of 29 and 29 of 33 lost extractors had no gun of ours within 450. Their standing extractors: 34 of 35 and 39 of
  41 with a gun within 450.
- All losses by minute 12: ours 24.4-24.6k metal, theirs 7.3-10.3k. Their guns account for 9-10k of ours.
- Contract: extractors with no turret reaching them 0.28 against the release's 0.13 (FAIL); outlying 0.40 against 0.20.

## What the planner logs say

- `pn-pairowed`: about 50 extractor-and-gun pairs priced per seat, 0-1 guns owed at any sample.
- `pn-protdbg`: from minute 10, 117 of 118 and 161 of 161 sampled gun starts read fM under 0.5; 63-82% read road=0.
  The sites are 1,900-3,700 from the hand.
- `pn-mexpair`: the pair beats the bare extractor only narrowly where it does; the gun's stop share works out at 1-6%.

## Tried

- brj22 (`brain-exp-gunrow`, 65a15106): a gun's rank no longer multiplied by the ladder's time ratio (0.6-0.75). The
  share at minute 10 read 0.13-0.19, gun metal by minute 12 3.8-8.5k: no movement. Not merged.

## Next

- brj23 (`brain-exp-pairlog`): counts of pair notes made and dropped by reason, bare extractors, the gun's stop share
  and wave, to see which step loses the gun that should follow its extractor.
- The stop share assumes raiders carry a light tower's killing power per metal; the kills table above says a tower
  out-trades them several times over. The metal a gun kills is not in its price at all.

## 12-26, later: the gun that should follow an extractor

- brj23 (`brain-exp-pairlog`, logging only, 4 games): 4,041 extractor-and-gun notes made over 16 seats, 2,934 lapsed,
  717 dropped as covered; a gun owed for 0-2 extractors a seat. The pair won 53 of 290 sampled pricings in one game.
- brj24 (`brain-exp-pairkeep`): the note kept until the spot is next priced without it. 87% lapsed: the pair loses
  most pricings, the 30 s clock was not the cause. Not merged.
- brj25 (`brain-exp-gunworth`): the gun's stop share read per arriving party (one commander among the arrivals had set
  the raid at 700-2,671 metal and the share at 0.02-0.07), and the gun charged only the loss it does not stop. Guns
  owed rose to 7-13 a sample, but gun metal by minute 12 fell (2.9-6.6k against 3.4-8.6k) and four of 12 games were
  lost, the worst batch. Not merged.
- Why owed is not built: once the extractor stands its spot is no longer priced as a pair, so the gun is offered only
  by the standing-extractor guard pass at its own low value; being owed waives the bill check and nothing else. The
  pair's price meanwhile carries the gun's cost on the extractor. The next change has to offer the owed gun at the
  pair's value to the hand that built the extractor, and be judged on guns built beside new extractors, not on owed.

## 12-26, last: the gun is not beside the extractor because the hand does not stay

- brj26 (`brain-exp-gunworth` head 98a31812: the standing-extractor gun offer reads the same stop share). Extractors
  started in minutes 0-12 that got a gun of the same team within 250 and 90 s (Mac `matches/brain/gunnear.py`):
  ours 103 of 506 (20%), v0.5.28 280 of 512 (55%); against BARb ours 41 of 283 (14%), BARb 84 of 187 (45%).
  brj18 read 19% and brj25 17%: no movement. Three of 12 lost. Not merged.
- One brj26 game (v0.5.28 seed 3), each builder's next job after it starts an extractor, to minute 12 (58 cases):
  another extractor 34%, a gun 21%, a solar 14%. The next job is over 900 from the extractor in 39 of 58 and within
  300 in 7; of the 12 guns, one was at the extractor, the rest 1,250-2,450 away.
- A sampled gun 3,348 from its hand kept s=0.743 of sv=0.95: the walk is added to the ladder's time (hundreds of
  seconds), so distance takes a fifth off a job across the map and a few percent off one 900 away. v0.5.28's market
  charges the walk as the builder's own time.

## 12-26/27: what the hand does after an extractor (brj27-brj30, branch `brain-exp-gunworth`)

- Instrument `pn-aftermex` / `pn-mexbuy` (each hand leaving an extractor job; each extractor purchase). One game
  vs v0.5.28, to minute 12: 74% of extractors are bought with no gun planned (no pair note); the planner's life for
  them is about right (290-590 s by depth against 300-725 real) and a death is priced as a rebuy.
- Real rebuys (three games): of 31-36 extractors killed by minute 12, 24-42% were never replaced; the rest came back
  in a median 72-100 s. v0.5.28 lost 14-26 and replaced every one (median 100-140 s).
- brj28: the pair's gun kept on offer until covered, on the pair's own scale: guns beside extractors unchanged (20%).
- brj29: a hot site closes the road only to a hand still walking to it (as maketask does). Kept.
- brj30: guns ranked against the best gun still open to start, not one being built. Guns standing at minute 12 over
  four games 143 -> 150 -> 178; defence share at minute 10 0.15-0.24 against a 0.18-0.20 target (brj18: 0.09/0.21),
  at minute 20 0.13-0.18 against 0.15-0.19. Guns beside extractors still 21% (v0.5.28 54-60%).
- v0.5.28's gun metal is still 2.5 times ours at minute 12 (16-19k against 6-7.5k) at a similar share: it spends
  more by then, and from minute 12 twice as much (93k started in minutes 12-18 against 55k).

## 12-31: v0.6.0 candidate against v0.5.30, release held

203e2e49 against v0.5.30, +50 both, same faction both sides, seats swapped: 4v4 Comet Catcher 0-4 (ended at minutes
19.5-25.2), 1v1 Comet Catcher 0-4, 1v1 Full Metal Plate 0-2 with two timeouts. In the four 4v4s, new / old:

| minute | extractors built | metal in towers | metal lost |
|---|---|---|---|
| 4 | 9-15 / 18-21 | 0.1-0.3k / 0.9-1.2k | 0-0.9k / 0-3.0k |
| 8 | 20-26 / 32-39 | 0.7-1.0k / 3.3-3.7k | 3.4-8.2k / 0.3-4.3k |
| 10 | 24-35 / 38-45 | 1.1-2.2k / 4.7-5.7k | 6.8-15.3k / 2.0-5.9k |

Army metal is level to minute 10 (19.6-23.2k / 22.3-25.8k). First to die on our side: solars, extractors, raiders.

Also left out of the candidate: main's price for a first ground lab beside a lone air plant (868aef63, branch
ground-lab-price); measure it with seats that go air because their land is cut off before merging it.
