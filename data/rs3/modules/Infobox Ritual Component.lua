-- <nowiki>
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')

local isDefined = infobox.isDefined

local component_types = {
    ["foundational"] = { name = "Foundational glyph", durability = 6, category = "Glyphs" },
    ["alteration"] = { name = "Alteration glyph", durability = 3, category = "Glyphs" },
    ["light"] = { name = "Light source", durability = 6, category = nil },
}

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'type', func = { name = typearg, params = { 'type' }, flag = 'd' }, dupes = true },
        { name = 'typedisp', func = { name = typedisp, params = { 'type' }, flag = 'd' } },
        { name = 'tier', func = to_number },
        { name = 'durability', func = { name = durabilityarg, params = { 'type', 'tier' }, flag = 'd' } },
        { name = 'bucketarg', func = { name = bucketarg, params = {
            'type', 'tier', 'durability'
        }, flag = 'd' } }
    }

    ret:useBucket('ritual_component', {
        bucketarg = 'json',
    })

    ret:setMaxButtons(4)
    ret:create()
    ret:cleanParams()
    ret:customButtonPlacement(true)

    ret:defineLinks({ hide = true })

    ret:defineName('Infobox Ritual Component')
    ret:addClass('infobox-ritual-component left-info')

    ret:addButtonsCaption()

    -- PARAMETER: name
    ret:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
    }

    ret:pad(20)

    -- PARAMETER: type
    ret:addRow {
        { tag = 'th', content = 'Type', colspan = '8' },
        { tag = 'argd', content = 'typedisp', colspan = '12' }
    }

    -- PARAMETER: tier
    ret:addRow {
        { tag = 'th', content = 'Tier', colspan = '8' },
        { tag = 'argd', content = 'tier', colspan = '12' }
    }

    -- PARAMETER: durability
    if ret:paramDefined('type') and ret:paramDefined('tier') then
        ret:addRow {
            { tag = 'th', content = 'Durability', colspan = '8' },
            { tag = 'argd', content = 'durability', colspan = '12' }
        }
    end

    ret:pad(20)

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

function typearg(arg)
    arg = arg:lower()
    return component_types[arg]
end

function typedisp(typearg)
    return typearg.name
end

function durabilityarg(typearg, tier)
    if not isDefined(typearg) and not isDefined(tier) then
        return nil
    end

    return typearg.durability * tier
end

-- bucket JSON
function bucketarg(typearg, tier, durability)
    local toJSON = {
        type = typearg.name,
        tier = tier,
        durability = durability,
    }

    for k, v in pairs(toJSON) do
        if v == '' or not infobox.isDefined(v) then
            toJSON[k] = nil
        elseif type(v) == "string" then
            toJSON[k] = mw.text.unstrip(v)
        end
    end

    return mw.text.jsonEncode(toJSON)
end

-- Categories
function addcategories(args, catargs)
    local ret = {}

    if infobox.isDefined(args.type.d) then
        local componentCat = args.type.d.category
        if componentCat ~= nil then
        	table.insert(ret, componentCat)
        end
    end

    local cat_map = {
        -- Added if the parameter has no content
        notdefined = {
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