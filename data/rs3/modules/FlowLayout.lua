local pt = require('Module:Paramtest')
local hc = pt.has_content
local p = {}

function p.main(frame)
	return p._main(frame:getParent().args)
end
function p._main(args)
	local maxw = nil
	if hc(args.maxwidth) then
		maxw = args.maxwidth
	end
	local out = mw.html.create('div')
	out:addClass('flow-box-wrapper')
	local i = 1
	while hc(args['content'..i]) do
		local content = out:tag('div')
		content:addClass('flow-box-content'):css({['max-width']=maxw})
		if hc(args['title'..i]) then
			content:tag('div'):addClass('flow-box-title'):wikitext(args['title'..i])
			content:newline()
		end
		content:wikitext(args['content'..i])
		i = i + 1
	end
	return out
end

return p