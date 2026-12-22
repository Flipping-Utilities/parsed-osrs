local p = {}

local commas = require('Module:Addcommas')._add
local currency = require('Module:Currency')._amount
local exchange = require('Module:Exchange')
local plinkt = require('Module:Plink')._plinkt
local hc = require('Module:Paramtest').has_content
local yn = require('Module:Yesno')

require('Module:Mw.html extension')

local collection_suffixes = {
    ['Museum - Training Weapons'] = ' (tutorial-only)'
}

local price_cache = {}

local function normalize(value, lower_case)
    if not hc(value) then
        return ''
    end

    if lower_case then
        return mw.ustring.lower(mw.text.trim(value))
    end

    return mw.text.trim(value)
end

local function link(page_name, display_text)
    display_text = display_text or page_name
    return '[[' .. page_name .. '|' .. display_text .. ']]'
end

local function plinkqty(item_name, qty)
    return mw.html.create()
        :td {string.format('%s ×', qty), css = {['white-space'] = 'pre', ['text-align'] = 'right'}}
        :td {string.format('[[File:%s.png|link=%s|alt=RuneScape inventory image of %s]]', item_name, item_name, item_name), css = {['text-align'] = 'center'}}
        :td(string.format('[[%s|%s]]', item_name, item_name))
        :allDone()
end

local function get_other_uses(args)
    local max_index = 0

    for key in pairs(args or {}) do
        local index = string.match(key, '^otheruses(%d+)$')

        if index then
            index = tonumber(index, 10)

            if index and index > max_index then
                max_index = index
            end
        end
    end

    local other_uses = {}
    for index = 1, max_index do
        local value = args['otheruses' .. index]

        if not hc(value) then
            error('Missing otheruses' .. index .. '. Other uses must be numbered consecutively starting from otheruses1')
        end

        table.insert(other_uses, mw.text.trim(value))
    end

    return other_uses
end

local function get_plinkt_pic_args(custom_image)
    if not hc(custom_image) then
        return {}
    end

    custom_image = mw.text.trim(custom_image)

    local file_name = mw.ustring.match(custom_image, '^(.*)%.[Pp][Nn][Gg]$')
    if file_name then
        return {
            pic = file_name
        }
    end

    file_name = mw.ustring.match(custom_image, '^(.*)%.[Gg][Ii][Ff]$')
    if file_name then
        return {
            pic = file_name,
            gif = true
        }
    end

    error('Invalid pic file type. Only .png and .gif files are supported')
end

local function add_plinkt_cells(row, name, custom_image)
    local plinkt_args = get_plinkt_pic_args(custom_image)
    plinkt_args.border = 'no'

    row:node(plinkt(name, plinkt_args))
end

local function add_or_na(row, value)
    if value then
        row:addOrNa(value)
    else
        row:td()
            :addClass('table-na')
            :css('text-align', 'center')
            :wikitext('N/A')
    end
end

local function query_collections_for_artefact(artefact_name)
    local query = bucket('infobox_collection_artefacts')
        .select('collection', 'index')
        .where('artefact', artefact_name)

    local bucketdata = query.run()
    if #bucketdata == 0 then
        return {}
    end

    local collections = {}
    for _, v in ipairs(bucketdata) do
        table.insert(collections, {
            name = v.collection,
            index = tonumber(v.index, 10)
        })
    end

    table.sort(collections, function(a, b)
        return a.name < b.name
    end)

    return collections
end

local function query_artefact_infobox_row(artefact_name)
    local normalized_artefact_name = normalize(artefact_name, true)

    local query = bucket('infobox_artefact')
        .select('page_name', 'chronotes')

    local bucketdata = query.run()
    for _, row in ipairs(bucketdata) do
        if normalize(row.page_name, true) == normalized_artefact_name then
            return row
        end
    end

    return nil
end

local function query_artefact_row(artefact_name)
    local artefact_row = query_artefact_infobox_row(artefact_name)

    if not artefact_row then
        return nil
    end

    local query = bucket('recipe')
        .select('page_name', 'production_json', 'infobox_artefact.chronotes')
        .join('infobox_artefact', 'infobox_artefact.page_name', 'recipe.page_name')
        .where('page_name', artefact_row.page_name)

    local bucketdata = query.run()
    if #bucketdata == 0 then
        return nil
    end

    return bucketdata[1]
end

local function convert_artefact(row)
    local artefact = {
        name = row.page_name,
        chronotes = tonumber(row['infobox_artefact.chronotes'], 10),
        materials = {}
    }

    local production = mw.text.jsonDecode(row.production_json or '{}')
    if not production then
        return artefact
    end

    for _, skill in ipairs(production.skills or {}) do
        if skill.name == 'Archaeology' then
            artefact.level = tonumber(skill.level, 10)
            artefact.experience = tonumber(skill.experience)
        end
    end

    for _, material in ipairs(production.materials or {}) do
        table.insert(artefact.materials, {
            name = material.name,
            quantity = tonumber(material.quantity, 10) or 1
        })
    end

    return artefact
end

local function get_material_price(material_name)
    if price_cache[material_name] ~= nil then
        return price_cache[material_name]
    end

    local price = exchange._price(material_name, 1, nil, nil, 0)
    price = tonumber(price) or 0

    price_cache[material_name] = price

    return price
end

local function calculate_material_cost(materials, artefact_name)
    local total_cost = 0
    local has_cost = false
    local damaged_artefact_name = artefact_name .. ' (damaged)'

    for _, material in ipairs(materials or {}) do
        local quantity = tonumber(material.quantity, 10) or 1
        local price = 0

        if material.name ~= damaged_artefact_name then
            price = get_material_price(material.name)
        end

        local total_price = price * quantity

        material.price = price
        material.total_price = total_price

        if price > 0 then
            has_cost = true
        end

        total_cost = total_cost + total_price
    end

    if not has_cost then
        return nil
    end

    return total_cost
end

local function calculate_gp_per_xp(material_cost, experience)
    if not material_cost or not experience or experience == 0 then
        return nil
    end

    return -material_cost / experience
end

local function calculate_chronote_value(chronotes)
    if not chronotes then
        return nil
    end

    local chronote_price = exchange._price('Chronotes', 1, nil, nil, 0)
    chronote_price = tonumber(chronote_price) or 0

    if chronote_price == 0 then
        return nil
    end

    return chronotes * chronote_price
end

local function query_artefact(artefact_name)
    if not hc(artefact_name) then
        error('No artefact found. Make sure an artefact name was provided')
    end

    local row = query_artefact_row(artefact_name)
    if not row then
        error('No artefact found. Make sure spelling and capitalisation are correct')
    end

    local artefact = convert_artefact(row)
    artefact.material_cost = calculate_material_cost(artefact.materials, artefact.name)
    artefact.gp_per_xp = calculate_gp_per_xp(artefact.material_cost, artefact.experience)
    artefact.chronote_value = calculate_chronote_value(artefact.chronotes)
    artefact.collections = query_collections_for_artefact(artefact.name)

    return artefact
end

local function format_number(value)
    if not value then
        return nil
    end

    return commas(value)
end

local function format_currency(value, currency_name)
    if not value then
        return nil
    end

    return currency(value, currency_name)
end

local function format_bullet_list(values, formatter)
    local list = mw.html.create('ul')
    local has_values = false

    if not values then
        return nil
    end

    for _, value in ipairs(values) do
        local formatted_value = formatter and formatter(value) or value

        if hc(formatted_value) then
            list:tag('li'):wikitext(formatted_value)
            has_values = true
        end
    end

    if not has_values then
        return nil
    end

    return tostring(list:allDone())
end

local function format_materials(materials)
    if not materials or #materials == 0 then
        return nil
    end

    local ret = mw.html.create('table')
        :addClass('products-materials')
        :attr('cellspacing', '1')
        :css('margin', '0')

    local has_materials = false

    for _, material in ipairs(materials) do
        if hc(material.name) then
            local quantity = material.quantity or 1

            ret:tr()
                :addClass('nohighlight')
                :node(plinkqty(material.name, quantity))

            has_materials = true
        end
    end

    if not has_materials then
        return nil
    end

    return tostring(ret:allDone())
end

local function format_collections(collections)
    return format_bullet_list(collections, function(collection)
        if not collection.name then
            return nil
        end

        return link(collection.name) .. (collection_suffixes[collection.name] or '')
    end)
end

local function format_other_uses(other_uses)
    return format_bullet_list(other_uses)
end

local function format_chronotes(chronotes, chronote_value)
    if not chronotes then
        return nil
    end

    if not chronote_value then
        return currency(chronotes, 'chronotes')
    end

    return tostring(mw.html.create('span')
        :css('white-space', 'nowrap')
        :wikitext(currency(chronotes, 'chronotes') .. '<br>(' .. currency(chronote_value, 'coins') .. ')')
        :allDone())
end

local function display_artefact_table_top(collapsed, frame)
    local gp_xp_ref = frame:extensionTag(
        'ref',
        'Does not account for profit from selling restored artefacts for chronotes.',
        {group = 'n'}
    )

    local other_uses_ref = frame:extensionTag(
        'ref',
        'Artefacts are consumed when handed in unless otherwise stated.',
        {group = 'n'}
    )

    local classes = 'wikitable smalllistmargin lighttable sticky-header sortable align-center-1 align-center-5 align-center-6 align-center-7 align-center-8'

    if collapsed then
        classes = classes .. ' mw-collapsible'
    end

    local ret = mw.html.create()
        :wikitext('<table class="' .. classes .. '" data-tableid="Artefacts list table">')

    ret:tag('tr')
        :th {'Level', attr = {['data-sort-type'] = 'number'}}
        :th {'Name', attr = {colspan = '2', width = '250'}}
        :th {'Materials', attr = {width = '250'}}
        :th {'Mat. cost', attr = {['data-sort-type'] = 'number'}}
        :th {'XP', attr = {['data-sort-type'] = 'number'}}
        :th {'GP/XP' .. gp_xp_ref, attr = {['data-sort-type'] = 'number'}}
        :th {'Chronotes', attr = {width = '125', ['data-sort-type'] = 'number'}}
        :th {'Collections', attr = {width = '200'}}
        :th {'Other uses' .. other_uses_ref, attr = {width = '250'}}

    return tostring(ret:allDone())
end

local function display_artefact_table_row(artefact, custom_image)
    local row = mw.html.create('tr')
        :attr('data-rowid', artefact.name)

    add_or_na(row, artefact.level and {
        format_number(artefact.level),
        attr = {['data-sort-value'] = artefact.level}
    })

    add_plinkt_cells(row, artefact.name, custom_image)

    add_or_na(row, format_materials(artefact.materials))

    add_or_na(row, artefact.material_cost and {
        format_currency(artefact.material_cost, 'coins'),
        attr = {['data-sort-value'] = artefact.material_cost}
    })

    add_or_na(row, artefact.experience and {
        format_number(artefact.experience),
        attr = {['data-sort-value'] = artefact.experience}
    })

    add_or_na(row, artefact.gp_per_xp and {
        format_currency(artefact.gp_per_xp, 'coins'),
        attr = {['data-sort-value'] = artefact.gp_per_xp}
    })

    add_or_na(row, artefact.chronotes and artefact.chronotes > 0 and {
        format_chronotes(artefact.chronotes, artefact.chronote_value),
        attr = {['data-sort-value'] = artefact.chronotes}
    })

    add_or_na(row, format_collections(artefact.collections))
    add_or_na(row, format_other_uses(artefact.other_uses))

    return tostring(row:allDone())
end

local function display_artefact_table_bottom(frame)
    return '</table>\n' .. frame:extensionTag('references', '', {group = 'n'})
end

local function display_artefact_table_row_from_args(args)
    local artefact_name = args.artefact or args[1]
    local artefact = query_artefact(artefact_name)

    artefact.other_uses = get_other_uses(args)

    return display_artefact_table_row(artefact, args.pic)
end

function p.top(frame)
    local args = frame:getParent().args
    local collapsed = yn(args.collapsed)

    return display_artefact_table_top(collapsed, frame)
end

function p.row(frame)
    local args = frame:getParent().args
    return display_artefact_table_row_from_args(args)
end

function p.bottom(frame)
    return display_artefact_table_bottom(frame)
end

return p