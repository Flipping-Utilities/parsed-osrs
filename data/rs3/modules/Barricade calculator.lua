-- <pre>
local p = {}

local lang = mw.getContentLanguage()

function p.main(frame)
	local args = frame:getParent().args
	--inputs
	local shieldTierArg = args.shieldTier
	local turtlingPerkRank = tonumber(args.turtlingRank)
	local nMalletopsTotems = tonumber(args.malletops)
	--outputs
	local res = ""
	
	--figure out value to use for shield tier calculation
	local shieldTierVal = -999
	
	if (shieldTierArg == "0-9") then shieldTierVal = 0
	elseif (shieldTierArg == "10-19") then shieldTierVal = 10
	elseif (shieldTierArg == "20-29") then shieldTierVal = 20
	elseif (shieldTierArg == "30-39") then shieldTierVal = 30
	elseif (shieldTierArg == "40-49") then shieldTierVal = 40
	elseif (shieldTierArg == "50-59") then shieldTierVal = 50
	elseif (shieldTierArg == "60-69") then shieldTierVal = 60
	elseif (shieldTierArg == "70-79") then shieldTierVal = 70
	elseif (shieldTierArg == "80-89") then shieldTierVal = 80
	elseif (shieldTierArg == "90-99") then shieldTierVal = 90
	end
	
	--calculations
	local barricadeDuration = -999
	local barricadeDurationInSeconds = -999
	barricadeDuration = math.floor((8 + math.floor(shieldTierVal/10)) * (1 + .1*turtlingPerkRank)) + nMalletopsTotems*3 --in ticks
	barricadeDurationInSeconds = barricadeDuration * .6 --in seconds
	
	local barricadeCooldown = -999
	local barricadeCooldownInSeconds = -999
	barricadeCooldown = math.floor(100 * (1 + .1*turtlingPerkRank)) --in ticks
	barricadeCooldownInSeconds = barricadeCooldown * .6 --in seconds
	--return results
	res = res .. "<div style=\"font-weight:bold\">The total duration of time Barricade will last is " .. barricadeDurationInSeconds .. " seconds (" .. barricadeDuration .. " ticks).</div>"
	res = res .. "Barricade will have a cooldown of " .. barricadeCooldownInSeconds .. " seconds (" .. barricadeCooldown .. " ticks).<br/>"
	res = res .. "This was calculated using a shield tier within [" .. shieldTierArg .. "], Turtling perk rank " .. turtlingPerkRank .. ", and " .. nMalletopsTotems .. " Malletops farm totems."
	
	return res
end

return p

--</pre>