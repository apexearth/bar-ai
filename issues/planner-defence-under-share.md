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
