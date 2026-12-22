local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local plink = require("Module:Plink")._plink
local var = mw.ext.VariablesLua
local lang = mw.language.getContentLanguage()
local isDefined = infobox.isDefined
local skillpic = require('Module:Skill clickpic')._main

local leveldisp, exchangearg, exchangedisp, exchangeamlodd, exchangebucket
local exchangelvlarg, exchangelvldisp, summonarg
local summondisp, summonpointdisp, combatmodedisp, basicdisp, specialdisp
local summonxpdisp, durationdisp, typedisp, specialitydisp
local scrolldisp, addcategories

local left = '8'
local right = '14'
local full = '22'

local function q_mark(text)
    text = text:gsub('"', '&quot;')
    return ' <sup class="hover-text noprint small" title="' .. text .. '">[?]</sup>'
end

local function positive_integer(arg)
    local num = tonumber(arg)

    if num == nil or num < 0 then
        return nil
    end

    local num2 = math.floor(num)
    if num ~= num2 then
        return nil
    end

    return num
end

local function familiar_lookup(arg)
    local result = bucket('infobox_familiar')
        .select('page_name_sub', 'json')
        .where('pouch', arg)
        .run()

    if result ~= nil and #result >= 1 then
        local item = result[1]
        local ret = mw.text.jsonDecode(item.json)
        ret.link = item.page_name_sub
        return ret
    end

    return nil
end

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

function p._main(args)
    local familiar = infobox.new(args)
    familiar:defineParams {
        { name = 'name', func = 'name' }, -- Module:Infobox default
        { name = 'exchange', func = { name = exchangearg, params = { 'exchange', 'exchangefrom' }, flag = { 'd', 'd' } } },
        { name = 'exchange_disp', func = { name = exchangedisp, params = { 'exchange' }, flag = { 'd' } } },
        { name = 'exchange_amlodd', func = { name = exchangeamlodd, params = { 'exchange' }, flag = { 'd' } } },
        { name = 'exchange_bucket_from', func = { name = exchangebucket, params = { 'exchange', 'from' }, flag = { 'd', 'l' } } },
        { name = 'exchange_bucket_to', func = { name = exchangebucket, params = { 'exchange', 'to' }, flag = { 'd', 'l' } } },
        { name = 'exchange_level', func = { name = exchangelvlarg, params = { 'exchangelvl', 'exchange' }, flag = { 'd' } } },
        { name = 'exchange_level_disp', func = { name = exchangelvldisp, params = { 'exchange_level' }, flag = { 'd' } } },

        { name = 'summon', func = { name = summonarg, params = { 'name' }, flag = { 'd' } } },
        { name = 'summon_disp', func = { name = summondisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'level', func = { name = leveldisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'summon_point', func = { name = summonpointdisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'duration', func = { name = durationdisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'combat_mode', func = { name = combatmodedisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'basic', func = { name = basicdisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'special', func = { name = specialdisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'summon_xp', func = { name = summonxpdisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'type', func = { name = typedisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'speciality', func = { name = specialitydisp, params = { 'summon' }, flag = { 'd' } } },
        { name = 'scroll', func = { name = scrolldisp, params = { 'summon' }, flag = { 'd' } } },
    }

    familiar:useBucket('infobox_summoning_trade_in', {
        name = 'name',
        exchange_bucket_from = 'from',
        exchange_bucket_to = 'to',
        exchange_level = 'level',
    })

    familiar:create()
    familiar:cleanParams()
    familiar:addButtonsCaption()

    familiar:defineLinks()

    familiar:defineName('Infobox Summoning pouch')
    familiar:addClass('infobox-summoning-pouch left-info')

    -- PARAMETER: name
    familiar:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = full },
    }
        :pad(full)

    familiar:addRow {
        { tag = 'th', content = 'Summon', colspan = left },
        { tag = 'argd', content = 'summon_disp', colspan = right },
    }

    local level = familiar:param('level')
    if isDefined(level) and level ~= 0 then
        familiar:addRow {
            { tag = 'th', content = 'Level', colspan = left },
            { tag = 'argd', content = 'level', colspan = right },
        }
    end

    familiar:addRow {
        { tag = 'th', content = 'Cost', colspan = left },
        { tag = 'argd', content = 'summon_point', colspan = right },
    }

    familiar:addRow {
        { tag = 'th', content = 'Duration', colspan = left },
        { tag = 'argd', content = 'duration', colspan = right },
    }

    familiar:addRow {
        { tag = 'th', content = 'Combat mode', colspan = left },
        { tag = 'argd', content = 'combat_mode', colspan = right },
    }

    familiar:addRow {
        { tag = 'th', content = 'Summon XP', colspan = left },
        { tag = 'argd', content = 'summon_xp', colspan = right },
    }

    -- Basic abilities subheader
    familiar:pad(full)
    familiar:addRow { { tag = 'th', content = 'Abilities', colspan = full, class = 'infobox-subheader' } }

    familiar:addRow {
        { tag = 'argd', content = 'basic', colspan = full },
    }

    -- Special move subheader
    familiar:addRow { { tag = 'th', content = 'Special move', colspan = full, class = 'infobox-subheader' } }

    familiar:addRow {
        { tag = 'argd', content = 'special', colspan = full },
    }

    -- Navigation subheader
    familiar:addRow { { tag = 'th', content = 'Navigation', colspan = full, class = 'infobox-subheader' } }
    familiar:pad(full)

    familiar:addRow {
        { tag = 'th', content = 'Type', colspan = left },
        { tag = 'argd', content = 'type', colspan = right },
    }

    familiar:addRow {
        { tag = 'th', content = 'Speciality', colspan = left },
        { tag = 'argd', content = 'speciality', colspan = right },
    }

    if isDefined(familiar:param('scroll')) then
        familiar:addRow {
            { tag = 'th', content = 'Scroll', colspan = left },
            { tag = 'argd', content = 'scroll', colspan = right },
        }
    end

    familiar:pad(full)

    -- Shard exchange
    familiar:addRow { { tag = 'th', content = '[[Summoning Trade In]]', colspan = full, class = 'infobox-subheader' } }


    if familiar:param('exchange_disp') == 'N/A' then
        familiar:addRow {
            { tag = 'td', content = "''Not available''", colspan = full, class = 'text-align-center' },
        }
    else
        familiar:pad(full)
        familiar:addRow {
            { tag = 'th', content = '[[Bogrog]]', colspan = left },
            { tag = 'argd', content = 'exchange_disp', colspan = right },
        }

        if isDefined(familiar:param('exchange_amlodd')) then
            familiar:addRow {
                { tag = 'th', content = '[[Lord Amlodd|Amlodd]]' .. q_mark('Rounding down. This benefit is only available after completion of the hard Tirannwn achievements.'), colspan = left },
                { tag = 'argd', content = 'exchange_amlodd', colspan = right },
            }
        end

        if isDefined(familiar:param('exchange_level')) then
            familiar:addRow {
                { tag = 'th', content = 'Required level', colspan = left },
                { tag = 'argd', content = 'exchange_level_disp', colspan = right },
            }
        end
        familiar:pad(full)
    end

    familiar:finish()
    if onmain() then
        local a1 = familiar:param('all')
        local a2 = familiar:categoryData()
        familiar:wikitext(addcategories(a1, a2))
    end

    return familiar:tostring()
end

function typedisp(arg)
    local typ = arg.type
    if typ == 'standard' then
        return 'Standard'
    elseif typ == 'ancient' then
        return '[[Ancient Summoning|Ancient]]'
    elseif typ == 'stealing creation' then
        return '[[Stealing Creation]]'
    elseif typ == 'daemonheim' then
        return '[[Dungeoneering/Summoning|Daemonheim]]'
    else
        return nil
    end
end

function specialitydisp(args)
    if not isDefined(args) then
        return nil
    end

    return table.concat(args.speciality, ", ")
end

function summonarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local familiar = familiar_lookup(arg)
    if familiar == nil then
        return nil
    end

    return familiar
end

function scrolldisp(arg)
    if not isDefined(arg) then
        return nil
    end

    local scroll = arg.scroll
    if scroll == nil then
        return nil
    end

    return plink(scroll)
end

function leveldisp(arg)
    if not isDefined(arg) then
        return nil
    end

    local level = arg.level
    var.vardefine('summoning_level', level)
    return skillpic('Summoning', level, true)
end

function exchangearg(exchange, exchangefrom)
    if not isDefined(exchange) then
        return nil
    end

    local lcarg = string.lower(exchange)
    if lcarg == "no" or lcarg == "none" or lcarg == "n/a" then
        return 'N/A'
    end

    if not isDefined(exchangefrom) then
        exchangefrom = 1
    end

    return { from = positive_integer(exchangefrom), to = positive_integer(exchange) }
end

function exchangedisp(arg)
    if not isDefined(arg) then
        return nil
    end

    if arg == 'N/A' then
        return 'N/A'
    end

    if arg.from ~= nil and arg.from ~= 1 then
        return arg.from .. ' for ' .. arg.to
    elseif arg.to ~= nil then
        return arg.to
    else
        return nil
    end
end

function exchangeamlodd(arg)
    if not isDefined(arg) then
        return nil
    end

    if arg == 'N/A' then
        return nil
    end

    if arg.from ~= nil and arg.from ~= 1 then
        return arg.from .. ' for ' .. math.floor(arg.to * 11) / 10
    elseif arg.to ~= nil then
        return math.floor(arg.to * 11) / 10
    else
        return nil
    end
end

function exchangebucket(arg, key)
    if not isDefined(arg) then
        return nil
    end

    if arg == 'N/A' then
        return false
    end

    var.vardefine('exchange_amount_' .. key, arg[key])
    return arg
end

function exchangelvlarg(level_arg, exchange)
    if not isDefined(level_arg) then
        return nil
    end

    if not isDefined(exchange) or exchange == 'N/A' then
        return nil
    end

    local level = positive_integer(level_arg)
    var.vardefine('exchange_summoning_level', level)
    return level
end

function exchangelvldisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return skillpic('Summoning', arg, true)
end

function combatmodedisp(arg)
    if not isDefined(arg) then
        return nil
    end

    local mode = arg.combat_mode
    if mode == 'passive' then
        return 'Passive'
    elseif mode == 'cannot fight' then
        return 'Cannot fight'
    elseif mode == 'aggressive' then
        return 'Aggressive'
    else
        return nil
    end
end

function basicdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg.basic
end

function specialdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    local spec = string.lower(arg.special)

    if spec == 'n/a' or spec == 'no' or spec == 'none' then
        return "''No special move''"
    end

    return arg.special
end

function summonxpdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg.summon_xp
end

function summondisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return '[[' .. arg.link .. '|' .. arg.name .. ']]'
end

function summonpointdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg.summoning_cost .. ' [[summoning points]]'
end

function durationdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    -- For safe only
    if arg.duration == 0 then
        return "N/A"
    else
        return string.format('%s minutes', lang:formatNum(arg.duration))
    end
end

local function find_pattern(val, pattern)
    return isDefined(val) and string.find(string.lower(tostring(val) or ''), pattern)
end

local function find_pattern_raw(val, pattern)
    if type(val) == "table" then
        for _, x in ipairs(val) do
            if find_pattern_raw(x, pattern) then
                return true
            end
        end
    else
        return find_pattern(val, pattern)
    end
end

local function check_catargs(arg, check_func)
    if not arg then
        return false
    end

    local val = arg.d
    if check_func(val) then
        return true
    end

    if arg.switches then
        for _, x in ipairs(arg.switches) do
            if check_func(x) then
                return true
            end
        end
    end

    return false
end

local function grep_args(arg, pattern)
    return check_catargs(arg, function(val)
        return find_pattern_raw(val, pattern)
    end)
end

local function check_one_existence(arg)
    return check_catargs(arg, isDefined)
end

function addcategories(args, catargs)
    local ret = { 'Summoning pouches' }

    local cat_map = {
        -- Added if the parameter has content
        defined = {
            exchange_level = 'Summoning pouches that can be traded in',
        },
        -- Added if the parameter has no content
        notdefined = {
            exchange = 'Summoning pouches missing exchange',
        },
        -- Parameters that have text
        -- map a category to a value
        grep = {
            exchange = {
                ['n/a'] = 'Summoning pouches that cannot be traded in',
            },
        },
    }

    -- Run and add mapped categories
    for n, v in pairs(cat_map.defined) do
        if check_one_existence(args[n]) then
            table.insert(ret, v)
        end
    end

    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
        end
    end

    -- searches
    for n, v in pairs(cat_map.grep) do
        for m, w in pairs(v) do
            if grep_args(args[n], m) then
                table.insert(ret, w)
            end
        end
    end

    -- combine table and format category wikicode
    for i, v in ipairs(ret) do
        if (v ~= '') then
            ret[i] = string.format('[[Category:%s]]', v)
        end
    end

    return table.concat(ret, '')
end

return p