local p = {}

local rotations = require('Module:Rotations')
local yesno = require('Module:Yesno')

local seconds_in_minute = 60
local lang = mw.language.new('en')

-- The events schedule begins at 11:30 game time on 16 December 2023 and loops infinitely.
local rotation_start_time = os.time { year = 2023, month = 10, day = 16, hour = 11, min = 30 }
local rotation_mins_offset = -rotations.to_minutes(rotation_start_time)
local rotation_interval = 60

local function is_active(i_rot, interval, curr_rot, next_in, duration)
    return (i_rot == curr_rot and interval - next_in < duration)
end

local function status_class(i_rot, interval, curr_rot, next_in, duration, total_rots)
    if is_active(i_rot, interval, curr_rot, next_in, duration) then
        return 'table-bg-green'
    elseif i_rot == (curr_rot % total_rots) + 1 then
        return 'table-bg-yellow'
    else
        return 'table-bg-grey'
    end
end


local function time_of(i_rot, interval, curr_rot, next_in, duration, total_rots)
    local increment = interval * ((i_rot - curr_rot - 1) % total_rots)
    local s = os.time() + seconds_in_minute * (next_in + increment)
    if is_active(i_rot, interval, curr_rot, next_in, duration) then
        return 'Now!'
    else
        return lang:formatDate('H:i', '@' .. s, nil)
    end
end

local function timestamp_of(i_rot, next_n_rot, interval, curr_rot, next_in, total_rots)
	local increment = interval * ((i_rot - curr_rot - 1) % total_rots + total_rots * (next_n_rot - 1))
    return os.time() + seconds_in_minute * (next_in + increment)
end

local function datetime_of(i_rot, next_n_rot, interval, curr_rot, next_in, total_rots)
    local s = timestamp_of(i_rot, next_n_rot, interval, curr_rot, next_in, total_rots)
    return lang:formatDate('D, j M, H:i', '@' .. s, nil)
end

local function page_link(page)
    return "[[" .. page .. "]]"
end

--[[

--]]
function p.simple_table_minutes(rotation_names, interval, offset, float)
    local total_rots = #rotation_names
    local rotation, next = rotations.rotation_minutes(interval, total_rots, offset)
    local align = 'center'
    float = float or 'right'

    local ret_table = mw.html.create('table')
        :addClass('wikitable')
        :css({
            ['text-align'] = align,
            ['margin'] = '3px',
            ['float'] = float,
            ['clear'] = float,
        })
        :tag('caption')
        :wikitext('Current rotation')
        :done()
    local tr, td
    for i, v in ipairs(rotation_names) do
        local name = page_link(v[1])
        local duration = v[2]

        local td_class = status_class(i, interval, rotation, next, duration, total_rots)
        tr = ret_table:tag('tr')
        tr:tag('td'):addClass(td_class)
            :wikitext(name)
            :done()
            :done()
            :done()

        tr:tag('td')
            :addClass(td_class)
            :css({
                ['text-align'] = 'right',
                ['font-size'] = '80%',
            })
            :wikitext(time_of(i, interval, rotation, next, duration, total_rots))
    end
    td = ret_table:tag('tr'):tag('td')
    td:css('text-align', 'center')
        :attr('colspan', 2)
        :wikitext("'''Next: " .. next .. ' ' .. rotations.plural('minute', next) .. "'''")
        :done()
        :done()      

	rotations.add_purge2(ret_table, td)
    return ret_table
end

--[============[
--	Pumpkin Parties
--]============]
function p.show_table(frame)
    local events = {
        { 'Draynor Village', 5 },
        { 'Fort Forinthry', 5 },
        { 'City of Um', 5 }
    }

    local args = frame:getParent().args
    local float = args['float'] or args[1]

    return p.simple_table_minutes(events, rotation_interval, rotation_mins_offset, float)
end

function p.main(frame)
    return p.show_table(frame)
end

return p