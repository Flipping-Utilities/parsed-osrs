-- <nowiki>
local p = {}
local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local isDefined = require('Module:Infobox').isDefined
local yesno = require('Module:Yesno')
local plink = require("Module:Plink")._plink
local skill_pic = require('Module:Skill clickpic')._main

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'title', func = { name = title_disp, params = { 'name' } } },
        { name = 'level', func = level_arg },
        { name = 'levelDisp', func = { name = level_disp, params = { 'level' } } },
        { name = 'max', func = to_number },
        { name = 'yieldDisp', func = { name = yield_disp, params = { 'max' } } },
        { name = 'xp', func = to_number },
        { name = 'output', func = { name = ore_arg, params = { 'output' } } },
        { name = 'outputDisp', func = { name = ore_disp, params = { 'output' } } },
        { name = 'core', func = { name = yesno, params = { 'core', 'no' }, flag = { 'p', 'l' } } },
        { name = 'bucketarg', func = { name = bucketarg, params = { 'output', 'xp', 'max' }, flag = 'd' } }
    }

    ret:useBucket('infobox_ore', {
        name = 'name',
        level = 'level',
        core = 'core',
        bucketarg = 'json'
    })

    ret:setAddRSWInfoboxClass(false)
    ret:customButtonPlacement(true)
    ret:addButtonsCaption()

    ret:defineLinks({ hide = true })

    ret:setNameCheck(false)
    ret:create()
    ret:cleanParams()

    ret:defineName('Infobox Dungeoneering rock')
    ret:addClass('infobox-dungeoneering-rock wikitable text-align-center')

    -- PARAMETER: image
    ret:addRow {
        { tag = 'argh', content = 'title', colspan = '2' }
    }

    ret:addRow {
        { tag = 'th', content = '[[Mining]] level' },
        { tag = 'argd', content = 'levelDisp' }
    }

    ret:addRow {
        { tag = 'th', content = 'XP per ore' },
        { tag = 'argd', content = 'xp' }
    }

    ret:addRow {
        { tag = 'th', content = 'Product' },
        { tag = 'argd', content = 'outputDisp' }
    }

    ret:addRow {
        { tag = 'th', content = 'Yield' },
        { tag = 'argd', content = 'yieldDisp' }
    }

    ret:addDropLevelVars('mining', 'level')

    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end

    ret:finish()
    return ret:tostring()
end

function p.ore(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'rock', func = { name = rock_args, params = { 'rock', 'name', 1 }, flag = 'd' } },
    }
    ret:setAddRSWInfoboxClass(false)
    ret:customButtonPlacement(true)
    ret:addButtonsCaption()

    ret:defineLinks({ hide = true })

    ret:setNameCheck(false)
    ret:create()
    ret:cleanParams()

    ret:defineName('Infobox Dungeoneering ore')
    ret:addClass('infobox-dungeoneering-rock wikitable text-align-center')

    local rock = ask_for_rock(ret:param("rock"))

    -- PARAMETER: image
    ret:addRow {
        { tag = 'th', content = rock.name, colspan = '2' }
    }

    ret:addRow {
        { tag = 'th', content = '[[Mining]] level' },
        { tag = 'td', content = level_disp(rock.level) }
    }

    ret:addRow {
        { tag = 'th', content = 'Source' },
        { tag = 'td', content = string.format('[[%s|%s]]', rock.page_name_sub, rock.name) }
    }

    ret:addRow {
        { tag = 'th', content = 'XP per ore' },
        { tag = 'td', content = rock.xp }
    }

    ret:addRow {
        { tag = 'th', content = 'Yield' },
        { tag = 'td', content = yield_disp(rock.max) }
    }

    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end

    ret:finish()
    return ret:tostring()
end

function title_disp(name)
    if infobox.isDefined(name) then
        return name
    end
    return nil
end

function level_arg(arg)
    if not isDefined(arg) then
        return 1
    end

    local level = tonumber(arg)
    if level == nil then
        return 1
    else
        return level
    end
end

function level_disp(level)
    return skill_pic('Mining', level)
end

function yield_disp(max)
    return '1–' .. max
end

function ore_arg(ore)
    if isDefined(ore) then
        return ore
    else
        return nil
    end
end

function ore_disp(ore)
    if isDefined(ore) then
        return plink(ore, { txt = ore:gsub(" ?%([Dd]ungeoneering%)", ''):gsub('#[^#]+$', '') })
    else
        return nil
    end
end

function rock_args(rock, name, arg1)
    if infobox.isDefined(rock) then
        return rock
    elseif infobox.isDefined(name) then
        return name
    elseif infobox.isDefined(arg1) then
        return arg1
    else
        return error('Please provide a rock name')
    end
end

function to_number(arg, default)
    if not isDefined(arg) then
        return nil
    end

    return tonumber(arg) or default
end

function bucketarg(output, experience, max)
    local toJSON = {
        output = {},
        experience = experience,
        ore_max = max,
    }

    if isDefined(output) then
        toJSON.output[1] = output
    end

    for k, v in pairs(toJSON) do
        if v == '' or not isDefined(v) then
            toJSON[k] = nil
        end
    end

    return mw.text.jsonEncode(toJSON)
end

local function json_decode(str)
    if str == nil then
        return {}
    end

    return mw.text.jsonDecode(str)
end

function ask_for_rock(rock_name)
    local result = bucket('infobox_ore')
        .select("page_name_sub", "name", "level", "core", "json")
        .where("page_name_sub", rock_name)
        .limit(1)
        .run()

    if #result == 0 then
        error("Failed to find data for given rock name")
    end

    local rock = result[1]
    local json = json_decode(rock.json)
    rock.json = json
    rock.xp = json.experience
    rock.max = json.ore_max
    return rock
end

--
-- category funcs
--
function addcategories(args, catargs)
    local ret = {}

    -- always added
    table.insert(ret, 'Mining')

    local cat_map = {
        -- Added if the parameter has content
        defined = {
        },
        -- Added if the parameter has no content
        notdefined = {
            level = 'Needs Mining level',
            xp = 'Needs Mining XP',
        },
    }

    -- Run and add mapped categories
    for n, v in pairs(cat_map.defined) do
        if catargs[n] and catargs[n].one_defined then
            table.insert(ret, v)
        end
    end
    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
        end
    end

    -- combine table and format category wikicode
    for i, v in ipairs(ret) do
        if v ~= '' then
            ret[i] = string.format('[[Category:%s]]', v)
        end
    end

    return table.concat(ret, '')
end

return p
-- </nowiki>