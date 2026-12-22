local p = {}
require("strict")
require("Module:Mw.html extension")

local exg = require('Module:Exchange')
local coins = require('Module:Currency')

local xps = mw.loadData('Module:Lamp/data').lamp_xps
local lang = mw.getContentLanguage()

local function gep(x)
    return exg._price(x, 1, nil, nil, 0)
end

local function coinscell(td, x)
    return td:wikitext(coins._coins(x)):attr('data-sort-value', x)
end

local function fnumcell(td, x)
    return td:wikitext(lang:formatNum(x)):attr('data-sort-value', x)
end

local function starts_with(str, start)
    return string.sub(str, 1, string.len(start)) == start
end

local function query_collection()
    local query = bucket("infobox_collection")
        .select('page_name', 'name', 'chronotes', 'recurring', 'recurring_quantity', 'collector', 'level')
        .where('name', '!=', 'Museum - Training Weapons')
        .where(bucket.Not('Category:Recurring content'))

    local bucketdata = query.run()
    if #bucketdata == 0 then
        return {}
    end

    table.sort(bucketdata, function(a, b)
        if a.collector == b.collector then
            if a.level == b.level then
                return a.name < b.name
            else
                return a.level < b.level
            end
        else
            return a.collector < b.collector
        end
    end)

    return bucketdata
end

local function convert_artefact(artefact_name, production, chronotes)
    local artefact = {}
    artefact.name = artefact_name
    artefact.chronotes = chronotes

    for _, skill in ipairs(production.skills) do
        if skill.name == 'Archaeology' then
            artefact.level = skill.level
            artefact.experience = skill.experience
        end
    end

    local materials = {}
    for _, material in ipairs(production.materials) do
        if not starts_with(material.name, artefact_name) then
            table.insert(materials, material)
        end
    end

    artefact.materials = materials

    return artefact
end

local function query_artefacts(names)
    local artefactsQuery = {}

    for _, name in ipairs(names) do
        table.insert(artefactsQuery, { 'production_main_output', name })
    end

    local query = bucket("recipe")
        .select('page_name', 'production_json', 'infobox_artefact.chronotes')
        .join("infobox_artefact", "infobox_artefact.page_name", "recipe.page_name")
        .where(bucket.Or(artefactsQuery))

    local bucketdata = query.run()
    if #bucketdata == 0 then
        return {}
    end

    local artefacts = {}
    for _, v in ipairs(bucketdata) do
        local production_json = mw.text.jsonDecode(v['production_json'] or '{}')
        if production_json then
            local artefact = convert_artefact(v['page_name'], production_json, v['infobox_artefact.chronotes'])
            table.insert(artefacts, artefact)
        end
    end

    return artefacts
end

local function query_artefacts_in_collection(collection_name)
    local query = bucket("infobox_collection_artefacts")
        .select('artefact', 'index')
        .where('collection', collection_name)

    local bucketdata = query.run()
    if #bucketdata == 0 then
        return {}
    end

    local names = {}
    for _, v in ipairs(bucketdata) do
        table.insert(names, v.artefact)
    end

    return query_artefacts(names)
end

function p.main(frame)
    local chronotes_gep = gep('Chronotes')

    local t = mw.html.create('table')
    t:addClass('wikitable sortable sticky-header align-center-2 align-right-3 align-right-4 align-right-5 align-right-6 align-right-7 align-right-8 align-right-9')
    t:tr()
        :th('[[Collections|Collection]]')
        :th('[[File:Archaeology-icon.png|25px|link=Archaeology]]')
        :th('Materials cost')
        :th('[[File:Chronotes.png|25px|link=Chronotes]]')
        :th('GE price')
        :th('Profit/loss')
        :th('XP with outfit')
        :th('Cost per XP')
        :th('Profit per XP')
        :done()
        :newline()

    local coll_list = query_collection()

    for _, coll in ipairs(coll_list) do
        local total_xp = 0
        local total_chronotes = coll.chronotes or 0
        local total_mats = {}
        local xp_note = ''

        local recurring = coll.recurring
        if recurring then
            for idx, recurr in ipairs(recurring) do
                local recurring_lower = recurr:lower() or ''
                if string.find(recurring_lower, 'pylon battery') or string.find(recurring_lower, 'rex skeleton fragments') then
                    local xp_per = 0.1 * math.floor(0.5 * xps[math.max(math.min(math.floor(coll.level), 120), 1)])
                    local qty = coll.recurring_quantity[idx]

                    if qty == nil then
                        qty = 0
                    elseif qty >= 100 then
                        qty = qty * 1.2
                    elseif qty >= 10 then
                        qty = qty * 1.1
                    end

                    total_xp = xp_per * qty

                    local item_name = string.gsub(recurring_lower, 'battery', 'batteries')
                    xp_note = xp_note .. string.format(' Includes XP from %s at level %s.', item_name, coll.level)
                end
            end
        end

        local artefacts = query_artefacts_in_collection(coll.name)
        for _, art_data in ipairs(artefacts) do
            local buffed_art_xp = math.floor(art_data.experience * 10 * 1.06) / 10
            total_xp = total_xp + buffed_art_xp
            total_chronotes = total_chronotes + (art_data.chronotes or 0)

            for _, mat in ipairs(art_data.materials) do
                local curr_mat_qty = total_mats[mat.name] or 0
                total_mats[mat.name] = curr_mat_qty + mat.quantity
            end
        end

        local total_mat_value = 0
        for mat, qty in pairs(total_mats) do
            total_mat_value = total_mat_value + gep(mat) * qty
        end

        local tr = t:tag('tr')
        tr:td('[[' .. coll.name .. ']]'):css('white-space', 'nowrap'):done()
            :td(coll.level):done()

        coinscell(tr:tag('td'), total_mat_value)
        fnumcell(tr:tag('td'), total_chronotes)
        coinscell(tr:tag('td'), total_chronotes * chronotes_gep)
        coinscell(tr:tag('td'), total_chronotes * chronotes_gep - total_mat_value)
        local xpcell = tr:tag('td')
        if xp_note ~= '' then
            xpcell:wikitext(frame:extensionTag { name = 'ref', content = xp_note, args = { group = 'o' } })
        end
        fnumcell(xpcell, total_xp)
        coinscell(tr:tag('td'), -total_mat_value / total_xp)
        coinscell(tr:tag('td'), (total_chronotes * chronotes_gep - total_mat_value) / total_xp)
    end

    return tostring(t) .. '\n' .. frame:extensionTag { name = 'references', args = { group = 'o' } }
end

return p