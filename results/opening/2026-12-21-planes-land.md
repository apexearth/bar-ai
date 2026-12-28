# Why our planes land (12-21, night)

Reported from a watch game (0.1, the v8 model): our fighters sit landed; a player's are up in the air.

Checked:
- Engine (AirCAI.cpp): the fly/land order (cmd 145) value 0 = fly, 1 = land. The game's air plant gadget
  (unit_air_plants.lua) gives every plane it makes the plant's setting, and a plant starts on land.
- 80 player games (scratchpad idle_kind.py): planes ending on fly -- fighters 100% (16,695), constructors 32%,
  bombers and gunships 22%, scouts 21%, transports 10%. Of the planes set to fly, 94% were set the frame they were
  made (the plant's button or a remembered default), 6% later by hand.
- Our test games: no fly/land order at all (the model has no such order kind; generated() also drops the
  at-creation ones from the labels, so it never saw players choose it).

So it is not undertraining: the model cannot give the order, and its data hides the choice. Every plane we make
keeps the plant's land setting, and an idle fighter lands.

Fix (data, inputs, order kinds; no rule): fly/land becomes a state order like fire and move state; the
at-creation settings players' plants and saved defaults give count as the player's choice, labelled at the
moment the plane appears; each plane shows its setting in its inputs. Needs a training restart.

## Built (12-21, 23:50)

- examples.py: fly/land (145) is an order kind and a state order; chosen_orders drops the plant's own land
  hand-down and keeps every fly setting (the plant's button or a saved default), timed just after the plane's first
  unit row; unit row column 17 and the last token column say an own unit flies when idle.
- C++: the same column (the reader counts our own fly/land orders), the order kind, F 224, 18 kinds.
- Checks: 6 player games: 2,211 of 4,355 fly/land rows kept (2,122 fly; 1,847 moved to the plane's first row);
  30 labelled moments: all kind fly/land with value fly, the plane selected in 28, its column still "lands" in all.
  Input parity 480 cases PASS (11,117 own rows set to fly in those games); decision parity 60 cases, 0 differ.
- Training: v11, from v10's snap-0003831 widened (new column at 0, the new kind a copy of fire state's, less likely).

## Review fixes (12-22, ~00:30)

A fresh reviewer read the change. Fixed before v11 had saved anything (v11 restarted from the same v10 save):
- The plant's land hand-down was kept as a player's choice when the plane was never finished (the generated mask
  needs a finish): all 127 "land" labels in 15 games were this. Now a life's first order, land, before it finishes,
  is the game's. Kept land labels in 6 games: 36 (were ~89).
- Off by one: a plane whose first row sat on the order's frame was "seen already" but not in the moment's snapshot
  (f-1): 3% of labels had no plane to select. Now the last row strictly before; selected in 30 of 30.
- The move to the first row now stays inside the plane's life (2 cases had landed in the next unit's).
- The plant's fly and a saved default moved to the same row are one order (180 of 200 doubled ones).
- Values other than fly and land are dropped (none in the data); the reader counts only 0 and 1.
- The writer sends a state order (fire, move, repeat, fly/land) only to a unit whose buttons have it, with a value
  that button has (Unit_getSupportedCommands): an early model could send fly/land to ground units (which clears
  their queue) or a third value the engine reads differently by plane type. Refused as NO_SUCH_MODE (-103).
Input parity again PASS (480 cases).
