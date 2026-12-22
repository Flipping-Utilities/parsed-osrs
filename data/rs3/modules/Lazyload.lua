-- <nowiki>
local p = {}

function p.main (frame)
	local args = frame:getParent().args
	local file = args[1]
	
	if not file then
		return ''
	end
	if file:lower() == 'all' then
		return p.allLink(args[2])
	end
	
	-- in case of full "[[File:Foo.gif|123px|frameless|etcetcetc]]" file syntax, extract filename ("Foo.gif")
	file = file:gsub('%[', ''):gsub('%]', ''):gsub('^[Ff]ile:', ''):gsub('{{!}}', '|')
	file = mw.text.split(file, '|', true)[1]
	
	if args[2] then
		args.disp = args[2]
	end
	
	return p.genLink(file, args)
end

function p.genLink(file, opts)
	if not file then
		error('No target file specified')
	end
	local opts = opts or {}
	local disp = opts['disp'] or 'Load '..file

	if opts['size'] then
		link = mw.ext.GloopTweaks.filepath(file, opts['size'])
	else
		link = mw.ext.GloopTweaks.filepath(file)
	end
	
	local ret = mw.html.create('span')
	ret	:addClass('rsw-lazyload')
		:attr({ ['data-file']=link })
		:wikitext('[[:File:'..file..'|'..disp..']]')

	if opts['alt'] then
		ret:attr({ ['data-alt']=opts['alt'] })
	end
	if opts['thumb'] then
		
	end
	if opts['class'] then
		if opts['thumb'] then
			local classes = opts['class'] .. ' thumbimage'
			ret:attr({ ['data-class']=classes })
		else
			ret:attr({ ['data-class']=opts['class'] })
		end
	else
		ret:attr({ ['data-class']='thumbimage' })
	end
	
	return ret
end

function p.allLink(text)
	local ret = ''
	if text then
		ret = '<span class="rsw-lazyload-all">[[#lazyload-all|' .. text .. ']]</span>'
	else
		ret = '<span class="rsw-lazyload-all lazyload-button">[[#lazyload-all|Load all images]]</span>'
	end
	
	return ret
end

return p
-- </nowiki>