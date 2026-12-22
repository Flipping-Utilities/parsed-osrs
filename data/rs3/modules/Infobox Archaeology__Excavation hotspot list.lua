--[[ Philosophy of this module:
Archaeology hierarchy:

Digsites
have
Excavation sites
have
Excavation hotspots

Not all excavation sites belong to digsites, and not all excavation hotspots belong to excavation sites
Excavation hotspots can be artefact spots or material caches

Excavation sites are the bucket point of entry for digsite -> site relationships and requirements
Excavation hotspots (equivalently, material caches) are the bucket point of entry for specific hotspot data:
- Material(s)
- Level
- XP
- Location
]] --

local p = {}

require("strict")
require("Module:Mw.html extension")
local skillpic = require('Module:Skill clickpic')._main
local leagues = require('Module:LeagueRegion')

local function to_member_data(is_members_only)
    local mems_icons = {
        [false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
        [true] = "[[File:P2P icon.png|30px|center|link=Members|Members]]"
    }
    return is_members_only ~= nil and mems_icons[is_members_only] or 'Unknown'
end

local function to_link_or_nil(str)
    return str and "[[" .. str .. "]]" or nil
end

-- Is nil or none (to handle the template args people pass in)
local function is_none(value)
    return value == nil or (type(value) == "string" and value:lower():match("none"))
end

-- Linked list, lol
local function to_linked_list(tbl)
    local t = type(tbl) == "table" and tbl or { tbl }
    if #t == 0 or is_none(t[1]) then return nil end
    return "[[" .. table.concat(t, "]]<br>[[") .. "]]"
end

local function to_bulleted_drops(tbl)
    local t = type(tbl) == "table" and tbl or { tbl }
    if #t == 0 or is_none(t[1]) then return nil end
    local result = mw.html.create('ul')
    for _, drop in ipairs(t) do
        result:tag('li')
            :tag('span')
            :addClass('pic-link inventory-image')
        -- I'm pretty sure this is just one of the plink family
            :wikitext(('[[File:%s.png|link=%s|alt=%s.png: RS3 Inventory image of %s]]'):format(
                drop:gsub(':', '-'), drop, drop, drop))
            :done()
            :wikitext(to_link_or_nil(drop))
            :done()
    end
    return tostring(result)
end

-- Build the common query but don't run it yet, since there's an optional where clause
local function get_data()
    return bucket('infobox_excavation_hotspot')
        .join('infobox_scenery', 'infobox_scenery.page_name', 'infobox_excavation_hotspot.page_name')
        .select(
            'page_name',
            'hotspots',
            'excavationsite',
            'dig_site',
            'level',
            'experience',
            'artefacts',
            'materials',
            'infobox_scenery.is_members_only',
            'league_region'
        )
        .where('Category:Excavation hotspots')
end

local function parse_data(row)
    return {
        hotspot = to_link_or_nil(row.page_name),
        count = row.hotspots and mw.text.split(row.hotspots[1], ";")[1] or 1,
        excavationsite = to_linked_list(row.excavationsite),
        digsite = to_linked_list(row.dig_site),
        level = skillpic("Archaeology", row.level),
        xp = row.experience,
        is_members_only = to_member_data(row['infobox_scenery.is_members_only']),
        artefacts = to_bulleted_drops(row.artefacts),
        materials = to_bulleted_drops(row.materials),
        league_region = row.league_region
    }
end

local function build_table(t, parsed_hotspots, variant)
    for _, hotspot in ipairs(parsed_hotspots) do
        local row = t:tr()
            :td(hotspot.level)
            :td(hotspot.hotspot)
            :td { hotspot.count, attr = { "align", "center" } }

        if variant == "all" or variant == "dig site" then
            if hotspot.excavationsite then
                row:td(hotspot.excavationsite)
            else
                row:na()
            end
        end

        if variant == "all" then
            if hotspot.digsite then
                row:td(hotspot.digsite)
            else
                row:na()
            end
        end

        row:td { hotspot.xp, attr = { "align", "center" } }

        if hotspot.artefacts then
            row:td(hotspot.artefacts):attr("align", "left")
        else
            row:na()
        end

        if hotspot.materials then
            row:td(hotspot.materials):attr("align", "left")
        else
            row:na()
        end

        row:td(hotspot.is_members_only)
        
        row:td{wikitext=hotspot.league_region, class="leagues-global-flag"}
    end
    return t:allDone()
end

local function initialize_output_table(header_table)
    local tbl = mw.html.create("table")
    local class_string = "wikitable sortable lighttable sticky-header"

    tbl:addClass(class_string)

    for _, header in ipairs(header_table) do
        tbl:th(header)
    end

    -- Leagues support
    tbl:th{wikitext='[[' .. leagues.DEFAULT_LEAGUE .. '|League region]]', class="leagues-global-flag", css = {['text-align'] = 'left', ['vertical-align'] = 'middle' }}

    return tbl
end

local function level_sort(a, b)
    return (tonumber(a.level) or 0) < (tonumber(b.level) or 0)
end

local function run_hotspot_query(where_tbl)
    local query = get_data()
    if where_tbl then query.where(where_tbl[1], where_tbl[2]) end -- i'm sure you could just pass the table
    local data = query.run()
    table.sort(data, level_sort)
    local parsed = {}
    for idx, row in ipairs(data) do
        parsed[idx] = parse_data(row)
    end
    return parsed
end

-- [[Template:Excavation hotspots table]]
function p.list_excavation_hotspots_at_an_excavation_site(frame)
    local args = frame:getParent().args

    local site = mw.title.getCurrentTitle().text
    local parsed_data = run_hotspot_query({ "excavationsite", site })

    local header = {
        "Level",
        "Excavation hotspot",
        "Instances",
        "XP per material",
        "[[Artefacts]]",
        "[[Materials (Archaeology)|Materials]]",
        "Members",
    }
    local table_header = initialize_output_table(header)

    local built_table = build_table(table_header, parsed_data, "site")

    if args[1] then
        built_table:wikitext('[[Category:Pages with deprecated parameters]]')
    end

    return tostring(built_table)
end

-- [[Template:ExcavationHotspotList]]
function p.list_excavation_hotspots_at_a_digsite(frame)
    local args = frame:getParent().args

    local digsite = mw.title.getCurrentTitle().text
    local parsed_data = run_hotspot_query({ "dig_site", digsite })

    local header = {
        "Level",
        "Excavation hotspot",
        "Instances",
        "Excavation site",
        "XP per material",
        "[[Artefacts]]",
        "[[Materials (Archaeology)|Materials]]",
        "Members",
    }
    local table_header = initialize_output_table(header)

    local built_table = build_table(table_header, parsed_data, "dig site")

    if args[1] then
        built_table:wikitext('[[Category:Pages with deprecated parameters]]')
    end

    return tostring(built_table)
end

-- [[Template:ExcavationHotspotList/All]]
function p.list_all_excavation_hotspots(frame)
    local args = frame:getParent().args

    local parsed_data = run_hotspot_query()

    local header = {
        "Level",
        "Excavation hotspot",
        "Instances",
        "Excavation site",
        "Dig site",
        "XP per material",
        "[[Artefacts]]",
        "[[Materials (Archaeology)|Materials]]",
        "Members",
    }
    local table_header = initialize_output_table(header)

    local built_table = build_table(table_header, parsed_data, "all")

    if args[1] then
        built_table:wikitext('[[Category:Pages with deprecated parameters]]')
    end

    return tostring(built_table)
end

return p