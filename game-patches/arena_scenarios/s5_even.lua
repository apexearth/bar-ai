-- S5, the even field fight at Battle Blitz unit mixes (the Fable session 11-28: in Blitz the model takes fights
-- outnumbered, arrives in ones and twos and leaves fights it is in; 5a showed it is the model's own fighting). Two even
-- armies of the rules army's minute-8 Blitz mix (tools/armynet/army_mix.py on blitz-g2b: Can, Warrior, Marauder,
-- Pawn, Halberd, Pyro, Mangonel; 12 units, 3,410 metal at Blitz costs), 1,800 apart on open ground. Theirs is scripted,
-- fighting its way through ours, marching together at its slowest unit's speed until the first hit (the rules army
-- gathers before it goes). Ours is the model. Known good: hold as one block and take
-- them as they come; known bad: charge, the fast units first. The try line logs how much of ours stood within 600 of
-- our lead unit at the first hit (arrive600) and what left the fight alive (left_m, left_healthy_m). Needs the Blitz
-- game settings (blitz = true: gym_actor adds them). Offsets in elmos from the map centre: x toward ally 1, z across.
local function mix(x, sign, group)
	local rows = {
		{ "corcan", 3, 0 }, { "corhal", 1, 0 }, { "armwar", 2, 80 }, { "legmrv", 2, 80 }, { "corpyro", 1, 80 },
		{ "armpw", 2, 160 }, { "armmanni", 1, 260 },
	}
	local out = {}
	for _, r in ipairs(rows) do
		out[#out + 1] = { def = r[1], n = r[2], x = x - sign * r[3], z = (#out % 2 == 0) and -90 or 90, pitch = 60,
			health = { 0.9, 1.0 }, group = group }
	end
	return out
end

return {
	blitz = true,
	fight_log = true,
	limit = 5400,                 -- 3 minutes
	gap = 150,
	result = "survive",
	score = "killed_minus_lost",
	jitter = 40,
	sides = {
		[0] = {
			units = mix(-900, 1, "all"),
			buildings = {
				{ def = "armrad", x = -1700, z = 0 },   -- our AI must know them to attack them (as s1, s3, s4)
			},
		},
		[1] = {
			fight = { -1800, 0 },     -- scripted, the same every try
			together = true,          -- marches at its slowest unit's speed until the first hit (it gathers before it goes)
			units = mix(900, -1, "all"),
		},
	},
	controls = {
		-- known good: stand as one block and fight what comes
		hold = {
			{ who = "all", cmd = "fight", at = { -900, 0 } },
		},
		-- the same, as a tight ball firing together on the enemy nearest it
		holdball = {
			{ who = "all", cmd = "focus", at = { -900, 0 }, r = 700 },
		},
		-- known bad: charge them, each unit at its own speed (our fast ones arrive alone)
		charge = {
			{ who = "all", cmd = "fight", at = { 900, 0 } },
		},
	},
}
