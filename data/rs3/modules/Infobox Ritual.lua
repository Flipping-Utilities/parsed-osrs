-- <nowiki>
local p = {}

-- local data = mw.loadData('Module:Infobox Ritual/data')

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local skillclickpic = require('Module:Skill clickpic')._main
local qty = require('Module:Quantity box')._main
local editbutton = require('Module:Edit button')
local edit = editbutton("'''?''' (edit)")

local max_iter = 6

local isDefined = infobox.isDefined

local ritual_types = {
    ["misc"] = { name = "Miscellaneous", },    -- 0
    ["communion"] = { name = "Communion", },   -- 1
    ["ensoul"] = { name = "Ensoul", },         -- 2
    ["essence"] = { name = "Essence", },       -- 3
    ["necroplasm"] = { name = "Necroplasm", }, -- 4
    ["ectoplasm"] = { name = "Ectoplasm", },   -- 5
}

local glyph_types = {
    ["Change I"] = { name = "Change I" },
    ["Change II"] = { name = "Change II" },
    ["Change III"] = { name = "Change III" },
    ["Commune I"] = { name = "Commune I" },
    ["Commune II"] = { name = "Commune II" },
    ["Commune III"] = { name = "Commune III" },
    ["Elemental I"] = { name = "Elemental I" },
    ["Elemental II"] = { name = "Elemental II" },
    ["Elemental III"] = { name = "Elemental III" },
    ["Reagent I"] = { name = "Reagent I" },
    ["Reagent II"] = { name = "Reagent II" },
    ["Reagent III"] = { name = "Reagent III" },
    ["Attraction I"] = { name = "Attraction I" },
    ["Attraction II"] = { name = "Attraction II" },
    ["Attraction III"] = { name = "Attraction III" },
    ["Multiply I"] = { name = "Multiply I" },
    ["Multiply II"] = { name = "Multiply II" },
    ["Multiply III"] = { name = "Multiply III" },
    ["Protection I"] = { name = "Protection I" },
    ["Protection II"] = { name = "Protection II" },
    ["Protection III"] = { name = "Protection III" },
    ["Speed I"] = { name = "Speed I" },
    ["Speed II"] = { name = "Speed II" },
    ["Speed III"] = { name = "Speed III" },
}

local ectoplasm_types = { 3, 7, 15 }

local light_types = { 4, 6, 10 }

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'release', func = 'release' },
        { name = 'removal', func = 'removal' },
        { name = 'members', func = membersarg },
        { name = 'level', func = to_number },
        { name = 'tier', func = to_number },
        { name = 'sites', func = sitesarg },
        { name = 'sitesdisp', func = { name = sitesdisp, params = { 'sites' }, flag = 'd' } },
        { name = 'type', func = { name = typearg, params = { 'type' }, flag = 'd' }, dupes = true },
        { name = 'typedisp', func = { name = typedisp, params = { 'type' }, flag = 'd' } },
        { name = 'exp', func = to_number },
        { name = 'expdisp', func = { name = expdisp, params = { 'exp' }, flag = 'd' } },
        { name = 'quest', func = 'has_content' },
        { name = 'ticks', func = to_number },
        { name = 'ticksdisp', func = { name = ticksdisp, params = { 'ticks' }, flag = 'd' } },
        { name = 'progress', func = { name = progressdisp, params = { 'ticks' }, flag = 'd' } },
        { name = 'light', func = { name = lightdisp, params = { 'tier' }, flag = 'd' } },
        { name = 'ectoplasm', func = { name = ectoplasmdisp, params = { 'tier' }, flag = 'd' } },
        { name = 'id', func = { name = iddisp, params = { 'id' }, flag = 'p' } },
        { name = 'structlink', func = { name = structlink, params = { 'id' } } },
    }

    local glyph_params = {}
    for i = 1, max_iter do
        local glyph_i = 'glyph' .. tostring(i)

        -- Glyphs
        ret:defineParams {
            { name = glyph_i, func = glypharg },
            { name = glyph_i .. 'qty', func = to_number },

            { name = glyph_i .. 'item', func = {
                name = pack_glyph_item,
                params = {
                    glyph_i,
                    glyph_i .. 'qty',
                },
                flag = 'd'
            } },
        }
        table.insert(glyph_params, glyph_i .. 'item')
    end

    ret:defineParams {
        { name = 'glyphs', func = {
            name = to_list,
            params = glyph_params,
            flag = 'd'
        } },
    }

    ret:setMaxButtons(4)
    ret:create()
    ret:cleanParams()
    ret:customButtonPlacement(true)

    ret:defineLinks()

    ret:defineName('Infobox Ritual')
    ret:addClass('infobox-ritual')

    ret:addButtonsCaption()

    -- PARAMETER: name
    ret:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
    }

    ret:pad(20)

    -- PARAMETER: release
    -- (update included automatically by infobox)
    ret:addRow {
        { tag = 'th', content = 'Release', colspan = '8' },
        { tag = 'argd', content = 'release', colspan = '12' }
    }

    -- PARAMETER: removal
    if ret:paramDefined('removal') then
        ret:addRow {
            { tag = 'th', content = 'Removal', colspan = '8' },
            { tag = 'argd', content = 'removal', colspan = '12' }
        }
    end

    -- PARAMETER: members
    ret:addRow {
        { tag = 'th', content = '[[Members]]', colspan = '8' },
        { tag = 'argd', content = 'members', colspan = '12' }
    }

    -- PARAMETER: level
    ret:addRow {
        { tag = 'th', content = skillclickpic('Necromancy') .. ' Level', colspan = '8' },
        { tag = 'argd', content = 'level', colspan = '12' }
    }

    -- PARAMETER: type
    ret:addRow {
        { tag = 'th', content = 'Type', colspan = '8' },
        { tag = 'argd', content = 'typedisp', colspan = '12' }
    }

    -- PARAMETER: site
    ret:addRow {
        { tag = 'th', content = 'Ritual sites', colspan = '8' },
        { tag = 'argd', content = 'sitesdisp', colspan = '12' }
    }

    -- PARAMETER: tier
    ret:addRow {
        { tag = 'th', content = '[[Rituals#Tiers|Ritual site tier]]', colspan = '8' },
        { tag = 'argd', content = 'tier', colspan = '12' }
    }

    -- PARAMETER: quest
    if ret:paramDefined('quest') then
        ret:addRow {
            { tag = 'th', content = '[[Quests|Quest]]', colspan = '8' },
            { tag = 'argd', content = 'quest', colspan = '12' }
        }
    end

    -- PARAMETER: ticks
    ret:addRow {
        { tag = 'th', content = '[[Ticks]]', colspan = '8' },
        { tag = 'argd', content = 'ticksdisp', colspan = '12' }
    }

    if ret:paramDefined('ticks') then
        ret:addRow {
            { tag = 'th', content = 'Progress', colspan = '8' },
            { tag = 'argd', content = 'progress', colspan = '12' }
        }
    end

    -- PARAMETER: light
    if ret:paramDefined('tier') then
        ret:addRow {
            { tag = 'th', content = '[[Light source spot|Light sources]]', colspan = '8' },
            { tag = 'argd', content = 'light', colspan = '12' }
        }
    end

    -- PARAMETER: glyphs
    local glyphs = param_or_nil(ret, 'glyphs')
    if glyphs then
        ret:addRow {
            { tag = 'th', content = 'Glyphs', colspan = '8' },
            { tag = 'td', content = glyphsdisp(glyphs), colspan = '12' },
        }
    end

    -- Base output
    ret:pad(20)
    ret:addRow {
        { tag = 'th', content = 'Base output', class = 'infobox-subheader', colspan = '20' },
    }
    ret:pad(20)

    -- PARAMETER: exp
    ret:addRow {
        { tag = 'th', content = 'Experience', colspan = '8' },
        { tag = 'argd', content = 'expdisp', colspan = '12' }
    }

    -- PARAMETER: ectoplasm
    if ret:paramDefined('tier') then
        ret:addRow {
            { tag = 'th', content = '[[Ectoplasm]]', colspan = '8' },
            { tag = 'argd', content = 'ectoplasm', colspan = '12' }
        }
    end

    ret:pad(20)

    -- Advanced data
    ret:addRow {
        { tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
        meta = { addClass = 'advanced-data' }
    }
    ret:pad(20, 'advanced-data')
    local has_id = ret:paramGrep('id', function(x) return string.lower(x or 'none') ~= 'none' end)
    if has_id then
        ret:addRow {
            { tag = 'th', content = 'DBrow ID', colspan = '8' },
            { tag = 'argd', content = 'id', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }

        ret:addRow {
            { tag = 'th', content = 'Links', colspan = '8' },
            { tag = 'argd', content = 'structlink', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }
    end
    ret:pad(20, 'advanced-data')

    ret:finish()
    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end
    return ret:tostring()
end

function to_number(arg, default)
    if not isDefined(arg) then
        return nil
    end

    return tonumber(arg) or default
end

function to_list(...)
    local list = {}
    for _, v in ipairs(arg) do
        if isDefined(v) then
            table.insert(list, v)
        end
    end

    if next(list) == nil then
        return nil
    else
        return list
    end
end

function param_or_nil(ret, key)
    local val = ret:param(key)
    return to_nil(val)
end

function to_nil(param)
    if isDefined(param) then
        return param
    else
        return nil
    end
end

local function plink(name, opts)
    local file = name .. '.png'
    local link = name
    local text = name
    if type(opts) == 'table' then
        if opts.txt then
            text = opts.txt
        end
        if opts.img then
            file = opts.img .. '.png'
        end
        if opts.link then
            link = opts.link
        end
    end
    if text ~= '' then
        text = string.format(' [[%s|%s]]', link, text)
    end
    return string.format('[[File:%s|link=%s|frameless|35px]]%s', file, link, text)
end

function expdisp(xp)
	if isDefined(xp) then
		return qty(xp)
	else
		return qty(0) .. edit
	end
end

function membersarg(arg)
    if not isDefined(arg) then
        return nil
    end

    if yesno(arg) then
        return 'Yes'
    else
        return 'No'
    end
end

function sitesarg(arg)
    if isDefined(arg) then
        return mw.text.split(arg, ",")
    else
        return nil
    end
end

function sitesdisp(sites)
    if not isDefined(sites) then
        return nil
    end

    local ret = {}
    for _, site in ipairs(sites) do
        if site ~= nil then
            local text = "[[" .. site .. " ritual site|" .. site .. "]]"
            table.insert(ret, text)
        end
    end
    return table.concat(ret, ', ')
end

function typearg(arg)
    arg = arg:lower()
    return ritual_types[arg]
end

function typedisp(type)
    return type.name
end

function ticksdisp(ticks)
    if not isDefined(ticks) then
        return nil
    end

    local secs = tonumber(ticks, 10) * 0.6
    return ticks .. ' (' .. secs .. 's) '
end

function progressdisp(ticks)
    if not isDefined(ticks) then
        return nil
    end

    return ticks / 2
end

function ectoplasmdisp(tier)
    if not isDefined(tier) then
        return nil
    end
    return ectoplasm_types[tier]
end

function lightdisp(tier)
    if not isDefined(tier) then
        return nil
    end
    return light_types[tier]
end

function glypharg(arg)
    if glyph_types[arg] then
        return arg
    else
        return nil
    end
end

function glyphsdisp(glyphs)
    local glyph_names = {}
    for _, glyph in ipairs(glyphs) do
        local type = glyph_types[glyph.name]
        table.insert(glyph_names, '*' .. glyph.qty .. ' &times; ' .. plink(type.name, type))
    end
    return table.concat(glyph_names, '\n')
end

function pack_glyph_item(name, qty)
    if not isDefined(name) or not isDefined(qty) then
        return nil
    end

    return {
        name = name,
        qty = to_nil(qty),
    }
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

function structlink(id)
    if tonumber(id) ~= nil then
        return string.format('[https://chisel.weirdgloop.org/structs_rs3/index.html?type=dbrows&id=%s Dbrow%s]', id, id)
    end
    return nil
end

-- Categories
function addcategories(args, catargs)
    local ret = {}
    table.insert(ret, 'Rituals')

    local cat_map = {
        -- Added if the parameter has no content
        notdefined = {
            release = 'Needs release date',
        },
    }

    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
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
-- </nowiki>