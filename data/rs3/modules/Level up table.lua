--
-- Implements [[Template:Level up table]]
--
require('Module:Mw.html extension')
local params = require('Module:Paramtest')
local p = {}

local MEM_COLS = {
	[true] = {
		wikitext = '[[File:P2P icon.png|30px|link=Members]]',
		attr = { title = 'Members only' },
		css = { cursor = 'help' },
	},
	[false] = {
		wikitext = '[[File:F2P icon.png|30px|link=Free-to-play]]',
		attr = { title = 'Free-to-play' },
		css = { cursor = 'help' },
	},
--[=[ previous method of displaying f2p/p2p column:
	[true] = {
		wikitext = 'Members',
		class = 'lvlupmem',
	},
	[false] = {
		wikitext = 'Free play',
		class = 'lvlupfree',
	},
--]=]
	header = {
		wikitext = '[[File:P2P-F2P icon.png|30px|link=]]',
		attr = { title = 'Free-to-play or Members only?' },
		css = { cursor = 'help' },
	},
}


function p.make_table(frame)
	local max_level
	local parameters = frame:getParent().args
	if not parameters['maxlevel'] then
		max_level = 99
	else
		max_level = tonumber(parameters['maxlevel'])
	end

	local lvl_ary = parameters

	-- Every table starts with this
	local ret = mw.html.create('table')
				:addClass('wikitable')
				:addClass('level-up-table')
				:addClass('sticky-header')
				:addClass('align-center-1')
			:tr()
				:th('Level')
				:th(MEM_COLS.header)
				:th{'New abilities', attr = {colspan = '2'}}

	-- Function for handling parameter names
	local function level_string(level, mems)
		local level_string = mems and "members" or "freeplay"
		if level <= 9 then
			level_string = level_string.."0"..level
		else
			level_string = level_string..level
		end
		return level_string
	end
	
	-- Function for building each row
	local function build_rows(level, freeparam, membersparam)
		if params.is_empty(freeparam) and params.is_empty(membersparam) then
			ret:tr()
				:td(level)
					:css('font-weight', 'bold')
				:td()
				:td("\n* ''No new abilities unlocked''\n")
		elseif params.is_empty(freeparam) or params.is_empty(membersparam) then
			if params.is_empty(freeparam) then
				ret:tr()
					:td(level)
						:css('font-weight', 'bold')
					:td(MEM_COLS[true])
					:td('\n'..membersparam..'\n')
			else
				ret:tr()
					:td(level)
						:css('font-weight', 'bold')
					:td(MEM_COLS[false])
					:td('\n'..freeparam..'\n')
			end
		elseif params.has_content(freeparam) and params.has_content(membersparam) then
			ret:tr()
				:td{level, attr = {rowspan = '2'}}
					:css('font-weight', 'bold')
				:td(MEM_COLS[false])
				:td('\n'..freeparam..'\n')
			:tr()
				:td(MEM_COLS[true])
				:td('\n'..membersparam..'\n')
		end	
	end

	-- Row(s) for "each level"
	build_rows('All', lvl_ary.freeplayall, lvl_ary.membersall)

	-- Rows for levels 1 - 99/120
	for i = 1, max_level, 1 do
		local free_param = lvl_ary[level_string(i, false)]
		local mems_param = lvl_ary[level_string(i, true)]
		build_rows(tostring(i), free_param, mems_param)
	end
	
	-- If max was 99 but data for level 120 was given, output a single additional row for 120
	if max_level < 120 then
		local free_param = lvl_ary[level_string(120, false)]
		local mems_param = lvl_ary[level_string(120, true)]
		
		if params.has_content(free_param) or params.has_content(mems_param) then
			build_rows("120", free_param, mems_param)
		end
	end
	return ret:allDone()
end

return p