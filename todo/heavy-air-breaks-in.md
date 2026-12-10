# Heavy gunships break in with the T3 push, and open the way for nukes (his 12-10)

His 12-10 8v8 on v0.5.26: seat 13 held 18 Tyrannus and 12 gunships at home all game. His view of what they were
for:
- with fighter cover, they could push;
- arriving at the same moment as a T3 ground push, they break through;
- flying in to kill the anti-nuke, then nukes landing behind them, is a big win.

## What exists and what is missing (12-10)

| Part | State |
|---|---|
| Gunships price the AA on their route as a fight, not as damage taken without reply | bacc66b1 (brain branch), Mac scenario `fortress_wing` |
| A team ground operation going GO asks the gunships to decide at once | built (`nnair.as`, `TeamGoOp`) |
| A cell's price counting our ground army arriving there at the same time | missing. The gunships price each cell as if they attack alone, so a joint push still reads as the whole wing lost. The friendly army at the cell should share the AA and defence fire in the race, and kill AA as it goes. |
| Fighter cover for gunships | missing. Escort pricing (`NaEscortDps`, `NaEscortWaitPays`) is bombers only. |
| The anti-nuke as an air target worth the nuke strikes it unlocks | missing. It is the same pattern as their AA as a bomber target (`NaAACands`): the cell is worth its own metal plus how much the best nuke volley's net rises with that anti gone. The nuke director already drops its bar when a sighted anti dies, so the follow-up launch happens on its own. |

## Order of work

1. Measure the route fix (`fortress_wing`: 3 runs against v0.5.26).
2. The anti-nuke unlock: priced off `nukes.as`'s best volley with and without that anti.
3. Ground arrival in the gunship race: our army's power at the cell in the same window.
4. Fighter cover for gunships, by the bombers' escort price.

Each step gets a scenario before a game. Related plays: [one-target-late-game](one-target-late-game.md), [strike-their-aa](strike-their-aa.md),
[air-arrives-together](air-arrives-together.md).
