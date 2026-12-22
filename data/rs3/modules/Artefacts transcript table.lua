require('Module:Mw.html extension')
local Tables = require('Module:Tables')

local p = {}

function p.main(frame)
	local args = frame:getParent().args
	local ret = mw.html.create('table')
		:addClass("wikitable sticky-header")

	local b = bucket('infobox_artefact')
		.select('page_name', 'description')
		.where('Category:Artefacts')
		.where('description', '!=', bucket.Null())
		.orderBy('page_name')
	
	b.printSQL()

	local data = b.run()
	mw.logObject(data)
	local header = {
		"Artefact",
		"Description"
	}
	Tables._row(ret:tr(), header, true)
	
	for _, line in ipairs(data) do
		local row = {
			"[["..line.page_name.."]]",
			line.description
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

return p