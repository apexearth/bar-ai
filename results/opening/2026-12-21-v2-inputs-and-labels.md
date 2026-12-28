# v2: inputs a player could have, and labels for removes and states (12-20/21)

## What players give that the model could not send (80 views, first 8 minutes, 100,117 orders)
- Kinds: build 50.5%, remove 18.8%, move 16.6%, move state 3.0%, guard 2.7%, insert 2.7%, repair 2.3%,
  reclaim 1.2%, fire state 0.8%, repeat 0.2%; the rest under 0.3% each.
- Units per order: one 94.5%, two 4.2%, three or more 1.3%. Group selection can wait for the army stage.
- Area forms (repair or reclaim with 4 params): 388 of 100,117.
- State values: move state 0 (hold) 2,366, 1 616, 2 16; fire state 2 787, 0 57; repeat on 190, off 22.

## Label bugs found and fixed
- A remove's one param is a queue item's tag; it was matched against unit ids, so the target label pointed at
  whatever token had that number. Now a remove points at the queue token of the item it took out (the recorder's
  QR line): 384 of 384 removes that took something out, on 12 games. 160 took nothing out; they keep only their
  kind and mode.
- Move state, fire state and repeat have the value (0-2) as their one param; it was matched against unit ids too.
  Now a `state` part (3 values) learns it.
- The target part is now learned only for repair, guard, reclaim and attack, and for removes.

## Inputs fixed (Python and the C++ reader's tokenizer together)
- A unit id the game gives again after a death: a death now ends only the rows before it, and a builder's queue
  from before its id's last death is not its queue.
- Enemies that died while seen are forgotten. Those that died out of sight stay remembered, as a player would.
- An enemy building in view counts as seen now (buildings are sampled every 10 s, mobile units every 1/3 s).
- An enemy's orders (command and target) are no longer an input; the player sees only where it goes.
- A team with no start unit: the map centre, in the clock-and-economy inputs as in the tokens.

## Check run
15 minutes of training on 1,716 games: every part learns; state loss 0.23-0.32; target loss 0.69-0.75 (it was
1.03-1.13 in the 3-hour run with the bad labels). The full run (10 hours) is `G:/bar-ai-archive/models/v2`.
