# Defences are not rebuilt nearer the base after the outer ones fall

His 11-28, watching hosted games: there is a lot of risk close to our base, and once the outer defences are lost
no newer ones go up closer in.

Contract check: `defence_short_minutes` (share of the game the defence stood under half of the pricer's own target
in spans where the enemy killed a finished structure on our half).

## Evidence (hosted 8-seat game ending 17:41 on 11-28, v0.5.23 script 6c76b3e0)

`defmeasured-stat`, target against standing defence metal:

| minute | seat 8 target / have | seat 14 target / have |
|---|---|---|
| 24 | 1,479 / 1,495 | 14,158 / 7,430 |
| 32 | 4,864 / 1,680 | 53,386 / 8,480 |
| 64 | 9,531 / 715 | 39,712 / 3,930 |
| 80 | 5,174 / 530 | 18,100 / 2,870 |
| 88 | 374 / 765 | 30,896 / 0 |

Structures lost by minute 88: seat 8 137, seat 14 200. The target asks for the defence; it is not built.

Where the candidates go (`defgates`, refused / seen, whole game):

| gate | seat 8 | seat 14 |
|---|---|---|
| site.nostop (the gun adds no share of the stop) | 13,000 / 17,746 | 11,678 / 23,716 |
| site.interior (less than half its reach outside the hull) | 6,940 / 28,527 | 3,457 / 31,584 |
| site.nostake | 3,795 / 21,541 | 4,366 / 28,082 |
| def.obsolete | 12,415 / 14,246 | 8,922 / 10,142 |
| def.nosite | 5,237 / 14,246 | 1,431 / 10,142 |

Late sample (seat 8, minute 82): the winning gun is priced with `threat=194460 cover=0->0 stopped=0.000`, value
0.0003. At minute 88 every gun in `defrank` reads -1.

## Reading, not yet proven

- A gun's worth is the share of `threat` it stops. With the believed enemy at 194k, one gun stops about nothing, so
  every site prices near zero exactly when the base is being hit. What arrives at one approach is far smaller
  (`arrM / arrivals`: about 1k each by minute 39, about 5.8k each by minute 88).
- The interior rule (his 09-19: no gun in the base interior) is measured against the hull of what we own. Whether
  the hull pulls in after the outer ring dies, so the new rim is near the base, is not checked yet.
- 87% of gun types are marked obsolete (discounted, not refused); not yet read for what it does to the cheap guns
  a broke seat can afford.

## Next

Instrument per defence loss: where the lost gun stood, the hull radius before and after, and the best site value
offered within its reach in the next two minutes with the gate that refused it. Then decide what `threat` should be
at a site (what arrives there, not their whole army); that is a pricing choice to put to him.
