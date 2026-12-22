local p = {}

local lang = mw.getContentLanguage()
local rotations = require('Module:Rotations')
local yesno = require('Module:Yesno')
require( "Module:Mw.html extension" )

local seconds_in_minute = 60
local events = {
    { name = 'Spider Swarm',				duration = 5,	special = false },
    { name = 'Unnatural Outcrop',			duration = 5,	special = false },
    { name = 'Stryke the Wyrm', 			duration = 5,	special = true },
    { name = 'Demon Stragglers',			duration = 5,	special = false },
    { name = 'Butterfly Swarm', 			duration = 5,	special = false },
    { name = 'King Black Dragon Rampage',	duration = 5,	special = true },
    { name = 'Forgotten Soldiers',			duration = 5,	special = false },
    { name = 'Surprising Seedlings',		duration = 5,	special = false },
    { name = 'Hellhound Pack',				duration = 5,	special = false },
    { name = 'Infernal Star',				duration = 10,	special = true },
    { name = 'Lost Souls',					duration = 5,	special = false },
    { name = 'Ramokee Incursion',			duration = 5,	special = false },
    { name = 'Displaced Energy',			duration = 5,	special = false },
    { name = 'Evil Bloodwood Tree', 		duration = 15,	special = true },
}

-- The events schedule begins at 11:00 game time on 17 October 2022 and loops infinitely.
-- Adjusted when WildWyrm was added on 5 December 2024
local rotation_start_time = os.time{ year = 2024, month = 2, day = 5, hour = 7 }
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

local function get_event_idx( event )
	for i, v in ipairs( events ) do
		if v.name == event then
			return i
		end
	end
	
	return nil
end

--[[

--]]
function p.simple_table_minutes(rotation_names, interval, offset, float, page)
    local total_rots = #rotation_names
    local rotation, next = rotations.rotation_minutes(interval, total_rots, offset)
    float = float or 'right'
    local next_special = nil

    local ret_table = mw.html.create('table')
        :addClass('wikitable align-center-1 align-right-2 wfe-rotations')
        :css{
            ['margin'] = '3px',
            ['float'] = float,
            ['clear'] = float,
        }
        :tag('caption'):wikitext('Current rotation'):done()
        :tr()
        	:th():wikitext('Event')
        	:th():wikitext('Time<br>(UTC)')
    
    for i, v in ipairs(rotation_names) do
        local name = string.format( "[[%s#%s|%s]]", page, v.name, v.name )
        if v.special then
            name = name .. "<br>''<small>Special</small>''"
            ns = timestamp_of(i, 1, interval, rotation, next, total_rots) - os.time()
            if next_special == nil or ns < next_special then
            	next_special = ns
            end
        end

        local table_class = status_class(i, interval, rotation, next, v.duration, total_rots)
        ret_table
        	:tr{ class = table_class }
        		:td( name )
				:td( "<small>" .. time_of(i, interval, rotation, next, v.duration, total_rots) .. "</small>" )
    end
    
    ret_table
    	:tr()
    		:td{ "'''Next: <time class=\"wfe-next\">" .. next .. ' ' .. rotations.plural('minute', next) .. "</time>'''", attr = { colspan = "2" } }
        
    local hours = math.floor(next_special / 3600)
    local mins = math.floor(next_special % 3600 / 60)
    local next_special_text = string.format(
    	"'''Next special: <time class=\"wfe-next-spec\">%s %s</time>'''",
    	hours > 0 and (hours .. " " .. rotations.plural("hour", hours) .. " ") or "",
    	mins .. " " .. rotations.plural("minute", mins)
	)
    
    local td = ret_table
    	:tr()
    		:td{ next_special_text, attr = { colspan = "2" } }
    rotations.add_purge2(ret_table, td)
    
    return ret_table:allDone()
end

--[============[
--	Wilderness Flash Events
--]============]
function p.show_table(frame)
    local args = frame:getParent().args
    local float = args['float'] or args[1]

    return p.simple_table_minutes(events, rotation_interval, rotation_mins_offset, float, "Wilderness Flash Events")
end

function p.future_table_minutes(event, sequence, total_rots, interval, offset, next_count, per_row, show_title)
    local rotation, next_in = rotations.rotation_minutes(interval, total_rots, offset)
    local next_remains = next_count - 1 -- one is displayed in a larger cell on the left
    local num_rows = math.ceil(next_remains / per_row)
    local nextevent = datetime_of(sequence, 1, interval, rotation, next_in, total_rots)
    local ret_table = mw.html.create('table')
        :addClass('wikitable text-align-center')
        :css{
            ['margin'] = '3px',
        }
	
	-- Caption above table
    if show_title then
        ret_table
        	:tag('caption'):wikitext('Rotation schedule'):done()
    end

	-- Active indicator row across top
    if is_active(sequence, interval, rotation, next_in, event.duration) then
        ret_table
        	:tr()
        		:td{ "It is now active!", class = "table-bg-green", attr = { colspan = 1 + per_row } }
    end


	-- Table headers
    ret_table
    	:tr()
    		:th{ "Next", class = "table-bg-yellow" }
			:th{ "Upcoming", attr = { colspan = per_row } }


	-- First table row; begins with the rowspanned "Next" cell on the left
    local tr = ret_table:tr()
    tr:td{
    	string.format(
    		"%s<br>%s%s%s",
    		nextevent,
    		'<span class="countdown" data-options="no-zeros" data-end="stop"><span class="countdowndate">',
    		lang:formatDate('F d Y H:i', nextevent),
    		' UTC</span><span class="nocountdown">Enable JS for countdown</span></span>'
		),
        attr = { rowspan = num_rows },
        class = "table-bg-yellow",
    }

	-- "Upcomming" cells on the right
    for i = 2, next_count do
    	-- Add cell to row
        tr:td( datetime_of(sequence, i, interval, rotation, next_in, total_rots) )
        
        -- If per_row cells have been added and more remain, start a new row
        if ( i - 1 ) % per_row == 0 and i < next_count then
            tr = ret_table:tr()
        end
    end

    return ret_table
end

function p.future_table(frame)
    local args = frame:getParent().args
    local event = args['event']
    local next_count = tonumber(args['next']) or 13
    local per_row = tonumber(args['per_row']) or 4
    local show_title = yesno(args['show_title'] or "yes")
    local idx = get_event_idx( event ) or error( "Invalid event name specified: " .. event )

    return p.future_table_minutes(events[idx], idx, #events, rotation_interval, rotation_mins_offset,
        next_count, per_row, show_title)
end

function p.map_icon_lookup(frame)
    local args = frame:getParent().args
    local event = args['event']
    local seqnum = get_event_idx( event ) or error( "Invalid event name specified: " .. event )
    local event = events[seqnum]
    local rotation, next_in = rotations.rotation_minutes(rotation_interval, #events, rotation_mins_offset)
    	
    if is_active(seqnum, rotation_interval, rotation, next_in, event.duration) then
    	return "greenPin"
    elseif seqnum == (rotation % #events) + 1 then
    	return "yellowPin"
    elseif event.special then
    	return "magentaPin"
    else
    	return "bluePin"
    end
end

function p.main(frame)
    return p.show_table(frame)
end

return p