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

local function thievingInputParse(args)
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

local function thievingDataSets(regimes)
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

local function generateDataSets(args)
    return thievingDataSets(thievingInputParse(args))
end

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

function p._main(args)
    local plot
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
    return plot
end


function p.getDataSets(args)
    return generateDataSets(args)
end

return p