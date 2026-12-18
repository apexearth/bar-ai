# Constructors die in the middle when their army crosses it

Reported 12-18 (his watch): constructors walk toward enemy ground for extractors and many are lost
before one gets through; his suggestions were a full army escort, or waiting until the army has
cleared the way.

## What is measured

- Contract `constructor metal the enemy killed on their half by minute 20`: 661 and 280 metal
  before b97dc574 (BARb 0-72); 110 after, over 8 games on four maps.
- Comet Catcher did not move. Constructors killed from minute 8 to 20 per game: 13-20 before,
  6-26 after. In one Armada game (12-18, cc-2) 26 died; 3 were on their half. The rest died
  around the middle between minutes 14 and 21, to the army BARb walks across it at that time
  (Bulldogs, Flashes, Janus, then Marauders, Thors). They were working the middle extractors
  when it arrived.
- Comet income at minute 20 fell from 184-229 to 109-139 over the same change, with extractor
  starts and extractor losses unchanged; cause not found.

## What is not built

- Nothing tells our army about ground our constructors want but cannot safely reach, so no
  squad goes to clear it (army control is stock BARb; `apex_squads` is off).
- A constructor already working in the middle is not priced against an army walking toward it;
  the road price is read when the job is chosen.

## Next

- Price the job's stay, not only the walk: the chance their army reaches the site before the
  build finishes, from what is seen moving and its speed.
- Ask the army for the ground: the extractor worth our constructors cannot claim, offered to the
  army as a target worth that income.
