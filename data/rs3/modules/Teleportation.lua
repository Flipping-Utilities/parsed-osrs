local map = require('Module:Map/templates')
local tt = require('Module:TableTools')

-- blacklist is teleport sources that are excluded from the map
local blacklist = {
    'Tele-other Lumbridge',      -- cannot use on self
    'Tele-other Camelot',        -- cannot use on self
    'Tele-other Falador',        -- cannot use on self
    'Max Guild',                 -- cannot teleport from anywhere
    'Skill portal',              -- cannot teleport from anywhere
    'Amulet of Glory (mounted)', -- cannot teleport from anywhere
    'Locator/FishGroup1',        -- page is only meant for transclusion
    'Locator/FishGroup2',        -- page is only meant for transclusion
    'Locator/HerbGroup1',        -- page is only meant for transclusion
    'Locator/HerbGroup2',        -- page is only meant for transclusion
    'Locator/LogsGroup1',        -- page is only meant for transclusion
    'Locator/LogsGroup2',        -- page is only meant for transclusion
    'Locator/LogsGroup3',        -- page is only meant for transclusion
    'Locator/LogsGroup4',        -- page is only meant for transclusion
    'Locator/OreGroup1',         -- page is only meant for transclusion
    'Locator/OreGroup2',         -- page is only meant for transclusion
    'Locator/OreGroup3',         -- page is only meant for transclusion
    'Locator/OreGroup4',         -- page is only meant for transclusion
}

--whitelist is priority for the icon shown when multiple teleports share the same destination
local whitelist = {
    'Leela\'s favour',                -- priority over teletabs
    'Master archaeologist\'s outfit', -- priority over teleport scrolls
    'Wicked hood',                    -- priority over teletabs
    'Witchdoctor mask',               -- priority over juju spiritbags
    'Hazelmere\'s signet ring',       -- priority over other luck rings
    'Slayer cape',                    -- priority over other cape variants
    'Dungeoneering cape',             -- priority over other cape variants
    'Quest Cape',                     -- priority over other cape variants
    'Manor farm Teleport',            -- priority over ardy cloak
    'Kandarin monastery Teleport',    -- priority over ardy cloak
    'Grand seed pod',                 -- priority over Master farmer
    'Master farmer hat',              -- priority over other outfits
    'Attuned crystal teleport seed',  -- priority over unattuned seed
    'Wilderness sword 4',             -- priority over augmented sword
    'Fremennik sea boots 4',          -- priority over lyre
    'Grace of the elves',             -- priority over skill portals
    'Moonclan Teleport',              -- priority over tele-group
    'Waterbirth Teleport',            -- priority over tele-group
    'Barbarian Teleport',             -- priority over tele-group
    'Khazard Teleport',               -- priority over tele-group
    'Fishing Guild Teleport',         -- priority over tele-group
    'Catherby Teleport',              -- priority over tele-group
    'Ice Plateau Teleport',           -- priority over tele-group
    'Trollheim Farm Teleport',        -- priority over tele-group
    'Grand Exchange Teleport',        -- priority over globetrotter arm guards
    'Bandit Camp Teleport',           -- priority over globetrotter arm guards
    'Clocktower Teleport',            -- priority over globetrotter arm guards
    'Gu\'Tanoth Teleport',            -- priority over globetrotter arm guards
    'Lighthouse Teleport',            -- priority over globetrotter arm guards
    'Fort Forinthry Teleport',        -- priority over globetrotter arm guards
    'Miscellania Teleport',           -- priority over globetrotter arm guards
    'Phoenix Lair Teleport',          -- priority over globetrotter arm guards
    'Pollnivneach Teleport',          -- priority over globetrotter arm guards
    'Tai Bwo Wannai Teleport',        -- priority over globetrotter arm guards
}

-- by default all icons are shown at size 24x24, which can be overwritten for certain pages
local sizelist = {
    ['Slayer cape'] = { X = 12 },
    ['Dungeoneering cape'] = { X = 12 },
    ['Quest Cape'] = { X = 12 },
    ['Nature\'s sentinel outfit'] = { X = 11 },
    ['Elder divination outfit'] = { X = 19 },
    ['Volcanic trapper outfit'] = { X = 20 },
    ['Master camouflage outfit'] = { X = 16 },
    ['Ectophial'] = { X = 11 },
    ['Wicked hood'] = { X = 19 },
    ['Grand Exchange Teleport'] = { Y = 18 },
    ['Bandit Camp Teleport'] = { Y = 18 },
    ['Clocktower Teleport'] = { Y = 18 },
    ['Gu\'Tanoth Teleport'] = { Y = 18 },
    ['Lighthouse Teleport'] = { Y = 18 },
    ['Fort Forinthry Teleport'] = { Y = 18 },
    ['Miscellania Teleport'] = { Y = 18 },
    ['Phoenix Lair Teleport'] = { Y = 18 },
    ['Pollnivneach Teleport'] = { Y = 18 },
    ['Tai Bwo Wannai Teleport'] = { Y = 18 },
    ['Big Book o\' Piracy'] = { X = 18 },
    ['J-Mod Lodestone (spell)'] = { X = 22 },
    ['Tuska Lodestone (spell)'] = { X = 22 },
    ['Yanille Lodestone (spell)'] = { X = 19 },
    ['Draynor Lodestone (spell)'] = { X = 19 },
    ['Falador Lodestone (spell)'] = { X = 19 },
    ['Varrock Lodestone (spell)'] = { X = 19 },
    ['Canifis Lodestone (spell)'] = { X = 20 },
    ['Taverley Lodestone (spell)'] = { X = 20 },
    ['Ardougne Lodestone (spell)'] = { X = 19 },
    ['Catherby Lodestone (spell)'] = { X = 19 },
    ['Tirannwn Lodestone (spell)'] = { X = 19 },
    ['Burthorpe Lodestone (spell)'] = { X = 19 },
    ['Edgeville Lodestone (spell)'] = { X = 19 },
    ['Al Kharid Lodestone (spell)'] = { Y = 21 },
    ['Lumbridge Lodestone (spell)'] = { X = 19 },
    ['Port Sarim Lodestone (spell)'] = { X = 19 },
    ['City of Um Lodestone (spell)'] = { X = 21 },
    ['Bandit Camp Lodestone (spell)'] = { Y = 21 },
    ['Eagles\' Peak Lodestone (spell)'] = { X = 20 },
    ['Seers\' Village Lodestone (spell)'] = { X = 19 },
    ['Fort Forinthry Lodestone (spell)'] = { X = 20 },
    ['Wilderness Crater Lodestone (spell)'] = { X = 21 },
}

local p = {}

function p.teleportmap(frame)
    local args = frame:getParent().args
    return p._teleportmap(args)
end

function p._teleportmap(args)
    local mapID = (args[1] and tonumber(args[1])) or (args.mapID and tonumber(args.mapID)) or 28

    local destinations = p.get_destinations(mapID)

    local formatted = p.format_destinations(destinations)

    local map_args = {
        plane = 0,
        mapID = mapID,
        width = 9999,
        height = 1000,
        mtype = 'pin',
        jagexcoords = 't',
        iconSize = '24,24',
        iconAnchor = '12,12',
        popupAnchor = '0,-12.5',
        plainTiles = 'true',
    }

    for _, result in pairs(formatted) do
        map_args[#map_args + 1] = result.map_line
    end

    --return '<pre>'..mw.text.jsonEncode(map_args, mw.text.JSON_PRETTY)..'</pre>'
    return map._maptemp(map_args, {})
end

function p.get_destinations(mapID)
    local query = bucket('coordinates')
        .where { 'mapid', mapID }
        .where { 'x', '>', 0 }
        .where { 'y', '>', 0 }
        .where { 'type', 'teleport destination' }
        .select('page_name', 'page_name_sub', 'x', 'y')
        .limit(5000)

    for _, item in ipairs(blacklist) do
        query.where { 'page_name', '!=', item }
    end

    local results = query.run()

    return results
end

-- sorted by position in whitelist, then alphabetically
local function name_sort(a, b)
    for _, item in ipairs(whitelist) do
        if item == a.page_name then
            return true
        elseif item == b.page_name then
            return false
        end
    end
    return a.page_name < b.page_name
end

local function avg(a)
    local s = 0
    local num = 0
    for _, x in ipairs(a) do
        s = s + x
        num = num + 1
    end
    return s / num
end

local function polygon_vertex_average(x, y)
    local xa, ya
    if #x == 1 then
        return x[1]
    else
        xa = avg(x)
    end

    if #y == 1 then
        return y[1]
    else
        ya = avg(y)
    end

    return xa, ya
end

function p.format_destinations(destinations)
    -- search through all results and combine any that share the same coordinates
    local formatted = {}

    for _, dest in ipairs(destinations) do
        -- Calculate the vertex average for quick fix
        local coords = dest.x and dest.y and 'x:' .. tostring(polygon_vertex_average(dest.x)) .. ',y:' .. tostring(polygon_vertex_average(dest.y))

        local name_sub = mw.text.split(dest.page_name_sub, '#')
        name_sub = name_sub[2] or ''

        if coords then
            if formatted[coords] == nil then
                formatted[coords] = {}
            end
            table.insert(formatted[coords], { page_name = dest.page_name, name_sub = name_sub })
        end
    end

    -- for each set of coordinates, construct the image, title, description
    for coords, pages in pairs(formatted) do
        table.sort(pages, name_sort)

        local title = 'title:&bull; [[' .. pages[1].page_name .. ']]'
        if pages[1].name_sub and pages[1].name_sub ~= '' then
            title = title .. ' (' .. pages[1].name_sub .. ')'
        end

        local desc = 'desc:'

        local image = p.teleport_image(pages[1].page_name)

        for i = 2, #pages do
            local page = pages[i].page_name
            local name_sub = pages[i].name_sub
            desc = desc .. '&bull; [[' .. page .. ']]'
            if name_sub and name_sub ~= '' then
                desc = desc .. ' (' .. name_sub .. ')'
            end
            if i ~= #pages then
                desc = desc .. '<br>'
            end
        end

        pages.map_line = ('%s,%s,%s,%s'):format(coords, title, desc, image)
    end

    return formatted
end

function p.teleport_image(page_name)
    --image if it is an item
    local img_item = bucket('infobox_item').where { 'page_name', page_name }.limit(1).select('image').run()
    img_item = type(img_item) == 'table' and type(img_item[1]) == 'table' and type(img_item[1].image) == 'table' and img_item[1].image[1] and string.gsub(img_item[1].image[1], '^File:', '')

    --image if it is a spell
    local img_spell = bucket('infobox_spell').where { 'page_name', page_name }.limit(1).select('json').run()
    img_spell = type(img_spell) == 'table' and type(img_spell[1]) == 'table' and img_spell[1].json and mw.text.jsonDecode(img_spell[1].json)
    img_spell = img_spell and type(img_spell.image) == 'string' and string.match(img_spell.image, 'File:.*%.png')
    img_spell = type(img_spell) == 'string' and string.gsub(img_spell, 'File:', '')
    img_spell = type(img_spell) == 'string' and string.gsub(img_spell, 'File:', '')

    --image if it is an outfit
    local img_outfit1 = string.gsub(page_name, ' outfit', ' head')
    local img_outfit2 = string.gsub(page_name, ' outfit', ' hat')
    local img_outfit3 = string.gsub(page_name, ' outfit', ' helm')
    local img_outfit_or = bucket.Or({ 'page_name', img_outfit1 }, { 'page_name', img_outfit2 }, { 'page_name', img_outfit3 })
    local img_outfit = bucket('infobox_item').where(img_outfit_or).limit(1).select('image').run()
    img_outfit = type(img_outfit) == 'table' and type(img_outfit[1]) == 'table' and type(img_outfit[1].image) == 'table' and img_outfit[1].image[1] and string.gsub(img_outfit[1].image[1], '^File:', '')

    --image if it is a familiar
    local img_familiar = bucket('infobox_monster').where { 'page_name', page_name }.limit(1).select('page_name').run()
    img_familiar = type(img_familiar) == 'table' and type(img_familiar[1]) == 'table' and type(img_familiar[1].page_name) == 'string' and img_familiar[1].page_name .. ' pouch.png'

    --image if it is a fairy ring
    local img_fairy = page_name == 'Fairy ring' and 'Portable fairy ring.png'

    --image if it is a spirit tree
    local img_tree = page_name == 'Spirit tree' and 'Spirit tree re-rooter.png'

    -- overall image
    local img = img_item or img_spell or img_outfit or img_familiar or img_fairy or img_tree or img_scenery or img_max or ''

    -- image size
    local iconSizeX = sizelist[page_name] and sizelist[page_name].X or 24
    local iconSizeY = sizelist[page_name] and sizelist[page_name].Y or 24

    img = ('iconSizeX:%s,iconSizeY:%s,iconAnchorX:%s,iconAnchorY:%s,iconWikiLink:%s'):format(iconSizeX, iconSizeY, iconSizeX / 2, iconSizeY / 2, img)
    return img
end

return p