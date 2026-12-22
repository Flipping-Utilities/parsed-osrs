--<nowiki>
require('Module:Mw.html extension')
local pt = require('Module:Paramtest')
local top_icons = require('Module:Top icons')._main
local hc = pt.has_content
local dt = pt.default_to
local lang = mw.getContentLanguage()
local title = mw.title.getCurrentTitle()

local p = {}

--[=[
--
-- HELPER TABLES AND FUNCTIONS
--
--]=]

-- replacement before calling encode
-- as lua patterns
local repl_before = {
	['%&%#32%;'] = '-',
	['%('] = '',
	['%)'] = '',
	['%!'] = '',
	['%&'] = '',
	["%'"] = '',
	['%#'] = '',
	['%|'] = '',
	['%"'] = '',
	['%$'] = '',
	['%£'] = '',
	['%%'] = '',
	['%+'] = '',
	['”'] = '',
	['’'] = '',
	['…'] = '',
	['ñ'] = 'n',
	['ö'] = 'o',
}

-- replacements after calling encode
-- as lua patterns
local repl_after = {
	['%+'] = '-',
	['%%2C'] = '',
	['%%2F'] = '',
	['%%3F'] = '',
	['%%26%%2338%%3B'] = '',
	['%%E2%%80%%93'] = '',
	['%.'] = '',
	['%%26quot%%3B'] = '',
	['%%26%%2339%%3B'] = '',
	['%%3A'] = '',
}

-- converting month names to hex for sortkeys
local hexmonthconv = {
	January = '1',
	February = '2',
	March = '3',
	April = '4',
	May = '5',
	June = '6',
	July = '7',
	August = '8',
	September = '9',
	October = 'A',
	November = 'B',
	December = 'C',
}

-- used by datePage func
local monthNumbers = {
	January = 1,
	February = 2,
	March = 3,
	April = 4,
	May = 5,
	June = 6,
	July = 7,
	August = 8,
	September = 9,
	October = 10,
	November = 11,
	December = 12
}

-- category mapping: {category name, type for use on date pages (eg [[28 November]])
local category_info = {
	bts = {'Behind the Scenes updates', 'Behind the Scenes'},
	community = {'Community updates', 'Community'},
	devblog = {'Developer Blogs', 'Developer Blog'},
	event = {'Event updates', 'Event update'},
	feedback = {'Feedback updates', 'Feedback'},
	future = {'Future updates', 'Future update'},
	game = {'Game updates', 'Game update'},
	shop = {'Shop updates', 'Shop update'},
	sof = {'Squeal of Fortune updates', 'Squeal of Fortune'},
	sgs = {'Solomon\'s Store updates', 'Solomon\'s Store'},
	support = {'Support updates', 'Support'},
	technical = {'Technical updates', 'Technical'},
	th = {'Treasure Hunter updates', 'Treasure Hunter'},
	website = {'Website updates', 'Website update'},
	competitions = {'Competition updates', 'Competitions'},
	mobile = {'Mobile updates', 'Mobile'},
	['#default'] = {'Missing update category', ''},
}

-- input mapping: accepted inputs -> keys for above table
local cat_switch = {
	bts = 'bts',
	['behind the scenes'] = 'bts',
	comm = 'community',
	community = 'community',
	dev = 'devblog',
	blog = 'devblog',
	['dev blog'] = 'devblog',
	['dev blogs'] = 'devblog',
	['developer blog'] = 'devblog',
	devblog = 'devblog',
	event = 'event',
	events = 'event',
	fb = 'feedback',
	feedback = 'feedback',
	yourfeedback = 'feedback',
	['your feedback'] = 'feedback',
	future = 'future',
	game = 'game',
	shop = 'shop',
	ss = 'sgs',
	sgs = 'sgs',
	solomon = 'sgs',
	['solomon\'s store'] = 'sgs',
	sof = 'sof',
	squeal = 'sof',
	cs = 'support',
	customer = 'support',
	['customer support'] = 'support',
	support = 'support',
	['squeal of fortune'] = 'sof',
	tech = 'technical',
	technical = 'technical',
	th = 'th',
	treasure = 'th',
	['treasure hunter'] = 'th',
	site = 'website',
	ws = 'website',
	website = 'website',
	competitions = 'competitions',
	mobile = 'mobile',

	['#default'] = '#default'
}

-- given a supported 'category' code, return the name of the category
local function get_update_category(catarg, idx)
	if hc(catarg) then
		catarg = string.gsub(string.lower(catarg), ' ?updates?', '')
		if cat_switch[catarg] and category_info[cat_switch[catarg]][idx] then
			return category_info[cat_switch[catarg]][idx]
		else
			return category_info[cat_switch['#default']][idx]
		end
	else
		return category_info[cat_switch['#default']][idx]
	end
end

-- given d,m,y, return the relevant time-based categories (with sorting)
local function get_time_categories(day, month, year)
	local ret = {}
	local hexmonth, dayzero

	if not day or not month or not hexmonthconv[month] or not year then
		table.insert(ret, '[[Category:Missing update date]]')
	else
		dayzero = ((tonumber(day) < 10 and '0'..day) or day)
		hexmonth = hexmonthconv[month]
		-- [[Category:28 November updates]], sorted by year (eg 2015)
		table.insert(ret, string.format('[[Category:%s %s updates|%s%s%s]]', day, month, year, hexmonth, dayzero))

		-- [[Category:2015 updates]], sorted by monthday, months converted to hex, eg B28 (28 November)
		table.insert(ret, string.format('[[Category:%s updates|%s%s]]', year, hexmonth, dayzero))

		-- [[Category:Updates by date]], sorted year month day
		table.insert(ret, string.format('[[Category:Updates by date|%s%s%s]]', year, hexmonth, dayzero))

	end

	local external = {}
	local hexmonthnr = tonumber(hexmonthconv[month], 16)
	if tonumber(year) < 2004 or (tonumber(year) == 2004 and (hexmonthnr < 3 or (hexmonthnr == 3 and tonumber(day) <= 29))) then
		table.insert(external, 'rsc')
	end
	if tonumber(year) < 2007 or (tonumber(year) == 2007 and (hexmonthnr < 8 or (hexmonthnr == 8 and tonumber(day) <= 10))) then
		table.insert(external, 'os')
	end
	if #external then
		table.insert(ret, top_icons(external))
	end

	return table.concat(ret)
end

--[=[
--
-- TEMPLATES
--
--]=]

-- {{Update}}
function p.update(frame)
	return p._update(frame:getParent().args, frame)
end

function p._update(args, frame)
	frame = frame or mw.getCurrentFrame()
	local div = mw.html.create('div')
		:addClass('official update')
	:done()

	local link, postDateInfo, transcriptInfo
	local postTitle = dt(args.title, title.baseText)

	if hc(args.link) then
		if args.link == 'no' then
			link = 'official news post'
		else
			link = '[' .. args.link .. ' official news post]'
		end
	else
		link = string.lower(postTitle)
		for i, v in pairs(repl_before) do
			link = string.gsub(link, i, v)
		end
		link = mw.uri.encode(link)
		for i, v in pairs(repl_after) do
			link = string.gsub(link, i, v)
		end

		link = '[https://secure.runescape.com/m=news/' .. link .. ' official news post]'
	end
	if hc(args.archiveurl) then
		link = link .. ' ([' .. args.archiveurl .. ' archive])'
	end

	local date_link, day, month, year, bucket_date
	if hc(args.date) then
		day = lang:formatDate('j', args.date)
		month = lang:formatDate('F', args.date)
		year = lang:formatDate('Y', args.date)
		bucket_date = os.time({year = year, month = lang:formatDate('m', args.date), day = day})
		date_link = '[[' .. day .. ' ' .. month .. ']] [[' .. year .. ']]'
	else
		date_link = '(missing date)'
	end

	local revised_cat = ''
	if hc(args.rev) then
		date_link = date_link .. ' and revised on or before ' .. lang:formatDate('[[j F]] [[Y]]', args.rev)
		revised_cat = '[[Category:Revised updates]]'
	end

	if hc(args.author) then
		date_link = date_link .. ' by ' .. args.author
	end

	if args.link == 'no' then
		postDateInfo = 'It was added on ' .. date_link .. ' but has since been removed.'
	else
		postDateInfo = 'It was added on ' .. date_link .. '.'
	end

	if hc(args.transcript) then
		transcriptInfo = '[[Transcript:' .. title.text .. '|Click here]] for a transcript associated with this update.'
	end

	local MAXIMUM_UPDATES_IN_A_SINGLE_DAY = 4
	local previous_updates = {}
	local next_updates = {}
	local navigation_text
	if hc(args.date) then
		local previous = bucket("update")
			.select("page_name", "date")
			.where("date", "<", bucket_date)
			.orderBy("date", "DESC")
			.limit(MAXIMUM_UPDATES_IN_A_SINGLE_DAY)
			.printSQL()
			.run()

		for i, result in ipairs(previous or {}) do
			if result.date ~= previous[1]['date'] then
				break
			end
			previous_updates[i] = '[[' .. result.page_name .. '|← Previous]]'
		end
		
		local next = bucket("update")
			.select("page_name", "date")
			.where("date", ">", bucket_date)
			.orderBy("date", "ASC")
			.limit(MAXIMUM_UPDATES_IN_A_SINGLE_DAY)
			.run()

		for i, result in ipairs(next or {}) do
			if result.date ~= next[1]['date'] then
				break
			end
			next_updates[i] = '[[' .. result.page_name .. '|Next →]]'
		end
		
		previous_updates = table.concat(previous_updates, '&nbsp;')
		next_updates = table.concat(next_updates, '&nbsp;')
		if previous_updates ~= '' and next_updates ~= '' then
			navigation_text = string.format('%s &bull; %s', previous_updates, next_updates)
		elseif previous_updates ~= '' then
			navigation_text = previous_updates
		elseif next_updates ~= '' then
			navigation_text = next_updates
		end
	end

	div
		:tag('strong')
			:wikitext('This ' .. link .. ' is copied verbatim from the \'\'RuneScape\'\' website.')
		:done()
		:tag('br'):done()
		:wikitext(postDateInfo)
		:IF(transcriptInfo)
			:tag('br'):done()
			:wikitext(transcriptInfo)
		:END()
		:IF(navigation_text)
			:tag('br'):done()
			:wikitext(navigation_text)
		:END()
	:done()

	local div2 = ''
	if hc(args.article) then
		div2 = mw.html.create('div')
			:addClass('update-redirect')
			:wikitext('This is a newspost. For the wiki article, see [[' .. args.article .. ']]')
		:done()
	end

	local cat = ''
	-- cats/bucket only in update namespace
	if hc(args.date) and title.namespace == 100 then
		cat = '[[Category:' .. get_update_category(args.category, 1) .. '|' .. postTitle .. ']]'
		cat = cat .. get_time_categories(day, month, year)
		cat = cat .. revised_cat

		local bucketYear = lang:formatDate('Y', args.date)
		local bucketMonth = lang:formatDate('n', args.date)
		local bucketDay = lang:formatDate('j', args.date)
		bucket('update').put({
			date = bucket_date,
			type = get_update_category(args.category, 2),
			year = bucketYear,
			month = bucketMonth,
			day = bucketDay
		})
	end

	if hc(args.title) then
		local parenthesisedFullDate = ''
		local parenthesisedMonthYear = ''
		if (hc(args.date) and day and month and year) then
			parenthesisedFullDate = string.format('(%s %s %s)', day, month, year)
			parenthesisedMonthYear = string.format('(%s %s)', month, year)
		end

		local pipeEscapedTitle = string.gsub(args.title, '|', '{{!}}')

		local titleOverride
		if (hc(parenthesisedFullDate) and (string.format('%s %s', args.title, parenthesisedFullDate) == title.baseText)) then
			titleOverride = string.format('{{Parentitle override|%s|%s}}', pipeEscapedTitle, parenthesisedFullDate)
		elseif (hc(parenthesisedMonthYear) and (string.format('%s %s', args.title, parenthesisedMonthYear) == title.baseText)) then
			titleOverride = string.format('{{Parentitle override|%s|%s}}', pipeEscapedTitle, parenthesisedMonthYear)
		else
			titleOverride = string.format('{{DISPLAYTITLE:%s}}', pipeEscapedTitle)
		end

		frame:getParent():preprocess(titleOverride)
	end

	local toc = ' __NOTOC__'
	if hc(args.toc) then
		local toclimit = tostring( tonumber(args.toclimit) or '1' )
		toc = frame:expandTemplate{ title = 'ToC', args = { 'right', limit = toclimit } }
	end

	local ret = '__NOEDITSECTION__' .. tostring(div2) .. tostring(div) .. toc .. cat .. '<div class="boldlinks">'

	return ret
end

-- {{Patch Notes}}
function p.patchnotes(frame)
	local function qfclink(qfc)
		return 'https://services.runescape.com/m=forum/forums.ws?' .. string.gsub(qfc, '%-', ',')
	end

	local args = frame:getParent().args
	local cat = ''

	local div = mw.html.create('div')
		:addClass('official patchnote')
	:done()

	local link
	if hc(args.qfc) then
		if args.qfc == 'no' then
			link = ' a forum thread'
		elseif args.qfc == 'none' then
			link = ''
		else
			link = '[' .. qfclink(args.qfc) .. ' this forum thread]'
		end
	else
		link = '(QFC missing)'
		cat = cat .. '[[Category:Missing patch notes QFC]]'
	end

	local newspostlink
	if hc(args.link) then
		newspostlink = '['..args.link..' this news post]'
	end

	local day, month, year = '', '', ''
	local bucket_date, date_link
	if hc(args.date) then
		day = lang:formatDate('j', args.date)
		month = lang:formatDate('F', args.date)
		year = lang:formatDate('Y', args.date)
		bucket_date = os.time({year = year, month = lang:formatDate('m', args.date), day = day})
		date_link = string.format('[[%s %s]] [[%s]]', day, month, year)
	else
		date_link = '(missing date)'
	end

	if hc(args.author) then
		date_link = date_link .. ' by ' .. args.author
	end

	local revised_cat = ''
	if hc(args.rev) then
		date_link = date_link .. ', and revised on or before ' .. lang:formatDate('[[j F]] [[Y]]', args.rev)
		revised_cat = '[[Category:Revised updates]]'
	end

	if hc(link) and hc(newspostlink) then
		div:wikitext('These official [[Patch Notes]] are copied verbatim from ' .. link .. ' of the ')
			:tag('span')
				:addClass('plainlinks')
				:wikitext('[https://services.runescape.com/m=forum/forums.ws \'\'RuneScape\'\' forums]')
			:done()
			:wikitext(' or alternatively from ' .. newspostlink .. ' of the ')
			:tag('span')
				:addClass('plainlinks')
				:wikitext('[https://secure.runescape.com/m=news/ \'\'RuneScape\'\' news posts]')
			:done()
			:wikitext('. It is copyrighted by [[Jagex]].')
			:tag('br'):done()
			:wikitext('These Patch Notes were announced on ' .. date_link .. '.')
		:done()
	elseif hc(link) then
		div:wikitext('These official [[Patch Notes]] are copied verbatim from ' .. link .. ' of the ')
			:tag('span')
				:addClass('plainlinks')
				:wikitext('[https://services.runescape.com/m=forum/forums.ws \'\'RuneScape\'\' forums]')
			:done()
			:wikitext('. It is copyrighted by [[Jagex]].')
			:tag('br'):done()
			:wikitext('These Patch Notes were announced on ' .. date_link .. '.')
		:done()
	elseif hc(newspostlink) then
		div:wikitext('These official [[Patch Notes]] are copied verbatim from ' .. newspostlink .. ' of the ')
			:tag('span')
				:addClass('plainlinks')
				:wikitext('[https://secure.runescape.com/m=news/ \'\'RuneScape\'\' news posts]')
			:done()
			:wikitext('. It is copyrighted by [[Jagex]].')
			:tag('br'):done()
			:wikitext('These Patch Notes were announced on ' .. date_link .. '.')
		:done()
	else
		div:wikitext('These official [[Patch Notes]] are copied verbatim from (missing link). It is copyrighted by [[Jagex]].')
			:tag('br'):done()
			:wikitext('These Patch Notes were announced on ' .. date_link .. '.')
		:done()
		cat = cat .. '[[Category:Missing patch notes link]]'
	end

	cat = cat .. '[[Category:Patch Notes|*' .. lang:formatDate('md', day .. ' ' .. month) .. ']]'
	cat = cat .. get_time_categories(day, month, year)
	cat = cat .. revised_cat

	-- bucket only in update namespace
	if hc(args.date) and title.namespace == 100 then
		local bucketYear = lang:formatDate('Y', args.date)
		local bucketMonth = lang:formatDate('n', args.date)
		local bucketDay = lang:formatDate('j', args.date)
		bucket('update').put({
			date = bucket_date,
			type = "Patch notes",
			year = bucketYear,
			month = bucketMonth,
			day = bucketDay
		})
	end

	-- not update namespace, remove cat
	if title.namespace ~= 100 then
		cat = ''
	end

	if hc(args.titleOverride) then
		if args.titleOverride ~= 'no' then
			frame:getParent():preprocess(string.format('{{DISPLAYTITLE:%s}}', string.gsub(args.titleOverride, '|', '{{!}}')))
		end
	else
		frame:getParent():preprocess(string.format('{{Parentitle override|Patch Notes|(%s %s %s)}}', day, month, year))
	end

	local toc = '<div style="float:right;margin-left:1em;">__TOC__</div>'
	if hc(args.notoc) then
		toc = '__NOTOC__'
	end

	local ret = '__NOEDITSECTION__' .. tostring(div) .. cat .. toc

	return ret
end

-- {{DevBlog}}
function p.devblog(frame)
	local args = frame:getParent().args
	local blogtitle = dt(args.title, title.baseTitle)
	local cat = ''

	local div = mw.html.create('div')
		:addClass('official devblog')
	:done()

	local link
	if hc(args.link) then
		if args.link == 'no' then
			link = "''RuneScape'' website"
		else
			link = '[' .. args.link .. " ''RuneScape'' website]"
		end
	else
		link = title.baseText
		for i, v in pairs(repl_before) do
			link = string.gsub(link, i, v)
		end
		link = mw.uri.encode(link)
		for i, v in pairs(repl_after) do
			link = string.gsub(link, i, v)
		end

		link = '[https://secure.runescape.com/m=rswiki/en/DevBlog:' .. link .. " ''RuneScape'' website]"
	end

	local day, month, year, bucket_date, date_link
	if hc(args.date) then
		day = lang:formatDate('j', args.date)
		month = lang:formatDate('F', args.date)
		year = lang:formatDate('Y', args.date)
		bucket_date = os.time({year = year, month = lang:formatDate('m', args.date), day = day})
		date_link = '[[' .. day .. ' ' .. month .. ']] [[' .. year .. ']]'
	else
		date_link = '(missing date)'
	end

	local authorstr
	if hc(args.author) then
		authorstr = "'''" .. args.author .. "'''"
	else
		authorstr = '(missing author)'
		cat = cat .. '[[Category:Missing devblog author]]'
	end

	div:wikitext('This [[Developer Blogs|Developer Blog]] is copied verbatim from the ')
		:tag('span')
			:addClass('plainlinks')
			:wikitext(link)
		:done()
		:wikitext('. It is copyrighted by [[Jagex]].')
		:tag('br'):done()
		:wikitext('It is written by ' .. authorstr .. ' and is dated ' .. date_link .. '.')
	:done()

	local div2 = mw.html.create('div')
		:css({
			['font-size'] = '150%',
			background = 'transparent none repeat scroll 0 0',
			['border-bottom'] = '1px solid #aaa',
			['font-weight'] = 'normal',
			['margin-bottom'] = '15px',
			['padding-bottom'] = '0.17em',
			['padding-top'] = '0.5em',
			['text-align'] = 'center',
		})
		:wikitext(blogtitle)
	:done()

	-- cats only in update namespace
	if title.namespace == 100 then
		cat = cat .. '[[Category:Developer Blogs|' .. blogtitle .. ']]'
		cat = cat .. get_time_categories(day, month, year)
	else
		cat = ''
	end

	if hc(args.date) and title.namespace == 100 then
		local bucketYear = lang:formatDate('Y', args.date)
		local bucketMonth = lang:formatDate('n', args.date)
		local bucketDay = lang:formatDate('j', args.date)
		bucket('update').put({
			date = bucket_date,
			type = "Developer blog",
			year = bucketYear,
			month = bucketMonth,
			day = bucketDay
		})
	end
	local ret = '__NOTOC__ __NOEDITSECTION__' .. tostring(div) .. cat .. tostring(div2)

	return ret
end

--[=[
--
-- CATEGORY FORMATTERS
--
--]=]

-- [[Category:28 November updates]] etc
function p.date_cat(frame)
	local frame = frame:getParent()
	local d
	if hc(frame.args[1]) then
		d = frame.args[1]
	else
		-- assumes 2016 so that leap years work
		d = string.gsub(title.text, ' ?updates?', '') .. ' 2016'
	end

	local ret = 'This category contains updates posted on ' .. lang:formatDate('[[j F]]', d) .. ', sorted chronologically.'
	-- cats only in category namespace
	if title.namespace == 14 then
		--updates by day, sorted by hexmonth,day: B28 (28 November)
		ret = ret .. '[[Category:Updates by day|' .. hexmonthconv[lang:formatDate('F', d)] .. lang:formatDate('d', d) .. ']]'
		--updates by month, sorted by [space]day
		ret = ret .. '[[Category:' .. lang:formatDate('F', d) .. ' updates| ' .. lang:formatDate('d', d) .. ']]'
	end

	return ret
end

-- [[Category:2015 updates]] etc
function p.year_cat(frame)
	local frame = frame:getParent()
	local d
	if hc(frame.args[1]) then
		d = frame.args[1]
	else
		d = string.gsub(title.text, ' ?updates?', '')
	end

	local ret = 'This category contains updates posted in [[' .. d .. ']], sorted chronologically.'
	-- cats only in category namespace
	if title.namespace == 14 then
		--updates by year, sorted by [space]year
		ret = ret .. '[[Category:Updates by year| ' .. d .. ']]'
	end

	return ret
end

--[=[
-- 
-- [[Bucket:Update]] query + processing originally used for {{RuneScape Wiki/On this day}}
-- and date pages e.g. [[1 January]]. Invoked by {{Date page}}
-- 
--]=]
function p.datePage(frame)
	local args = frame:getParent().args
	local dateName = args[1] or mw.title.getCurrentTitle().text

	local dayNum, monthName = unpack(mw.text.split(dateName, '%s'))
	dayNum = tonumber(dayNum)
	monthNum = monthNumbers[monthName]

	if dayNum == nil or monthNum == nil then
		return '* ... Nothing interesting happened.'
	end

	local updateInfos = bucket('update')
		.select('page_name', 'type', 'year')
		.where({
			day = dayNum,
			month = monthNum
		})
		.orderBy('year', 'desc')
		.run()

	if #updateInfos == 0 or #updateInfos > 100 then
		return '* ... Nothing interesting happened.'
	end

	local outStrings = {}
	for i, updateInfo in ipairs(updateInfos) do
		local pageName = string.gsub(updateInfo['page_name'], '^Update:', '')
		local pageYear = updateInfo['year']
		local pageTypeClean = string.gsub(string.lower(updateInfo['type']), ' ?updates?', '')
		local pageType

		if pageTypeClean == 'patch notes' then
			pageType = 'Patch Notes'
		else
			local switched = cat_switch[pageTypeClean]
			local info = category_info[switched]
			if not info then 
				error(pageTypeClean)
			end
			pageType = info[2]
		end

		outStrings[i] = string.format("*'''%s''' – %s: [[Update:%s|%s]]", pageYear, pageType, pageName, pageName)
	end

	return table.concat(outStrings, '\n')
end

return p
--</nowiki>