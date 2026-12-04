local p = {}

local arr = require('Module:Array')
local yesno = require('Module:Yesno')
local cleanimg = require('Module:Clean image').clean
require("Module:Mw.html extension")

local mems_icons = {
    [false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
    [true] = "[[File:P2P icon.png|30px|center|link=Members|Members]]",
}

local level_sort = function(a, b) return (tonumber(a.level) or 0) < (tonumber(b.level) or 0) end
local name_sort = function(a, b) return a.name < b.name end

local function get_spells(spell_cats, spellbook, spell_type, daemonheim)
    local b = bucket('infobox_spell')
        .select(
            'page_name',
            'spellbook',
            'type',
            'json',
            'is_members_only',
            'Category:Enchant Crossbow Bolt',
            'Category:Senntisten spells',
            'Category:Seren spells'
        )
        .where(bucket.Not { 'Category:Removed spells' })
        .where(bucket.Not { 'Category:Future content' })
        .where(bucket.Not { 'Category:Pages using information from game APIs or cache' })
        .where(bucket.Not { 'Category:Catalyst League' })
        .where(bucket.Not { 'Category:Equilibrium League' })

    if spellbook then
        b.where('spellbook', spellbook)
    end

    if spell_type then
        b.where('type', spell_type)
    end

    local or_cats = {}
    for _, cat in pairs(spell_cats) do
        table.insert(or_cats, { 'Category:' .. cat })
    end
    -- The unpack function takes each member of a table and passes them as arguments
    -- equivalent to: or_cats[1], or_cats[2], or_cats[3] etc
    b.where(bucket.Or(unpack(or_cats)))

    local bucket_data = b.run()

    --
    -- MUDSCAPE !!!!!!!
    -- The runes being (mostly) empty is EXPECTED on the dev wiki
    -- The magic infobox format changed and I didn't bother to update all the spell pages on dev.
    -- Air wave is updated for testing
    --

    local spells = {}
    for _, entry in pairs(bucket_data) do
        local spell_data = mw.text.jsonDecode(entry["json"])

        local exp = spell_data["exp"]
        local exp_daemonheim = spell_data["exp_daemonheim"]
        if daemonheim and exp_daemonheim ~= nil then
            exp = exp_daemonheim
        end

        table.insert(spells, {
            page = entry["page_name"],
            name = spell_data["name"],
            image = spell_data["image"],
            runes = spell_data["runes"],
            type = spell_data["type"],
            level = spell_data["level"],
            members = entry["is_members_only"],
            spellbook = spell_data["spellbook"],
            description = spell_data["description"],
            exp = exp,
            damage = spell_data["damage"],
            boltenchant = entry["Category:Enchant Crossbow Bolt"],
            senntisten = entry["Category:Senntisten spells"],
            seren = entry["Category:Seren spells"],
        })
    end
    return spells
end

local function format_name(spell)
    if spell.boltenchant then
        return string.format("[[%s|%s]]", spell.page, spell.page)
    else
        return string.format("[[%s|%s]]", spell.page, spell.name)
    end
end

local function format_image(image)
    return cleanimg { file = image, width = 30, height = 30 }
end

local function suffixWithDungeoneering(str)
    local suffix = " (Dungeoneering)"
    local sub = string.sub(str, - #suffix)
    if sub == suffix then
        return str
    else
        return str .. suffix
    end
end

local function format_cost(runes, daemonheim)
    if not runes then
        return 'None'
    end

    local rune_pics = '<span style="white-space:nowrap">'
    for _, rune in ipairs(runes) do
        local name = daemonheim and suffixWithDungeoneering(rune.name) or rune.name
        rune_pics = rune_pics .. string.format('<sup>%d</sup>[[File:%s.png|20px|%s|link=%s]]', rune.qty, name, name, name)
    end
    return rune_pics .. '</span>'
end

local function format_spellbook(spellbook)
    if spellbook == 'standard' then
        return '[[Standard spells|Standard]]'
    elseif spellbook == 'lunar' then
        return '[[Lunar spells|Lunar]]'
    elseif spellbook == 'ancient' then
        return '[[Ancient Magicks|Ancient]]'
    elseif spellbook == 'daemonheim' then
        return '[[Dungeoneering/Magic|Daemonheim]]'
    elseif spellbook == 'all' then
        return 'All'
    elseif spellbook == 'necromancy' then
        return '[[Incantations|Necromancy Incantations]]'
    elseif spellbook == nil then
        return { text = "N/A", css = 'text-align:center', class = 'table-na nohighlight' }
    else
        return 'Unknown'
    end
end

local function format_spelltype(type)
    if type == 'combat' then
        return '[[Combat spells|Combat]]'
    elseif type == 'teleport' then
        return '[[Teleport spells|Teleport]]'
    elseif type == 'skilling' then
        return '[[Skilling spells|Skilling]]'
    elseif type == 'lodestone' then
        return '[[Lodestone Network|Lodestone teleport]]'
    elseif type == 'misc' then
        return 'Miscellaneous'
    else
        return nil
    end
end

local function build_table(spells, version, daemonheim)
    local t = mw.html.create('table')
    if version == "simple" then
        t:addClass('wikitable sortable align-center-1 align-left-3 align-center-4')
        t:tr()
            :th { "Spell", attr = { colspan = 2 } }
            :th { "Description", css = { ['width'] = '350px' } }
            :th("Members")
    elseif version == "show details" then
        t:addClass('wikitable sortable align-center-1 align-left-3 align-center-4 align-left-5 align-left-6 align-center-7')
        t:tr()
            :th { "Spell", attr = { colspan = 2 } }
            :th("Level")
            :th("Runes")
            :th("Experience")
            :th { "Description", css = { ['width'] = '350px' } }
            :th("Members")
    elseif version == "show details and damage" then
        t:addClass('wikitable sortable align-center-1 align-left-3 align-center-4 align-left-5 align-left-6 align-left-7 align-left-8 align-left-9 align-center-10')
        t:tr()
            :th { "Spell", attr = { colspan = 2 } }
            :th("Level")
            :th("Runes")
            :th("Experience")
            :th("Damage")
            :th { "Description", css = { ['width'] = '350px' } }
            :th("Members")
    else
        t:addClass('wikitable sortable align-center-1 align-left-3 align-center-4 align-left-5 align-left-6 align-left-7 align-left-8 align-left-9 align-center-10')
        t:tr()
            :th { "Spell", attr = { colspan = 2 } }
            :th("Level")
            :th("Runes")
            :th("Experience")
            :th("Damage")
            :th("Type")
            :th("Spellbook")
            :th { "Description", css = { ['width'] = '350px' } }
            :th("Members")
    end

    for _, spell in ipairs(spells) do
        local members = yesno(spell.members, nil)
        if version == "simple" then
            t:tr()
                :td(format_image(spell.image))
                :td(format_name(spell))
                :td(spell.description)
                :td(members ~= nil and mems_icons[members] or 'Unknown')
        elseif version == "show details" then
            t:tr()
                :td(format_image(spell.image))
                :td(format_name(spell))
                :td(spell.level)
                :td(format_cost(spell.runes, daemonheim))
                :td(spell.exp)
                :td(spell.description)
                :td(members ~= nil and mems_icons[members] or 'Unknown')
        elseif version == "show details and damage" then
            t:tr()
                :td(format_image(spell.image))
                :td(format_name(spell))
                :td(spell.level)
                :td(format_cost(spell.runes, daemonheim))
                :td(spell.exp)
                :IF(spell.damage)
                :td(spell.damage)
                :ELSE()
                :na()
                :END()
                :td(spell.description)
                :td(members ~= nil and mems_icons[members] or 'Unknown')
        else
            t:tr()
                :td(format_image(spell.image))
                :td(format_name(spell))
                :td(spell.level)
                :td(format_cost(spell.runes, daemonheim))
                :td(spell.exp)
                :IF(spell.damage)
                :td(spell.damage)
                :ELSE()
                :na()
                :END()
                :td(format_spelltype(spell.type))
                :td(format_spellbook(spell.spellbook))
                :td(spell.description)
                :td(members ~= nil and mems_icons[members] or 'Unknown')
        end
    end
    return t:allDone()
end

function p.main(frame)
    local args = frame:getParent().args
    local spell_cats = { args[1] }
    local spell_type = (args.type and args.type:lower()) or nil
    local version = args.version
    local spellbook = (args.spellbook and args.spellbook:lower()) or nil
    local daemonheim = (args.daemonheim or ''):lower() == 'yes'
    local spells = get_spells(spell_cats, spellbook, spell_type, daemonheim)
    table.sort(spells, level_sort)
    return build_table(spells, version, daemonheim)
end

function p.all_table(frame)
    local spell_cats = { 'Ancient magicks', 'Lunar spells', 'Standard spells', 'Dungeoneering spells', 'Incantations', 'Enchant Crossbow Bolt' }
    local spells = get_spells(spell_cats, nil, nil, nil)
    table.sort(spells, level_sort)
    return build_table(spells)
end

function p.lodestone_table(frame)
    local spell_cats = { "Lodestone teleport spells" }
    local spells = get_spells(spell_cats, 'all', 'lodestone', nil)
    table.sort(spells, name_sort)
    return build_table(spells, "simple")
end

function p.ancient_combat_table(frame)
    local spell_cats = { "Ancient magicks" }
    local version = "show details and damage"
    local spells = get_spells(spell_cats, 'ancient', 'combat', nil)
    spells = arr.filter(spells, function(spell) return spell.senntisten ~= true and spell.seren ~= true end)
    table.sort(spells, level_sort)
    return build_table(spells, version)
end

return p