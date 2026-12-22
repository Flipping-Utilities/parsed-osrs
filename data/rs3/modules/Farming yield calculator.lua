local ssc = require('Module:Farming harvest chart')
local utils = require('Module:SkillUtils')
local buffs = require('Module:SkillUtils/HarvestBuffs')
local Array = require('Module:Array')

local p = {}

--[[
Farming "contexts". Static data describing the different buffs/items that modify skill roll pairs for seeds.
]]--
local contexts = {
	{short="base", label="Base", image='', low_mod=0, high_mod=0, allotment_only=false},
	{short="secateurs", label="Magic secateurs", image="Magic secateurs.png", low_mod=0.1, high_mod=0.1, allotment_only=false},
	{short="ring", label="Ring of whispers", image='Ring of Whispers.png', low_mod=0.03, high_mod=0.03, allotment_only=false},
	{short="secateurs_and_ring", label="Secateurs and ring", image="Ring of Whispers.png", low_mod=0.13, high_mod=0.13, allotment_only=false},
	{short="amulet", label="Amulet of nature", image="Amulet of nature.png", low_mod=0.05, high_mod=0.05, allotment_only=true},
	{short="amulet_and_ring", label='Amulet and ring', image="Amulet of nature.png", low_mod=0.08, high_mod=0.08, allotment_only=true},
	{short="amulet_and_secateurs", label='Amulet and secateurs', image="Amulet of nature.png", low_mod=0.15, high_mod=0.15, allotment_only=true},
	{short="everything", label='Amulet, secateurs, and ring', image="Amulet of nature.png", low_mod=0.18, high_mod=0.18, allotment_only=true}
}

local NO_BUFF = { boost = 0, name = "None", category="category_a_multiplicative"}

local COMPOST_LIVES = {
    ["None"] = 0,
    ["Compost"] = 1,
    ["Supercompost"] = 2,
    ["Ultracompost"] = 3
}

local OUTFIT_CHANCE = {
    ["None"] = 0,
    ["Tree farmer"] = 0,
    ["Crop farmer"] = 0.05,
    ["Master farmer"] = 0.1
}

local FLOWER_HARVESTER_TIERS = {
    {tier_name="None (1-34)", buff=NO_BUFF},
    {tier_name="Competent (35-54)", buff=buffs["Competent flower harvester (35)"]},
    {tier_name="Expert (55-64)", buff=buffs["Expert flower harvester (55)"]},
    {tier_name="Master (65+)", buff=buffs["Master flower harvester (65)"]}
}

local PLANT_POWER_LIVES = { ['1'] = 0, ['2'] = 2, ['4'] = 5, ['7'] = 9, ['10'] = 12 }

local function insert_buff(tbl, buff)
    if buff.boost > 0 then
        table.insert(tbl, buff)
    end
end

local function string_to_float_or_one(fraction_string)
	if not fraction_string then return 1 end
	local try_int = tonumber(fraction_string)
	if try_int then return try_int end
    local numerator_str, denominator_str = fraction_string:match("(%d+)/(%d+)")
    if not (numerator_str and denominator_str) then return nil end
    local numerator = tonumber(numerator_str)
    local denominator = tonumber(denominator_str)
    if not (numerator and denominator and denominator ~= 0) then return nil end
    return numerator / denominator
end

--
-- query a seed page for planting/harvest values
--
function p.getSeedInfo(seed_name)
    local seed_query = bucket('infobox_seed')
    	.select('level', 'max_harvest_action', 'harvest_life', 'yield_per_harvest', 'seed_amount', 'crop_json')
    	.where('page_name', '=', seed_name)
    	.where('crop_json', '!=', '[{"name":"None"}]')
    	.limit(1)
    local result = seed_query.run()
    if #result == 0 then error("No seed information found for " .. seed_name .. ".") end
    local plant = result[1]
    local produce_json = mw.text.jsonDecode(plant.crop_json)
    local all_crops = Array.map(produce_json, function (crop) return {name=crop.name, rarity=string_to_float_or_one(crop.rarity)} end)
    table.sort(all_crops, function (crop1, crop2) return crop1.rarity > crop2.rarity end)
    -- Right now we only show the highest rarity crop. #TODO
    plant.crop = all_crops[1]
    return plant
end

-- Collect active buffs from arguments
local function getActiveBuffs(args, patch_type)
    local active_buffs = {}

    -- Handle dropdown/selection parameters (aura/outfit/familiar mostly)
    for selection_parameter, options in pairs(buffs.SELECTION_PARAMS) do
        local buff_name = options[args[selection_parameter]]
        if buff_name then
            local buff = buffs[buff_name]
            active_buffs[buff.name] = buffs.applies_to_patch(buff, patch_type) and buff or nil
        end
    end

    -- Handle toggle parameters (bountiful, practiced, etc.)
    for toggle_parameter, buff_name in pairs(buffs.TOGGLE_INPUTS) do
        local buff_is_active = tostring(args[toggle_parameter])
        if buff_is_active == "true" then
            local buff = buffs[buff_name]
            active_buffs[buff.name] = buffs.applies_to_patch(buff, patch_type) and buff or nil
        end
    end
    return active_buffs
end

-- Ugh do people even have these anymore
local function handleHarvester(active_buffs)
    -- Find flower harvester buff if present
    local flower_harvester_buff = nil

    -- Look for any buff that might be a flower harvester
    for name, buff in pairs(active_buffs) do
        if name:find("flower harvester") then
            flower_harvester_buff = buff
            break
        end
    end

    -- If we have both Dwarven harvester and a flower harvester, combine them
    if flower_harvester_buff and active_buffs["Dwarven harvester"] then
        -- Create a new copy of the Dwarven harvester buff
        local combined_buff = {
            name = "Dwarven harvester",
            boost = active_buffs["Dwarven harvester"].boost + flower_harvester_buff.boost,
            category = "category_a_multiplicative"
        }

        -- Replace the original Dwarven harvester with the combined one
        active_buffs["Dwarven harvester"] = combined_buff
    end

    return active_buffs
end

-- Calculate final buff values
local function calculateBuffValues(active_buffs)
    local buffs_data = {
        additive = {boost = 0, buffs = {}},
        category_a_multiplicative = {boost = 1, buffs = {}},
        category_b_multiplicative = {boost = 1, buffs = {}}
    }
    -- Process each active buff
    for _, buff in pairs(active_buffs) do
        if buff.category == "additive" then
            buffs_data.additive.boost = buffs_data.additive.boost + buff.boost
            insert_buff(buffs_data.additive.buffs, buff)
        elseif buff.category == "category_a_multiplicative" then
            buffs_data.category_a_multiplicative.boost = buffs_data.category_a_multiplicative.boost + buff.boost
            insert_buff(buffs_data.category_a_multiplicative.buffs, buff)
        elseif buff.category == "category_b_multiplicative" then
            buffs_data.category_b_multiplicative.boost = buffs_data.category_b_multiplicative.boost * (1 + buff.boost)
            insert_buff(buffs_data.category_b_multiplicative.buffs, buff)
        end
    end

    return buffs_data
end

local function life_mod_builder(name)
    local new_contexts = contexts
    new_contexts[1].image = name .. '.png'
    return new_contexts
end

function p._life_harvests(name, lives, level_requirement, low, high, harvest_life_save_chance, buffs_data, patch_type)
    local ssc_args = {}
    ssc_args.skill = 'farming'
    ssc_args.variety = "lives"
    ssc_args.xlabel = 'Farming level'
    ssc_args.ylabel = 'Average yield'
    ssc_args.label = name .. ' yield'
    ssc_args.lives = lives
    ssc_args.level = level_requirement
    ssc_args.harvest_life_save_chance = harvest_life_save_chance
    ssc_args.buffs = buffs_data

    for index, context in ipairs(life_mod_builder(name)) do
        if not context.allotment_only or patch_type == "allotment" then
            ssc_args['label' .. index] = context.label
            ssc_args['image' .. index] = context.image
            ssc_args['low' .. index] = math.floor(low * (1 + context.low_mod))
            ssc_args['high' .. index] = math.floor(high * (1 + context.high_mod))
        end
    end
    return ssc_args
end

function p._yield_harvests(name, base_yield, max_harvests, level_requirement, buffs_data)
    local ssc_args = {}
    ssc_args.skill = 'farming'
    ssc_args.variety = "harvests"
    ssc_args.xlabel = 'Farming level'
    ssc_args.ylabel = 'Average yield'
    ssc_args.label = name .. ' yield'
    ssc_args.base_yield = base_yield
    ssc_args.max_harvests = max_harvests
    ssc_args['level1'] = level_requirement
    ssc_args['buffs1'] = buffs_data
    ssc_args['label1'] = "Base yield"
    ssc_args['image1'] = name .. '.png'
    return ssc_args
end

function p._flower_harvests(name, base_yield, level_requirement, all_buffs_data)
    local ssc_args = {}
    ssc_args.skill = 'farming'
    ssc_args.variety = "flower_harvests"
    ssc_args.xlabel = 'Farming level'
    ssc_args.ylabel = 'Average yield'
    ssc_args.label = name .. ' yield'
    ssc_args.base_yield = base_yield
    for idx, buffs_data in ipairs(all_buffs_data) do
	    ssc_args['level'..idx] = level_requirement
	    ssc_args['buffs'..idx] = buffs_data.data
	    ssc_args['label'..idx] = buffs_data.tier
	    ssc_args['image'..idx] = name .. '.png'
    end
    return ssc_args
end

function p.main(frame)
    local args = frame.args
    local data_only = args.data_only
    local seed_name = args.seed or mw.title.getCurrentTitle().text
    local seed_info = p.getSeedInfo(seed_name)
    local crop_name = seed_info.crop.name
    local base_harvests = (seed_info.max_harvest_action or 0) * (seed_info.yield_per_harvest or 1)
    local max_harvests = seed_info.max_harvest_action or 1
    local level_requirement = seed_info.level or 99
    local patch_type = args.patch_type
    local ssc_args

    -- Special case for farmer_flower patches
    if patch_type == "farmer_flower" then
        local all_buffs_data = {}

        -- For each tier of flower harvester
        for _, tier in ipairs(FLOWER_HARVESTER_TIERS) do
            local tier_name = tier.tier_name
            local flower_harvester_buff = tier.buff

            local active_buffs = getActiveBuffs(args, patch_type)

            active_buffs[flower_harvester_buff.name] = flower_harvester_buff

            if active_buffs["Dwarven harvester"] then
                active_buffs = handleHarvester(active_buffs)
            end

            table.insert(all_buffs_data, {data=calculateBuffValues(active_buffs), tier=tier_name})
        end
        ssc_args = p._flower_harvests(crop_name, base_harvests, level_requirement, all_buffs_data)
    else
        local all_buffs_data = {}
        local active_buffs = getActiveBuffs(args, patch_type)

        if active_buffs["Dwarven harvester"] then
            active_buffs = handleHarvester(active_buffs)
        end

        all_buffs_data = calculateBuffValues(active_buffs)

        local lives = tonumber(seed_info.harvest_life or 0)
        if lives > 0 then
            lives = lives + (COMPOST_LIVES[args.compost] or 0) + (PLANT_POWER_LIVES[args.num_seeds] or 0)
            local harvest_life_save_chance = OUTFIT_CHANCE[args.outfit] or 0
            local seed_low_high = utils.get_seed_record(seed_name) or { low = 0, high = 0 }
            ssc_args = p._life_harvests(crop_name, lives, level_requirement, seed_low_high.low,
                                   seed_low_high.high, harvest_life_save_chance, all_buffs_data, patch_type)
        else
            ssc_args = p._yield_harvests(crop_name, base_harvests, max_harvests, level_requirement, all_buffs_data)
        end
    end
    
	if data_only then
		local output = ssc.getDataSets(ssc_args)
		if patch_type == "farmer_flower" then
			if data_only == "base" then
				return output["Base yield"][1]["data"]
			end
			local flower_harvester = args.flower_harvester or "None" -- None/Competent/Expert/Master
			local total = 0
			for _, bufftbl in pairs(output) do
				for _, coltbl in ipairs(bufftbl) do
					if coltbl["colName"]:sub(1, #flower_harvester) == flower_harvester then
						total = total + coltbl["data"]
						break
					end
				end
			end
			return total
		elseif ssc_args["variety"] == "lives" then
			local level = math.max(tonumber(args.level) or 1, ssc_args["level"])
			local context_str = data_only == "base" and "Base" or contexts[tonumber(args.context) or 1].label  -- 1-8
			for _,ptinfo in ipairs(output) do
				if ptinfo["label"] and ptinfo["label"]:sub(1, -3) == context_str then
					local x_start = ptinfo["data"][1]["x"]
					if x_start <= level and level <= x_start+#ptinfo["data"]-1 then
						return ptinfo["data"][level-x_start+1]["y"]
					end
				end
			end
			return 0
		else
			if data_only == "base" then
				return output[1].data
			end
			local total = 0
			for _, tbl in pairs(output) do
				total = total + tbl["data"]
			end
			return total
		end
    end
	
	return ssc._main(ssc_args)
end

return p