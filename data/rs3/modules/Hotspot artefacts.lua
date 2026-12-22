-- <nowiki>
local p = {}

require("strict")
require("Module:Mw.html extension")
local yesno = require('Module:Yesno')

local otheruses = mw.loadData('Module:Hotspot artefacts/otheruses')
local research = mw.loadData('Module:Hotspot artefacts/research')

local lang = mw.getContentLanguage()

local function convert_artefact(artefact_name, production)
    local artefact = {}
    artefact.name = artefact_name

    for _, skill in ipairs(production.skills) do
        if skill.name == 'Archaeology' then
            artefact.level = skill.level
            artefact.experience = lang:parseFormattedNumber(skill.experience)
        end
    end

    return artefact
end

local function query_artefact(name)
    local query = bucket("recipe")
        .select('page_name', 'production_json', 'infobox_artefact.excavation_hotspot', 'infobox_artefact.dig_site', 'infobox_artefact.chronotes')
        .join("infobox_artefact", "infobox_artefact.page_name", "recipe.page_name")
        .where('uses_material', name)

    local bucketdata = query.run()
    if #bucketdata == 0 then
        return nil
    end

    local artefact = bucketdata[1]
    local production_json = mw.text.jsonDecode(artefact['production_json'] or '{}')
    if production_json then
        return convert_artefact(artefact['page_name'], production_json)
    end

    return nil
end

local function get_artefacts(hotspot)
    if hotspot == nil then
        hotspot = mw.title.getCurrentTitle().text
    end

    local query = bucket("infobox_excavation_hotspot")
        .select('artefacts')
        .where('page_name', hotspot)

    local result = query.run()
    if #result == 0 then
        return {}
    end

    local arts_list = {}
    for _, v in ipairs(result[1].artefacts) do
        local artefact = query_artefact(v)
        if artefact then
            table.insert(arts_list, artefact)
        end
    end

    return arts_list
end

local function get_collections(artefact)
    if artefact == nil then
        return {}
    end

    local query = bucket("infobox_collection_artefacts")
        .select('collection', 'infobox_collection.collector')
        .join('infobox_collection', 'infobox_collection.name', 'infobox_collection_artefacts.collection')
        .where('artefact', artefact)

    local result = query.run()
    if #result == 0 then
        return {}
    end

    local collection_data = {}
    for idx, v in ipairs(result) do
        collection_data[idx] = '[[' .. v.collection .. ']] ([[' .. v['infobox_collection.collector'] .. ']])'
    end

    return collection_data
end

local function format_collections(collection_data)
    if #collection_data == 0 then return nil end
    local collection_node = mw.html.create('ul')
    for _, collection_string in ipairs(collection_data) do
        collection_node:tag('li'):wikitext(collection_string)
    end
    return collection_node
end

function p.main(frame)
    local _args = frame:getParent().args
    local hotspot = _args[1]
    local caption = yesno(_args['caption'], false)

    local arts_list = get_artefacts(hotspot)

    local ret = mw.html.create('table')
    ret:addClass('wikitable lighttable align-center-1 align-center-3 align-center-4 align-center-5')

    if caption and hotspot ~= nil then
        ret:tag('caption'):wikitext('Artefacts from [[' .. hotspot .. ']]'):done()
    end

    ret:tr()
        :th { 'Artefact', attr = { colspan = 2 } }
        :th('Restore XP')
        :th('Needed')
        :th('From [[Research#Special research|research]]')
        :th('[[Collections]]')
        :th('Other uses')

    for _, art in ipairs(arts_list) do
        local collection_data = get_collections(art.name)
        local count = #collection_data

        local name_img = string.format('[[File:%s.png|link=%s]]', art.name, art.name)
        local name_string = string.format('[[%s]]', art.name)
        local xp = lang:formatNum(art.experience)

        local otherusetxt = ''
        if otheruses[art.name] then
            otherusetxt = otheruses[art.name].text
            count = count + otheruses[art.name].count
        end

        local tr = ret:tr()
        tr:td(name_img)
            :td(name_string)
            :td(xp)
            :td(count)

        local artefact_research = research[art.name]
        if artefact_research then
            tr:td(artefact_research)
        else
            tr:na()
        end

        local collection_node = format_collections(collection_data)
        if collection_node then
            tr:tag('td'):node(collection_node)
        else
            tr:td('This artefact is not part of a collection.')
        end

        if otherusetxt ~= '' then
            tr:td(otherusetxt)
        else
            tr:na()
        end
    end

    return tostring(ret)
end

return p