-- <pre>
local dpl = require('Module:DPLlua')
local p = {}

local remove_templates = {
	'dialogue',
	'document',
	'fromgame',
	'god letter',
	'incomplete',
	'inuse',
	'construction',
	'lore',
	'questnpc',
	'transcript npc',
	'mentioned in transcript',
}

local ignore_templates = {
	'!',
	'*',
	'anchortext',
	'clear',
	'color',
	'colour',
	'kg',
	'nbsp',
	'qact',
	'quote',
	'rsfont',
	'sic',
	'titleanchor',
}

local headerSize = {
	['=='] = 18,
	['==='] = 17,
	['===='] = 15,
	['====='] = 12,
	['======'] = 11
}

function p.main(frame)
	local args = frame:getParent().args
	local ret = {}

        -- for handling multiple transcript transclusions on single page
	for _, v in ipairs(args) do
		table.insert(ret, p._main(mw.text.decode(v)))
	end

	return frame:preprocess(table.concat(ret, '\n'))
end

function p._main(title)
	local ret = mw.html.create('div')

	if title == nil or title == '' then
		ret:addClass('seealso error')
			:wikitext(string.format(
				'No transcript page was given. Please specify which transcript should be included.',
				title
			))
		return tostring(ret)
    end

	-- split "Foo bar#Example #1" into "Foo bar" (title) and "Example #1" (section)
	local _tdata
	local section = title:match('#(.+)$')
	if section then
		title = title:match('^(.-)#')
		local query = dpl.ask{
			namespace = 'Transcript',
			titlematch = title,
			include = '#' .. section,
			count = 1,
		}
		_tdata = query[1] and query[1]['include'] and query[1]['include']['#' .. section]
	else
		local _t = mw.title.new('Transcript:' .. title)
		_tdata = _t.exists and _t:getContent()
	end
	
	if not _tdata then
		ret:addClass('seealso')
			:wikitext(string.format(
				'[[Transcript:%s]] does not exist. Please create this %s or correct this parameter.',
				section and string.format('%s#%s|Transcript:%s § %s', title, section, title, section) or title,
				section and 'section' or 'page'
				))
		return tostring(ret)
	end

	local _tsplit = mw.text.split(_tdata,'\n')

	
	ret	:tag('div')
			:addClass('seealso')
			:wikitext(string.format(
				'The following text is transcluded from [[Transcript:%s]].',
				section and string.format('%s#%s|Transcript:%s § %s', title, section, title, section) or title
				))
		:done()

	local txt = ret:tag('div')
			:addClass('transcript')

	for _, _v in ipairs(_tsplit) do
		local v = _v:lower()

		local lineToAdd = _v

		local addLine = true
		-- look for lines that are a single template
		if v:find('^{{.*}}$') then
			-- filter template name
			local t_name = v:gsub('template:',''):match('{{(.-)[|}]')

			-- check the kill list
			for _, w in ipairs(remove_templates) do
				if w == t_name then
					addLine = false
					break
				end
			end

			-- other templates
			-- we'll see later
		end

		-- formatting for headers changes
		if addLine then
			local headingtype, headingtitle = _v:match('(=+)(.-)(=+)')

			if headingtype and headingtitle and headerSize[headingtype] then
				addLine = false
				txt	:tag('div')
						:css({ ['font-size'] = headerSize[headingtype] .. 'px', ['font-weight'] = 'bold', ['padding-top'] = '10px' })
						:wikitext(headingtitle)
					:done()
					:tag('hr')
					:done()
			end

			-- remove category transclusion
			lineToAdd = lineToAdd:gsub('%[%[[Cc]ategory:.-%]%]','')
						-- remove default sorting
						:gsub('{{DEFAULTSORT.+}}','')
		end

		if addLine then
			txt:newline()
			txt:wikitext(lineToAdd)
		end

	end
				
	return tostring(ret)
end

return p