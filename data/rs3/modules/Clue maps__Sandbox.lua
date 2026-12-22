local maps = require('Module:Map')
local get_args = require('Module:Arguments').getArgs
local on_main = require('Module:Mainonly').on_main()

local p = {}

local function parse_pair(str)
    if not str then return nil, nil end
    local parts = mw.text.split(str, '%s*,%s*')
    return tonumber(parts[1]), tonumber(parts[2])
end

local function navBar(name)
    local viewSpan = mw.html.create('span')
        :attr('title', 'View this map')
        :wikitext('v')

    local talkSpan = mw.html.create('span')
        :attr('title', 'Discussion about this map')
        :wikitext('d')

    local editSpan = mw.html.create('span')
        :attr('title', 'You can edit this map. Please use the preview button before saving.')
        :wikitext('e')

    local pgtitle = mw.title.getCurrentTitle()

    local ret = mw.html.create('div')
        :addClass('amap-nav plainlinks noprint')

    if pgtitle.prefixedText ~= 'Map:' .. name then
        ret:wikitext('[[Map:' .. name .. '|' .. tostring(viewSpan) .. ']]')
            :wikitext('&nbsp;')
            :tag('span'):css('font-size', '80%'):wikitext('&bull;'):done()
            :wikitext('&nbsp;')
    end

    ret:wikitext('[' .. tostring(mw.uri.fullUrl('Map talk:' .. name)) .. ' ' .. tostring(talkSpan) .. ']')
        :wikitext('&nbsp;')
        :tag('span'):css('font-size', '80%'):wikitext('&bull;'):done()
        :wikitext('&nbsp;')
        :wikitext('[' .. tostring(mw.uri.fullUrl('Map:' .. name, 'action=edit')) .. ' ' .. tostring(editSpan) .. ']')

    return ret
end

local function genMap(args, rows)
    local opts = {
        mapID = args.mapID or 28, -- surface
        plane = tonumber(args.plane) or 0,
    }

    local featCol = {}

    for _, row in ipairs(rows) do
        local x = row.x_coordinate
        local y = row.y_coordinate
        local mapID = row.map_id
        local plane_val = row.plane

        if x and y then
            local pointOpts = {
                mapID = mapID or opts.mapID,
                plane = tonumber(plane_val) or opts.plane
            }

            local clue_type = row.clue_type or 'scan'
            local clue_icon = clue_type .. ' clue'

            local clue_val = row.clue

            -- Use clue as popup title, fall back based on clue type
            local popup_title
            if clue_type == 'scan' or clue_type == 'compass' then
                popup_title = clue_val or row.title or row.location or row.group or 'Location'
            else
                popup_title = clue_val or row.solution or row.location or
                    (clue_type:gsub('^%l', string.upper) .. ' clue')
            end

            local desc_parts = {}
            -- For map clues, show clueimage (the clue scroll image) if available
            if clue_type == 'map' and row.clueimage then
                table.insert(desc_parts, string.format('[[%s]]', row.clueimage))
            end
            if row.image then
                table.insert(desc_parts, string.format('[[%s]]', row.image))
            else
                table.insert(desc_parts, '[[Special:Upload|Please upload an image!]]')
            end
            local desc_text = row.solution or row.location
            if desc_text then
                table.insert(desc_parts, desc_text)
            end
            table.insert(desc_parts, string.format('(%s,%s)', x, y))

            local title
            if clue_val then
                title = string.format('[[%s#%s|%s]]', row.page_name, clue_val, popup_title)
            else
                title = popup_title
            end

            local ftargs = {
                title = title,
                description = table.concat(desc_parts, '<br>'),
                icon = clue_icon,
                radius = '6',
                r = '6',
                jagexCoords = true,
            }

            table.insert(featCol, maps.featIcon(ftargs, pointOpts, { x = x, y = y }))
        end
    end

    local mapopts = {
        x = args.x,
        y = args.y,
        width = args.width or 600,
        height = args.height or 600,
        mapID = opts.mapID,
        plane = opts.plane,
        zoom = args.zoom or 2,
        align = ((args.maponly and args.align) or 'center'):gsub('centre', 'center'),
        group = args.group,
        text = args.caption,
        frameless = not args.caption and '' or nil,
        plainTiles = args.noicons and 'true' or 'false',
        mapVersion = args.mapVersion,
    }

    return {
        type = 'FeatureCollection',
        features = featCol
    }, mapopts
end

local function getData(args)
    if not args.cluepages then
        return {}
    end

    local orwheres = {}
    for pg in string.gmatch(args.cluepages, '[^,]+') do
        table.insert(orwheres, { 'page_name', pg })
    end

    local rows = bucket('clue')
        .select(
            'page_name',
            'clue_type',
            'clue',
            'title',
            'solution',
            'location',
            'image',
            'x_coordinate',
            'y_coordinate',
            'map_id',
            'plane',
            'type_data'
        )
        .where(bucket.Or(unpack(orwheres)))
        .limit(args.limit or 5000)
        .run()

    for _, row in ipairs(rows) do
        for k, v in pairs(row) do
            if type(v) == 'table' then
                row[k] = v[1]
            end
        end

        row.type_data = row.type_data and mw.text.jsonDecode(row.type_data) or {}
        row.group = row.type_data.group
        row.clueimage = row.type_data.clueimage
    end

    return rows
end

function p.main(frame)
    local args = get_args(frame)

    local cx, cy = parse_pair(args.center)
    args.x = args.x or cx
    args.y = args.y or cy

    local dw, dh = parse_pair(args.dimensions or args.size)
    args.width = args.width or dw
    args.height = args.height or dh

    local rows = getData(args)
    local ftjson, mapopts = genMap(args, rows)
    local mapframe = tostring(mw.html.create('mapframe')
        :attr(mapopts):newline():wikitext(mw.text.jsonEncode(ftjson)):newline())

    if args.nopreprocess then
        return mapframe
    end

    local intmap = mw.getCurrentFrame():preprocess(mapframe)

    if args.maponly then
        return intmap
    end

    local title = args.title or 'Add a title!'
    local width = args.width or 600
    local class = 'advanced-map'
    local nsp = mw.title.getCurrentTitle().namespace

    -- set alignment class (not in map namespace)
    local valid_align = { left = true, right = true }
    local align = args.align and args.align:lower()

    if nsp ~= 118 and valid_align[align] then
        class = class .. ' amap-' .. align
    end

    -- optional drop shadows for pins/imgs
    local valid_shadow = { dark = true, light = true }
    local shadow = args.shadows and args.shadows:lower()
    if valid_shadow[shadow] then
        class = class .. ' amap-drop' .. shadow
    end

    local ret = mw.html.create('div')
    ret:addClass(class)
        :css({ width = width .. 'px' })

    -- Add navigation buttons to top left like navbox	
    if args.name then
        ret:node(navBar(args.name))
    end

    if string.find(title, '%[%[') then
        ret:tag('div'):addClass('amap-title')
            :wikitext(title)
            :done()
    else
        ret:tag('div'):addClass('amap-title')
            :tag('span'):wikitext(title):done()
            :done()
    end
    ret:tag('div')
        :addClass('amap-map')
        :wikitext(intmap)
        :done()

    local categories = {}

    if on_main then
        table.insert(categories, '[[Category:Pages using advanced maps]]')
        for cat in mw.text.gsplit(args.pgcats or '', '%s*,%s*') do
            if cat ~= '' then
                table.insert(categories, '[[Category:' .. cat .. ']]')
            end
        end
    elseif nsp == 118 then
        table.insert(categories, '[[Category:Advanced maps]]')
        for cat in mw.text.gsplit(args.mapcats or '', '%s*,%s*') do
            if cat ~= '' then
                table.insert(categories, '[[Category:' .. cat .. ']]')
            end
        end
    end

    return tostring(ret) .. table.concat(categories)
end

return p