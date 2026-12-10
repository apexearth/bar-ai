-- S6 engaged (Fable 11-30): the corners with our army already in a fight at its post when the lab is attacked (an idle army answering tells little). S6, a costly building of ours under attack while the army is away (the Fable session 11-30): does sending the army
-- pay, and in which cells? The replays cannot say (at matched threat, the buildings players sent army to survived less
-- often: issues/army-ignores-buildings-at-risk.md). Defend mode in dev_arena.lua: the building (an advanced bot lab)
-- at the home end; our army posted on the flank away from the attack; their group walks at the building from a random
-- bearing, a feint in one try of four turning back at 800. Both armies Warriors. Cells, cycling with the try number
-- (4 x 4 x 3 = 48): timing, our army's arrival in seconds after the attacker's (-30 before, 0 with, 30, 60 after);
-- size, the attacker's metal over the building's cost; ours, our army's metal over the attacker's. Arms
-- (dev_arena_control0): held, sent, matched. Result line [BARAI_DEFEND]; tools/armynet/defend_table.py reads them.
return {
	limit = 10800,                -- fight_s + return_s, at most
	gap = 150,
	jitter = 30,
	defend = {
		building = "armalab",
		unit = "armwar",
		home = -1800,             -- the building, along the line from the centre toward ally 0's start
		attack_dist = 2000,       -- the attacker's start, from the building
		arc = 60,                 -- the attack's bearing: within this many degrees of the line toward ally 1
		post_deg = 70,            -- our post's bearing from the building, on the flank away from the attack
		min_post = 400,
		timing = { -30, 60 },
		size = { 0.5, 3 },
		ours = { 2 },             -- at 2x the matched arm sends half; at 1x or less it is sent
		feint = 0.25,
		feint_at = 800,
		fight_s = 180,
		return_s = 180,
		return_r = 300,
		tries = 20,               -- five passes over the 4 cells, then the game ends
		engage = { mult = 0.5, dist = 500 },   -- an enemy group of half our metal fighting at our post
	},
	controls = { held = {}, sent = {}, matched = {} },
	sides = { [0] = {}, [1] = {} },
}
