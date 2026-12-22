-- <nowiki>

local p = {}

local utils = require('Module:SkillUtils')
local yesNo = require('Module:Yesno')
local format_amount = require('Module:Currency')._amount
local cal_price = require('Module:Item Price').cal_price
local round = require('Module:Number')._round
local seed_low_high = require('Module:SkillUtils/SeedData')
local buffs = require('Module:SkillUtils/HarvestBuffs')
local arr = require('Module:Array')

require('Module:Mw.html extension')

-- prevent disease factor, base harvest life, leprechaun fee, needed compost cost?
local compost_consts = {
    ["None"] = { 1, 3, 0, false },
    ["Compost"] = { 2, 4, 500, true },
    ["Supercompost"] = { 5, 5, 1500, true },
    ["Ultracompost"] = { 10, 6, 2500, true },
    ["Farming master cape"] = { 5, 5, 0, false },
}

local plant_power_lives = { ['1'] = 0, ['2'] = 2, ['4'] = 5, ['7'] = 9, ['10'] = 12 }

local function json_decode(str)
    if str == nil then
        return nil
    end

    return mw.text.jsonDecode(str)
end

local function price_disp(price)
    if price == nil then
        return nil
    else
        return format_amount(price, 'coins')
    end
end

local function plink(name)
    local file = name .. '.png'
    return string.format('[[File:%s|link=%s|frameless|35px]] [[%s]]', file, name, name)
end

local function chanceToSave(low, high, level, harvest_life, secateurs_used, whispers_used, outfit_saved)
    if secateurs_used and whispers_used then
        low = math.floor(low * 1.13)
        high = math.floor(high * 1.13)
    elseif secateurs_used then
        low = math.floor(low * 1.1)
        high = math.floor(high * 1.1)
    elseif whispers_used then
        low = math.floor(low * 1.03)
        high = math.floor(high * 1.03)
    end

    return utils.farming_yield(low, high, math.min(level, 99), 1, harvest_life, harvest_life - 1, outfit_saved)
end

-- returns
-- average actions without farming cape perk, effective average actions (kind of, the math here is wrong)
local function harvestActions(harvest_life, calculated_yield, cape_used)
    local average_chance = (1 - 1 / (calculated_yield / harvest_life))

    if not cape_used then
        return calculated_yield, calculated_yield
    else
        -- formula derived using the fundamental matrix of an absorbing markov chain
        -- this isn't true anymore but it does sound cool
        local cape_chance = 0.05
        local scaled_chance_to_spend = (1 - cape_chance) * average_chance
        local ratio = scaled_chance_to_spend / (cape_chance + scaled_chance_to_spend)
        local effective_actions = (1 - ratio ^ harvest_life) / cape_chance

        return calculated_yield, effective_actions
    end
end

local function harvestYield(harvest_actions, potion_increment, bountiful_harvest_2, dwarven_harvester_increment, boon_of_crondis_increment)
    return harvest_actions * (1 + potion_increment + bountiful_harvest_2 + dwarven_harvester_increment + boon_of_crondis_increment)
end

local function calculateHerbValue(herb_name, herb_price, outfit_used)
    if outfit_used > 0 then
        herb_name = herb_name:gsub('Grimy', 'Clean')
    end

    return cal_price(herb_name, herb_price) or 0
end

local function calculateUnfPrice(herb_name)
    local potion_name = herb_name:gsub('Grimy ', '') .. ' potion (unfinished)'

    return cal_price(potion_name) or 0
end

local function calculateVialOfWaterPrice(juju)
    if juju then
        return cal_price('Juju vial of water')
    else
        return cal_price('Vial of water')
    end
end

local function calculateDiseaseChance(growth_cycle, reduce_factor, disease_free)
    if yesNo(disease_free) or growth_cycle <= 1 then
        return 0
    end

    local disease_chance_per_cycle = math.floor(26 / reduce_factor) / 128
    local healthy_to_grown = (1 - disease_chance_per_cycle) ^ (growth_cycle - 1)
    return 1 - healthy_to_grown
end

-- returns
-- prevent disease factor, base harvest life, leprechaun fee and compost cost
local function getCompostConst(compost, auto_compost)
    local const = compost_consts[compost]
    if const == nil then
        const = compost_consts.None
    end

    local compost_cost = 0
    if yesNo(auto_compost) then
        compost_cost = compost_cost + const[3]
    end
    if const[4] then
        compost_cost = compost_cost + cal_price(compost)
    end

    return const[1], const[2], compost_cost
end

local function parseOutfit(input)
    if input == "Crop" then
        return 0.05
    elseif input == "Master" then
        return 0.1
    end
    return 0
end

-- returns
-- yield increment, potion dose cost
local function findPotionCost(potion_used)
    if not yesNo(potion_used) then
        return 0, 0
    end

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

    return buffs["Juju farming potion"].boost, potion_dose_cost
end

-- returns
--growth cycle, growth cycle cost
local function calculateGrowthCycle(rapid_growth_used, speedy_growth_used)
    local cost = 0
    local cycle = 4
    if yesNo(rapid_growth_used) then
        cycle = cycle - 1
        cost = cost + cal_price("Nature rune") * 3 + cal_price("Soul rune") * 3
    end
    if yesNo(speedy_growth_used) then
        cycle = cycle - 1
    end

    return cycle, cost
end

local function parsePlantPower(plant_power, compost_given)
    return tonumber(plant_power), compost_given + plant_power_lives[plant_power]
end

function p.main(frame)
    local args = frame:getParent().args

    local farm_level = args.farming_level
    local cape_used = yesNo(args.cape_used, false)
    local compost_disease_factor, base_harvest_lift, compost_cost = getCompostConst(args.compost_used, args.auto_compost)
    local seed_used, harvest_life = parsePlantPower(args.plant_power_used, base_harvest_lift)
    local secateurs_used = yesNo(args.magic_secateurs, false)
    local whispers_used = yesNo(args.ring_of_whispers, false)

    local potion_increment, potion_cost = findPotionCost(args.potion_used)
    local bountiful_harvest_2 = yesNo(args.bountiful_harvest_2) and buffs["Bountiful Harvest 2"].boost or 0
    local dwarven_harvester_increment = yesNo(args.dwarven_harvester) and buffs["Dwarven harvester"].boost or 0
    local boon_of_crondis_increment = yesNo(args.boon_of_crondis) and buffs["Boon of Crondis"].boost or 0
    local outfit_saved = parseOutfit(args.outfit_used)

    local growth_cycle, growth_cycle_cost = calculateGrowthCycle(args.rapid_growth_used, args.speedy_growth_used)
    local disease_chance = calculateDiseaseChance(growth_cycle, compost_disease_factor, args.disease_free)

    local scroll_saved = yesNo(args.scroll_used) and 0.1 or 0
    local addon_saved = yesNo(args.addon_used) and 0.02 or 0

    local fixed_cost = potion_cost + compost_cost + growth_cycle_cost

    local seed_data_list = bucket('infobox_seed')
        .select('page_name', 'crop_json', 'level', 'patch')
        .where(bucket.Or({ 'patch', 'Herb patch' }, { 'patch', 'Herb patch (Wilderness)' }, { 'patch', 'Vine herb patch' }))
        .where(bucket.Not('page_name', 'Gout tuber'))
        .run()

    local seed_data = {}
    for _, v in ipairs(seed_data_list) do
        v.crops = json_decode(v.crop_json)
        seed_data[v.page_name] = v
    end

    local herb_seeds = arr.slice(seed_low_high, 9, 28)
    herb_seeds = arr.insert(herb_seeds, arr.slice(seed_low_high, 39, 43), nil, true)

    local seeds = {}
    for _, seed_tbl in ipairs(herb_seeds) do
        local seed_name = seed_tbl.seed:gsub("_", " "):gsub("^%l", string.upper)
        local seed = seed_data[seed_name]

        if seed ~= nil then
            seed.name = seed_name
            seed.lo = seed_tbl.low
            seed.hi = seed_tbl.high
            table.insert(seeds, seed)
        end
    end

    local tbl = mw.html.create("table")
        :addClass("wikitable sortable sticky-header text-align-right align-left-1")

    tbl:tr()
        :th("Seed")
        :th("[[File:Farming-icon.png|20px|link=]] level")
        :th("Actions")
        :th("Yield")
        :th("Yield per seed")
        :th("Disease chance")
        :th("Seed cost")
        :th("Herb price")
        :th("Herb profit")
        :th("Unfinished price")
        :th("Unfinished profit")

    for _, seed in ipairs(seeds) do
        local chance_to_save = chanceToSave(seed.lo, seed.hi, farm_level, harvest_life, secateurs_used, whispers_used, outfit_saved)
        local actions, effective_actions = harvestActions(harvest_life, chance_to_save, cape_used)
        local yield = harvestYield(actions, potion_increment, bountiful_harvest_2, dwarven_harvester_increment, boon_of_crondis_increment)
        local juju = seed.patch[1] == 'Vine herb patch'
        local herb = seed.crops[1]
        local herb_value = calculateHerbValue(herb.name, juju and 'no' or herb.price, outfit_saved)
        local seed_value = cal_price(seed.name, juju and 'no' or seed.seed_price) or 0
        -- scroll saves (1 to seed_used) for an average (seed_used+1)/2; addon saves 1 (needs checking)
        local seed_cost = seed_value * (seed_used - scroll_saved * (seed_used + 1) / 2 - addon_saved)
        local total_cost = seed_cost + fixed_cost
        local herb_profit = (herb_value * yield) - total_cost
        local unf_price = calculateUnfPrice(herb.name)
        local water_price = calculateVialOfWaterPrice(juju)
        local unf_profit = ((unf_price - water_price) * yield) - total_cost

        local row = tbl:tr()
            :td(plink(seed.name))
            :td(seed.level)
            :td(round(effective_actions, 2))
            :td(round(yield, 2))
            :td(round(yield / seed_used, 2))
            :td(round(disease_chance, 3) * 100 .. "%")

        if seed_cost == 0 then
            row:na()
        else
            row:td(price_disp(round(seed_cost)))
        end

        if herb_value == 0 then
            row
                :na()
                :na()
        else
            row
                :td(price_disp(round(herb_value)))
                :td(price_disp(round(herb_profit)))
        end

        row
            :td(price_disp(round(unf_price)))
            :td(price_disp(round(unf_profit)))
    end

    return tostring(tbl)
end

return p
--</nowiki>