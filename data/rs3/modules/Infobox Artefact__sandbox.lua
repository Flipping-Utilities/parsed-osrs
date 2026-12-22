require("strict")
local p = {}

--
-- imports
--
local arr = require('Module:Array')
local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local collections_data = mw.loadData('Module:Collections table/data')

local isDefined = infobox.isDefined

local REF_GROUP = "art"

local culture_names = {
    ["armadylean"] = { smw = "Armadylean", txt = "[[File:Armadylean culture icon.png|x25px|link=]] Armadylean" },
    ["bandosian"] = { smw = "Bandosian", txt = "[[File:Bandosian culture icon.png|x25px|link=]] Bandosian" },
    ["dragonkin"] = { smw = "Dragonkin", txt = "[[File:Dragonkin culture icon.png|x25px|link=]] Dragonkin" },
    ["saradominist"] = { smw = "Saradominist", txt = "[[File:Saradominist culture icon.png|x25px|link=]] Saradominist" },
    ["zamorakian"] = { smw = "Zamorakian", txt = "[[File:Zamorakian culture icon.png|x25px|link=]] Zamorakian" },
    ["zarosian"] = { smw = "Zarosian", txt = "[[File:Zarosian culture icon.png|x25px|link=]] Zarosian" },
    ["miscellaneous"] = { smw = "Miscellaneous", txt = "Miscellaneous" },
    ["none"] = { smw = nil, txt = "None" },
}

local dig_site_names = {
    ["daemonheim"] = { link = "Daemonheim Dig Site", img = "Archaeology - Daemonheim achievement icon", txt = "Daemonheim", size = "25px" },
    ["kharid-et"] = { link = "Kharid-et Dig Site", img = "Archaeology - Kharid-et achievement icon", txt = "Kharid-et", size = "25px" },
    ["infernal source"] = { link = "Infernal Source Dig Site", img = "Archaeology - Infernal Source achievement icon", txt = "Infernal Source", size = "25px" },
    ["everlight"] = { link = "Everlight Dig Site", img = "Archaeology - Everlight achievement icon", txt = "Everlight", size = "25px" },
    ["orthen"] = { link = "Orthen Dig Site", img = "Archaeology - Orthen achievement icon", txt = "Orthen", size = "25px" },
    ["senntisten"] = { link = "Senntisten Dig Site", img = "Archaeology - Senntisten achievement icon", txt = "Senntisten", size = "25px" },
    ["stormguard citadel"] = { link = "Stormguard Citadel Dig Site", img = "Archaeology - Stormguard achievement icon", txt = "Stormguard Citadel", size = "25px" },
    ["warforge"] = { link = "Warforge Dig Site", img = "Archaeology - Warforge achievement icon", txt = "Warforge", size = "25px" },
    ["archaeology guild"] = { link = "Archaeology Guild", img = "Qualification icon", txt = "Archaeology Guild", size = "25px" },
    ["none"] = "None",
}

local function plink(name, opts)
    local file = name .. '.png'
    local link = name
    local text = name
    local size = "35px"
    if type(opts) == 'table' then
        if opts.txt then
            text = opts.txt
        end
        if opts.img then
            file = opts.img .. '.png'
        end
        if opts.link then
            link = opts.link
        end
        if opts.size then
            size = opts.size
        end
    end
    if text ~= '' then
        text = string.format(' [[%s|%s]]', link, text)
    end
    return string.format('[[File:%s|link=%s|frameless|%s]]%s', file, link, size, text)
end

local function link_only(name, txt)
    if name == nil then
        return nil
    elseif txt == nil then
        return '[[' .. name .. ']]'
    else
        return '[[' .. name .. '|' .. txt .. ']]'
    end
end

local function get_collections_list(artefact_name)
    if artefact_name == nil then
        return {}
    end
    local result = collections_data.artefacts[artefact_name]
    local data = {}
    if result ~= nil then
        for _, v in ipairs(result.collections) do
            table.insert(data, v)
        end
    end

    return table.concat(data, infobox.splitpoint)
end

function p.ask_for_collections(artefact_name)
    if artefact_name == nil then
        return {}
    end

    local result = collections_data.artefacts[artefact_name]
    local collections = collections_data.collections

    local data = {}
    if result ~= nil then
        -- no shallow copy from the "table" loaded by mw.loadData(1)
        for _, v in ipairs(result.collections) do
            table.insert(data, { name = v, collector = collections[v].collector })
        end
    end

    return data
end

--
-- infobox template funcs
--
local function ref(content, name)
    if content == nil then
        return ""
    end

    return mw.getCurrentFrame():extensionTag('ref', content, { name = name, group = REF_GROUP })
end

local function chronotes_disp(amount)
    if type(amount) == "number" and amount > 0 then
        return amount .. " (" .. math.floor(amount * 0.4) .. ")"
    else
        return 0
    end
end

local function excavation_hotspot_disp(hotspot)
    if type(hotspot) == "string" then
        if hotspot:lower() == "none" then
            return "None"
        else
            return link_only(hotspot)
        end
    else
        return "None"
    end
end

local function culture_disp(type)
    if type == nil then
        return "None"
    end

    local culture = culture_names[type]
    if culture == nil then
        return "None"
    else
        return culture.txt
    end
end

local function dig_site_disp(type)
    if type == nil then
        return "None"
    end

    local dig_site = dig_site_names[type]
    if dig_site == "None" then
        return "None"
    else
        return plink(type, dig_site)
    end
end

local function collection_link(name, collector)
    return link_only(name) .. " (" .. link_only(collector) .. ")"
end

local function collections_disp(collections)
    if #collections == 0 then
        return "None"
    end

    local ret = mw.html.create('ul')
    for _, collection in ipairs(collections) do
        ret:tag('li'):wikitext(collection_link(collection.name, collection.collector))
    end
    return tostring(ret:done())
end

--
-- param parsing and cleaning funcs
--

local function artefact_args(artefact, arg1)
    if isDefined(artefact) then
        return mw.text.decode(artefact)
    elseif isDefined(arg1) then
        return mw.text.decode(arg1)
    end
    return nil
end

local function culture_args(culture, alignment)
    if isDefined(culture) then
        return culture:lower()
    elseif isDefined(alignment) then
        return alignment:lower()
    else
        return nil
    end
end

local function culture_smw(type)
    if type == nil then
        return nil
    end

    local culture = culture_names[type]
    if culture == nil then
        return nil
    else
        return culture.smw
    end
end

local function dig_site_smw(type)
    if type == nil then return nil end
    local page = dig_site_names[type:lower()]
    if page == nil then return nil end
    return page.link
end

local function hotspot_args(type)
    if type == nil then
        return nil
    end

    local typelc = type:lower()
    if typelc == 'no' or typelc == 'none' then
        return 'None'
    end

    return type
end

local function hotspot_smw(type)
    if type == nil then
        return nil
    end

    local typelc = type:lower()
    if typelc == 'none' then
        return nil
    end

    return type
end

local function to_number(arg, default)
    if not isDefined(arg) then
        return nil
    end

    return tonumber(arg) or default
end

local function to_lower(arg, default)
    if not isDefined(arg) then
        return nil
    end

    return arg:lower():gsub(" dig site", "") or default
end

local function param_or_nil(ret, key)
    local val = ret:param(key)
    if isDefined(val) then
        return val
    else
        return nil
    end
end

local function description_smw(arg)
    if isDefined(arg) then
        return arg
    end
    return nil
end

--
-- category funcs
--
local function addcategories(args, catargs)
    local ret = {}

    -- always added
    -- table.insert(ret, 'Artefacts')

    local cat_map = {
        -- Added if the parameter has content
        defined = {
        },
        -- Added if the parameter has no content
        notdefined = {
            chronotes = 'Missing chronotes amount for artefact',
            culture = 'Missing culture for artefact',
            digsite = 'Missing dig site for artefact',
            excavationhotspot = 'Missing excavation hotspot for artefact',
            description = 'Missing description for artefact',
        },
    }

    -- Run and add mapped categories
    for n, v in pairs(cat_map.defined) do
        if catargs[n] and catargs[n].one_defined then
            table.insert(ret, v)
        end
    end
    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
        end
    end

    -- combine table and format category wikicode
    for i, v in ipairs(ret) do
        if v ~= '' then
            ret[i] = string.format('[[Category:%s]]', v)
        end
    end

    return table.concat(ret, '')
end

--
-- main
--

function p.render(ret, artefact)
    ret:addRow {
        { tag = 'th', content = artefact.name, colspan = 12, class = 'infobox-header' }
    }
    ret:pad(12)

    ret:addRow {
        { tag = 'th', content = '[[Chronotes]]' .. ref('This is the amount for trading in the artefact at the listed [[collectors]]. A part of the collections give an additional amount of chronotes upon completion. The amount in the parentheses is the amount obtained when donating to the [[museum donation bin]], which will give only 40% of the amount one would get from a collector.'), colspan = 5 },
        { tag = 'td', content = chronotes_disp(artefact.chronotes), colspan = 7 },
    }

    ret:addRow {
        { tag = 'th', content = 'Culture', colspan = 5 },
        { tag = 'td', content = culture_disp(artefact.culture), colspan = 7 },
    }

    ret:addRow {
        { tag = 'th', content = '[[Dig sites|Dig site]]', colspan = 5 },
        { tag = 'td', content = dig_site_disp(artefact.dig_site), colspan = 7 },
    }

    ret:addRow {
        { tag = 'th', content = '[[Excavation hotspots|Excavation hotspot]]', colspan = 5 },
        { tag = 'td', content = excavation_hotspot_disp(artefact.hotspot), colspan = 7 },
    }

    ret:addRow {
        { tag = 'th', content = '[[Collections]]', colspan = 5 },
        { tag = 'td', content = collections_disp(artefact.collections), colspan = 7 },
    }

    ret:addRow {
        { tag = 'th', content = 'Description', colspan = 5 },
        { tag = 'td', content = artefact.description, colspan = 7 },
    }
    ret:pad(12)

    local ref_list = mw.getCurrentFrame():extensionTag('references', '', { group = REF_GROUP })
    ret:append(ref_list)
end

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        -- General infomation
        { name = 'artefact', func = { name = artefact_args, params = { 'artefact', 'name' }, flag = 'd' } },
        { name = 'culture', func = { name = culture_args, params = { 'culture', 'alignment' }, flag = 'd' } },
        { name = 'culture_smw', func = { name = culture_smw, params = { 'culture' }, flag = 'd' } },
        { name = 'digsite', func = to_lower },
        { name = 'digsite_smw', func = { name = dig_site_smw, params = { 'digsite' }, flag = 'd' } },
        { name = 'excavationhotspot', func = hotspot_args },
        { name = 'excavationhotspot_smw', func = { name = hotspot_smw, params = { 'excavationhotspot' }, flag = 'd' } },
        { name = 'chronotes', func = to_number },
        { name = 'description', func = 'has_content' },
        { name = 'description_smw', func = { name = description_smw, params = { 'description' }, flag = 'd' } },
        { name = 'in_collections', func = { name = get_collections_list, params = { 'artefact' }, flag = 'd' } }
    }

    ret:customButtonPlacement(true)
    ret:setDefaultVersionSMW(true)

    ret:create()
    ret:cleanParams()

    ret:addButtonsCaption()

    ret:useSMWSubobject {
        culture_smw = 'Culture',
        digsite_smw = 'Dig site',
        excavationhotspot_smw = 'Excavation hotspot',
        chronotes = 'Chronotes',
        description_smw = 'Description'
    }

    ret:useSMWOne {
        in_collections = 'Included in collection'
    }
    
    ret:useBucket('infobox_artefact', {
    	culture_smw = 'culture',
    	digsite_smw = 'dig_site',
    	excavationhotspot = 'excavation_hotspot',
        chronotes = 'chronotes',
		description_smw = 'description',
		in_collections = 'in_collections'
    })

    ret:defineName('Infobox Artefact')
    ret:defineLinks({ hide = true })
    ret:addClass('infobox-artefact left-info')

    local artefact_name = param_or_nil(ret, 'artefact')
    local artefact = {
        name = artefact_name,
        culture = param_or_nil(ret, 'culture'),
        dig_site = param_or_nil(ret, 'digsite'),
        hotspot = param_or_nil(ret, 'excavationhotspot'),
        chronotes = param_or_nil(ret, 'chronotes'),
        description = param_or_nil(ret, 'description'),
        collections = p.ask_for_collections(artefact_name)
    }

    p.render(ret, artefact)

    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end
    ret:finish()
    return ret:tostring()
end

local function ask_for_artefact(artefact_name)
	local result = bucket('infobox_artefact').select('culture','dig_site','excavation_hotspot','chronotes','description').where('page_name', artefact_name).limit(1).run()

    if result ~= nil and #result >= 1 then
        local artefact = result[1]
        artefact.hotspot = artefact.excavation_hotspot
        artefact.name = artefact_name
        local _, found = arr.find(culture_names, function(culture)
            return culture.smw == artefact.culture
        end)
        artefact.culture = found
        _, found = arr.find(dig_site_names, function(dig_site)
            return dig_site.link == artefact.dig_site
        end)
        artefact.dig_site = found
        artefact.collections = p.ask_for_collections(artefact_name)
        return artefact
    end

    return nil
end

function artefact_args(artefact, name, arg1)
    if infobox.isDefined(artefact) then
        return artefact
    elseif infobox.isDefined(name) then
        return name
    elseif infobox.isDefined(arg1) then
        return arg1
    else
        return error('Please provide a valid artefact name')
    end
end

function p.artefact_page(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'artefact', func = { name = artefact_args, params = { 'artefact', 'name', '1' }, flag = 'd' } },
    }
    ret:cleanParams()

    local artefact = ask_for_artefact(ret:param("artefact"))

    ret:customButtonPlacement(true)
    ret:create()
    ret:cleanParams()

    ret:defineLinks({ hide = true })

    ret:defineName('Infobox Artefact page')
    ret:addClass('infobox-artefact-page left-info')

    if artefact ~= nil then
        p.render(ret, artefact)
    else
        return error('Failed to find data for given artefact name')
    end

    ret:finish()
    return ret:tostring()
end

return p
-- </nowiki>