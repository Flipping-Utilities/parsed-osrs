-- <nowiki>
local icons = mw.loadData('Module:Map/icons')

local p = {}

function p.main()
	local ret = mw.html.create('table')
	ret	:addClass('wikitable sortable')
		:tag('tr')
			:tag('th'):wikitext('Icon'):done()
			:tag('th'):wikitext('Name / Alias'):done()
			:tag('th'):wikitext('Size<br>Anchor'):done()
		:done()
	
	for i,v in pairs(icons) do
		ret	:tag('tr')
				:tag('td'):wikitext( string.format('[[File:%s|%sx%spx|link=]]', v.icon, math.ceil(v.iconSize[1]), math.ceil( v.iconSize[2])) ):done()
				:tag('td'):wikitext( '<i>'..i..'</i>' )
				:tag('td'):wikitext( string.format('%s X %s<br>%s X %s', v.iconSize[1], v.iconSize[2], v.iconAnchor[1], v.iconAnchor[2]) )
			:done()
	end
	
	return ret
end

return p