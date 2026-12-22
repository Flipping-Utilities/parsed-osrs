local p = {}
local currency = require('Module:Currency short')._amount
local artefactsInCollection = require('Module:Collections table')._query_artefacts_in_collection
local hc = require('Module:Paramtest').has_content
local yn = require('Module:Yesno')

require('Module:Mw.html extension')

local function normalize(value, remove_dig_site_suffix, lower_case)
    if not hc(value) then
        return ''
    end

    if lower_case then
        value = mw.ustring.lower(mw.text.trim(value))
    else
        value = mw.text.trim(value)
    end
    
    if remove_dig_site_suffix then
        value = mw.ustring.gsub(value, '%s+[Dd]ig%s+[Ss]ite$', '')
    end

    return value
end

local function query_collections()
    local query = bucket("infobox_collection")
        .select('page_name', 'name', 'first', 'recurring', 'chronotes', 'collector', 'level', 'artefacts', 'achievement.id')
        .join('achievement', 'infobox_collection.achievement', 'achievement.page_name')
        .orderBy('level', 'ASC')
    local bucketdata = query.run()
    if #bucketdata == 0 then
        error('No collections found.')
        return {}
    end

    return bucketdata
end

local function get_collection_dig_sites(collection_name)
    local artefacts = artefactsInCollection(collection_name)
    local dig_sites = {}
    local dig_site_lookup = {}

    local function add_dig_site(dig_site)
        if not hc(dig_site) then
            return
        end

        if type(dig_site) == 'table' then
            for _, site in ipairs(dig_site) do
                add_dig_site(site)
            end

            return
        end

        if not dig_site_lookup[dig_site] then
            table.insert(dig_sites, dig_site)
            dig_site_lookup[dig_site] = true
        end
    end

    for _, artefact in pairs(artefacts) do
        add_dig_site(artefact.dig_site)
    end

    table.sort(dig_sites, function(a, b)
        return normalize(a, true, true) < normalize(b, true, true)
    end)

    return dig_sites
end

local function filter_collections(collections, collector, dig_site)
    local ret = {}
    local normalized_collector = normalize(collector, false, true)
    local normalized_dig_site = normalize(dig_site, true, true)
    local collector_found = not hc(normalized_collector)
    local dig_site_found = not hc(normalized_dig_site)

    for _, collection in ipairs(collections) do
        local collection_collector = normalize(collection.collector, false, true)
        local collector_matches = not hc(normalized_collector) or collection_collector == normalized_collector
        collection.dig_sites = get_collection_dig_sites(collection.name)

        if collection_collector == normalized_collector then
            collector_found = true
        end

        local dig_site_matches = not hc(normalized_dig_site)
        for _, collection_dig_site in ipairs(collection.dig_sites) do
            if normalize(collection_dig_site, true, true) == normalized_dig_site then
                dig_site_found = true
                dig_site_matches = true
                break
            end
        end

        if collector_matches and dig_site_matches then
            table.insert(ret, collection)
        end
    end

    if #ret > 0 then
        return ret
    end

    if not collector_found then
        error('No collector found. Make sure spelling and capitalisation are correct.')
    elseif not dig_site_found then
        error('No dig site found. Make sure spelling and capitalisation are correct.')
    elseif hc(collector) and hc(dig_site) then
        error('No collections found for this collector and dig site.')
    elseif hc(collector) then
        error('No collections found for this collector.')
    elseif hc(dig_site) then
        error('No collections found for this dig site.')
    else
        error('Nothing found.')
    end

    return {}
end

local function link(page_name, display_text)
    display_text = display_text or page_name
    return '[[' .. page_name .. '|' .. display_text .. ']]'
end

local function format_list(values, formatter)
    local ret = {}

    if not values then
        return nil
    end

    if type(values) ~= 'table' then
        return formatter and formatter(values) or values
    end

    for _, value in ipairs(values) do
        if hc(value) then
            table.insert(ret, formatter and formatter(value) or value)
        end
    end

    if #ret == 0 then
        return nil
    end

    return table.concat(ret, '<br>')
end

local function display_collection_table(collections, collapsed)
    local ret = mw.html.create('table')
        :addClass('wikitable lighttable sortable sticky-header align-center-1 align-center-7 align-center-8')
        :addClassIf(collapsed, 'mw-collapsible')
        :attr('data-tableid', 'Achievements list')

    ret:tr()
        :th{'Level', attr = {['data-sort-type'] = 'number'}}
        :th('[[Collections|Collection]]')
        :th('[[Collectors|Collector]]')
        :th{'[[Dig sites|Dig site]]', css = {['white-space'] = 'nowrap'}}
        :th{'One-time reward', css = {['white-space'] = 'nowrap'}}
        :th{'Recurring reward', css = {['white-space'] = 'nowrap'}}
        :th{'[[Chronotes]]', attr = {['data-sort-type'] = 'number'}}
        :th{'[[Artefacts]]', attr = {['data-sort-type'] = 'number'}}

    for _, collection in ipairs(collections) do
        local achievement_id = collection['achievement.id']

        if achievement_id == nil then
            if collection.name == 'Museum - Training Weapons' then
                achievement_id = 'tutorial_1'
            end
        end

        ret:tr()
            :attrIf(achievement_id, 'data-rowid', achievement_id)
            :addClassIf(achievement_id == nil, 'nohighlight')
            :td {collection.level, attr = {['data-sort-value'] = collection.level}}
            :td(link(collection.page_name, collection.name))
            :td(link(collection.collector))
            :addOrNa(format_list(collection.dig_sites, function(site)
                local display_text = normalize(site, true, false)
                return link(site, display_text)
            end))
            :addOrNa(format_list(collection.first))
            :addOrNa(format_list(collection.recurring))
            :addOrNa(collection.chronotes and {
                currency(collection.chronotes, 'chronotes'),
                attr = {['data-sort-value'] = collection.chronotes}
            })
            :td {collection.artefacts, attr = {['data-sort-value'] = collection.artefacts}}
    end

    return tostring(ret:allDone())
end

function p._main(args)
    local collector = args.collector
    local dig_site = args.site
    local collapsed = yn(args.collapsed)

    if not hc(collector) and not hc(dig_site) then
        error('No collector or dig site specified.')
    end

    local collections = filter_collections(query_collections(), collector, dig_site)
    return display_collection_table(collections, collapsed)
end

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

return p