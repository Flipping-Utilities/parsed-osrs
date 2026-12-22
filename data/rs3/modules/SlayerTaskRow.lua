local p = {}

local yesno = require('Module:Yesno')

function p.main(frame)
	local args = frame:getParent().args
	local ret = mw.html.create('tr')
	local cluster = args['cluster']

	if not yesno(cluster) then
		ret:tag('td'):wikitext(args[1]):done()
			:tag('td'):wikitext(args[2]):done()
			:tag('td'):wikitext(args[3]):done()
			:tag('td'):wikitext(args[4]):done()
			:tag('td'):wikitext(args[5]):done()
			:tag('td'):wikitext(args[6]):done()
			:tag('td'):wikitext(args[7]):done()
	else
		ret:tag('td'):wikitext(args[1]):done()
			:tag('td'):wikitext(args[2]):done()
			:tag('td'):attr('colspan', args['colspan'] or 4):wikitext(args[3]):done()
			:tag('td'):wikitext(args[4]):done()
	end

	return ret
end

return p