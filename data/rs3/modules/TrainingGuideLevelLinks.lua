-- Server-side version of [[MediaWiki:Gadget-trainingguidelinks.js]] that can
-- build the "Jump to level range" box from the headings of another page.
-- Used by [[Template:TrainingGuideLevelLinks]] when |page= is set.
-- Styling comes from [[MediaWiki:Gadget-trainingguidelinks.css]], which loads on every page.
--
-- Note: Lua uses its own "patterns" rather than full regular expressions.
-- % escapes a special character, .- matches as few characters as possible,
-- [^x] matches any character except x, and %d matches a digit.
local p = {}

-- Turn the raw text of a heading into the text the reader sees,
-- e.g. " [[Foo|Bar]] '''76''' " -> "Bar 76"
local function clean(s)
	s = s:gsub('<!%-%-.-%-%->', '')                 -- remove HTML comments: <!-- ... -->
	s = s:gsub('%[%[[^%]|]-|([^%]]-)%]%]', '%1')   -- piped link [[Target|Label]] -> Label
	s = s:gsub('%[%[([^%]]-)%]%]', '%1')           -- plain link [[Target]] -> Target
	s = s:gsub("'''", ''):gsub("''", '')           -- remove bold first, then italics
	s = s:gsub('<[^>]->', '')                       -- remove any other HTML tags, keeping their contents
	return mw.text.trim(s)                          -- remove spaces at both ends
end

-- Decide whether a cleaned heading belongs in the box.
-- Returns the label to show (the heading without its prefix), or nil to skip it.
local function stripPrefix(text, prefix)
	local lower = mw.ustring.lower(text)
	if prefix == '' then
		-- No prefix: keep headings that start with a digit, e.g. "52—56"
		return lower:match('^%d') and text or nil
	end
	local lp = mw.ustring.lower(mw.text.trim(prefix))
	local rest
	if lp == 'levels?' then
		-- Default prefix: "Level 99+" or "Levels 1–42" -> "99+" or "1–42"
		rest = lower:match('^levels? (%d.*)$')                 -- "level" or "levels", a space, then a digit
			and text:gsub('^[Ll][Ee][Vv][Ee][Ll][Ss]? ', '', 1) -- remove that word and space, in any capitalisation
	elseif lower:sub(1, #lp + 1) == lp .. ' '               -- starts with the prefix and a space...
		and lower:sub(#lp + 2, #lp + 2):match('%d') then     -- ...followed by a digit
		rest = text:sub(#lp + 2)                             -- everything after the prefix and space
	end
	return rest
end

function p._main(args)
	local page = mw.text.trim(args.page or '')
	local level = tonumber(args.level) or 3
	local prefix = args.prefix
	if prefix == nil then prefix = 'Levels?' end

	local title = mw.title.new(page)
	if not title or not title.exists then
		return '<strong class="error">TrainingGuideLevelLinks: page "' .. page .. '" does not exist</strong>'
	end
	local content = title:getContent() or ''

	local eq = string.rep('=', level)  -- e.g. "====" for level 4
	local rows = { {}, {}, {}, {}, {}, {} }
	local found = 0
	for line in mw.text.gsplit(content, '\n') do
		-- A heading line at this level, e.g. "====52—56====" captures "52—56".
		-- [^=] stops a deeper heading such as "=====x=====" from matching.
		local h = line:match('^' .. eq .. '([^=].-)' .. eq .. '%s*$')
		if h and not h:match('=$') then  -- skip unbalanced headings such as "====x====="
			local text = clean(h)
			local txt = stripPrefix(text, prefix)
			if txt then
				local num = tonumber(txt:match('^%d+'))  -- first number, e.g. 52 from "52—56"
				local row = num and math.min(5, math.floor(num / 20)) + 1 or 6  -- rows: 1+, 20+, 40+, 60+, 80+, 100+
				table.insert(rows[row], { num = num or 200, txt = txt, anchor = text })
				found = found + 1
			end
		end
	end
	if found == 0 then return '' end

	local root = mw.html.create('div'):addClass('trainingguide-levels-static')
	-- Title styled like a level-3 heading. A real <h3> would be turned into a wiki section
	-- (with its own contents entry and anchor), which the gadget's version is not.
	root:tag('div')
		:attr('role', 'heading')
		:attr('aria-level', '3')
		:css({
			['font-family'] = "'PT Serif', 'Palatino', 'Georgia', serif", -- the wiki's heading font (MediaWiki:Common.css)
			['color'] = 'var(--base-heading-color, inherit)',          -- the wiki's heading colour, if defined
			['font-size'] = '1.2em',
			['font-weight'] = 'bold',
			['margin-top'] = '0.3em',
			['padding-top'] = '0.5em',
		})
		:wikitext('Jump to level range:')
	for i, links in ipairs(rows) do
		if #links > 0 then
			table.sort(links, function(a, b)
				if a.num ~= b.num then return a.num < b.num end
				return a.txt < b.txt
			end)
			local r = root:tag('div'):addClass('trainingguide-levels-row')
			r:tag('div'):addClass('trainingguide-levels-links-label')
				:wikitext('Level ' .. (i == 1 and 1 or (i - 1) * 20) .. '+')
			local l = r:tag('div'):addClass('trainingguide-levels-links')
			for _, link in ipairs(links) do
				l:wikitext('[[' .. page .. '#' .. link.anchor .. '|' .. link.txt .. ']]')
			end
		end
	end
	return tostring(root)
end

function p.main(frame)
	return p._main(frame.args)
end

return p