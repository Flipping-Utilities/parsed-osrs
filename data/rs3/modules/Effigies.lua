--
-- Implements [[Calculator:Other/Dragonkin lamps]]
--
local p = {}

local effigy_exp = mw.loadData("Module:Effigies/data");
local commas = require('Module:Addcommas')
local XP = require("Module:Experience");
local yn = require("Module:Yesno");

function p.effigies_for_level(frame)
    local target_level = frame.args.level
    local current_xp = frame.args.xp
	local skill120 = yn(frame.args.dg);
	local isElite = yn(frame.args.elite);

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
		local level = XP._level_at_xp(xp, isElite);
		-- Clamp virtual levels
		if (level > 120) then
			level = 120;
		end
		if (level > 99 and not (skill120 or isElite)) then
            return 99
        else
            return level
        end
    end

    local target_xp = tonumber(XP._xp_at_level(target_level, isElite))
    local effigies = 0

    while current_xp < target_xp do
        effigies = effigies + 1
        current_level = level_at_xp(current_xp)
        local xp_per_effigy = effigy_exp[current_level]

		if isElite then
			-- Elite skill XP gain is halved from Dragonkin lamps
			xp_per_effigy = xp_per_effigy / 2
		end

        current_xp = current_xp + xp_per_effigy
    end

    return 'You will need '..commas._add(effigies)..' dragonkin lamps or stars.'
end

return p