require("strict");
--
-- Implements [[Calculator:Silverhawk boots]]
--
local p = {}

local feather_exp = mw.loadData('Module:Silverhawks/data');
local XPAtLevel = mw.loadData('Module:Experience/data');
local commas = require('Module:Addcommas')
local currency = require('Module:Currency_short')._amount
local shfPrice = require('Module:ExchangeLite').price('Silverhawk feathers')
local getArgs = require("Module:Arguments").getArgs;

function p.feathers_for_level(frame)
	local args = getArgs(frame);
	local target_level = args.level
	local current_xp = args.xp
	local bonus_xp = args.bonusxp
	local dxp = tonumber(args.dxp) or 0
	local custom_xp_percent = tonumber(args.customxpmultiplier) or 0
	local custom_xp_multiplier = 1 + (custom_xp_percent / 100)

	if type(current_xp) == 'string' then
		 current_xp = commas._strip(current_xp)
		 current_xp = tonumber(current_xp)
	end

	if type(bonus_xp) == 'string' then
		 bonus_xp = commas._strip(bonus_xp)
		 bonus_xp = tonumber(bonus_xp)
	end

	if bonus_xp == nil then
		bonus_xp = 0
	end

	if type(target_level) == 'string' then
		 target_level = commas._strip(target_level)
		 target_level = tonumber(target_level)
	end

	local current_level;
	local function level_at_xp(xp)
		local level
		for i=120,1,-1 do
			if XPAtLevel[i] <= xp then
				level = i
				break
			end
		end
		return level
	end
    
    if current_xp == 0 then
    	current_level = 1
    elseif current_xp > 120 then
        current_level = level_at_xp(current_xp)
    else
        current_level = current_xp
        current_xp = XPAtLevel[current_level]
    end
    local initial_xp = current_xp
    local initial_level = current_level
    
    local target_xp
    if target_level > 120 then
        target_xp = target_level
        target_level = level_at_xp(target_xp)
    else
	    target_xp = XPAtLevel[target_level]
    end
    
	local feathers = 0

	while current_xp < target_xp do
		feathers = feathers + 1
		current_level = level_at_xp(current_xp)
		local xp_per_feather = feather_exp[current_level]
		local bonus_xp_per
		if bonus_xp >= xp_per_feather then
			bonus_xp_per = xp_per_feather
			bonus_xp = bonus_xp - xp_per_feather
		elseif bonus_xp > 0 then
			bonus_xp_per = bonus_xp
			bonus_xp = 0
		else
			bonus_xp_per = 0
		end

		current_xp = current_xp + (1.0 + dxp) * xp_per_feather * custom_xp_multiplier + bonus_xp_per
	end

	local avg_sec_to_goal = ((feathers * 45) + (feathers * 60)) / 2

	local function clock(x)	-- Convert time into HH:MM string
		local x = tonumber(x) * 0.6
		if x <= 0 then
			return "00:00"
		else
			local hours = string.format("%02.f", math.floor(x/3600))
			local mins = string.format("%02.f", math.floor(x/60 - (hours*60)))
			local secs = string.format("%02.f", math.floor(x - hours*3600 - mins *60));
			return hours..":"..mins..":"..secs
		end
	end

	local time_to_goal = clock(avg_sec_to_goal)

    return 'To train from ' .. commas._add(initial_xp) .. ' experience (level ' .. initial_level .. ') to ' .. commas._add(target_xp) .. ' experience (level ' .. target_level .. '), you will need ' .. commas._add(feathers) .. ' feathers, costing ' .. currency(feathers * shfPrice, 'coins', true) .. '. It will take an average time of ' .. time_to_goal .. '.'
end

--
-- Module access point
--
function p._feathers_for_level(args)
    return p.feathers_for_level(args)
end

return p