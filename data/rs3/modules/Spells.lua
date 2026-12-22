local spells = mw.loadData('Module:Spells/data')
local hc = require('Module:Paramtest').has_content

local p = {}

function p.main(frame)
	return p._main(frame:getParent().args[1], not hc(frame:getParent().args[2]))
end

function p._main(spell, linked)
	spell = string.lower(tostring(spell))
	local sdata = spells[spell]
	if not sdata then
		return 'Invalid spell: '..spell
	end
	local link = ''
	if linked then
		link = string.format(' [[%s]]', sdata.link)
	end
	return string.format('[[File:%s.png|link=%s|30x30px|frameless]]%s', sdata.image, sdata.link, link)
end

return p