# 8v8: level army at minute 16, half of theirs at minute 20, on the same income

Supreme Isthmus 8v8 v BARb hard, +50, 12-30, 8 games (Mac, 4 games of an earlier build: 66k v 96k at minute 20). Metal
income level throughout (515 v 522 at minute 16, 720 v 725 at 20, 853 v 869 at 24).

Finished metal a game, ours v theirs (4 games): minutes 16-24 energy and conversion 77k v 35k; T3 units 13k v 52k; to
minute 24 T3 13k v 52k, defence 57k v 109k.

- Energy thrown away by minute 12: 428k v 220k. T1 converters standing: 60 v 91 at minute 12, 87 v 152 at 20, on the
  same energy income. We buy T2 converters (370 metal) instead: 23 v 8 at minute 20, 44 v 16 at 24.
- T2 labs: 5.4 v 2.5 at minute 12 at 2,600 each. First gantries: 0 v 0.4 at minute 16, 0.6 v 2.2 at 20.
- Nano turrets 120 v 92 at minute 24.
- Comet 4v4 (8 games) has the same shape with a higher income than theirs: energy thrown away 112k v 23k by minute 12,
  435k v 213k by 24; no gantry of ours finished by minute 24 against 1.1.

Next: why a seat that is throwing energy away does not buy T1 converters.

## Why no converter while energy is thrown away, 12-30

`DPowerOf` (eta.as) takes the energy all started frames are owed off the measured spill before it credits a converter, as
if all of it were due within the 30 s lookahead. Over 16 games, minutes 4-16, with 70 E/s or more thrown away, that
charge took the whole credit in 82% of samples on Isthmus (median 517 charged against 173 thrown away) and 91% on
Comet (662 against 138). The market price of the same converter was 52-79 against 0.3-5 for the generators the planner
started instead. A frame draws only as fast as the hands on it build, and that draw is already out of the spill.

Thrown away, minutes 4-16: ours 10% of the energy made on Isthmus (8.1k metal a game at 70 E a metal), BARb 4% (2.9k);
Comet 6% and 2%. 16 of 64 Isthmus seats lose over 15%. Same charge on the generator's credit, where it hid the waste.
Tried: charge only the draw above the measured pull (`OwedDrawE`). Reverted, no gain shown. Isthmus waste per game 5, 14,
8, 4% against 4, 7, 11, 17, 8, 5, 20, 9% before; basic converters by minute 12 no higher. Comet from the same start side
7% (5 games) against 5-7% (16 games), metal income at minute 20 434 against about 513, army level.

A second cause, in few seats: the charge for the ground a basic converter holds (`groundW`, ProposeConvert) takes its
whole yield. One seat (owI3 t6) was refused 143 of 243 times by minute 13 and lost 44% of its energy while it raised 48
winds on the same ground, which pay no such charge. 9 of 96 Isthmus seats are refused over 40% of the time; they lose
16% of their energy and make 15% of all the waste. 62% of the waste is in seats refused under 5% of the time.

Start side on Comet: with the same code, army at minute 20 is 36k v 22k from one side and 32k v 37k from the other. All
16 older PC games were from the first side, so comparisons must hold the side fixed.

## The army target read under the army held, fixed 12-30

On a map with water the naval lead seats keep 75% of the army target for ships. The land labs took that share off the
whole target, which is the army held plus what is still owed, so it read under the army standing and they ordered
nothing: 44% of land lab decisions after minute 8, about 5 of 8 seats a game, 91% of them in seats with no yard; 5 of 29
finished gantries never started a unit (12 Isthmus games). Now the share comes off what is still owed, and only once a
yard stands. Contract row "land factory told enough army, target under the army held".

Four games, sides alternating, against the 12 before: our army at minute 20 77, 83, 86, 83k (mean 82k) against 46-70k
(mean 57k); BARb's 78k against 87k. At minute 16 51k against BARb's 28k. Metal income at minute 20 766 against 703.
Comet has no water and is not touched. T3 finished in minutes 16-24 is still 20k against 46k.
