local nbinomial = require('Module:Probability').nbinomial
local chart = require('Module:Chart data')

local p = {}

local function jagex_interpolate(low, high, level)
    return math.floor((low * (99 - level)) / 98) + math.floor((high * (level - 1)) / 98)
end

local function stat_random(low, high, level, mult)
    mult = mult or 1
    return (jagex_interpolate(low, high, level) + 1) / (256 * mult)
end

local function farming_yield(low, high, level, mult, lives, extra_chance_trials, extra_chance)
    extra_chance_trials = extra_chance_trials or 0
    local base_chance = 1 - stat_random(low, high, level, mult)
    extra_chance = 1 - extra_chance
    local first_set = nbinomial.trials(base_chance, extra_chance_trials) * (1 / extra_chance)
    local last_set = nbinomial.trials(base_chance, lives - extra_chance_trials)
    return first_set + last_set
end

local function farmingInputParse(args)
    local regimes = {}
    local i = 1
    while args['label' .. i] do
        table.insert(regimes, {
            lives = args.lives,
            req = args.level,
            extra_chance = args.harvest_life_save_chance,
            buffs = args.buffs,
            label = args['label' .. i],
            image = args['image' .. i],
            low = args['low' .. i],
            high = args['high' .. i],
        })
        i = i + 1
    end
    return regimes
end

local function farmingHarvestInputParse(args)
    local regimes = {}
    local i = 1
    while args['label' .. i] do
        table.insert(regimes, {
            base_yield = tonumber(args.base_yield),
            max_harvests = tonumber(args.max_harvests or 1),
            req = args['level' .. i],
            buffs = args['buffs' .. i],
            label = args['label' .. i],
            image = args['image' .. i],
        })
        i = i + 1
    end
    return regimes
end

local function farmingDataSets(regimes)
    local dataSets = {}
    for _, regime in ipairs(regimes) do
        local first_data = {}
        local last_data = {}
        for level = regime.req, 120 do
            local harvest = farming_yield(regime.low, regime.high, math.min(level, 99), 1, regime.lives,
                regime.lives - 1, regime.extra_chance)
            local additive = regime.buffs.additive.boost
            local cat_a_mult = regime.buffs.category_a_multiplicative.boost
            local cat_b_mult = regime.buffs.category_b_multiplicative.boost
            harvest = harvest * cat_a_mult * cat_b_mult + additive
            if level == regime.req then
                table.insert(first_data, { x = level, y = harvest })
            elseif level == regime.req + 1 then
                table.insert(first_data, { x = level, y = harvest })
                table.insert(last_data, { x = level, y = harvest })
            else
                table.insert(last_data, { x = level, y = harvest })
            end
        end
        table.insert(dataSets, {
            data = first_data,
            label = regime.label .. "  ",
            borderDash = {},
            borderCapStyle = 'round',
            pointRadius = 0,
            --baseColor = input.color,
            pointStyleImg = regime.image
        })
        table.insert(dataSets, {
            data = last_data,
            label = regime.label .. "  ",
            borderDash = {},
            borderCapStyle = 'round',
            --baseColor = input.color,
            pointRadius = 0,
        })
        table.insert(dataSets, {})
    end
    return dataSets
end

local function farmingHarvestDataSets(regimes)
    local dataSet = {}
    for _, regime in ipairs(regimes) do
        local harvest_yield = regime.base_yield
        local max_harvests = regime.max_harvests
        table.insert(dataSet, { data = harvest_yield, label = "Base yield" })
        for _, additive in ipairs(regime.buffs.additive.buffs) do
            table.insert(dataSet, { data = regime.max_harvests * additive.boost, label = additive.name })
        end
        for _, cat_a_mult in ipairs(regime.buffs.category_a_multiplicative.buffs) do
            table.insert(dataSet, { data = cat_a_mult.boost * harvest_yield, label = cat_a_mult.name })
        end
        for _, cat_b_mult in ipairs(regime.buffs.category_b_multiplicative.buffs) do
            table.insert(dataSet,
                {
                    data = cat_b_mult.boost * harvest_yield * regime.buffs.category_a_multiplicative.boost,
                    label =
                        cat_b_mult.name
                })
        end
    end
    return dataSet
end

local function farmingFlowerHarvestDataSets(regimes)
    -- Create an organized structure for datasets by buff type, across different harvester types
    local buffTypes = {}
    local columnLabels = { "None (1-34)", "Competent (35-54)", "Expert (55-64)", "Master (65+)" }

    -- First organize all data by buff type rather than by column
    for _, regime in ipairs(regimes) do
        local harvest = regime.base_yield
        local regime_name = regime.label

        -- Add base yield data if not yet tracked
        if not buffTypes["Base yield"] then
            buffTypes["Base yield"] = {}
            for _, col in ipairs(columnLabels) do
                buffTypes["Base yield"][col] = 0
            end
        end
        buffTypes["Base yield"][regime_name] = harvest

        -- Process additive buffs
        for _, additive in ipairs(regime.buffs.additive.buffs) do
            if not buffTypes[additive.name] then
                buffTypes[additive.name] = {}
                for _, col in ipairs(columnLabels) do
                    buffTypes[additive.name][col] = 0
                end
            end
            buffTypes[additive.name][regime_name] = additive.boost
        end

        -- Process category A multiplicative buffs
        for _, cat_a_mult in ipairs(regime.buffs.category_a_multiplicative.buffs) do
            if not buffTypes[cat_a_mult.name] then
                buffTypes[cat_a_mult.name] = {}
                for _, col in ipairs(columnLabels) do
                    buffTypes[cat_a_mult.name][col] = 0
                end
            end
            buffTypes[cat_a_mult.name][regime_name] = cat_a_mult.boost * harvest
        end

        -- Process category B multiplicative buffs
        for _, cat_b_mult in ipairs(regime.buffs.category_b_multiplicative.buffs) do
            if not buffTypes[cat_b_mult.name] then
                buffTypes[cat_b_mult.name] = {}
                for _, col in ipairs(columnLabels) do
                    buffTypes[cat_b_mult.name][col] = 0
                end
            end
            buffTypes[cat_b_mult.name][regime_name] = cat_b_mult.boost * harvest *
                regime.buffs.category_a_multiplicative.boost
        end
    end

    -- Convert organized data into the format expected by the charting code
    local dataSets = {}
    for buffName, values in pairs(buffTypes) do
        dataSets[buffName] = {}
        for col, value in pairs(values) do
            table.insert(dataSets[buffName], { colName = col, data = value, label = buffName })
        end
    end

    return dataSets
end

local function generateDataSets(args)
    local variety = args.variety or ''
    if variety == "flower_harvests" then
        return farmingFlowerHarvestDataSets(farmingHarvestInputParse(args))
    elseif variety == "harvests" then
        return farmingHarvestDataSets(farmingHarvestInputParse(args))
    else
        return farmingDataSets(farmingInputParse(args))
    end
end

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

function p._main(args)
    local variety = args.variety or ''
    local plot

    if variety == "flower_harvests" then
        plot = chart.newChart { type = 'bar' }
            :setTitle("Expected " .. args.label)
            :setXLabel("Flower Harvester tier and buffs")
            :setYLabel("Expected yield")
            :setOptions { scales = { x = { stacked = { true } } } }
            :setOptions { scales = { y = { stacked = { true } } } }

        plot.options.colorPalette = chart.colorPalettes.dutch_field
        local dataSets = generateDataSets(args)
        local ordering = { "None (1-34)", "Competent (35-54)", "Expert (55-64)", "Master (65+)" }

        -- Process each buff type as a separate dataset - this creates stacked bars
        local colorIndex = 1

        -- Define buff order based on the sequence in farmingFlowerHarvestDataSets
        -- This follows the order in farming_yield_calculator.lua's parseBuffs function
        local buffOrder = {
            "Base yield",
            -- Category A buffs (multiplicative)
            "Competent flower harvester (35)",    -- flower_harvester1
            "Expert flower harvester (55)",       -- flower_harvester2
            "Master flower harvester (65)",       -- flower_harvester3
            "Master farmer outfit",               -- outfit_m
            "Tree farmer outfit",                 -- outfit
            "Wolpertinger",                       -- wolpertinger
            "Bountiful harvest upgrade",          -- bountiful
            "Bountiful harvest 2",                -- bountiful 2
            "Practiced Farmer",                   -- practiced
            "Tirannwn quiver 3/4",                -- quiver_moss
            "Tirannwn quiver 4",                  -- quiver_blossom
            "Morytania legs 4",                   -- legs
            "Juju farming potion",                -- juju
            "Perfect juju Farming/Perfect plus",  -- pjuju
            -- Additive buffs
            "Giant ent",                          -- ent (additive)
            "Dwarven harvester",                  -- harvester
            -- Category B buffs (multiplicative)
            "Zygomite perk (tier 2)",             -- zygomite2
            "Zygomite perk (tier 1)",             -- zygomite1
            "Frog perk"                           -- frog
        }

        -- First process buffs in the specified order
        for _, buffName in ipairs(buffOrder) do
            local dataPoints = dataSets[buffName]
            if dataPoints then
                local set = plot:newDataSet()
                set.color = chart.colorPalettes.dutch_field[colorIndex]
                set.label = buffName
                colorIndex = colorIndex + 1

                -- Add data points for each column
                for _, column in ipairs(ordering) do
                    local value = 0
                    -- Find the data point for this column
                    for _, dataPoint in ipairs(dataPoints) do
                        if dataPoint.colName == column then
                            value = dataPoint.data
                            break
                        end
                    end
                    set:addDataPoint(value)
                end
            end
        end

        -- Process any remaining buffs not explicitly listed
        for buffName, dataPoints in pairs(dataSets) do
            -- Skip if we've already processed this buff
            local alreadyProcessed = false
            for _, orderedBuff in ipairs(buffOrder) do
                if buffName == orderedBuff then
                    alreadyProcessed = true
                    break
                end
            end

            if not alreadyProcessed then
                local set = plot:newDataSet()
                set.color = chart.colorPalettes.dutch_field[colorIndex]
                set.label = buffName
                colorIndex = colorIndex + 1

                -- Add data points for each column
                for _, column in ipairs(ordering) do
                    local value = 0
                    -- Find the data point for this column
                    for _, dataPoint in ipairs(dataPoints) do
                        if dataPoint.colName == column then
                            value = dataPoint.data
                            break
                        end
                    end
                    set:addDataPoint(value)
                end
            end
        end

        plot:addDataLabels(ordering)
    elseif variety == "harvests" then
        plot = chart.newChart { type = 'bar' }
            :setTitle("Expected " .. args.label)
            :setXLabel("Harvest buffs")
            :setYLabel("Expected yield")
            :setOptions { scales = { x = { stacked = { true } } } }
            :setOptions { scales = { y = { stacked = { true } } } }

        plot.options.colorPalette = chart.colorPalettes.dutch_field
        local dataSets = generateDataSets(args)
        for i, dataSet in ipairs(dataSets) do
            local set = plot:newDataSet()
            set.color = chart.colorPalettes.dutch_field[i]
            set.label = dataSet.label
            set:addDataPoint(dataSet.data)
        end
        plot:addDataLabels({ "Buffed" })
    else
        plot = chart.newChart { type = 'scatter' }
            :setTitle(args.label)
            :setDimensions('540px', '400px', '540px', '400px', true)
            :setXLabel(args.xlabel or 'Level')
            :setYLabel(args.ylabel or 'Success rate')
            :setXLimits(nil, nil, 1)
        plot:setDatasetsPerGroup(3)
        plot.options.colorPalette = chart.colorPalettes.dutch_field
        plot:setTooltipFormat('harvestLives')
        local dataSets = generateDataSets(args)
        for _, dataSet in ipairs(dataSets) do
            plot:newDataSet(dataSet)
        end
    end
    return plot
end


function p.getDataSets(args)
    return generateDataSets(args)
end

return p