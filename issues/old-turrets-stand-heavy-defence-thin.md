# Old light turrets crowd the base late; heavy defence is thin

Online 8v8 on Baryon Tar Lake v1.1, 12-29, beta lane build (ef01fd43), read at minute 45. The other online games of that
evening (Cells, Koom Valley 3) are further examples; Koom is in gameview, `matches/online/`.

## What the logs show

Guns each seat placed over 45 minutes (`apex: placed`):

| seat | light and T1.5 | heavier |
|---|---|---|
| t8 | armbeamer 24, armllt 22, armguard 5 | armpb 2, armamb 2 |
| t9 | armllt 32, armguard 19, armbeamer 15 | armpb 3, armamb 2 |
| t10 | corllt 20, corhllt 6 | cortoast 4, corvipe 1 |
| t11 | armbeamer 26, armllt 23, armguard 4 | armamb 5, armpb 2 |
| t12 | armguard 16, armllt 12, armbeamer 9 | armpb 1, armhlt 1, armamb 1 |
| t15 | corhllt 38, corllt 8 | cortoast 5 |

No seat placed a T3 gun. Defence stood at a tenth of its target: `have=6965 target=69503` on t8 at minute 26.6.

Old guns are kept by a rule, not a price: `apex: reclaim-def-kept ... why=short have=6965 target=69503`, 97 kept to
6 reclaimed on t8. While the defence total is short of target no old gun may go, and with light guns the total
never reaches it, so the ground they stand on is never freed.

Placed after minute 25, same game: t8 13 beamers; t9 14 beamers, 13 armguard, 11 light towers; t15 20 corpun, 20 corhllt. Also after minute 25: t8 73 basic construction turrets to 9 advanced, t15 45 to 13, t9 36 to 17, which crowd the base the same way.

First reading on question 2 (t15, minute 40.2, `apex: pn-prot`): `corhllt@?:d2899=.../v24.6/.../k5.03` beside
`cortoast@?:d529=.../v1.5/.../k2.27`. A gun's plan worth is the extractor stream it keeps, and a light tower is
credited as much stream as a heavy gun at a fraction of the metal, whatever army they field by then. The kept
figure does not ask whether the gun survives or stops what would arrive at minute 40.

Second reading (same seat). Hands at minute 23: 17 basic construction bots and 3 basic vehicles to 7 advanced, so
most elections can only place a basic gun. Where an advanced hand ranks them (`apex: defrank by=corack`), the
heaviest guns are candidates and score lowest: `cordoom=0.0013/kill695/ok0.23`, `armanni=0.0005/kill394/ok0.17`
beside `cortoast=0.0025/ok0.70`, `armamb=0.0006/ok0.83`; 27 of 35 such lines late have every gun refused before
pricing (-1). `apex: pn-guntrace` at one site (raid there 444 metal): `armpb m689 v0.82`, `armguard m1116 v0.74`,
`armbeamer m194 v0.63`, `armamb m2516 v0.56`, `armanni m3516 v0.20-0.51`. A gun is priced by the share of the raid
seen at its site per metal, with the surplus over that raid counted as overkill (`ok`), so the biggest gun scores
worst and a beamer ties a heavy gun. Not priced: the ground each gun takes, and what the army they field at minute
40 (29,000 seen) does to a beamer compared with a gun that outranges it.

## Questions

1. What does an old light gun cost where it stands (ground a heavy gun or a plant needs, the reclaim metal) against
   what it still stops of the army they field now? That comparison should decide, not the shortfall test.
2. Why does the defence row buy light guns at minute 30-45 with the target ten times what stands: is a heavy gun's
   kept figure read at the same site, and can the hands that are there build it?
3. T3 guns: are they candidates at all on these seats (hands, unlock), and what do they score?

## To do

Contract check `light guns after m25` is in; then the fix. Reproduce on a long 8v8.
