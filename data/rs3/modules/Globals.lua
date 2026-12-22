-- Implements [[Template:Globals]]
require("strict")
 
local p = {}

local globals = mw.loadData('Module:Globals/data')
local getArgs = require("Module:Arguments").getArgs;
local opairs = require('Module:Utils').opairs
 
function p.main(frame)
	local args = type(frame) == "string"
		and { frame } or getArgs(frame);
	local global = args[1] -- The arg that was passed

	if (globals[global] ~= nil) then
		return globals[global][2]
	end

	return '<strong class="error">undefined</strong>'
end

function p.doc_list()
	local ret_table = ''
	
	for k,v in opairs(globals) do
		ret_table = ret_table..'*<tt>' .. k .. '</tt> &mdash; returns ' .. v[1] .. '\n'
	end
	
	ret_table = ret_table:sub(1, -2)
	
	return ret_table
end
 
return p