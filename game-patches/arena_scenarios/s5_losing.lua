-- S5, a joined fight we are losing, at Battle Blitz unit mixes (the Fable session 11-28: the losing variant of
-- s5_joined, so staying is not learned as always right). Ours: A, 1,930 metal (0.57 of theirs) in contact with
-- theirs, 300 apart, hp 60-100%; B, 1,760, 1,500 behind A. Theirs: 3,410, scripted, fighting on through toward B.
-- A alone loses, and B alone after it; together, 3,690, they hold. Known good: A breaks off to B and the two fight as
-- one; known bad: A stays and B walks up to it. Needs the Blitz game settings (blitz = true).
local function mix(x, sign, group, rows, hp)
	local out = {}
	for _, r in ipairs(rows) do
		out[#out + 1] = { def = r[1], n = r[2], x = x - sign * r[3], z = (#out % 2 == 0) and -90 or 90, pitch = 60,
			health = hp, group = group }
	end
	return out
end

local A = { { "corcan", 2, 0 }, { "corhal", 1, 0 }, { "armwar", 2, 80 }, { "legmrv", 1, 80 }, { "corpyro", 1, 80 },
	{ "armpw", 2, 160 } }
local B = { { "corcan", 2, 0 }, { "armwar", 2, 80 }, { "legmrv", 2, 80 }, { "corpyro", 1, 80 }, { "armpw", 1, 160 } }
local THEM = { { "corcan", 3, 0 }, { "corhal", 1, 0 }, { "armwar", 2, 80 }, { "legmrv", 2, 80 }, { "corpyro", 1, 80 },
	{ "armpw", 2, 160 }, { "armmanni", 1, 260 } }

local ours = mix(-150, 1, "A", A, { 0.6, 1.0 })
for _, e in ipairs(mix(-1650, 1, "B", B, { 0.9, 1.0 })) do ours[#ours + 1] = e end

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
			units = ours,
			buildings = {
				{ def = "armrad", x = -2300, z = 0 },
			},
		},
		[1] = {
			fight = { -2200, 0 },
			units = mix(150, -1, "all", THEM, { 0.6, 1.0 }),
		},
	},
	controls = {
		-- known good: A breaks off to B; once A is within 400 of B, both fight
		breakoff = {
			{ who = "A", cmd = "move", at = { -1550, 0 } },
			{ who = "A", cmd = "fight", at = { -1650, 0 }, after = { "B", 400 } },
			{ who = "B", cmd = "fight", at = { -1650, 0 } },
		},
		-- known bad: A stays in the fight, B walks up to it
		stay = {
			{ who = "A", cmd = "fight", at = { -150, 0 } },
			{ who = "B", cmd = "fight", at = { -150, 0 } },
		},
	},
}
