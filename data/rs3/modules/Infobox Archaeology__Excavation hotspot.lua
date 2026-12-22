local commas = require("Module:Addcommas")._add
local plink = require("Module:Plink")._plink
local plinkp = require("Module:Plink")._plinkp
local round = require('Module:Number')._round
local htmlext = require("Module:Mw.html extension")
local digsite_plink, culture_records, initial_scenery = (function()
    local c = require('Module:Infobox Archaeology/Common')
    return c.digsites, c.cultures, c.initial_scenery
end)()
local edit_btn = require( "Module:Edit button" )( "? (edit)" )
local p = {}

-- Create helper functions for commonly used td/th table cells with a colspan of 2
htmlext.addFunction(function(self, x) return self:td { x, attr = { "colspan", 2 } } end, "td2")
htmlext.addFunction(function(self, x) return self:td { x, attr = { ['colspan'] = 2, ['align'] = 'left' } } end, "ltd2")
htmlext.addFunction(function(self, x) return self:th { x, attr = { ['colspan'] = 2, ['style'] = 'text-align:right' } } end, "th2")

local NO_CULTURE = {
    agnostic = true,
    miscellaneous = true,
    none = true,
}

local NO_DIGSITE = {
    ["archaeology guild"] = true,
    none = true,
}

local function keys_to_array(set_tbl)
    local out = {}
    for k, _ in pairs(set_tbl) do
        out[#out + 1] = k
    end

    table.sort(out)
    return out
end

local function to_link(str)
    return "[[" .. str .. "]]"
end

local function split_on(arg, arg_splitter)
    if not arg then
        return {}
    end

    return mw.text.split(arg, arg_splitter)
end

local function split_comma(arg)
    return split_on(arg, ", *")
end

local function split_semicolon(arg)
    return split_on(arg, "; *")
end

local function to_table(drop_table)
    local result = mw.html.create('table'):addClass("align-center-1")
    for _, drop in ipairs(drop_table) do
        result
            :tr()
            :tag('td'):addClass('pic-link inventory-image')
            :wikitext(('[[File:%s.png|link=%s|alt=%s.png: RS3 Inventory image of %s]]'):format(drop:gsub(':', '-'), drop, drop, drop))
            :tag('td'):wikitext(to_link(drop))
    end
    return tostring(result)
end

local function to_bulleted_sites(sites)
    local result = mw.html.create('div')
    for _, site in ipairs(sites) do
        result:tag('div')
            :tag('span')
            :wikitext(to_link(site))
            :done()
            :done()
    end
    return tostring(result)
end

local function to_bulleted_digsites(digsites)
    local result = mw.html.create('div')
    for _, digsite in ipairs(digsites) do
        local digsite_dict = digsite_plink[digsite]
        result:tag('div')
            :tag('span'):addClass('pic-link inventory-image')
            :wikitext(string.format('[[File:%s.png|link=%s|25px]]', digsite_dict.pic, digsite_dict.link))
            :done()
            :wikitext(string.format('[[%s|%s]]', digsite_dict.link, digsite_dict.txt))
            :done()
    end
    return tostring(result)
end

local function get_sites_and_digsites(excavationsite, digsite)
    local sites_set, digsites_set = {}, {}
    local excavation_sites_table = split_semicolon(excavationsite or '')

    for _, site in ipairs(excavation_sites_table) do
        if site and site ~= '' and site:lower() ~= 'none' then
            -- Normal site format: "Dig Site - Short Name"
            local maybe_digsite, maybe_short = site:match("^(.-) %- (.-)$")
            -- Use parsed short from split if present, otherwise whole site, and also drop the excavation site suffix
            local parsed_short = (maybe_short and maybe_short or site):gsub(" excavation site$", "")
            if maybe_digsite then
                -- If the digsite exists, add it to the set
                digsites_set[maybe_digsite:lower()] = true
            end

            sites_set[site .. "|" .. parsed_short] = true
        end
    end

    local sites = keys_to_array(sites_set)
    local digsites
    if digsite and digsite ~= '' and digsite:lower() ~= 'none' then
        -- Override with the digsite prefix if the arg is provided
        digsites = { digsite:gsub(" Dig Site$", ""):lower() }
    else
        -- From the excavation sites' names
        digsites = keys_to_array(digsites_set)
    end
    return sites, digsites
end

local function get_culture(culture_arg, digsites)
    local hotspot_culture = culture_arg and culture_arg:lower() or nil
    local culture
    if hotspot_culture and not NO_CULTURE[hotspot_culture] then
        culture = culture_records[hotspot_culture]
    elseif #digsites == 1 and not NO_DIGSITE[digsites[1]] then
        culture = culture_records[digsites[1]]
    end
    return culture
end

local function get_hotspots(hotspots_arg)
    local hotspots_table = split_semicolon(hotspots_arg)
    local hotspots_count = {}
    for _, hotspot in ipairs(hotspots_table) do
        local count = tonumber(hotspot) or 1
        table.insert(hotspots_count, count)
    end
    return hotspots_count
end

local function get_xp_values(successxp, failxp, artefactxp, eqexp)
    local xp_success = tonumber(successxp)
    local xp_fail = tonumber(failxp)
    local xp_artefact = tonumber(artefactxp)
    local xp_item = tonumber(eqexp)

    -- No success, but artefact
    if not xp_success and xp_artefact then
    	xp_success = math.floor( 10 * xp_artefact * 0.09 ) / 10
    end

    -- No fail, but artefact
    if not xp_fail and xp_artefact then
    	xp_fail = math.floor( 10 * xp_artefact * 0.01 ) / 10
    end

    -- No fail, but success
    if not xp_fail and xp_success then
    	xp_fail = math.floor( 10 * xp_success / 9 ) / 10
    end

    -- No item xp, but success
    if not xp_item and xp_success then
    	xp_item = xp_success and round(0.288 * xp_success, 2) or nil
    end

    if not xp_success and not xp_fail and not xp_artefact and not xp_item then
        error("Can't derive one or more experience values from the provided arguments.")
    end

    return xp_success, xp_fail, xp_artefact, xp_item
end

local function leaguesArg(region)
	if region ~= nil and region ~= '' then
		local leagues = require('Module:LeagueRegion')
		return leagues.regionsForInfobox(region)
	end
end

local function parse_data(args)
    local site_name = args.name or error("No hotspot name specified.")
	local site_type = args.name:lower():match("material cache") and "Material cache" or "Excavation hotspot"
    local site_level = tonumber(args.archlevel or 1)
    local sites, digsites = get_sites_and_digsites(args.excavationsite, args.digsite)
    local culture = get_culture(args.culture, digsites)
    local hotspots = get_hotspots(args.hotspots)
    local xp_success, xp_fail, xp_artefact, xp_item = get_xp_values(args.successxp, args.failxp, args.artefactxp, args.eqexp)
	local league_region = leaguesArg(args.leagueRegion)

    local data = {
        type = site_type,
        name = site_name,
        level = site_level,
        hotspots = hotspots,
        culture = culture,
        digsites = digsites,
        excavation_sites = sites,

        hitpoints = tonumber(args.hitpoints),
        xp_success = xp_success,
        xp_fail = xp_fail,
        xp_artefact = xp_artefact,
        xp_item = xp_item,

        initial = args.initial or initial_scenery[digsites[1]],
        materials = split_comma(args.materials),
        artefacts = split_comma(args.artefacts) or "none",
        league_region = league_region,
    }

    return data
end

function p.main(frame)
    local args = frame:getParent().args
    local data = parse_data(args)

    mw.ext.VariablesLua.vardefine("DropLevel_archaeology_DEFAULT", data.level)

    -- Begin infobox output
    local infobox = mw.html.create("table"):addClass("wikitable")

    infobox
        :tr()
        :th { data.name, attr = { "colspan", 4 } }
        :tr()
        :th2("Level")
        :td2(data.level .. " [[File:Archaeology-icon.png|21x21px|link=Archaeology]]")

    if data.type == "Excavation hotspot" then
        infobox
            :tr()
            :th2("Hitpoints")
            :td2(data.hitpoints ~= nil and commas(data.hitpoints) or edit_btn)

        if data.initial and data.initial ~= "N/A" then
            infobox
                :tr()
                :th2("Covered")
                :td2(to_link(data.initial))
        end

        local row = infobox
            :tr()
            :th2(to_link("Excavation sites|Excavation site"))

        if #data.excavation_sites > 0 then
            row:td2(to_bulleted_sites(data.excavation_sites))
        else
            row:td2('N/A')
        end

        if #data.excavation_sites > 0 then
            row = infobox
                :tr()
                :th2(to_link("Dig sites|Dig site"))
            if (#data.digsites == 1 and data.digsites[1]:lower():match("none")) or #data.digsites == 0 then
                row:td2('N/A')
            else
                row:td2(to_bulleted_digsites(data.digsites))
            end
        end

        if data.culture ~= nil then
            row = infobox
                :tr()
                :th2("Culture")

            if #data.culture.link > 0 then
                row:td2(plink(data.culture.link, data.culture))
            else
                row:td2(plinkp(data.culture.link, data.culture) .. ' ' .. data.culture.txt)
            end
        end
    end

	if data.league_region then
		infobox
			:tr():addClass("leagues-global-flag")
			:th2("League region")
			:td2(data.league_region)
		
		infobox:wikitext('[[Category:Pages with League region]]')
	end

    local xp_section = infobox
        :tr()
        :th { "Excavation experience", attr = { "colspan", 4 } }

    if data.xp_artefact then
        xp_section
            :tr()
            :th2("Artefact")
            :td2(data.xp_artefact)
    end

    xp_section
        :tr()
        :th2("Material")
        :td2(data.xp_success or edit_btn)
        :tr()
        :th2("Nothing")
        :td2(data.xp_fail or edit_btn)
        :tr()
        :th2("[[File:Invention-icon.png|link=|20px]] [[Equipment level#Equipment experience|Item]]")
        :td(data.xp_item or edit_btn)

    infobox
        :th { "Drops", attr = { "colspan", 4 } }

    if data.type == "Excavation hotspot" and #data.artefacts ~= 0 and data.artefacts[1]:lower() ~= "none" then
        infobox
            :tr()
            :th2("[[Artefacts]]")
            :ltd2(to_table(data.artefacts))
    end

    if #data.materials ~= 0 and data.materials[1]:lower() ~= "none" then
        infobox
            :tr()
            :th2("[[Materials (Archaeology)|Materials]]")
            :ltd2(to_table(data.materials))
    end

    -- Set category, if applicable
    infobox:wikitext("[[Category:Archaeology]]")
    infobox:wikitext("[[Category:" .. data.type .. "s]]")

    local digsites_bucket = {}
    for _, digsite in ipairs(data.digsites) do
        if digsite:lower() ~= "none" then
            local plinked = digsite_plink[digsite]
            table.insert(digsites_bucket, plinked.link)
        end
    end

    local culture_bucket = data.culture and data.culture.link ~= "" and data.culture.link or nil

    if data.excavation_sites and #data.excavation_sites > 0 then
        for idx, site in ipairs(data.excavation_sites) do
            local split_site = mw.text.split(site, "|")
            bucket('infobox_excavation_hotspot').put {
                culture = culture_bucket,
                drops = mw.text.jsonEncode { materials = data.materials, artefacts = data.artefacts },
                level = data.level,
                experience = data.xp_success,
                excavationsite = split_site[1],
                hotspots = { data.hotspots[idx] .. ";" .. split_site[1] },
                dig_site = digsites_bucket,
                materials = data.materials,
                artefacts = data.artefacts,
                league_region = data.league_region,
            }
        end
    else
        bucket('infobox_excavation_hotspot').put {
            culture = culture_bucket,
            drops = mw.text.jsonEncode { materials = data.materials, artefacts = data.artefacts },
            level = data.level,
            experience = data.xp_success,
            excavationsite = nil,
            hotspots = nil,
            dig_site = digsites_bucket,
            materials = data.materials,
            artefacts = data.artefacts,
            league_region = data.league_region,
        }
    end

    return tostring(infobox)
end

return p