local tables = require('Module:Tables')
local p = {}

function formatTimestamp(timestamp)
	if timestamp == nil then
		return ''
	end
	local h,m,s = 0, 0, 0
	local parts = {}
	for i in string.gmatch(timestamp, '([^:]+)') do
		table.insert(parts, i)
	end
	if #parts == 3 then
		h,m,s = parts[1], parts[2], parts[3]
	elseif #parts == 2 then
		h,m,s = 0, parts[1], parts[2]
	elseif #parts == 1 then
		h,m,s = 0, 0, parts[1]
	end
	return string.format('%02i:%02i:%02i',h,m,s)	
end

function p.main(frame)
	local args = frame:getParent().args
	
	local data = bucket('media')
		.select('json', 'page_name')
		.where('Category:Livestreams')
		.limit(4000)
		.run()
		
	local ret = mw.html.create('table')
		:addClass('wikitable sortable sticky-header livestream-table align-center-6 align-center-7 align-center-8 autosort=1,d')
		
	local header = {
		{text = "Date", attr = {width = '150'}},
		{text = "Livestream", attr = {width = '30%'}},
		{text = "Category", attr = {width = '150'}},
		"Subject",
		"Participants",
		{text = "Link", attr = {colspan = 2}},
		"Duration",
	}
	tables._row(ret:tag('tr'), header, true)
	
	for _,entry in ipairs(data) do
		local line = mw.text.jsonDecode(entry.json)
		local youtube_link = line.youtube or ''
		local twitch_link = line.twitch or ''
		local category = line.category or ''
		local subject = line.subject or ''
		local participants = line.participants or ''
		local duration = line.duration or ''
		if duration ~= '' then
			duration = formatTimestamp(duration)
		end
		if youtube_link ~= '' then
			youtube_link = '[[File:YouTube small logo.png|20px|class=media-logo|link='..line.youtube..']]'
		end
		if twitch_link ~= '' then
			twitch_link = '[[File:Twitch small logo.png|20px|class=media-logo|link='..line.twitch..']]'
		end
		
		local row = {
			line.date,
			'[['..entry.page_name..']]',
			category,
			subject,
			participants,
			youtube_link,
			twitch_link,
			duration --Apparently Module:Tables doesn't like adding the data-sort-value attribute
		}
		tables._row(ret:tag('tr'), row, false)
	end
	return ret
end

return p