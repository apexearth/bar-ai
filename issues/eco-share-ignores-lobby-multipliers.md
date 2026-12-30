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
