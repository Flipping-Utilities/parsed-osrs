-- <nowiki>
local p = {}

function p.main(frame)
	local args = frame.args
	local str = args['string'] or ''
	return p._main(str)
end

function p._main(origstr)
	origstr = mw.text.unstripNoWiki(origstr)
	origstr = origstr:gsub('&#123;', '{'):gsub('&#125;', '}')
	mw.log(origstr)
	local str = origstr
	str = string.gsub( string.gsub(str, '{{', '{'), '}}', '}' )
	str = string.gsub( string.gsub(str, '}}', '} }'), '}}', '} }' )
	mw.log(str)
	str = string.gsub(str, '}%-{', '} - {')
	str = string.gsub(str, '|', '¦')
	
	local val = ''
	if origstr and type(origstr) == 'string' then
		val = mw.getCurrentFrame():preprocess(origstr)
	end
	
	local ret = string.format("'''Infobox calcvalue code:'''\n<pre>%s</pre>\n\n'''Resulting wikitext:'''\n<pre>%s</pre>\n\n'''Resulting value:''' <code>%s</code>", str, origstr, val)
	
	return ret
end

return p
-- </nowiki>