# A front line across the middle of the map

His 12-16, watching games against BARb hard on Red Comet.

## What he wants

Hold our half of the map with a line of towers across the middle, planned top-down by the base planner as one
project. Build it early (the commander can start it), take the extractors behind it, then keep thickening the same
line: stronger guns, construction turrets behind it, radar jammers. Do not spread towers beside every extractor: the
same metal concentrated on the line is far harder to break. If the line does break there is little behind it, so the
army is the reserve that meets the breach.

## Why

- Minutes 10-20, 80 games at +0: we put 1,606 m into guns and BARb 7,955 m; 21% of ours stand in the middle fifth
  of the way between the bases, 35% of BARb's.
- We lose 7,140 army metal there to BARb's 3,910, a quarter of it to towers and most of the rest to units fighting
  beside them: our army spends itself pushing into their defended ground.
- 61% of our new extractors get no tower within a minute (BARb 32%).

## Pricing, not a rule

A gun beside an extractor keeps that extractor. A gun in a closed line keeps its share of every stake behind the
line, weighted by the chance the line holds against the wave it faces (the knot cover already measures that). The
line's place is where our half ends: between our starts and theirs.

## Check

`tools/contract.py`: share of gun metal started in the middle of the map, minutes 10-20 (us 0.13, BARb 0.33).
