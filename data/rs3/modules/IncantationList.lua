local p = {}

local yesno = require('Module:Yesno')
local cleanimg = require('Module:Clean image').clean
require("Module:Mw.html extension")

local mems_icons = {
    [false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
    [true] = "[[File:P2P icon.png|30px|center|link=Members|Members]]"
}

local level_sort = function(a, b) return (tonumber(a.level) or 0) < (tonumber(b.level) or 0) end
local name_sort = function(a, b) return a.name < b.name end

function endswith(str, suffix)
    return str:sub(- #suffix) == suffix
end

local function get_spells(daemonheim)
    local b = bucket('infobox_incantation')
        .select(
            'page_name',
            'json',
            'is_members_only'
        )
        .where(bucket.Not({ 'Category:Future content' }))
        .where(bucket.Not({ 'Category:Pages using information from game APIs or cache' }))

    local bucket_data = b.run()

    local spells = {}
    for _, entry in pairs(bucket_data) do
        local spell_data = mw.text.jsonDecode(entry["json"])
        local spell_name = spell_data["name"]

        if not daemonheim or not endswith(spell_name, "Teleport") then
            table.insert(spells, {
                page = entry["page_name"],
                name = spell_name,
                image = spell_data["image"],
                runes = spell_data["runes"],
                level = spell_data["level"],
                members = entry["is_members_only"],
                description = spell_data["description"],
                exp = spell_data["exp"],
            })
        end
    end
    return spells
end

local function format_name(spell)
    return string.format("[[%s|%s]]", spell.page, spell.name)
end

local function format_image(image)
    return cleanimg { file = image, width = 30, height = 30 }
end

local function suffixWithDungeoneering(str)
    local suffix = " (Dungeoneering)"
    if endswith(str, suffix) then
        return str
    else
        return str .. suffix
    end
end

local function format_cost(runes, daemonheim)
    if not runes then
        return ''
    end

    local rune_pics = '<span style="white-space:nowrap">'
    for _, rune in ipairs(runes) do
        local name = daemonheim and suffixWithDungeoneering(rune.name) or rune.name
        rune_pics = rune_pics .. string.format('<sup>%d</sup>[[File:%s.png|20px|%s|link=%s]]', rune.qty, name, name, name)
    end
    return rune_pics .. '</span>'
end

local function build_table(spells, daemonheim)
    local t = mw.html.create('table')
    t:addClass('wikitable sortable align-center-1 align-left-3 align-center-4 align-left-5 align-left-6 align-center-7')
    t:tr()
        :th { "Spell", attr = { colspan = 2 } }
        :th("Level")
        :th("Runes")
        :th("Experience")
        :th { "Description", css = { ['width'] = '350px' } }
        :th("Members")

    for _, spell in ipairs(spells) do
        local members = yesno(spell.members, nil)
        t:tr()
            :td(format_image(spell.image))
            :td(format_name(spell))
            :td(spell.level)
            :td(format_cost(spell.runes, daemonheim))
            :td(spell.exp)
            :td(spell.description)
            :td(members ~= nil and mems_icons[members] or 'Unknown')
    end
    return t:allDone()
end

function p.main(frame)
    local args = frame:getParent().args
    local daemonheim = (args.daemonheim or ''):lower() == 'yes'

    local spells = get_spells(daemonheim)
    table.sort(spells, level_sort)
    return build_table(spells, daemonheim)
end

return p