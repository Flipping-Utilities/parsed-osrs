-- <nowiki>
--------------------------
-- Module for [[Template:Infobox Miniquest]]
--------------------------

local p = {}

-- "imports"
local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local infoquest = require('Module:Infobox Quest')

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	infoquest.defineParams(ret, 'miniquest')
	infoquest.setup(ret)
	infoquest.useBucket(ret)

	ret:defineName('Infobox Miniquest')
	infoquest.display(ret, 'miniquest')

	ret:finish()
	if onmain() then
		local allargs = ret:param('all')
		local catargs = ret:categoryData()
		ret:wikitext(infoquest.addcategories(allargs, catargs, 'miniquest'))
	end
	return ret:tostring()
end

return p
-- </nowiki>