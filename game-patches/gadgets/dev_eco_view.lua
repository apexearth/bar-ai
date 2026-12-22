--------------------------------------------------------------------------------
-- dev_eco_view.lua -- every team's bank, storage, income and spending, for the
-- gameview economy panel (tools/gameview.py reads the [BARAI_ECO] lines).
--
-- One line per team every 150 frames (5 game seconds):
--   [BARAI_ECO] frame=F team=T ally=A m=cur ms=storage mi=income mu=expense
--               e=cur es=storage ei=income eu=expense
--
-- Inert unless the start script sets `dev_stats=1` (run_match.py does).
--------------------------------------------------------------------------------

local modOptions = Spring.GetModOptions() or {}
local enabled = tostring(modOptions.dev_stats or "") == "1"

-- Telemetry goes through the log sink (dev_log_sink.lua), not the console.
local function BARAI_Echo(line)
	if GG and GG.BARAI_LOG then
		GG.BARAI_LOG(line)
	else
		Spring.Echo(line)
	end
end

function gadget:GetInfo()
	return {
		name    = "Dev Eco View",
		desc    = "Per-team bank, storage, income and spending for the gameview economy panel.",
		author  = "bar-ai (local)",
		date    = "2026-12-20",
		license = "GNU GPL, v2 or later",
		layer   = 1003,
		enabled = enabled,
	}
end

if not gadgetHandler:IsSyncedCode() then
	return
end

local PERIOD = 150
local gaia = Spring.GetGaiaTeamID()

function gadget:Initialize()
	if not enabled then
		gadgetHandler:RemoveGadget(self)
	end
end

function gadget:GameFrame(frame)
	if frame % PERIOD ~= 0 then
		return
	end
	for _, teamID in ipairs(Spring.GetTeamList()) do
		if teamID ~= gaia then
			local mc, ms, _, mi, mu = Spring.GetTeamResources(teamID, "metal")
			local ec, es, _, ei, eu = Spring.GetTeamResources(teamID, "energy")
			-- nil for a team id the engine does not know: no line for it
			if mc ~= nil and ec ~= nil then
				local _, _, _, _, _, allyTeam = Spring.GetTeamInfo(teamID, false)
				-- ACCEPTED: a dead team keeps getting lines with what the engine reports (zeros) -> its row
				-- shows no income; true and harmless.
				BARAI_Echo(string.format(
					"[BARAI_ECO] frame=%d team=%d ally=%d m=%d ms=%d mi=%.1f mu=%.1f e=%d es=%d ei=%d eu=%d",
					frame, teamID, allyTeam or -1,
					mc, ms or 0, mi or 0, mu or 0,
					ec, es or 0, ei or 0, eu or 0))
			end
		end
	end
end
