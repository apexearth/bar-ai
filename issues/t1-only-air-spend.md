# T1-only games: the rules side pours its metal into aircraft

**Since:** 2026-12-03 (the air ownership 4v4s; his hosted 12-03 game).

## What is wrong

With advanced labs closed (`unit_restrictions_notech2=1`), our seats spend a very large share of their metal on
aircraft, under either owner of the aircraft. On Carrot Mountains 4v4 at +50, seed 1: model-air side 3,563 aircraft
(369k metal), rules-air side 4,094 (376k), against about 450-470k metal built per side in all. In seed 1 swapped the
rules-air side built 2,491 (285k of 604k). Most of it dies: 1,965-3,580 aircraft lost per side.

## Evidence

- `results/armynet` air ownership page (12-03); `tools/armynet/air_arm_read.py`, `tools/armynet/side_tally.py`.
- His hosted game 12-03 (T1 only, randomizer): t7's air plant priced Thunders on the strike wing (`prodrank ...
  armthund:wing=28902` at min ~9, src=rich, income 350-410 m/s) and its `ShareWing` passed 1,180 of them to t6; with
  the model holding them, the rules wing never counted them, so the demand never closed. t6's air plant bought
  Banshees as army (`aT` 48k->193k against `aV` 30k->172k, armkam the only priced air candidate; 1,448 died).
- Rules-air (aircraft never held, the default from rc5) closes the never-counted part, but the 4v4s show the spend
  stays huge: the price of air when the T2 ladder is closed is the open question.

## Where to look

`air/wing.as` and the strike demand (`NaDemandStep`, `StrikeGainFor`), the air plant's ranking in
`market/production.as` (`src=rich`, the army gap filled by gunships), and whether the tech/eco wants that would
absorb metal in a normal game are all closed off by the restriction, leaving air as the only sink.
