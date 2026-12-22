local p = {}

require("strict")
require("Module:Mw.html extension")

local yesno = require('Module:Yesno')
local editBtn = '? <small>' .. require('Module:Edit button')() .. '</small>'
local hc = require('Module:Paramtest').has_content
local onmain = require('Module:Mainonly').on_main()
local mapLink = require('Module:Map/templates')._maptemp
local common = require('Module:Infobox Archaeology/Common')
local var = mw.ext.VariablesLua

local function to_link(str)
    if str == nil then
        return nil
    end

    return "[[" .. str .. "]]"
end

local function to_member_data(parsed_member)
    local mems_icons = {
        [false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
        [true] = "[[File:P2P icon.png|30px|center|link=Members|Members]]"
    }
    local memyesno = yesno(parsed_member, nil)
    local members = memyesno ~= nil and mems_icons[memyesno] or 'Unknown'
    return members
end

local function querySitesByName(name)
    local b = bucket('infobox_excavation_site')
        .join('infobox_location', 'infobox_excavation_site.page_name', 'infobox_location.page_name')
        .select(
            'site_name',
            'dig_site',
            'infobox_location.is_members_only',
            'json'
        )
        .where('site_name', name)
        .where('Category:Excavation sites')

    return b.run()
end

local function getSiteInfoByName(site_name)
    if hc(site_name) then
        local sites = querySitesByName(site_name)
        if #sites > 0 then
            local site = sites[1]
            local membs = to_member_data(site['infobox_location.is_members_only'])
            local requirement_json = mw.text.jsonDecode(site["json"])
            local requirements = common.to_bulleted("requirements", requirement_json.requirements)

            return {
                valid = true,
                site = site['site_name'],
                site_name = to_link(site['site_name']),
                dig_site_name = to_link(site['dig_site']),
                membs = membs,
                requirements = requirements,
            }
        end
    end

    return {
        valid = false,
        site_name = editBtn,
        dig_site_name = editBtn,
        membs = 'Unknown',
        requirements = 'Unknown'
    }
end

-- {{MaterialCacheLocLine}}
function p.material_cache_location_line(frame)
    local args = frame:getParent().args

    local site_info = getSiteInfoByName(args.site)

    -- Copy args into new table to avoid custom scribunto iteration behavior on args
    local mapArgs = {}
    for k, v in pairs(args) do
        -- Only copy named and non-map args
        if k ~= 'site' and not tonumber(k) then
            mapArgs[k] = v
        end
    end

    if not hc(mapArgs.mtype) then
        mapArgs.mtype = 'pin'
    end

    if not hc(mapArgs.icon) then
        mapArgs.icon = 'bluePin'
    end

    mapArgs.ptype = 'object'
    mapArgs.type = 'maplink'

    -- Assume coordinates are jagex coordinates
    -- (ie the game tile) so center pin in squares.
    -- Allow override using "exact" param
    mapArgs.jagexCoords = 'true'
    if hc(args.exact) then
        mapArgs.jagexCoords = 'false'
    end

    local spawns = 0
    for _, arg in ipairs(args) do
        local argStr = mw.text.trim(arg)

        table.insert(mapArgs, argStr)
        spawns = spawns + 1
    end

    if hc(args.spawns) then
        spawns = tonumber(args.spawns) or spawns
    end

    if site_info.valid then
        bucket('infobox_excavation_hotspot_location').put({
            site = site_info.site,
            instances = spawns,
            map_args = mapArgs
        })
    end

    -- if at least one spawn given, add the maplink
    -- otherwise, force spawn and maplink cols to editBtn and tag with 'Needs map' category
    -- this prevents claiming zero spawns and a map of Lumbridge, a rather useless/misleading output
    local map, instances
    if instances == 0 then
        spawns = editBtn
        map = editBtn .. '[[Category:Needs map]]'
    else
        instances = tostring(spawns)
        map = mapLink(mapArgs, { type = 'maplink' })
    end

    -- Handle League Region variable storage and display
    local leagueRegion = ''
    local categoryString = ''
    local locRegions = {}
    if args.leagueRegion and args.leagueRegion ~= '' then
        local leagues = require('Module:LeagueRegion')
        leagueRegion = leagues.regionsWithSizeThreshold(args.leagueRegion)
		
		categoryString = categoryString .. '[[Category:Pages with League region]]'
        
        local dropVersions = args.dropversion or ''
        
        -- All regions are additionally saved to the DEFAULT drop version
        dropVersions = dropVersions .. ',DEFAULT'
        
        local valuesToSet = {}
        for dropVersion in string.gmatch(dropVersions, ' *([^,]+) *') do
            local varName = string.format('LeagueRegion_%s', dropVersion)
            
            local valuesForVersion = {}
            -- read any existing values for this var so we can append to it
            local previousRegions = var.var(varName)
            for previousRegion in string.gmatch(previousRegions, ' *([^,]+) *') do
                previousRegion = string.lower(previousRegion)
                valuesForVersion[previousRegion] = true
            end
            
            -- add in new regions
            for region in string.gmatch(args.leagueRegion, ' *([^,]+) *') do
                region = string.lower(region)
				if region ~= 'no' and region ~= 'n/a' then
					valuesForVersion[region] = true
					table.insert(locRegions, region)
				end
            end
            
            valuesToSet[varName] = valuesForVersion
        end
        
        -- set new values for each var
        for varName, regions in pairs(valuesToSet) do
            local ordered = {}
            for region, _ in pairs(regions) do
                table.insert(ordered, region)
            end
            table.sort(ordered)
            mw.log('LocLine defining var', varName, table.concat(ordered, ', '))
            var.vardefine(varName, table.concat(ordered, ','))
        end
    else
        if onmain then
            categoryString = categoryString .. '[[Category:Needs League region]]'
        end
    end

    -- build table row to return
    -- column order (from {{MaterialCacheLocationTableHead}}): Excavation site, Dig site, Members, Requirements, Instances, Map, League Region
    local ret = mw.html.create('tr')
        :td(site_info.site_name)
        :IF(site_info.dig_site_name)
        :td(site_info.dig_site_name)
        :ELSE()
        :na()
        :END()
        :td(site_info.membs)
        :td(site_info.requirements)
        :td(instances)
        :td(map)
        :IF(leagueRegion and leagueRegion ~= "" and leagueRegion ~= 'None')
            :td{leagueRegion, class = "leagues-global-flag"}
        :ELSE()
            :td{"N/A", attr = { "data-sort-value", "" }, class = "table-na leagues-global-flag" }
        :END()

    return ret:allDone():wikitext(categoryString)
end

return p