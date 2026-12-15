# Outplayed: turtle, trade efficiently, rebuild (his 12-11)

## What he described

When we hold much less of the map, we have that much less income: on a third of theirs no split of ours outspends
them, so more army is not the answer. A player then trades efficiently instead: strong defences, nano turrets healing
them, shields, long-range units to answer their artillery. Defences kept alive cost little after they stand, so the
money goes into economy until we are strong enough to break out.

But spam never stops: their army arrives with radar jammers and artillery that our towers cannot see, and cheap fast
units are what find, spot and hit it.

## Built so far (12-11, behind apex_army_price, under test)

- Army is priced in the defence currency: hold (as towers) plus take (their extractors over the army it takes).
- The army's share of income rises while they hold more known spots, scaled by whether the ground can be won back:
  (our army / theirs)^2 x our spots / theirs, each at most 1. Far behind, the lift fades and towers, their healing
  turrets (want_nano.as fort turret) and economy outbid army; the army keeps its base share and hold price.

## Not built

- Spam and spotters priced by unseen fire: protect_shelled.as already records where our statics take fire from
  shooters out of reach or unseen, but prices only our jammers. The same ledger should raise the worth of cheap fast
  units (and radar coverage) that find and kill the shooters.
- Long-range units against their artillery when we are shelled: check what the counters pricing already offers.
- Check in a lost game that the money moves to defence, healing and economy, and that defences outlast their cost.
