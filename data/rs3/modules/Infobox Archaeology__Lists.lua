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
local arr = require('Module:Array')
local yesno = require('Module:Yesno')
local skillpic = require('Module:Skill clickpic')._main
local plink = require('Module:Plink')._plink
local plinkp = require('Module:Plink')._plinkp
local materials_data = require("Module:SkillUtils/Data/Archaeology_Materials")
local to_pagename = materials_data.to_pagename
local common = require('Module:Infobox Archaeology/Common')
local mapLink = require('Module:Map/templates')._maptemp
local group_by = require('Module:Functools').list.group_by

local function to_member_data(parsed_member)
    local mems_icons = {
        [false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
        [true] = "[[File:P2P icon.png|30px|center|link=Members|Members]]"
    }
    local memyesno = yesno(parsed_member, nil)
    local members = memyesno ~= nil and mems_icons[memyesno] or 'Unknown'
    return members
end

local function level_sort(a, b)
    return (tonumber(a.level) or 0) < (tonumber(b.level) or 0)
end

local function build_category_string(cat_table)
    local filtered = arr.filter(cat_table, function(comp) return comp ~= '' end)
    local mapped = arr.map(filtered, function(category) return string.format('[[Category:%s]]', category) end)
    return table.concat(mapped, '')
end

local function to_link(str)
    if str == nil then
        return nil
    end

    return "[[" .. str .. "]]"
end

-- Takes in a header table with rows of the form {"Label", "alignment"}
local function initialize_output_table_with_alignment(header_table)
    local tbl = mw.html.create("table")
    local class_string = "wikitable sortable lighttable sticky-header"

    for idx, header in ipairs(header_table) do
        class_string = class_string .. " align-" .. header[2] .. "-" .. idx
    end

    tbl:addClass(class_string)

    for _, header in ipairs(header_table) do
        tbl:th(header[1])
    end

    return tbl
end

local function initialize_output_table(header_table)
    local tbl = mw.html.create("table")
    local class_string = "wikitable sortable lighttable sticky-header"

    tbl:addClass(class_string)

    for _, header in ipairs(header_table) do
        tbl:th(header)
    end

    return tbl
end

local Sites = {}

function Sites.parse_from_bucket(bucket)
    local material = bucket["infobox_excavation_hotspot.materials"] and bucket["infobox_excavation_hotspot.materials"][1] or "None"
    local site = {
        cache = to_link(bucket["page_name"]),
        instances = bucket["instances"],
        site = to_link(bucket["site"]),
        level = bucket["infobox_excavation_hotspot.level"],
        members = to_member_data(bucket["infobox_location.is_members_only"]),
        material_p = plinkp(material),
        material_name = to_link(material),
    }
    return site
end

function Sites.parse_material_cache_from_bucket(bucket)
    local site_json = mw.text.jsonDecode(bucket["infobox_excavation_site.json"])
    local material = bucket["infobox_excavation_hotspot.materials"] and bucket["infobox_excavation_hotspot.materials"][1] or "None"
    local site = {
        cache = to_link(bucket["page_name"]),
        instances = bucket["instances"],
        site = to_link(bucket["site"]),
        level = bucket["infobox_excavation_hotspot.level"],
        digsite = to_link(bucket["infobox_excavation_site.dig_site"]),
        members = to_member_data(bucket["infobox_location.is_members_only"]),
        requirements = common.to_bulleted("requirements", site_json.requirements),
        material_p = plinkp(material),
        material_name = to_link(material),
    }
    return site
end

function Sites.parse_microsite_from_bucket(bucket)
    local site_json = mw.text.jsonDecode(bucket["json"])
    local site = {
        site = to_link(bucket["site_name"]),
        members = to_member_data(bucket["infobox_location.is_members_only"]),
        requirements = common.to_bulleted("requirements", site_json.requirements),
        materials = common.to_bulleted("drops", bucket["infobox_excavation_hotspot.materials"]),
    }
    return site
end

function Sites.query_all_material_caches()
    local b = bucket('infobox_excavation_hotspot_location')
        .join('infobox_excavation_hotspot', 'infobox_excavation_hotspot.page_name', 'infobox_excavation_hotspot_location.page_name')
        .join('infobox_location', 'infobox_location.page_name', 'infobox_excavation_hotspot_location.site')
        .join('infobox_excavation_site', 'infobox_excavation_site.site_name', 'infobox_excavation_hotspot_location.site')
        .select(
            'page_name',
            'instances',
            'site',
            'infobox_excavation_site.dig_site',
            'infobox_excavation_site.json',
            'infobox_excavation_hotspot.level',
            'infobox_excavation_hotspot.materials',
            'infobox_location.is_members_only'
        )
        .where('Category:Material caches')

    return b.run()
end

function Sites.query_digsite(arg)
    local b = bucket('infobox_excavation_hotspot_location')
        .join('infobox_excavation_hotspot', 'infobox_excavation_hotspot.page_name', 'infobox_excavation_hotspot_location.page_name')
        .join('infobox_location', 'infobox_location.page_name', 'infobox_excavation_hotspot_location.site')
        .join('infobox_excavation_site', 'infobox_excavation_site.site_name', 'infobox_excavation_hotspot_location.site')
        .select(
            'page_name',
            'instances',
            'site',
            'infobox_excavation_site.dig_site',
            'infobox_excavation_hotspot.level',
            'infobox_excavation_hotspot.materials',
            'infobox_location.is_members_only'
        )
        .where('Category:Material caches')
        .where('infobox_excavation_site.dig_site', arg)

    return b.run()
end

function Sites.query_microsites()
    local b = bucket('infobox_excavation_site')
        .join('infobox_excavation_hotspot_location', 'infobox_excavation_hotspot_location.site', 'infobox_excavation_site.site_name')
        .join('infobox_excavation_hotspot', 'infobox_excavation_hotspot.page_name', 'infobox_excavation_hotspot_location.page_name')
        .join('infobox_location', 'infobox_location.page_name', 'infobox_excavation_site.page_name')
        .select(
            'site_name',
            'infobox_location.is_members_only',
            'json',
            'infobox_excavation_hotspot.materials'
        )
        .where('Category:Excavation sites')
        .where('Category:Archaeology microsites')

    local result = b.run()
    result = group_by(function(r) return r.site_name end, result)

    local reduced_rows = {}
    for _, sites in pairs(result) do
        local curr_site = sites[1]
        local curr = {
            site_name = curr_site.site_name,
            ['infobox_location.is_members_only'] = curr_site['infobox_location.is_members_only'],
            json = curr_site.json,
            ['infobox_excavation_hotspot.materials'] = {}
        }

        for _, s in ipairs(sites) do
            table.insert(curr['infobox_excavation_hotspot.materials'], s['infobox_excavation_hotspot.materials'][1])
        end

        table.insert(reduced_rows, curr)
    end
    return reduced_rows
end

function Sites.build_table(result)
    local parsed_sites = arr.map(result, Sites.parse_from_bucket)
    table.sort(parsed_sites, level_sort)

    local tbl = mw.html.create("table")
    tbl:addClass("wikitable sortable lighttable sticky-header align-center-1 align-center-3 align-center-5 align-center-7")

    tbl
        :th("Level")
        :th("Material cache")
        :th("Instances")
        :th("Site")
        :th("Material"):attr("colspan", "2")
        :th("Members")

    for _, row in ipairs(parsed_sites) do
        tbl:tr()
            :td(skillpic("Archaeology", row.level))
            :td(row.cache)
            :td(row.instances)
            :td(row.site)
            :td(row.material_p)
            :td(row.material_name)
            :td(row.members)
    end
    return tbl:allDone()
end

function Sites.build_all_material_caches_table(result)
    local parsed_sites = arr.map(result, Sites.parse_material_cache_from_bucket)
    table.sort(parsed_sites, level_sort)

    local tbl = mw.html.create("table")
    tbl:addClass("wikitable sortable lighttable sticky-header align-center-1 align-center-3 align-center-5 align-center-9")

    tbl
        :th("Level")
        :th("Material cache")
        :th("Material"):attr("colspan", "2")
        :th("Instances")
        :th("Site")
        :th("Dig site")
        :th("Site requirements")
        :th("Members")

    for _, row in ipairs(parsed_sites) do
        tbl:tr()
            :td(skillpic("Archaeology", row.level))
            :td(row.cache)
            :td(row.material_p)
            :td(row.material_name)
            :td(row.instances)
            :td(row.site)
            :IF(row.digsite)
            :td(row.digsite)
            :ELSE()
            :na()
            :END()
            :td(row.requirements)
            :td(row.members)
    end
    return tbl:allDone()
end

function Sites.build_microsites_table(result)
    local parsed_sites = arr.map(result, Sites.parse_microsite_from_bucket)

    local tbl = mw.html.create("table")
    tbl:addClass("wikitable sortable lighttable sticky-header align-center-4")

    tbl
        :th("Site")
        :th("Material")
        :th("Site requirements")
        :th("Members")

    for _, row in ipairs(parsed_sites) do
        tbl:tr()
            :td(row.site)
            :td(row.materials)
            :td(row.requirements)
            :td(row.members)
    end
    return tbl:allDone()
end

-- Copy of old parse_from_bucket because it was erroring and confusing
function Sites.parse_from_bucket2(bucket)
	local site = {
		sitename = bucket["site_name"],
		digsite = bucket["dig_site"],
		members = bucket["infobox_location.is_members_only"],
		site_json = mw.text.jsonDecode(bucket["json"]),
	}
	return site
end

function Sites.build_simple_table(query)
    local parsed_sites = arr.map(query, Sites.parse_from_bucket2)
    local row_table = {}
    for _, site in ipairs(parsed_sites) do
        table.insert(row_table, {
            site = to_link(site.sitename),
            digsite = to_link(site.digsite),
            requirements = common.to_bulleted("requirements", site.site_json.requirements),
            members = to_member_data(site.members)
        })
    end
    table.sort(row_table, level_sort)

    local header = {
        { "Site", "left" },
        { "Dig site", "center" },
        { "Site requirements", "left" },
        { "Members", "center" }
    }
    local t = initialize_output_table_with_alignment(header)
    for _, row in ipairs(row_table) do
        t:tr()
            :td(row.site)
            :IF(row.digsite)
            :td(row.digsite)
            :ELSE()
            :na()
            :END()
            :td(row.requirements)
            :td(row.members)
    end
    return t:allDone()
end

local Caches = {}

function Caches.query(site)
    local b = bucket('infobox_excavation_hotspot_location')
        .join('infobox_excavation_hotspot', 'infobox_excavation_hotspot.page_name', 'infobox_excavation_hotspot_location.page_name')
        .join('infobox_location', 'infobox_location.page_name', 'infobox_excavation_hotspot_location.site')
        .select(
            'page_name',
            'instances',
            'map_args',
            'infobox_excavation_hotspot.level',
            'infobox_excavation_hotspot.materials',
            'infobox_location.is_members_only'
        )
        .where('Category:Material caches')
        .where('site', site)

    return b.run()
end

-- Parse from table is used on the page where the bucket gets written
-- Note the swap between None and nil for digsite. This is for table formatting; we want None in the bucket properties
function Caches.parse_from_table(cache)
    local material = cache['infobox_excavation_hotspot.materials'][1]
    local level = cache['infobox_excavation_hotspot.level']
    return {
        hotspot = to_link(cache.page_name),
        material = material,
        material_plink = plink(material),
        instances = cache.instances,
        level = skillpic("Archaeology", level),
        members = to_member_data(cache['infobox_location.is_members_only'] or level >= 20),
        map = mapLink(mw.text.jsonDecode(cache.map_args), { type = 'maplink' }),
    }
end

-- Takes template args and converts the wikitext data into a display table on the same page
-- TODO: compose these different fronts with different ends. Input, display, output (categories only right now)
function Caches.material_cache_template_to_table_display(site)
    local site_caches = Caches.query(site)

    -- Normal parsing pathway - it is as if we pulled from bucket
    local parsed_caches = arr.map(site_caches, Caches.parse_from_table)
    table.sort(parsed_caches, level_sort)

    local headers = {
        { "Level", "center" },
        { "Material cache", "left" },
        { "Instances", "center" },
        { "[[Materials (Archaeology)|Materials]]", "left" },
        { "Members", "center" },
        { "Map", "left" }
    }
    local t = initialize_output_table_with_alignment(headers)
    for _, cache in ipairs(parsed_caches) do
        t:tr()
            :td(cache.level)
            :td(cache.hotspot)
            :td(cache.instances)
            :td(cache.material_plink)
            :td(cache.members)
            :td(cache.map)
    end
    t = t:allDone()

    -- Need to do categories too, because this is at the end of the assign
    local titles = arr.map(parsed_caches, function(cache) return 'Excavation sites with ' .. to_pagename(cache.material) .. ' caches' end)
    local category_string = build_category_string(titles)

    -- Returns the table and categories
    return tostring(t) .. category_string
end

local Cache_sites = {}

function Cache_sites.query(material)
    return bucket('infobox_excavation_hotspot')
        .join('infobox_excavation_hotspot_location', 'infobox_excavation_hotspot_location.page_name', 'infobox_excavation_hotspot.page_name')
        .join('infobox_excavation_site', 'infobox_excavation_site.site_name', 'infobox_excavation_hotspot_location.site')
        .join('infobox_location', 'infobox_location.page_name', 'infobox_excavation_site.page_name')
        .select(
            'page_name',
            'level',
            'infobox_excavation_site.site_name',
            'infobox_excavation_site.dig_site',
            'infobox_location.is_members_only',
            'infobox_excavation_site.json',
            'infobox_excavation_hotspot_location.instances',
            'infobox_excavation_hotspot_location.map_args'
        )
        .where('Category:Material caches')
        .where('materials', material)
        .run()
end

function Cache_sites.parse_from_bucket(bucket)
    local site_json = mw.text.jsonDecode(bucket["infobox_excavation_site.json"]);
    local level = bucket["level"]
    return {
        site = to_link(bucket["infobox_excavation_site.site_name"]),
        digsite = to_link(bucket["infobox_excavation_site.dig_site"]),
        members = to_member_data(bucket["infobox_location.is_members_only"] or level >= 20),
        requirements = common.to_bulleted("requirements", site_json.requirements),
        hotspot = to_link(bucket["page_name"]),
        level = bucket["level"],
        instances = bucket['infobox_excavation_hotspot_location.instances'],
        map = mapLink(mw.text.jsonDecode(bucket["infobox_excavation_hotspot_location.map_args"]), { type = 'maplink' })
    }
end

function Cache_sites.build_source_table(parsed_sites)
    table.sort(parsed_sites, level_sort)

    local tbl = mw.html.create("table"):addClass("wikitable sortable sticky-header")

    tbl:tr()
        :th("Level")
        :th("Excavation hotspot")
        :th("Instances")
        :th("Excavation site")
        :th("Dig site")
        :th("Members")
        :th("Requirements")
        :th("Map")

    for _, row in ipairs(parsed_sites) do
        tbl:tr()
            :td(skillpic("Archaeology", row.level))
            :td(row.hotspot)
            :td(row.instances):css("text-align", "center")
            :td(row.site)
            :IF(row.digsite):td(row.digsite)
            :ELSE():na()
            :END()
            :td(row.members)
            :td(row.requirements)
            :td(row.map)
    end
    return tbl:allDone()
end

-- [[Template:Infobox Excavation/Site]]
function p.material_caches_at_site(frame)
    local args = frame:getParent().args

    local site = args[1] or mw.title.getCurrentTitle().text or ''

    return Caches.material_cache_template_to_table_display(site)
end

-- [[Template:MaterialCacheList]]
function p.sites_with_material_caches_table(frame)
    local args = frame:getParent().args
    local title = mw.title.getCurrentTitle().text

    local material = title

    if args[1] then
        material = args[1]
    end

    local result_rows = Cache_sites.query(material)
    local parsed_sites = arr.map(result_rows, Cache_sites.parse_from_bucket)

    local tbl = Cache_sites.build_source_table(parsed_sites)

    return tostring(tbl)
end

-- [[Template:Material caches list]], [[Template:MicrositeList]]
function p.material_list_digsite_or_all(frame)
    local args = frame:getParent().args

    local tbl
    if args[1] and args[1] == "all" then
        local result = Sites.query_all_material_caches()
        tbl = Sites.build_all_material_caches_table(result)
    elseif args[1] and args[1] == "microsites" then
        local result = Sites.query_microsites()
        tbl = Sites.build_microsites_table(result)
    else
        local digsite = args[1] or mw.title.getCurrentTitle().text or ''
        local result = Sites.query_digsite(digsite)
        tbl = Sites.build_table(result)
    end

    return tostring(tbl)
end

function Sites.query(variant, arg)
	local b = bucket('infobox_excavation_site')
		.join('infobox_location', 'page_name', 'infobox_location.page_name')
		.select(
			'site_name',
			'dig_site',
			'infobox_location.is_members_only',
			'json'
		)
		.where('Category:Excavation sites')
	if variant == "material" then
		b.where('Category:Excavation sites with ' .. arg .. ' caches')
	elseif variant == "digsite" then
		b.where('dig_site', arg)
	elseif variant == "microsites" then
		b.where('Category:Archaeology microsites')
	end

	return b.run()
end


-- [[Template:MaterialCacheList/All]]
function p.simple_site_list(frame)
    local args = frame:getParent().args
    local variant = "simple"
    local query = Sites.query(variant)

    local tbl = Sites.build_simple_table(query)
    return tostring(tbl)
end

return p