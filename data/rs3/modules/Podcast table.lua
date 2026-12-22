local tables = require('Module:Tables')
local p = {}

function formatTimestamp(timestamp)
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
	local abovethelore = (args.abovethelore or ''):lower()
	local pollcast = (args.pollcast or ''):lower()
	
	local data = bucket('media')
		.select('json', 'page_name')
		.where('Category:Podcasts')
		.limit(4000)
		.run()
	local ret = mw.html.create('table')
		:addClass('wikitable sortable sticky-header livestream-table align-center-6 autosort=1,a')
		
	local header = {
		{text = "Date", attr = {width = '145px'}},
		"Title",
		"Category",
		"Subject",
		"Participants",
		"Audio",
		"Duration",
	}
	tables._row(ret:tag('tr'), header, true)
	
	for _,entry in ipairs(data) do
		local line = mw.text.jsonDecode(entry.json)
		local _date = line.date or ''
		local category = line.category or ''
		local subject = line.subject or ''
		local participants = line.participants or ''
		local file = line.file or ''
		local duration = line.duration or ''
		if duration ~= '' then
			duration = formatTimestamp(duration)
		end
		
		local row = {
			_date,
			'[['..entry.page_name..']]',
			category,
			subject,
			participants,
			file,
			duration --Apparently Module:Tables doesn't like adding the data-sort-value attribute
		}
		
		-- This is messy
		if abovethelore == 'yes' or pollcast == 'yes' then
			if category:lower() == 'above the lore' and abovethelore == 'yes' then
				tables._row(ret:tag('tr'), row, false)
			end
			if category:lower() == 'pollcast' and pollcast == 'yes' then
				tables._row(ret:tag('tr'), row, false)
			end
		else
			if category:lower() == 'above the lore' and abovethelore ~= 'no' then
				tables._row(ret:tag('tr'), row, false)
			end
			if category:lower() == 'pollcast' and pollcast ~= 'no' then
				tables._row(ret:tag('tr'), row, false)
			end
			if category:lower() ~= 'above the lore' and category:lower() ~= 'pollcast' then
				tables._row(ret:tag('tr'), row, false)
			end
		end
		
	end
	return ret
end

return p