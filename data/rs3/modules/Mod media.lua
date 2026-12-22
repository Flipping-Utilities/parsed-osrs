local tables = require('Module:Tables')
local p = {}

function is_participant(person, participants)
	if #participants == 0 then
		return false
	end
	for _,participant in ipairs(participants) do
		if participant ~= nil then
			participant = participant:lower()
			if participant:find(person..']]', 1, true) or participant:find(person..'|', 1, true) then
				return true
			end
		end
	end
	return false
end

function media_type(t)
	if t == nil then
		return 'Unknown'
	else
		t = t:lower()
		if t == 'stream' then
			return '[[Livestream]]'
		elseif t == 'video' then
			return '[[Video]]'
		elseif t == 'podcast' then
			return '[[Podcast]]'
		end
	end
	return 'Unknown'
end

function p.main(frame)
	local args = frame:getParent().args
	local person = (args[1] or ''):lower()
	local data = bucket('media')
		.select('json', 'page_name')
		.where(bucket.Or({'Category:Videos'},{'Category:Livestreams'},{'Category:Podcasts'}))
		.limit(4000)
		.run()
		
	local ret = mw.html.create('table')
		:addClass('wikitable sortable autosort=3,d')
		
	local header = {
		"Media",
		"Type",
		"Date"
	}
	tables._row(ret:tag('tr'), header, true)
	
	for _,entry in ipairs(data) do
		local line = mw.text.jsonDecode(entry.json)
		local participants = line.participants or ''
		local participants_parts = {}
		for i in string.gmatch(participants, '([^,]+)') do
			table.insert(participants_parts, i)
		end
		if is_participant(person, participants_parts) then
			local row = {
				'[[' .. entry.page_name .. ']]',
				media_type(line.type),
				line.date
			}
			tables._row(ret:tag('tr'), row, false)
		end
	end
	return ret
end

return p