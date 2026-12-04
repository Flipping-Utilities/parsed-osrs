-- WIP banner template for events, recent updates, and more

local p = {}

local wrapperStyle = 'display: flex; gap: 1.8rem; flex-wrap: wrap; justify-content: center; align-items: center; margin-bottom: 0.9rem;'
local bannerStyle = 'flex-basis: 50%; flex-grow: 1; padding: 0.5em 1em 1em 1.5em; max-width: unset; border-left: 10px solid var(--body-dark);'
local titleStyle = 'margin-top: 0.5em'
local buttonStyle = 'flex-grow: 1; font-weight: bold'

local params = require('Module:Paramtest')

function p.main(frame)
	local args = frame:getParent().args
	
	return p._main(args)
end

function p._main(args)
	local title = args.title
	local update = args.update
	local desc = args.description
	local links = args.links
	
	local wrapper = mw.html.create('div')
		:addClass('mainpage-events')
		:cssText(wrapperStyle)
		
	wrapper:tag('div')
		:wikitext(args.image)
		
	local banner = wrapper:tag('div')
		:addClass('tile')
		:cssText(bannerStyle)
		:css({ ['border-color'] = args.bordercolor or 'var(--body-dark)' })
	
	if params.has_content(title) and params.has_content(update) then
		banner:tag('h2')
			:cssText(titleStyle)
			:wikitext(string.format('%s - [[Update:%s|Update]]', title, update))
	end
	
	banner:tag('p')
		:wikitext(params.has_content(desc) and desc or '')
	
	local listWrapper = banner:tag('div')
		:addClass('jumbo-buttons hlist')
		:cssText(buttonStyle)
	
	local ul = listWrapper:tag('ul')
	
	if params.has_content(links) then
		for val in string.gmatch(links .. '\n', '(.-)[\r\n]+') do
			local li = ul:tag('li')
			li:wikitext(val)
		end
	end
	
	return tostring(wrapper)
end

return p