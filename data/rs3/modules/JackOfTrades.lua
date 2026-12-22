local p = {}
local jot_exp = mw.loadData("Module:JackOfTrades/data")
local commas = require('Module:Addcommas')
local XP = require("Module:Experience")
local yn = require("Module:Yesno")

-- Function to apply multiplier based on Jack of Trades aura tier
local function applyMultiplier(xp_per_jot, jotTier)
    if jotTier == "Normal" then
        return xp_per_jot * 3 / 2
    elseif jotTier == "Master" then
        return xp_per_jot * 2
    elseif jotTier == "Supreme" then
        return xp_per_jot * 5 / 2
    elseif jotTier == "Legendary" then
        return xp_per_jot * 3
    else
        return xp_per_jot
    end
end

function p.jot_for_level(frame)
    local target_level = frame.args.level
    local current_xp = frame.args.xp
    local skill120 = yn(frame.args.dg)
    local isElite = yn(frame.args.elite)
    local jotTier = frame.args.jotTier or "Normal"  -- Default to "Normal" if not provided

    if type(current_xp) == 'string' then
        current_xp = commas._strip(current_xp)
        current_xp = tonumber(current_xp)
    end

    if type(target_level) == 'string' then
        target_level = commas._strip(target_level)
        target_level = tonumber(target_level)
    end

    local current_lvl

    local function level_at_xp(xp)
        local level = XP._level_at_xp(xp, isElite)
        
        -- Clamp virtual levels
        if level > 120 then
            level = 120
        end

        if level > 99 and not (skill120 or isElite) then
            return 99
        else
            return level
        end
    end

    local target_xp = tonumber(XP._xp_at_level(target_level, isElite))
    local jot = 0

    while current_xp < target_xp do
        jot = jot + 1
        current_level = level_at_xp(current_xp)
        local xp_per_jot = jot_exp[current_level]

        -- Apply the multiplier based on Jack of Trades aura tier
        xp_per_jot = applyMultiplier(xp_per_jot, jotTier)

        if isElite then
            -- Elite skill XP gain is halved from lamps
            xp_per_jot = xp_per_jot / 2
        end

        current_xp = current_xp + xp_per_jot
    end
	
	local output = 'You will need ' .. commas._add(jot)
	if jot == 1 then
		output = output .. ' day.'
	else
		output = output .. ' days.'
	end
	
	return output
	
end

return p