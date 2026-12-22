-- <nowiki>
local p = {}

local cal_price = require('Module:Item Price').cal_price

-- @@ Helper functions @@
local function tryResolveTable(paramName, tbl, default)
	local lwr = string.lower(paramName)
	local val = tbl[lwr]

	if val ~= nil then
		return val
	end

	for k, v in pairs(tbl) do
		if string.find(k, lwr) then
			return v
		end
	end

	return default
end

local function askForHerb(seed_name)
    local seed_query = bucket('infobox_seed')
    	.select('level', 'crop_json')
    	.where('page_name', '=', seed_name)
    	.limit(1)
    local result = seed_query.run()

    if result ~= nil and #result >= 1 then
        local plant = result[1]
        if plant.crop_json ~= nil then
			plant.crops = mw.text.jsonDecode(plant.crop_json)
        end
        return plant
    end

    return nil
end

--
-- Helper function that collects information about a herb/seed
--
local function CreateHerbInfo(seedInfo)
	local seed_name = seedInfo[1]
	local plant = askForHerb(seed_name)
	if plant == nil then error("Plant does not exist.") end
	local herb_name = plant.crops[1].name

	return {
		herbName = seed_name:gsub(' seed', ''),
		lv1Const = seedInfo[2],
		lv99Const = seedInfo[3],
		herbPrice = cal_price(herb_name:gsub('Grimy', 'Clean'), 'gemw', 0),
		grimyPrice = cal_price(herb_name, 'gemw', 0),
		seedPrice = cal_price(seed_name, 'gemw', 0),
		requiredLevel = plant.level,
	}
end

--
-- Helper function that collects information about a plant power.
--
local function CreatePlantPowerInfo(seeds, lives)
	return {
		seeds = seeds,
		lives = lives,
	}
end

--
-- Helper function that collects information about compost.
--
local function CreateCompostInfo(compostInfo)
	local price = 0
	if compostInfo[5] == true then
		price = cal_price(compostInfo[1], 'gemw', 0)
	end

	return {
		name = compostInfo[1],
		preventDiseaseFactor = compostInfo[2],
		extraHarvestLife = compostInfo[3],
		leprechaunFee = compostInfo[4],
		price = price
	}
end

-- @@ Constant values @@
local secateurMultiplier = 1.1

--
-- Information about all herbs/seeds in-game
--
local herbConstants = {
	["guam"] = { "Guam seed", 25, 80 },
	["marrentill"] = { "Marrentill seed", 28, 80 },
	["tarromin"] = { "Tarromin seed", 31, 80 },
	["harralander"] = { "Harralander seed", 36, 80 },
	["gout tuber"] = { "Gout tuber", 39, 80 },
	["ranarr"] = { "Ranarr seed", 39, 80 },
	["spirit weed"] = { "Spirit weed seed", 43, 80 },
	["toadflax"] = { "Toadflax seed", 43, 80 },
	["irit"] = { "Irit seed", 46, 80 },
	["wergali"] = { "Wergali seed", 48, 80 },
	["avantoe"] = { "Avantoe seed", 50, 80 },
	["kwuarm"] = { "Kwuarm seed", 54, 80 },
	["bloodweed"] = { "Bloodweed seed", 57, 80 },
	["snapdragon"] = { "Snapdragon seed", 57, 80 },
	["cadantine"] = { "Cadantine seed", 60, 80 },
	["lantadyme"] = { "Lantadyme seed", 64, 80 },
	["arbuck"] = { "Arbuck seed", 67, 80 },
	["dwarf weed"] = { "Dwarf weed seed", 67, 80 },
	["torstol"] = { "Torstol seed", 71, 80 },
	["fellstalk"] = { "Fellstalk seed", 15, 90 },
}

--
-- Information about all farming auras
--
local auraConstants = {
    ["basic (3%)"] = 0.03,
    ["greater (5%)"] = 0.05,
    ["master (7%)"] = 0.07,
    ["supreme (10%)"] = 0.1,
    ["legendary (15%)"] = 0.15,
}

-- Values for compost
-- { Name, Prevent disease factor, extra harvest life, Leprechaun fee, Added costs }
local compostConstants = {
    ["none"] = { "None", 1, 0, 0, false },
    ["compost"] = { "Compost", 2, 1, 500, true },
    ["supercompost"] = { "Supercompost", 5, 2, 1500, true },
    ["ultracompost"] = { "Ultracompost", 10, 3, 2500, true },
    ["farming master cape"] = { "Farming master cape", 5, 2, 0, false },
}
--
-- Information about plant power effects
--
local plantpowerConstants = {
    ["none (1 seed)"] = CreatePlantPowerInfo(1, 3),
    ["tier 1 (2 seeds)"] = CreatePlantPowerInfo(2, 5),
    ["tier 2 (4 seeds)"] = CreatePlantPowerInfo(4, 8),
    ["tier 3 (7 seeds)"] = CreatePlantPowerInfo(7, 12),
    ["tier 4 (10 seeds)"] = CreatePlantPowerInfo(10, 15),
}

-- @@ Implementation @@
--
-- Returns info about a herb and its seed variant
--
-- @param herb_name {string} The name of the herb
-- @return {HerbInfo} Returns a HerbInfo table containing information about the herb
--
function p.getHerbInfo(herb_name)
	local lwrName = string.lower(herb_name)
	local seedInfo = herbConstants[lwrName]

	if seedInfo == nil then
		error("Herb information for herb " .. herb_name .. " does not exist. Check spelling.")
	end

	return CreateHerbInfo(seedInfo)
end

function p.getAuraInfo(aura_name)
	return tryResolveTable(aura_name, auraConstants, 0)
end

function p.getPlantPowerInfo(plant_power_tier)
	return tryResolveTable(plant_power_tier, plantpowerConstants, plantpowerConstants["none (1 seed)"])
end

function p.getCompostInfo(compost_name)
	local compostData = tryResolveTable(compost_name, compostConstants, compostConstants["None"])
	return CreateCompostInfo(compostData)
end

function p.getOutfitSaveChance(outfit_name)
	outfit_name = string.lower(outfit_name)
    if outfit_name == "crop" then
        return 0.05
    elseif outfit_name == "master" then
        return 0.1
    end

    return 0
end

--
-- Returns the cheapest juju farming potion for one dose
--
-- @return {decimal} The price of the cheapest juju farming potion dose
--
function p.cheapestJujuDose()
    local potion_dose_cost = math.huge
    local potion_costs = {
        cal_price("Juju_farming_potion_(1)"),
        cal_price("Juju_farming_potion_(2)") / 2,
        cal_price("Juju_farming_potion_(3)") / 3,
        cal_price("Juju_farming_potion_(4)") / 4,
    }

    for _, v in ipairs(potion_costs) do
        potion_dose_cost = math.min(potion_dose_cost, v)
    end

    return potion_dose_cost
end

--
-- Calculates the chance to save a crop life
--
-- @param herb_info {HerbInfo} HerbInfo object containing data about the seed/herb
-- @param farm_level {integer} The player's farming level
-- @param secateurs_used {boolean} 'True' if magic secateurs are used
-- @param outfit_name {string} Name of the currently worn farming outfit
-- @return {decimal} Chance to save a crop life
--
function p.chanceToSave(herb_info, farm_level, secateurs_used, outfit_name)
	if herb_info == nil then
		error('HerbInfo may not be nil')
	end

	local outfit_saved = p.getOutfitSaveChance(outfit_name)
	local secateurs_increment = 1
	if secateurs_used == true then secateurs_increment = secateurMultiplier end

    local a = (herb_info.lv1Const * (99 - farm_level)) / 98
    local b = (herb_info.lv99Const * (farm_level - 1)) / 98
    local c = math.floor(a + b)
    local base_chance_to_save = (math.floor(c * secateurs_increment) + 1) / 256
    local outfit_chance_to_save = (1 - base_chance_to_save) * outfit_saved
    return base_chance_to_save + outfit_chance_to_save
end

function p.calculateDiseaseChance(growth_cycle, reduce_factor, disease_free)
	if disease_free == true or growth_cycle <= 1 then
		return 0
	end

    local disease_chance_per_cycle = math.floor(26 / reduce_factor) / 128
    local healthy_to_grown = (1 - disease_chance_per_cycle) ^ (growth_cycle - 1)
    return 1 - healthy_to_grown
end

function p.calculateGrowthCycle(rapid_growth_used, speedy_growth_used)
    local cost = 0
    local cycle = 4
    if rapid_growth_used == true then
        cycle = cycle - 1
        cost = cost + cal_price("Nature rune") * 3 + cal_price("Soul rune") * 3
    end
    if speedy_growth_used == true then
        cycle = cycle - 1
    end

	return {
		totalCycles = cycle,
		cost = cost,
	}
end

function p.calculateHarvestActions(harvest_life, chance_to_save, cape_used)
	local chance_to_spend = 1 - chance_to_save
	local base_actions = harvest_life / chance_to_spend

	if cape_used == true then
		-- formula derived using the fundamental matrix of an absorbing markov chain
		local cape_chance = 0.05
		local scaled_chance_to_spend = (1 - cape_chance) * chance_to_spend
		local ratio = scaled_chance_to_spend / (cape_chance + scaled_chance_to_spend)
		local effective_actions = (1 - ratio ^ harvest_life) / cape_chance

		return {
			baseActions = base_actions,
			effectiveActions = effective_actions,
		}
	else
		return {
			baseActions = base_actions,
			effectiveActions = base_actions,
		}
	end
end

return p
--</nowiki>