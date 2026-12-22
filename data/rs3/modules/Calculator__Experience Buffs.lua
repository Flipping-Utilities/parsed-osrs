-- <nowiki>
local p = {}
local skillpic = require('Module:Skill clickpic')._main
local commas = require('Module:Addcommas')._add

local multiplier_list = {
	["altar_powder"] 	= {["Altar"] = 2500, ["Chaos altar"] = 2500, ["Powder"] = 2500},
	["antisun"] 		= {["true"] = 50},
	["apmeken"]			= {["true"] = 10},
	["artificer"]		= {["10"] = 50},
	["avatar"]			= {["3%"] = 30,	["4%"] = 40, ["5%"] = 50, ["6%"] = 60},
	["beach"]			= {["true"] = 1}, -- Act as a boolean
	["bonus"]			= {["true"] = 1000},
	["brawling"]		= {["50%"] = 500, ["75%"] = 750},
	["chisel"]			= {["true"] = 10},
	["cinder_buff"]		= {["2%"] = 20,	["4%"] = 40, ["6%"] = 60, ["8%"] = 80, ["10%"] = 100},
	["cinder_pocket"]	= {["true"] = 1500},
	["cocktail"]		= {["true"] = 100},
	["dwarven_tool"]	= {["true"] = 1000},
	["dxp"]				= {["true"] = 1000},
	["focus"]			= {["true"] = 200},
	["fort_kitchen"]	= {["true"] = 50},
	["incense"] 		= {["1"] = 5, ["2"] = 10, ["3"] = 15, ["4"] = 20},
	["inspire"]			= {["true"] = 20},
	["juju"]			= {["true"] = 50},
	["outfit"]			= {["1%"] = 10,	["2%"] = 20, ["3%"] = 30, ["4%"] = 40, ["5%"] = 50,	["6%"] = 60},
	["pontifex"]		= {["1%"] = 10,	["3%"] = 30},
	["portable"]		= {["true"] = 100},
	["portable_range"]	= {["true"] = 100},
	["pulse_buff"]		= {["2%"] = 20,	["4%"] = 40, ["6%"] = 60, ["8%"] = 80, ["10%"] = 100},
	["pulse_pocket"]	= {["true"] = 500},
	["ranger_workroom"]	= {["true"] = 50},
	["resilience"] 		= {["2%"] = 20, ["4%"] = 40},
	["skillchompa"] 	= {["true"] = 100},
	["small_bomb"] 		= {["true"] = 500},
	["valentine_flip"] 	= {["1%"] = 10, ["2%"] = 20},
	["valentine_slam"] 	= {["2%"] = 20, ["4%"] = 40},
	["vos"] 			= {["true"] = 200},
	["wise"] 			= {["1"] = 10,	["2"] = 20, ["3"] = 30, ["4"] = 40},
	["yaktwee"] 		= {["true"] = 20},
}

-- Given the name and form value of a boost, returns the corresponding multiplier using multiplier_list, or 0 if the value can't be found
local function getMultiplier(boost_name, form_value)
	local boost_table = multiplier_list[boost_name]
	if boost_table then
		return boost_table[form_value] or 0
	end
	return 0
end

-- Apply a boost to an XP drop in the same fashion as RuneScript: with no decimal and rounded down
local function applyBoost(xp, boost)
	if xp >= 0 and boost then
		return math.floor(xp * boost / 1000)
	else
		return 0
	end
end

-- Apply all boosts (exact order unknown for some)
local function calcBoosts(xp)
	-- Base XP boosts
	local dxp_isactive = boosts_multipliers.dxp > 0
	local base = xp
	if boosts_multipliers.altar_powder > 0 and not dxp_isactive then
    	if args.altar_powder == "Altar" or args.altar_powder == "Chaos altar" then
    		base = base + applyBoost(base, boosts_multipliers.juju)
    	end
    	base = base + applyBoost(base, boosts_multipliers.altar_powder)
	else
	    base = base + boosts_multipliers.beach * (applyBoost(base, boosts_multipliers.antisun) + applyBoost(base, boosts_multipliers.cocktail))
	    base = base + applyBoost(base, boosts_multipliers.skillchompa)
	    base = base + applyBoost(base, boosts_multipliers.vos)
	    base = base + applyBoost(base, boosts_multipliers.juju)
	    base = base + applyBoost(base, boosts_multipliers.portable)
	    base = base + applyBoost(base, boosts_multipliers.portable_range)
	    base = base + applyBoost(xp, boosts_multipliers.fort_kitchen) -- additive, using 'xp' instead
	    base = base + applyBoost(xp, boosts_multipliers.ranger_workroom) -- additive, using 'xp' instead
	    base = base + applyBoost(base, boosts_multipliers.focus)
	end
	if not dxp_isactive then
    	base = base + applyBoost(base, boosts_multipliers.dwarven_tool) -- dwarven tools deactivate during dxp, order unknwown
	end
	
	-- Standalone boosts
	local standalone = base
	if dxp_isactive then
		standalone = standalone + applyBoost(standalone, boosts_multipliers.dxp + boosts_multipliers.apmeken)
	else
		standalone = standalone + applyBoost(standalone, boosts_multipliers.small_bomb + boosts_multipliers.antisun + boosts_multipliers.cocktail + boosts_multipliers.apmeken)
	end
	standalone = standalone - base
    
    -- Category A boosts
	local cat_a = base
    cat_a = cat_a + applyBoost(cat_a, boosts_multipliers.pulse_pocket)
    cat_a = cat_a + applyBoost(cat_a, boosts_multipliers.pulse_buff)
    cat_a = cat_a + applyBoost(cat_a, boosts_multipliers.valentine_slam)
    cat_a = cat_a + applyBoost(cat_a, boosts_multipliers.valentine_flip)
    cat_a = cat_a + applyBoost(cat_a, boosts_multipliers.resilience)
    cat_a = cat_a + applyBoost(cat_a, boosts_multipliers.incense)
    cat_a = cat_a - base
    
    -- Category B boosts
	local cat_b = base
    cat_b = cat_b + applyBoost(cat_b, boosts_multipliers.wise + boosts_multipliers.outfit + boosts_multipliers.inspire + boosts_multipliers.artificer + boosts_multipliers.yaktwee + boosts_multipliers.chisel + boosts_multipliers.pontifex)
    if not dxp_isactive then
    	cat_b = cat_b + applyBoost(cat_b, boosts_multipliers.brawling)
    end
    cat_b = cat_b - base
    
    -- Global boosts (avatar)
	local global = base + cat_a + cat_b
	global = global + applyBoost(global, boosts_multipliers.avatar)
	
	-- Bonus XP
	local bonus_xp = 0
	if boosts_multipliers.bonus == 1000 then
		bonus_xp = global + applyBoost(global, boosts_multipliers.cinder_pocket)
		bonus_xp = bonus_xp + applyBoost(bonus_xp, boosts_multipliers.cinder_buff)
	end
	local total = standalone + global + bonus_xp
	return total, total - base, bonus_xp
end

-- Format the given message in a mw.html element wrapped around <p> tags
local function formatMessage(message, message_type)
	local wrapper = mw.html.create('p')
	wrapper
		:wikitext(message)
	if message_type == "warning" then
		wrapper
			:css('color', 'orange')
	elseif message_type == "danger" then
		wrapper
			:css('color', 'red')
	end
	return wrapper
end

-- Return 1 if the value is strictly positive, 0 otherwise
local function valToBinary( value )
	if tonumber(value) ~= nil and tonumber(value) > 0 then
		return 1
	else 
		return 0
	end
end

function p.main( frame )
	args = frame:getParent().args
	local base = args.base*10
	
	boosts_multipliers = mw.clone( multiplier_list )
	-- Initialising all boosts; defaulting to 0 for values missing from the form
	for v, k in pairs( boosts_multipliers ) do
		local input_value = args[v] or false
		boosts_multipliers[v] = getMultiplier(v, input_value)
	end
	--debug
	--mw.logObject(boosts_multipliers)
	
	local total, bonus, consumed_bxp, consumed_xp_festive = calcBoosts(base)
	
	local result = mw.html.create('div')
	result
		:node(formatMessage('With the selected boosts, ' .. commas(base/10) .. ' base experience will turn into a total of ' .. commas(total/10) .. ' experience (' .. commas(bonus/10) .. ' bonus experience). '))
	if args.bonus == "true" then
		result
			:node(formatMessage('[[File:Radiant Star.png]] This will consume ' .. commas(consumed_bxp/10) .. ' of your stored bonus experience. '))
	end
	
	-- Various alert messages
	if args.altar_powder == "Powder" and args.juju == "true" then
		result
			:node(formatMessage('The perfect juju prayer potion doesn\'t work with the powder of burials. It has been excluded from the calculation.', 'warning'))
	end
	if args.dxp == "true" and (boosts_multipliers.dwarven_tool > 0 or boosts_multipliers.brawling > 0 or boosts_multipliers.small_bomb > 0 or boosts_multipliers.altar_powder > 0) then
		result
			:node(formatMessage('Dwarven tools, brawling gloves, knowledge bombs, Prayer altars, and powder of penance are disabled when Double XP is active.', 'warning'))
	end
	if args.altar_powder == "Chaos altar" and boosts_multipliers.brawling > 0 then
		result
			:node(formatMessage('Warning: brawling gloves cancel the effect of the chaos altar. Consider using your gloves at a gilded altar or with powder of burials instead.', 'danger'))
	end
	local pocket_items_count = valToBinary(boosts_multipliers.pulse_pocket) + valToBinary(boosts_multipliers.cinder_pocket)
	if pocket_items_count > 1 then
		result
			:node(formatMessage('Error: only one pocket item can be equipped at a time.', 'danger'))
	end
	
	return result
end

return p
--</nowiki>