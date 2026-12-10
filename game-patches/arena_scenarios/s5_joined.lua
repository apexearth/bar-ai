-- S5, a fight already joined at Battle Blitz unit mixes (the Fable session 11-28; see s5_even.lua for the mix): even
-- metal, the two armies 300 apart and in each other's range at the start, hp 60-100% (the fight has been going). Theirs
-- is scripted and fights on through. Known good: stay until it is decided; known bad: pull back and come again. In
-- Blitz the model's units left fights they were in (8.9k of metal over 12 fights in 5a). s5_losing is the case where
-- leaving is right, so staying is not learned as always right. Needs the Blitz game settings (blitz = true).
local function mix(x, sign, group)
	local rows = {
		{ "corcan", 3, 0 }, { "corhal", 1, 0 }, { "armwar", 2, 80 }, { "legmrv", 2, 80 }, { "corpyro", 1, 80 },
		{ "armpw", 2, 160 }, { "armmanni", 1, 260 },
	}
	local out = {}
	for _, r in ipairs(rows) do
		out[#out + 1] = { def = r[1], n = r[2], x = x - sign * r[3], z = (#out % 2 == 0) and -90 or 90, pitch = 60,
			health = { 0.6, 1.0 }, group = group }
	end
	return out
end

return {
	blitz = true,
	fight_log = true,
	limit = 5400,
	gap = 150,
	result = "survive",
	score = "killed_minus_lost",
	jitter = 30,
	sides = {
		[0] = {
			units = mix(-150, 1, "all"),
			buildings = {
				{ def = "armrad", x = -1700, z = 0 },
			},
		},
		[1] = {
			fight = { -1800, 0 },
			units = mix(150, -1, "all"),
		},
	},
	controls = {
		-- known good: fight on the spot until it is decided
		stay = {
			{ who = "all", cmd = "fight", at = { -150, 0 } },
		},
		-- known bad: pull back 1,350, then come again
		leave = {
			{ who = "all", cmd = "move", at = { -1500, 0 } },
			{ who = "all", cmd = "fight", at = { 150, 0 }, queue = true },
		},
	},
}
