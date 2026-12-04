local chart = require('Module:Chart data')
local yesno = require('Module:Yesno')
local pt = require('Module:Paramtest')
local hc = pt.has_content

local p = {}

local long_buff_contexts = {
    {
        short = "One",
        label = "One finger discount (tier 1)",
        image = "Thieving.png",
        buff = 2,
    },
    {
        short = "Two",
        label = "Two finger discount",
        image = "Thieving.png",
        buff = 4,
    },
    {
        short = "Three",
        label = "Three finger discount",
        image = "Thieving.png",
        buff = 6,
    },
    {
        short = "Four",
        label = "Four finger discount",
        image = "Thieving.png",
        buff = 8,
    },
    {
        short = "Five",
        label = "Five finger discount",
        image = "Thieving.png",
        buff = 10,
    },
    {
        short = "soul_in_a_box",
        label = "Soul-in-a-box",
        image = "Soul-in-a-box.png",
        buff = 2,
    },
    {
        short = "gloves_of_silence",
        label = "Gloves of silence",
        image = "Gloves of silence.png",
        buff = 5,
    },
    {
        short = "ardougne_cloak",
        label = "Ardougne cloak 3",
        image = "Ardougne cloak 3.png",
        buff = 10,
    },
    {
        short = "ring_of_vitur",
        label = "Ring of Vitur",
        image = "Ring of Vitur.png",
        buff = 5,
    },
    {
        short = "magpie",
        label = "Magpie",
        image = "Magpie.png",
        buff = 3,
    },
    {
        short = "menaphos_merchant",
        label = "Tier 8 reputation with Merchant district",
        image = "Merchant faction icon.png",
        buff = 15,
    },
    {
        short = "winter_week",
        label = "Winter Week",
        image = "Winter Weeks (heading) icon.png",
        buff = 20,
    },
}

local short_buff_contexts = {
    {
        short = "crystal_mask",
        label = "Crystal Mask",
        image = "Crystal mask icon.png",
        buff = 15,
        duration = 5 * 60,
    },
    {
        short = "light_form",
        label = "Crystal Mask + Light Form",
        image = "Light form.png",
        buff = 15,
        depends = "crystal_mask",
    },
}

local max_afk_ticks = 15 * 60 / 0.6
local base_pickpocket_chance = 75

local base_pickpocket_ticks = 3
local base_pickpocket_decay = 0.25
local sticky_pickpocket_ticks = 2
local sticky_pickpocket_decay = 0.17

-- Strictly constrain probabilities to be between 0 and 1 (there's some numerical instability in the interpolation functions)
local function clamp(value)
    return math.max(math.min(value, 1), 0)
end

local function stat_random(low, high, level)
    -- RS3's interpolation function. Not monotonically increasing!!!!

    return (low + math.floor((high - low) * (level - 1)) / 98) / 2.55 / 100
end

local function consecutive(consecutive_stat_bonus, consecutive_debuff_threshold, consecutive_debuff_amount, num_action)
    if num_action > consecutive_debuff_threshold then
        return consecutive_stat_bonus - (num_action - consecutive_debuff_threshold) * consecutive_debuff_amount
    else
        return consecutive_stat_bonus
    end
end

-- (low + ((level - 1 + SUM(buffs) + IF(num_action > consecutive_debuff_threshold, consecutive_stat_bonus - (num_action - consecutive_debuff_threshold) * consecutive_debuff_amount, consecutive_stat_bonus)) * (high - low)) / 98) / 2.55 / 100
local function apply_buffs_and_decay_stat_random(args, low, high, level, consecutive_stat_bonus, consecutive_debuff_threshold, consecutive_debuff_amount, num_action)
    local buff_modifier = 0

    for _, context in ipairs(long_buff_contexts) do
        if yesno(args[context.short]) then
            buff_modifier = buff_modifier + context.buff
        end
    end

    return clamp(stat_random(low, high, level + (buff_modifier * 100) + consecutive(consecutive_stat_bonus, consecutive_debuff_threshold, consecutive_debuff_amount, num_action)))
end

local function parse_long_buffs(args)
    local buff_modifier = 0

    for _, context in ipairs(long_buff_contexts) do
        if yesno(args[context.short]) then
            buff_modifier = buff_modifier + context.buff
        end
    end

    return buff_modifier
end

local function parse_short_buffs(args)
    local buff_modifier = 0
    local buff_duration = math.huge

    for _, context in ipairs(short_buff_contexts) do
        local buff_arg = args[context.short]
        if yesno(buff_arg) and
            (context.depends == nil or yesno(args[context.depends])) then
            buff_modifier = buff_modifier + context.buff

            if context.duration ~= nil then
                buff_duration = math.min(buff_duration, context.duration)
            end
        end
    end

    return buff_modifier, buff_duration
end

local function apply_buffs_and_decay_static(level_bonus, consecutive_stat_bonus, consecutive_debuff_threshold, consecutive_debuff_amount, num_action, buff_modifier)
    if num_action > consecutive_debuff_threshold then
        consecutive_stat_bonus = consecutive_stat_bonus - (num_action - consecutive_debuff_threshold) * consecutive_debuff_amount
    end

    return clamp((base_pickpocket_chance + buff_modifier + (level_bonus + consecutive_stat_bonus)) / 100)
end

local function format_duration(one_tenth_seconds)
    if one_tenth_seconds == 0 then
        return "0s"
    end

    local output = {}

    local one_mintue = 600
    if one_tenth_seconds > one_mintue then
        table.insert(output, math.floor(one_tenth_seconds / one_mintue) .. "m")
        one_tenth_seconds = one_tenth_seconds % one_mintue
    end

    if one_tenth_seconds > 0 then
        table.insert(output, (one_tenth_seconds / 10) .. "s")
    end

    return table.concat(output, " ")
end

local function parse_level_input(args)
    local curr_level = tonumber(args.curr_level) or 1
    local req_level = tonumber(args.req) or 1
    if curr_level < req_level then
        curr_level = req_level
    end

    return curr_level, req_level
end

local function create_skill_data_sets(args, curr_level, req_level)
    local consecutive_stat_bonus = tonumber(args.bonus_level) or 10
    local consecutive_debuff_threshold = tonumber(args.threshold) or 10
    local sticky_fingers = yesno(args.sticky_fingers, false)
    local consecutive_debuff_amount = sticky_fingers and sticky_pickpocket_decay or base_pickpocket_decay
    if yesno(args.oblivious, false) then
    	consecutive_stat_bonus = consecutive_stat_bonus + 5 * consecutive_debuff_amount
    end
    local pickpocket_ticks = sticky_fingers and sticky_pickpocket_ticks or base_pickpocket_ticks
    local long_buff_modifier = parse_long_buffs(args)
    local short_buff_modifier, short_buff_duration = parse_short_buffs(args)
    -- converting duration to 1/10 seconds
    short_buff_duration = short_buff_duration * 10

    local labels = {}
    local data_points = {}
    local cumulative
    local last_100_action_idx

    for num_action = 0, max_afk_ticks / pickpocket_ticks, 1 do
        local one_tenth_seconds = num_action * 6 * pickpocket_ticks
        local buff_modifier = long_buff_modifier
        if one_tenth_seconds < short_buff_duration then
            buff_modifier = buff_modifier + short_buff_modifier
        end

        -- current_chance = apply_buffs_and_decay_stat_random(args, -94, 157, 120, 25, 30, .25, actions)
        local current_chance = apply_buffs_and_decay_static(curr_level - req_level, consecutive_stat_bonus, consecutive_debuff_threshold, consecutive_debuff_amount, num_action + 1, buff_modifier)
        local current_cumulative = (cumulative or 1) * current_chance

        if current_cumulative < 1 and cumulative ~= nil and cumulative >= 1 then
            last_100_action_idx = num_action - 1
        elseif current_cumulative < 0.01 then
            break
        end

        table.insert(labels, format_duration(one_tenth_seconds))
        table.insert(data_points, current_cumulative)
        cumulative = current_cumulative
    end

    -- Line at level requirement
    return labels, data_points, last_100_action_idx
end

function p.main(frame)
    local args = frame.args
    return p._main(args)
end

function p._main(args)
    local ssc_args = p.get_chart_args(args)
    local curr_level, req_level = parse_level_input(args)
    local labels, data_points, last_100_action_idx = create_skill_data_sets(args, curr_level, req_level)

    local plot = chart.newChart { type = 'line' }
        :setTitle(ssc_args.label)
        :setDimensions('540px', '400px', '300px', '300px', true)

        :setXLabel(ssc_args.xlabel)
        :setXLimits(nil, nil, 0.6)

        :setYLabel(ssc_args.ylabel)
        :setYLimits(0, 1, 0.1)
        :setYFormat('percent')
        :setOptions {
            tooltips = {
                mode = 'nearest',
                axis = 'x',
                intersect = false,
            },
        }

    local duration_100_msg = ''
    if last_100_action_idx then
        plot:newDataSet({
            data = { unpack(data_points, last_100_action_idx - 3) },
            label = "Consecutive chance (level " .. curr_level .. ")",
            baseColor = '#333333',
            pointRadius = 0,
        })
        plot:addDataLabels({ unpack(labels, last_100_action_idx - 3) })

        duration_100_msg = mw.html.create('p')
            :wikitext("The success rate of continuous pickpocketing remains 100% within ''")
            :wikitext(labels[last_100_action_idx + 1])
            :wikitext(" (", last_100_action_idx + 1, " attempts)")
            :wikitext(".")
    else
        plot:newDataSet({
            data = data_points,
            label = "Consecutive chance (level " .. curr_level .. ")",
            baseColor = '#333333',
            pointRadius = 0,
        })
        plot:addDataLabels(labels)
    end

    return plot .. duration_100_msg
end

function p.get_chart_args(args)
    -- Take the variant of the finger discount buff received from the calculator and make that satisfy yesno
    local discount_type = args.discount
    if discount_type and discount_type ~= 'None' then
        args[discount_type] = 'yes'
    end

    local ssc_args = {
        skill = 'thieving',
        xlabel = 'Pickpocketing duration',
        ylabel = 'Success chance',
        label = hc(args.label) and args.label or 'Pickpocketing success chance',
    }

    return ssc_args
end

function p.makecalc(frame)
    local args = frame:getParent().args
    return p._makecalc(args)
end

function p._makecalc(args)
    local name = args.name or 'Pickpocketing success calculator'
    local id = hc(args.id) and ('-' .. args.id) or ''

    local out = {
        'module=Pickpocketing success calculator',
        'modulefunc=main',
        'name=' .. name,
        'form=PickpocketingSuccessForm' .. id,
        'result=PickpocketingSuccessResult' .. id,
        'autosubmit=disabled'
    }

    local curr_level = tonumber(args.curr_level) or 1
    local req_level = tonumber(args.req) or 1

    local default_level = 1
    if curr_level >= req_level then
        default_level = curr_level
    elseif req_level then
        default_level = req_level
    end

    local bonus_level = tonumber(args.bonus_level) or 10
    local threshold = tonumber(args.threshold) or 10

    local menaphos_merchant = yesno(args.menaphos_merchant, false)
    local curr_month = os.date("!%m", os.time())

    -- level lookup
    table.insert(out, 'param=name|Name||hs|curr_level,18,1')
    -- .oo-ui-numberInputWidget-field { width: calc(37px * 2 + 16px + 5ch); }
    table.insert(out, 'param=curr_level|Thieving level|' .. default_level .. '|int|' .. default_level .. '-150')

    -- hidden fields
    table.insert(out, 'param=req||' .. req_level .. '|hidden')
    table.insert(out, 'param=bonus_level||' .. bonus_level .. '|hidden')
    table.insert(out, 'param=threshold||' .. threshold .. '|hidden')
    table.insert(out, 'param=label||' .. args.label .. '|hidden')

    -- Buffs
    table.insert(out, 'param=sticky_fingers|[[File:Sticky Fingers.png|30x30px|link=]] [[Sticky Fingers]]|false|toggleswitch|||Increases the rate of auto-pickpocketing by 50%')
    -- .jsCalc-field-buttonselect .oo-ui-buttonSelectWidget { justify-content: right; }
    table.insert(out, 'param=discount|[[File:Thieving.png|30x30px|link=]] [[Dodgy Derek\'s Dirty Deals|Dodgy Derek\'s Finger Discount]]|None|buttonselect|None,One,Two,Three,Four,Five')
    table.insert(out, 'param=ring_of_vitur|[[File:Ring of Vitur.png|link=]] [[Ring of Vitur]] worn|false|toggleswitch|||+5% success chance')
    table.insert(out, 'param=magpie|[[File:Magpie chathead.png|30x30px|link=]] [[Magpie]] familiar|false|toggleswitch|||+3% success chance')
    table.insert(out, 'param=crystal_mask|[[File:Crystal Mask icon.png|30x30px|link=]] [[Crystal Mask]] applied|false|toggleswitch||light_form|+15% success chance<br>Last 5 minutes')
    table.insert(out, 'param=light_form|[[File:Light Form.png|30x30px|link=]] [[Light Form]] used|false|toggleswitch|||Additional +15% success chance when used with Crystal Mask')
    table.insert(out, 'param=gloves_of_silence|[[File:Gloves of silence.png|link=]] [[Gloves of silence]] / [[File:Exoskeleton bracers.png|link=]] [[exoskeleton bracers]] worn|false|toggleswitch|||+5% success chance; gloves and bracers give the same bonus')
    table.insert(out, 'param=ardougne_cloak|[[File:Ardougne cloak 3.png|link=]] [[Ardougne achievements]]|false|toggleswitch|||+10% success chance after medium Ardougne achievements is completed, just applies within east and west Ardougne; applies everywhere once hard Ardougne achievements are complete')
    table.insert(out, 'param=soul_in_a_box|[[File:Soul-in-a-box.png|link=]] [[Soul-in-a-box]] active|false|toggleswitch|||+2% success chance')
    table.insert(out, 'param=oblivious|[[File:Oblivious.png|link=]] [[Oblivious]] perk|false|toggleswitch|||+5 boosted attempts')

    if menaphos_merchant then
        table.insert(out, 'param=menaphos_merchant|[[File:Merchant faction icon.png|30x30px|link=]] [[Menaphos Merchant district#Reputation|Tier 8 reputation with Merchant district]]|false|toggleswitch|||+15% success chance')
    end

    if curr_month == '12' then
        table.insert(out, 'param=winter_week|[[File:Winter Weeks (heading) icon.png|30x30px|link=]] [[Winter Weeks (2025)#Week 3: Skilling|Winter Week]] active|false|toggleswitch|||+20% success chance, does not apply to ironmen')
    end

    return '<div class="jcConfig">\n' .. table.concat(out, '\n') .. '\n</div>\n<div class="pickpocketing-success-wrapper success-chart-calc-wrapper">\n<div class="pickpocketing-success-form success-chart-calc-form" id="PickpocketingSuccessForm' .. id .. '">Please select choices and submit the form.</div>\n<div class="pickpocketing-success-result success-chart-calc-result" id="PickpocketingSuccessResult' .. id .. '">\n' .. p._main(args) .. '\n</div>\n</div>'
end

return p