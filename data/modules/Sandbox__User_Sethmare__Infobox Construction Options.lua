local p = {}

local REVIEWED = 'User:Sethmare/Sandbox/Construction/Reviewed Infobox Construction Options'

-- "[[Parlour]], [[dungeon|Dungeon]]" -> "parlour", "dungeon" (lowercased keys)
local function splitRooms(raw)
    local rooms = {}
    -- [[Target|shown]] -> shown ; [[Target]] -> Target
    raw = raw:gsub('%[%[([^%]|]*)|?([^%]]*)%]%]', function(target, shown)
        if shown ~= '' then return shown end
        return target
    end)
    raw = raw:gsub('<br%s*/?>', ',')
    for part in mw.text.gsplit(raw, '[,;\n]') do
        part = mw.text.trim(part)
        if part ~= '' then
            table.insert(rooms, mw.ustring.lower(part))
        end
    end
    return rooms
end

local function display(key)
    return mw.ustring.upper(mw.ustring.sub(key, 1, 1)) .. mw.ustring.sub(key, 2)
end

-- Runs the cheap room-only query. withFilter=true applies the options filter.
local function roomQuery(frame, withFilter)
    local qargs = {
        '',
        namespace = '0',
        uses = 'Template:Infobox Construction',
        include = '{Infobox Construction}:room',
        notlinksfrom = REVIEWED,
        mode = 'userformat',
        format = ',\n@@@%PAGE%###%INCLUDE%@@@,,',
        count = '500',
        allowcachedresults = 'true',
        cacheperiod = '3600',
    }
    if withFilter then
        qargs.includenotmatch = '/\\|\\s*options\\d*\\s*=/i'
    end
    return frame:callParserFunction{ name = '#dpl', args = qargs }
end

-- DPL output looks like: @@@Page###%INCLUDE%@@@ROOM@@@Page###%INCLUDE%@@@ROOM...
-- Returns a list of { page = ..., rooms = {...} } in output order.
local function parseResults(raw)
    local tokens = {}
    for t in mw.text.gsplit(raw, '@@@', true) do
        table.insert(tokens, t)
    end
    local results = {}
    local i = 2
    while i <= #tokens do
        local page = mw.text.trim((tokens[i]:match('^(.-)###')) or '')
        local roomRaw = tokens[i + 1] or ''
        if page ~= '' then
            table.insert(results, { page = page, rooms = splitRooms(roomRaw) })
        end
        i = i + 2
    end
    return results
end

function p.main(frame)
    local args = frame.args
    local showroom = args.showroom and mw.ustring.lower(mw.text.trim(args.showroom)) or ''
    local offset = tonumber(args.offset) or 0
    local boxcount = tonumber(args.boxcount) or 25

    local rawA = roomQuery(frame, true)   -- options filter ON
    local rawB = roomQuery(frame, false)  -- options filter OFF (every page)

    if args.debug == 'yes' then
        return '<pre>' .. mw.text.nowiki(rawA) .. '</pre>'
    elseif args.debug == 'all' then
        return '<pre>' .. mw.text.nowiki(rawB) .. '</pre>'
    end

    -- Which pages have a room when the filter is off?
    local hasRoomUnfiltered = {}
    for _, r in ipairs(parseResults(rawB)) do
        if #r.rooms > 0 then
            hasRoomUnfiltered[r.page] = true
        end
    end

    -- Group pages by room (a page appears under every room it lists)
    local groups, order = {}, {}
    local excludedCount = 0
    local NOROOM = 'no room found (check)'
    local function add(room, page)
        if not groups[room] then
            groups[room] = {}
            table.insert(order, room)
        end
        table.insert(groups[room], page)
    end

    for _, r in ipairs(parseResults(rawA)) do
        if #r.rooms > 0 then
            local seen = {}
            for _, room in ipairs(r.rooms) do
                if not seen[room] then
                    seen[room] = true
                    add(room, r.page)
                end
            end
        elseif hasRoomUnfiltered[r.page] then
            -- Blank only because the options filter rejected it: hide it
            excludedCount = excludedCount + 1
        else
            -- Blank either way: no usable "room" parameter, so keep it visible
            add(NOROOM, r.page)
        end
    end
    table.sort(order)

    -- Output
    local out = {}
    if excludedCount > 0 then
        table.insert(out, "''" .. excludedCount .. " pages hidden because they already have an options parameter.''\n")
    end

    for _, room in ipairs(order) do
        local pages = groups[room]
        table.sort(pages)
        local isShown = (room == showroom)

        -- Collapsed rooms are narrow so the expand link sits next to the name.
        -- The selected room starts expanded and full width.
        if isShown then
            table.insert(out, '<div class="mw-collapsible">')
        else
            table.insert(out, '<div class="mw-collapsible mw-collapsed" style="max-width:22em;">')
        end
        table.insert(out, "<div style='font-weight:bold; font-size:120%;'>"
            .. display(room) .. ' (' .. #pages .. ')</div>')
        table.insert(out, '<div class="mw-collapsible-content">')
        for _, pg in ipairs(pages) do
            table.insert(out, '* [[' .. pg .. ']]')
        end

        -- Infoboxes only for the selected room
        if isShown then
            table.insert(out, "\n''Infoboxes for items " .. (offset + 1) .. '–'
                .. math.min(offset + boxcount, #pages) .. ":''")
            for n = offset + 1, math.min(offset + boxcount, #pages) do
                local pg = pages[n]
                table.insert(out, "<div style='clear:both;'></div>")
                table.insert(out, "<div>'''[[" .. pg .. "]]'''</div>")
                table.insert(out, frame:callParserFunction{
                    name = '#dpl',
                    args = {
                        '',
                        title = pg,
                        include = '{Infobox Construction}',
                        mode = 'userformat',
                        allowcachedresults = 'true',
                    }
                })
            end
            table.insert(out, "<div style='clear:both;'></div>")
        end
        table.insert(out, '</div></div>')
    end

    return frame:preprocess(table.concat(out, '\n'))
end

return p