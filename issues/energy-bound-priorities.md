# Energy-bound base spends on the wrong things (Carrot 1v1 vs v0.5.28, his watch 12-14)

Energy is the binding input from about minute 8 to the end: we spill a quarter of our metal while the release
holds twice our energy. His watch game of the 12-14 build (Apexplant lane-plant, constructor wait and extractor
draw priced) showed what we buy instead of energy:

- Opening: metal stall, and a pop-up beam tower plus a light tower stood inside the small home base early, while the
  extractors outside had none.
- A T2 lab started, then dropped for lack of energy; later two T2 labs built at once.
- Extractor upgrades while metal already spilled.
- A Juno (energy-heavy) while short of energy.
- Too few nanos at the newer plants (energy could not feed them anyway).
- Army chased the enemy army through our base and lost half of it.
- Outlying extractors still bare; the cloaked ones did survive enemy armies walking past, so cloak earns its keep.
- Nuked at minute 22 with no anti-nuke standing.
- A few constructors on a fusion late; it should come far sooner.

Instruments: `scratchpad eco20.py` (energy, generators, spill at 15/20 min), contract `metal spilled from a full
bank`, `pn-eco-trace` (best energy, moho, fusion prices), `pn-mexdef` (plain vs cloaked extractor at one spot).

Second watch (12-14, constructor fix in): no anti-air until enemy bombers arrived, and the first bombing runs took a
large share of our energy income. A few AA at the base's outskirts before any air is seen would have stopped it.
A second advanced lab framed while the first stood half built, at energy that could not feed one.
T2 constructors spent the energy-short middle game on work any T1 hand could do (two helped frame a T1 lab, one went
to help a T1 AA tower) and walking between jobs; the first fusion started near minute 30. Their time is only theirs
to give to fusions, upgrades and advanced converters; a T1 job they take frees nothing the T1 hands lacked.
Same game: their nukes launched in volleys (about seven at once by minute ~38) against one anti. The salvo estimate
read 10 from their volleys and silos at minute 34.8 and asked for a second anti (one stops about six at once), but
the second never stood in time: the 38,000 E bill, one frame abandoned at 35.8 when its builder fled hurt, restarted
at 39.9, scored 1.18 beside extractors. The planner scores a project against the best of its own kind and caps how
far one kind's row can rise over another, so an anti guarding the whole base (100k+ metal) cannot outrank ordinary
work by what it protects.
