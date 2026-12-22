require('Module:Mw.html extension')
local IDListUtils = require('Module:IDListUtils')
local Tables = require('Module:Tables')
local addcommas = require('Module:Addcommas')._add

local p = {}

function p.main(args)
	local bucket_builder = {
		bucket_name='infobox_scenery',
		fields={'object_id', 'page_name', 'examine'},
		wheres={'examine', '!=', bucket.Null()}
	}
	local results = IDListUtils.fetchQuery(bucket_builder, 'object_id')
	local data = {}
	local i = 1
	for key, _ in pairs(results) do
		data[i] = mw.text.jsonDecode(key)
		i = i + 1
	end
	table.sort(data, function (a, b) return a.object_id < b.object_id end)
	return p.build_table(data)
end

function p.build_table(data)
	local ret = mw.html.create('table')
		:addClass("wikitable sticky-header")
	
	local header = {
		"Object ID",
		"Page",
		"[[Examine]]"
	}
	Tables._row(ret:tr(), header, true)
	
	for _, line in ipairs(data) do
		local row = {
			addcommas(line.object_id),
			"[["..line.page_name.."]]",
			line.examine
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

return p