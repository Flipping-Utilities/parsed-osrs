local hc = require('Module:Paramtest').has_content
local p = {}
local lang = mw.getContentLanguage()

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	local dt = args[1]
	return p._parse(dt)
end

function p._parse(dt)
	if not hc(dt) then
		return 0
	end

	dt = mw.getCurrentFrame():preprocess(dt)
	dt = mw.text.trim(dt)
	dt = dt:gsub('%[%[[cC]ategory:.-%]%]', '')
	dt = dt:gsub('[][]', '')
	dt = mw.text.unstrip(dt)

	return lang:formatDate('U', dt)
end

function p.table(frame)
	local u = p._main(frame:getParent().args)
	return 'data-sort-value="'..u..'"'
end

return p