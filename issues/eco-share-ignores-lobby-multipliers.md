# Economy spend does not follow the lobby's resource multipliers

Reported 12-29 from an online game hosted with energy conversion 0.1, resource income 0.5, metal extraction x2 and
energy production x2: converters return almost nothing there, and a steady third of spend on economy is wasted once
the extractors stand.

What the code reads: the game applies these multipliers to the unit defs before the AI loads
(`gamedata/alldefs_post.lua`: extraction and energy make times the income multiplier, `energyconv_efficiency` times
conversion times income), and the catalog takes converter efficiency from that custom parameter, so a converter's
price should already be a twentieth of normal. No script reads the `multiplier_*` modoptions themselves.

Not yet measured: whether converters are in fact left unbuilt, and where the economy share of spend goes once
extraction is done. The share's weight (`ecoW` in `apex: budget`) is fixed, not derived from what the best remaining
economy purchase returns.

To run: one 4v4 Comet game with the four modoptions; read converters built, energy spilled, economy / army share of
spend per five minutes, generators built after the last extractor.

Second part of the report: with conversion near nothing the extractors are almost the whole income, so the ground
they stand on decides the game. The spend freed from economy belongs in the army and towers that take and keep
spots. To read in the test game as well: extractors held ours / theirs per five minutes, spots lost and retaken,
and what an extractor spot is priced at against a generator.

## Reading, a live multiplayer game with those settings (beta lane logs, five seats, minute 23)

- Metal income 8-46 a second a seat; energy income 800-2,470 with 600-1,000 a second spilled and storage full.
- Each seat has placed 54-72 converters and 30-67 generators. Economy took 0.11-0.33 of spend, army 0.35-0.60.
- The converter want's own price is right: `convprice v=0.04 gain=0.01`. The plan still starts it at `s=0.8-1.5`:
  `pn-ecodbg armmakr sv=0.94 eta=76726 etaMin=72173`.
- Cause 1: an economy row is scored `ref / time` (`PnRowTime` at weight 1), its time to the target against the best
  row's. The target (four times today's power) is 8-20 hours away here, no row brings it meaningfully nearer, and
  every row, a converter that returns nothing included, scores 0.8-0.95.
- Cause 2 (to confirm): generators are still started with energy spilling; what a generator's energy is counted at
  when conversion is 5% and the bank is full has not been read yet.
- A basic converter costs 1 metal, so the converters themselves waste hands and ground more than metal; the metal
  went to wind turbines, advanced solars and fusions.
