-- S6 engaged grid (the Fable session 11-30): the price of leaving a fight. Our army (2x the attacker) is in a fight at
-- its post when the lab is attacked: the post fight 0.25 / 0.5 / 1x our metal, the attacker 0.5 / 1 / 3x the lab's
-- cost, our arrival 30 s before or after theirs; 18 cells, cycling with the try number. Arms (dev_arena_control0):
-- held (all stay in the post fight), sent (all leave for the lab), split (1.2x the post fight's metal stays, the rest
-- leave; nothing leaves when nothing is over). The fight ends when the lab attack, and the post fight, are decided
-- (or 180 s): the net counts what the post fight did to those left and what the leavers lost. No feints.
return {
	limit = 10800,
	gap = 150,
	jitter = 30,
	defend = {
		building = "armalab",
		unit = "armwar",
		home = -1800,
		attack_dist = 2000,
		arc = 60,
		post_deg = 70,
		min_post = 400,
		timing = { -30, 30 },
		size = { 0.5, 1, 3 },
		ours = { 2 },
		feint = 0.0,
		feint_at = 800,
		fight_s = 180,
		return_s = 120,
		return_r = 300,
		tries = 36,               -- two passes over the 18 cells, then the game ends
		engage = { mults = { 0.25, 0.5, 1.0 }, dist = 500 },
	},
	controls = { held = {}, sent = {}, split = {}, matched = {} },
	sides = { [0] = {}, [1] = {} },
}
