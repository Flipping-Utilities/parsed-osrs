local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local plink = require("Module:Plink")._plink
local skillpic = require('Module:Skill clickpic')._main
local var = mw.ext.VariablesLua
local lang = mw.language.getContentLanguage()
local isDefined = infobox.isDefined

local levelarg, leveldisp, summonpointarg, summonpointdisp, combatmodearg, combatmodedisp, specialarg, specialpointarg, specialpointdisp, specialcooldownarg, specialcooldowndisp, autofirearg, autofiredisp
local durationarg, durationdisp, slotarg, slottitledisp, usexparg, xparg, typearg, typedisp, castxparg, specialityarg, specialitydisp, skillarg, skilldisp
local poucharg, pouchdisp, pouchcharmarg, pouchcharmdisp, pouchsharddisp, pouchtertiarydisp, pouchbucket
local scrollarg, scrolldisp, scrollbucket
local iddisp, idbucket, make_chisel_links, bucketarg, addcategories

local left = '8'
local right = '14'
local full = '22'

local function positive_number(arg)
    local num = tonumber(arg)

    if num == nil or num < 0 then
        return nil
    end

    return num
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

local function split_comma(arg)
    if not arg then
        return {}
    end

    local arg_lower = arg:lower()
    if arg_lower == "no" or arg_lower == "none" then
        return {}
    end

    return mw.text.split(arg, "%s*,%s*")
end

local function item_lookup(arg)
    local result = bucket('infobox_item')
        .select('page_name', 'item_name')
        .where(bucket.Or({ 'item_name', arg }, { 'page_name', arg }))
        .run()

    if result ~= nil and #result >= 1 then
        local item = result[1]
        return { link = item.page_name, display = item.item_name }
    end

    return nil
end

local function primary_charm_disp(arg)
    local accept_values = {
        ['gold charm'] = 'Gold',
        ['green charm'] = 'Green',
        ['crimson charm'] = 'Crimson',
        ['blue charm'] = 'Blue',
        ['elder charm'] = 'Elder',

        -- dungeoneering
        ['gold charm (dungeoneering)'] = 'Gold',
        ['green charm (dungeoneering)'] = 'Green',
        ['crimson charm (dungeoneering)'] = 'Crimson',
        ['blue charm (dungeoneering)'] = 'Blue',
    }

    local lower = arg:lower()
    local display = accept_values[lower]
    if display ~= nil then
        return display
    end

    return nil
end

local function is_pouch(arg)
    local accept_values = {
        ['pouch'] = true,
        ['pouch (dungeoneering)'] = true,
        ['binding contract'] = true,
    }

    local lower = arg:lower()
    local display = accept_values[lower]
    if display then
        return true
    end

    return false
end

local function format_material_qty(value)
    local link = plink(value.link, { txt = value.display })
    local qty = value.quantity
    if qty ~= nil and qty > 1 then
        return link .. " × " .. qty
    else
        return link
    end
end

local function convert_recipe(item, production)
    local recipe = { link = item.page_name, display = item.item_name, materials = {} }

    if production.materials == nil then
        return recipe
    end

    local materials = {}
    local tertiary = {}
    for _, material in ipairs(production.materials) do
        local name = material.name
        local name_lower = name:lower()
        local primary = primary_charm_disp(name_lower)
        if primary ~= nil then
            materials.charm = { link = name, display = primary, quantity = tonumber(material.quantity) }
        elseif name_lower == 'spirit shards' then
            materials.shard = tonumber(material.quantity)
        elseif not is_pouch(name_lower) then
            table.insert(tertiary, {
                link = name,
                display = string.gsub(material.name, ' (Dungeoneering)', ''),
                quantity = tonumber(material.quantity),
            })
        end
    end

    recipe.materials = materials
    recipe.materials.tertiary = tertiary

    return recipe
end

local function recipe_lookup(arg)
    local result = bucket('infobox_item')
        .select('page_name', 'item_name', 'recipe.production_json')
        .join('recipe', 'infobox_item.page_name', 'recipe.page_name')
        .where(bucket.Or({ 'item_name', arg }, { 'page_name', arg }))
        .run()

    if result ~= nil and #result >= 1 then
        local item = result[1]
        local production_json = mw.text.jsonDecode(item['recipe.production_json'] or '{}')
        if production_json ~= nil then
            return convert_recipe(item, production_json)
        else
            return { link = item.page_name, display = item.item_name, materials = {} }
        end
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
        { name = 'name', func = 'name' }, -- Module.Infobox default
        { name = 'level', func = { name = levelarg, params = { 'level' }, flag = { 'd' } } },
        { name = 'level_disp', func = { name = leveldisp, params = { 'level' }, flag = { 'd' } } },
        { name = 'summon_point', func = { name = summonpointarg, params = { 'summon_point' }, flag = { 'd' } } },
        { name = 'summon_point_disp', func = { name = summonpointdisp, params = { 'summon_point' }, flag = { 'd' } } },
        { name = 'duration', func = { name = durationarg, params = { 'duration' }, flag = { 'd' } } },
        { name = 'duration_disp', func = { name = durationdisp, params = { 'duration' }, flag = { 'd' } } },
        { name = 'combat_mode', func = { name = combatmodearg, params = { 'combat_mode' }, flag = { 'd' } } },
        { name = 'combat_mode_disp', func = { name = combatmodedisp, params = { 'combat_mode' }, flag = { 'd' } } },
        { name = 'basic', func = 'has_content' },
        { name = 'special', func = { name = specialarg, params = { 'special' }, flag = { 'd' } } },
        { name = 'special_name', func = 'has_content' },
        { name = 'special_point', func = { name = specialpointarg, params = { 'special_point' }, flag = { 'd' } } },
        { name = 'special_point_disp', func = { name = specialpointdisp, params = { 'special_point' }, flag = { 'd' } } },
        { name = 'special_cd', func = { name = specialcooldownarg, params = { 'special_cd' }, flag = { 'd' } } },
        { name = 'special_cd_disp', func = { name = specialcooldowndisp, params = { 'special_cd' }, flag = { 'd' } } },
        { name = 'autofire', func = { name = autofirearg, params = { 'autofire' }, flag = { 'p' } } },
        { name = 'autofire_disp', func = { name = autofiredisp, params = { 'autofire' }, flag = { 'd' } } },
        { name = 'use_xp', func = { name = usexparg, params = { 'use_xp' }, flag = { 'd' } } },
        { name = 'summon_xp', func = { name = xparg, params = { 'summon_xp', 'use_xp' }, flag = { 'd' } } },
        { name = 'type', func = { name = typearg, params = { 'type' }, flag = { 'd' } } },
        { name = 'type_disp', func = { name = typedisp, params = { 'type' }, flag = { 'd' } } },
        { name = 'cast_xp', func = { name = castxparg, params = { 'cast_xp', 'use_xp', 'type' }, flag = { 'd' } } },
        { name = 'speciality', func = { name = specialityarg, params = { 'speciality' }, flag = { 'd' } }, dupes = true },
        { name = 'speciality_disp', func = { name = specialitydisp, params = { 'speciality' }, flag = { 'd' } } },
        { name = 'slot', func = { name = slotarg, params = { 'slot' }, flag = { 'd' } } },
        { name = 'slot_title', func = { name = slottitledisp, params = { 'slot', 'speciality' }, flag = { 'd', 'd' } } },
        { name = 'skill', func = { name = skillarg, params = { 'skill' }, flag = { 'd' } }, dupes = true },
        { name = 'skill_disp', func = { name = skilldisp, params = { 'skill' }, flag = { 'd' } } },
        { name = 'pouch', func = { name = poucharg, params = { 'pouch' }, flag = { 'd' } } },
        { name = 'pouch_disp', func = { name = pouchdisp, params = { 'pouch' }, flag = { 'd' } } },
        { name = 'pouch_charm', func = { name = pouchcharmarg, params = { 'pouch' }, flag = { 'd' } } },
        { name = 'pouch_charm_disp', func = { name = pouchcharmdisp, params = { 'pouch_charm' }, flag = { 'd' } } },
        { name = 'pouch_shard', func = { name = pouchsharddisp, params = { 'pouch' }, flag = { 'd' } } },
        { name = 'pouch_tertiary', func = { name = pouchtertiarydisp, params = { 'pouch' }, flag = { 'd' } } },
        { name = 'pouch_bucket', func = { name = pouchbucket, params = { 'pouch' }, flag = { 'd' } } },
        { name = 'scroll', func = { name = scrollarg, params = { 'scroll' }, flag = { 'd' } } },
        { name = 'scroll_disp', func = { name = scrolldisp, params = { 'scroll' }, flag = { 'd' } } },
        { name = 'scroll_bucket', func = { name = scrollbucket, params = { 'scroll' }, flag = { 'd' } } },
        { name = 'id', func = { name = iddisp, params = { 'id' }, flag = 'd' } },
        { name = 'id_bucket', func = { name = idbucket, params = { 'id' }, flag = 'd' } },
        { name = 'chisel_links', func = { name = make_chisel_links, params = { 'id_bucket', 'name' }, flag = 'd' } },
        { name = 'bucketarg', func = { name = bucketarg, params = {
            'name', 'level', 'summon_point', 'duration', 'basic', 'special', 'special_name', 'special_point', 'special_cd',
            'autofire', 'combat_mode', 'slot', 'summon_xp', 'cast_xp', 'type', 'speciality', 'skill', 'pouch', 'scroll', 'id' },
            flag = 'd' } },
    }

    familiar:useBucket('infobox_familiar', {
        name = 'name',
        level = 'level',
        summon_point = 'summoning_cost',
        duration = 'duration',
        basic = 'basic',
        special = 'special',
        special_point = 'special_cost',
        slot = 'slot',
        pouch_bucket = 'pouch',
        scroll_bucket = 'scroll',
        bucketarg = 'json',
        id_bucket = 'dbrow_id',
    })

    familiar:useBucket('dbrow', {
        id_bucket = 'id',
    })

    familiar:create()
    familiar:cleanParams()
    familiar:addButtonsCaption()

    familiar:defineLinks()

    familiar:defineName('Infobox Summoning familiar')
    familiar:addClass('infobox-familiar left-info')

    -- PARAMETER: name
    familiar:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = full },
    }
        :pad(full)

    -- PARAMETER: level
    if not familiar:paramDefined('level') or familiar:paramDefined('level') and familiar:param('level') ~= 0 then
        familiar:addRow {
            { tag = 'th', content = 'Level', colspan = left },
            { tag = 'argd', content = 'level_disp', colspan = right },
        }
    end

    -- PARAMETER: summon_point
    familiar:addRow {
        { tag = 'th', content = 'Cost', colspan = left },
        { tag = 'argd', content = 'summon_point_disp', colspan = right },
    }

    -- PARAMETER: duration
    familiar:addRow {
        { tag = 'th', content = 'Duration', colspan = left },
        { tag = 'argd', content = 'duration_disp', colspan = right },
    }

    -- PARAMETER: combat_mode
    familiar:addRow {
        { tag = 'th', content = 'Combat mode', colspan = left },
        { tag = 'argd', content = 'combat_mode_disp', colspan = right },
    }

    -- PARAMETER: summon_xp
    familiar:addRow {
        { tag = 'th', content = 'Summon XP', colspan = left },
        { tag = 'argd', content = 'summon_xp', colspan = right },
    }

    -- Basic abilities subheader
    familiar:pad(full)
    familiar:addRow { { tag = 'th', content = 'Abilities', colspan = full, class = 'infobox-subheader' } }

    -- PARAMETER: basic
    familiar:addRow {
        { tag = 'argd', content = 'basic', colspan = full },
    }

    -- PARAMETER: slot
    if familiar:paramDefined('slot') then
        familiar:addRow {
            { tag = 'argh', content = 'slot_title', colspan = left },
            { tag = 'argd', content = 'slot', colspan = right },
        }
        familiar:pad(full)
    end

    -- Special move subheader
    familiar:addRow { { tag = 'th', content = 'Special move', colspan = full, class = 'infobox-subheader' } }

    local spec = familiar:param('special')
    if spec == 'none' then
        familiar:addRow {
            { tag = 'td', content = "''No special move''", colspan = full, class = 'text-align-center' },
        }
    else
        familiar:pad(full)
        -- PARAMETER: special_name
        familiar:addRow {
            { tag = 'th', content = 'Name', colspan = left },
            { tag = 'argd', content = 'special_name', colspan = right },
        }

        -- PARAMETER: special_point
        familiar:addRow {
            { tag = 'th', content = 'Cost', colspan = left },
            { tag = 'argd', content = 'special_point_disp', colspan = right },
        }

        local cast_xp = familiar:param('cast_xp')
        if isDefined(cast_xp) then
            -- PARAMETER: cast_xp
            familiar:addRow {
                { tag = 'th', content = 'Cast XP', colspan = left },
                { tag = 'argd', content = 'cast_xp', colspan = right },
            }
        end

        -- PARAMETER: autofire
        familiar:addRow {
            { tag = 'th', content = 'Autofire', colspan = left },
            { tag = 'argd', content = 'autofire_disp', colspan = right },
        }

        -- PARAMETER: special_cd
        if familiar:paramDefined('special_cd') then
            familiar:addRow {
                { tag = 'th', content = 'Cooldown', colspan = left },
                { tag = 'argd', content = 'special_cd_disp', colspan = right },
            }
        end

        familiar:addRow {
            { tag = 'argd', content = 'special', colspan = full },
        }
    end

    -- Navigation subheader
    familiar:addRow { { tag = 'th', content = 'Navigation', colspan = full, class = 'infobox-subheader' } }
    familiar:pad(full)

    -- PARAMETER: type
    familiar:addRow {
        { tag = 'th', content = 'Type', colspan = left },
        { tag = 'argd', content = 'type_disp', colspan = right },
    }

    -- PARAMETER: speciality
    familiar:addRow {
        { tag = 'th', content = 'Speciality', colspan = left },
        { tag = 'argd', content = 'speciality_disp', colspan = right },
    }

    -- PARAMETER: skills
    if familiar:paramDefined('skill') then
        familiar:addRow {
            { tag = 'th', content = '[[Skills|Skill]] focus', colspan = left },
            { tag = 'argd', content = 'skill_disp', colspan = right },
        }
    end

    -- PARAMETER: pouch
    familiar:addRow {
        { tag = 'th', content = 'Pouch', colspan = left },
        { tag = 'argd', content = 'pouch_disp', colspan = right },
    }

    -- PARAMETER: scroll
    if familiar:paramDefined('scroll') then
        familiar:addRow {
            { tag = 'th', content = 'Scroll', colspan = left },
            { tag = 'argd', content = 'scroll_disp', colspan = right },
        }
    end

    familiar:pad(full)

    local pouch_charm_param = familiar:param('pouch_charm_disp')
    local pouch_shard_param = familiar:param('pouch_shard')
    local pouch_tertiary_param = familiar:param('pouch_tertiary')
    if isDefined(pouch_charm_param) or isDefined(pouch_shard_param) or isDefined(pouch_tertiary_param) then
        -- Materials subheader
        familiar:addRow { { tag = 'th', content = 'Pouch materials', colspan = full, class = 'infobox-subheader' } }
        familiar:pad(full)

        -- PARAMETER: pouch
        if isDefined(pouch_charm_param) then
            familiar:addRow {
                { tag = 'th', content = 'Charm', colspan = left },
                { tag = 'argd', content = 'pouch_charm_disp', colspan = right },
            }
        end

        -- PARAMETER: pouch
        if isDefined(pouch_shard_param) then
            familiar:addRow {
                { tag = 'th', content = 'Shard', colspan = left },
                { tag = 'argd', content = 'pouch_shard', colspan = right },
            }
        end

        -- PARAMETER: pouch
        if isDefined(pouch_tertiary_param) then
            familiar:addRow {
                { tag = 'th', content = 'Tertiary', colspan = left },
                { tag = 'argd', content = 'pouch_tertiary', colspan = right },
            }
        end

        familiar:pad(full)
    end

    -- Advanced data
    familiar:addRow {
        { tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = full },
        meta = { addClass = 'advanced-data' },
    }
        :pad(full, 'advanced-data')
    -- PARAMETER: id
        :addRow {
            { tag = 'th', content = 'Dbrow ID', colspan = left },
            { tag = 'argd', content = 'id', colspan = right },
            meta = { addClass = 'advanced-data' },
        }

    -- PARAMETER: links
    if isDefined(familiar:param('chisel_links')) then
        familiar:addRow {
            { tag = 'th', content = 'Links', colspan = left },
            { tag = 'argd', content = 'chisel_links', colspan = right },
            meta = { addClass = 'advanced-data' },
        }
    end
    familiar:pad(full, 'advanced-data')

    familiar:addDropLevelVars('summoning', 'level')

    familiar:finish()
    if onmain() then
        local a1 = familiar:param('all')
        local a2 = familiar:categoryData()
        familiar:wikitext(addcategories(a1, a2))
    end

    return familiar:tostring()
end

function usexparg(arg)
    if not isDefined(arg) then
        return nil
    end

    return positive_number(arg)
end

function xparg(arg, default)
    if not isDefined(arg) then
        return default
    end

    return positive_number(arg)
end

function typearg(arg)
    if not isDefined(arg) then
        return nil
    end

    local pouch_type = string.lower(arg)

    if pouch_type == 'standard' or pouch_type == 'normal' then
        return 'standard'
    elseif pouch_type == 'binding contract' or pouch_type == 'binding' or
        pouch_type == 'ancient' then
        return 'ancient'
    elseif pouch_type == 'stealing creation' then
        return 'stealing creation'
    elseif pouch_type == 'daemonheim' then
        return 'daemonheim'
    else
        return nil
    end
end

function typedisp(typ)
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

function castxparg(arg, default, type)
    -- Skip Dungeoneering familiars at this moment
    if type == 'daemonheim' then
        return nil
    end

    if not isDefined(arg) then
        return default
    end

    return positive_number(arg)
end

function specialityarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local accept_values = {
        -- 0
        ['combat'] = 'Combat',
        -- 1
        ['beast of burden'] = 'Beast of Burden',
        -- 2
        ['defensive'] = 'Defensive',
        -- 3
        ['forager'] = 'Forager',
        -- 4
        ['skill booster'] = 'Skill booster',
        -- 5
        ['teleportation'] = 'Teleportation',
        ['teleporter'] = 'Teleportation',
        -- 6: unknown
        -- [''] = '',
        -- 7
        ['remote view'] = 'Remote View',
    }

    local ret = {}

    local tags = split_comma(arg)
    for _, value in ipairs(tags) do
        local accept_value = accept_values[value:lower()]
        if accept_value ~= nil then
            table.insert(ret, accept_value)
        end
    end

    return ret
end

function specialitydisp(args)
    if not isDefined(args) then
        return nil
    end

    return table.concat(args, ", ")
end

function skillarg(arg)
    if not isDefined(arg) then
        return nil
    end

    return split_comma(arg)
end

function skilldisp(args)
    if not isDefined(args) then
        return nil
    end

    for i, value in ipairs(args) do
        args[i] = "[[" .. value .. "]]"
    end

    return table.concat(args, ", ")
end

function poucharg(arg)
    if not isDefined(arg) then
        return nil
    end

    local item = recipe_lookup(arg)
    if item == nil then
        return nil
    end

    return item
end

function pouchdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return plink(arg.link, { txt = arg.display })
end

function pouchcharmarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local charm = arg.materials.charm
    if charm == nil then
        return nil
    end

    return charm
end

function pouchcharmdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return format_material_qty(arg)
end

function pouchsharddisp(arg)
    if not isDefined(arg) then
        return nil
    end

    local shard = arg.materials.shard
    if shard == nil then
        return nil
    end

    return lang:formatNum(shard)
end

function pouchtertiarydisp(arg)
    if not isDefined(arg) then
        return nil
    end

    local tertiary = arg.materials.tertiary
    if tertiary == nil or #tertiary == 0 then
        return nil
    elseif #tertiary == 1 then
        return format_material_qty(tertiary[1])
    end

    local txt = '<div class="plainlist">\n'
    local links = {}
    for _, value in ipairs(tertiary) do
        table.insert(links, "* " .. format_material_qty(value))
    end

    return txt .. table.concat(links, "\n") .. "</div>"
end

function pouchbucket(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg.link
end

function scrollarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local item = item_lookup(arg)
    if item == nil then
        return nil
    end

    return { link = item.link, display = item.display }
end

function scrolldisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return plink(arg.link, { txt = arg.display })
end

function scrollbucket(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg.link
end

function levelarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local level = positive_number(arg)
    var.vardefine('summoning_level', level)
    return level
end

function leveldisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return skillpic('Summoning', arg, true)
end

function combatmodearg(arg)
    if not isDefined(arg) then
        return nil
    end

    local mode = string.lower(arg)

    if mode == 'passive' then
        return 'passive'
    elseif mode == 'cannot fight' or mode == 'cannot' or
        mode == 'n/a' or mode == 'no' or mode == 'none' then
        return 'cannot fight'
    elseif mode == 'aggressive' then
        return 'aggressive'
    else
        return nil
    end
end

function combatmodedisp(element)
    if element == 'passive' then
        return 'Passive'
    elseif element == 'cannot fight' then
        return 'Cannot fight'
    elseif element == 'aggressive' then
        return 'Aggressive'
    else
        return nil
    end
end

function specialarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local spec = string.lower(arg)

    if spec == 'n/a' or spec == 'no' or spec == 'none' then
        return 'none'
    end

    return arg
end

function specialpointarg(arg)
    if not isDefined(arg) then
        return nil
    end

    return positive_number(arg)
end

function specialpointdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg .. ' [[Special move#Points|special move points]]' ..
        '<br>' .. math.floor(arg * 0.8) .. ' points (with [[spirit cape]])'
end

function slotarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local lcarg = string.lower(arg)
    if lcarg == "no" or lcarg == "none" then
        return nil
    end

    return positive_number(arg)
end

function slottitledisp(slot, tag)
    if not isDefined(slot) then
        return nil
    end

    if not isDefined(tag) then
        return 'Slot'
    end

    for _, value in ipairs(tag) do
        if value == 'Beast of Burden' then
            return '[[Beasts of Burden|BoB]] slot'
        elseif value == 'Forager' then
            return 'Forager slot'
        end
    end

    return 'Slot'
end

function summonpointarg(arg)
    if not isDefined(arg) then
        return nil
    end

    return positive_number(arg)
end

function summonpointdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    return arg .. ' [[summoning points]]'
end

function autofirearg(arg)
    if not isDefined(arg) then
        return nil
    end

    local mode = string.lower(arg)

    if mode == 'familiar attacks' or mode == 'familiar attack' or
        mode == 'attacks' or mode == 'attack' then
        return 'familiar attacks'
    elseif mode == 'seconds' or mode == 'second' or
        mode == 'ticks' or mode == 'tick' then
        return 'seconds'
    elseif mode == 'n/a' or mode == 'no' or mode == 'none' then
        return 'none'
    else
        return nil
    end
end

function autofiredisp(arg)
    if arg == 'familiar attacks' then
        return 'Familiar attacks'
    elseif arg == 'seconds' then
        return 'Seconds'
    elseif arg == 'none' then
        return 'None'
    else
        return nil
    end
end

function specialcooldownarg(arg)
    if not isDefined(arg) then
        return nil
    end

    return positive_integer(arg)
end

function specialcooldowndisp(arg)
    if not isDefined(arg) then
        return nil
    end

    if arg == 0 then
        return "None"
    else
        return string.format('[[File:Ability timer.png|20px]] %s %s (%ss)', lang:formatNum(arg), arg == 1 and 'tick' or 'ticks', lang:formatNum(arg * 0.6))
    end
end

function durationarg(arg)
    if not isDefined(arg) then
        return nil
    end

    return positive_integer(arg)
end

function durationdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    -- For safe only
    if arg == 0 then
        return "N/A"
    else
        return string.format('%s minutes', lang:formatNum(arg))
    end
end

function iddisp(id)
    if isDefined(id) then
        if id:lower() ~= 'no' and id:lower() ~= 'none' then
            local r = string.gsub(id, ', *', ', ')
            return r
        elseif id:lower() == 'no' or id:lower() == 'none' then
            return 'None'
        end
    end
    return nil
end

function idbucket(id)
    if isDefined(id) and id:lower() ~= 'no' and id:lower() ~= 'none' then
        local r = string.gsub(id, ', *', infobox.splitpoint)
        return r
    end
    return nil
end

function make_chisel_links(id)
    local link1 = 'https://chisel.weirdgloop.org/structs_rs3/'
    if isDefined(id) then
        link1 = link1 .. "index.html?type=dbrows&id=" .. id
        return string.format('[%s Dbrow%s]', link1, id)
    else
        return nil
    end
end

-- bucket JSON
local function to_json_value(value, default)
    if isDefined(value) then
        return value
    else
        return default
    end
end

function bucketarg(name, level, summon_point, duration, basic, special, special_name, special_point, special_cd,
                   autofire, combat_mode, slot, summon_xp, cast_xp, typ, speciality, skill, pouch, scroll, id)
    local toJSON = {
        name = to_json_value(name),
        level = to_json_value(level),
        summoning_cost = to_json_value(summon_point),
        duration = to_json_value(duration),
        basic = to_json_value(basic),
        special = to_json_value(special),
        special_name = to_json_value(special_name),
        special_cost = to_json_value(special_point),
        special_cd = to_json_value(special_cd),
        autofire = to_json_value(autofire),
        combat_mode = to_json_value(combat_mode),
        slot = to_json_value(slot),
        summon_xp = to_json_value(summon_xp),
        cast_xp = to_json_value(cast_xp),
        type = to_json_value(typ),
        speciality = to_json_value(speciality),
        skill = to_json_value(skill),
        pouch = to_json_value(pouch.link),
        scroll = to_json_value(scroll.link),
        id = to_json_value(id),
    }

    return mw.text.killMarkers(mw.text.jsonEncode(toJSON))
end

local function find_pattern(val, pattern)
    return isDefined(val) and string.find(string.lower(tostring(val) or ''), pattern)
end

local function find_pattern_raw(val, pattern)
    if type(val) == "table" then
        for _, x in ipairs(val) do
            if find_pattern(x, pattern) then
                return true
            end
        end
    else
        return find_pattern(val, pattern)
    end
end

local function grep_args(arg, pattern, key)
    if not arg then
        return false
    end

    local val = arg.d
    if key ~= nil then
        val = val[key]
    end
    if find_pattern_raw(val, pattern) then
        return true
    end

    if arg.switches then
        for _, x in ipairs(arg.switches) do
            if key ~= nil then
                x = x[key]
            end
            if find_pattern_raw(x, pattern) then
                return true
            end
        end
    end

    return false
end

function addcategories(args, catargs)
    local ret = { 'Familiars' }

    local cat_map = {
        -- Added if the parameter has content
        defined = {},
        -- Added if the parameter has no content
        notdefined = {
            id = 'Familiars missing id',
            duration = 'Familiars missing duration',
            type = 'Familiars missing type',
            level = 'Familiars missing level',
            experience = 'Familiars missing experience',
            summon_point = 'Familiars missing summoning points',
            basic = 'Familiars missing abilities',
        },
        -- Parameters that have text
        -- map a category to a value
        grep = {
            type = {
                ['standard'] = 'Standard familiars',
                ['ancient'] = 'Ancient familiars',
                ['stealing creation'] = 'Stealing Creation familiars',
                ['daemonheim'] = 'Dungeoneering familiars',
            },
            speciality = {
                ['combat'] = 'Combat familiars',
                ['beasts of burden'] = 'Beasts of Burden',
                ['defensive'] = 'Defensive familiars',
                ['forager'] = 'Familiars that are foragers',
                ['skill booster'] = 'Familiars that are skill boosters',
                ['teleportation'] = 'Familiars that provide teleportation',
                ['remote view'] = 'Familiars that provide remote view',
            },
            pouch_charm = {
                ['gold charm'] = 'Familiars that require gold charm',
                ['green charm'] = 'Familiars that require green charm',
                ['crimson charm'] = 'Familiars that require crimson charm',
                ['blue charm'] = 'Familiars that require blue charm',
                ['elder charm'] = 'Familiars that require elder charm',
            },
            skill = {
                agility = 'Familiars focusing on Agility',
                archaeology = 'Familiars focusing on Archaeology',
                attack = 'Familiars focusing on Attack',
                constitution = 'Familiars focusing on Constitution',
                construction = 'Familiars focusing on Construction',
                cooking = 'Familiars focusing on Cooking',
                crafting = 'Familiars focusing on Crafting',
                defence = 'Familiars focusing on Defence',
                divination = 'Familiars focusing on Divination',
                dungeoneering = 'Familiars focusing on Dungeoneering',
                farming = 'Familiars focusing on Farming',
                firemaking = 'Familiars focusing on Firemaking',
                fishing = 'Familiars focusing on Fishing',
                fletching = 'Familiars focusing on Fletching',
                herblore = 'Familiars focusing on Herblore',
                hunter = 'Familiars focusing on Hunter',
                invention = 'Familiars focusing on Invention',
                magic = 'Familiars focusing on Magic',
                mining = 'Familiars focusing on Mining',
                necromancy = 'Familiars focusing on Necromancy',
                prayer = 'Familiars focusing on Prayer',
                ranged = 'Familiars focusing on Ranged',
                runecrafting = 'Familiars focusing on Runecrafting',
                slayer = 'Familiars focusing on Slayer',
                smithing = 'Familiars focusing on Smithing',
                strength = 'Familiars focusing on Strength',
                summoning = 'Familiars focusing on Summoning',
                thieving = 'Familiars focusing on Thieving',
                woodcutting = 'Familiars focusing on Woodcutting',
            },
        },
        grep_key = {
            pouch_charm = 'link',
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

    -- searches
    for n, v in pairs(cat_map.grep) do
        local key = cat_map.grep_key[n]
        for m, w in pairs(v) do
            if grep_args(args[n], m, key) then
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