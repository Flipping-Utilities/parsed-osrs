local pt = require('Module:Paramtest')
local dt = pt.default_to
local p = {}

function make_msgbox(text1, text2, img, noproj)
	local out = mw.html.create('table')
	out:addClass('messagebox r2r-project obsolete plainlinks')
	local tr = out:tag('tr')
	tr:tag('td'):cssText('width: 40px;'):wikitext('[[File:'..img..'|30x30px|center|link=]]'):done()
	local td = tr:tag('td')
	td:wikitext("'''",text1,"'''")
			:tag('div')
				:cssText('font-size:0.85em; line-height:1.45em; clear:both;')
				:wikitext(text2)
				:done()
	if not noproj then
		td:tag('div')
			:cssText('font-size:0.85em; line-height:1.45em; clear:both;')
			:wikitext('For more details, see the [[RuneScape:Road to Restoration projects|Road to Restoration projects]].')
			:done()
	end
	return out
end

function make_inline(text1, text2)
	local out = mw.html.create('sup')
		out:addClass('noprint fact')
			:wikitext('&#91;')
			:tag('span')
				:addClass('fact-text hover-text')
				:attr('title', text2)
				:wikitext(text1)
				:done()
			:wikitext('&#93;')
	return out
end

function save_to_bucket(template, reason)
	local ns = mw.title.getCurrentTitle().namespace
	if ns == 0 or ns == 116 or ns == 118 then
		bucket('maintenance_templates').put({template=template,reason=reason})
	end
end

function p.msgbox(frame)
	local fargs = frame.args
	local args = frame:getParent().args
	local img = fargs.image
	local text1 = fargs.text
	local noproj = fargs.noproj == 'true'
	local reason = dt(args[1], "no reason given")
	local text2 = "Reason: ''"..reason.."''"
	save_to_bucket(fargs.template, reason)
	return make_msgbox(text1, text2, img, noproj)
end

function p.inline(frame)
	local fargs = frame.args
	local args = frame:getParent().args
	local text1 = fargs.text
	local titleintro = dt(fargs.titleintro, '')
	local reason = dt(args[1], "no reason given")
	local text2 = reason
	if titleintro ~= '' then
		text2 = titleintro ..' '.. text2
	end
	save_to_bucket(fargs.template, reason)
	return make_inline(text1, text2)
end

return p