local tables = require('Module:Tables')
local yesno = require('Module:Yesno')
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
		.where('Category:Videos')
		.limit(4000)
		.run()
	local ret = mw.html.create('table')
		:addClass('wikitable sortable sticky-header video-table align-center-6 align-center-7 autosort=1,d')
		
	local header = {
		{text = "Date", attr = {width = '150'}},
		{text = "Video", attr = {width = '30%'}},
		{text = "Category", attr = {width = '150'}},
		"Subject",
		"Participants",
		"Link",
		"Duration",
	}
	tables._row(ret:tag('tr'), header, true)
	
	for _,entry in ipairs(data) do
		local line = mw.text.jsonDecode(entry.json)
		local participants = { text = line.participants or '' }
		if line.participants == 'no' then
			participants = { text = 'N/A', attr = { class = 'table-na nohighlight' } }
		end

		local mediaLinks = {}

		for _, platform in ipairs({
			{ key = 'youtube', icon = 'YouTube small logo.png' },
			{ key = 'facebook', icon = 'Facebook-logo-Update-Hints.png' },
		}) do
			local url = line[platform.key]

			if url and url ~= '' then
				table.insert(mediaLinks, string.format(
					'[[File:%s|20px|class=media-logo|link=%s]]',
					platform.icon,
					url
				))
			end
		end

		local mediaCell = table.concat(mediaLinks, ' ')

		local row = {
			line['date'],
			'[['..entry.page_name..']]',
			line['category'] or '',
			line['subject'] or '',
			participants,
			mediaCell,
			formatTimestamp(line['duration'])
		}
		tables._row(ret:tag('tr'), row, false)
	end
	return ret
end

return p