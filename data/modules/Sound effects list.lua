require('strict')

local hc = require('Module:Paramtest').has_content
local p = {}

function p._main(args)
	local ret = mw.html.create('table'):addClass('wikitable align-right-1 embed-audio-links')
		:tag('tr')
			:tag('th'):wikitext('ID'):done()
			:tag('th'):wikitext('Sound'):done()
			:tag('th'):wikitext('Notes'):addClass('unsortable'):done()
			:tag('th'):wikitext('File'):addClass('unsortable'):done()
		:done()

	local rows = {}
	local batch, owners, n = {}, {}, 0
	local i = 1
	while args[i] ~= nil do
		local id = tonumber(args[i])
		local name = args[i + 1] and mw.text.trim(args[i + 1])
		local notes, file, skipflag
		if hc(args[i + 2]) and (type(tonumber(args[i + 2])) == 'nil') then
			notes = args[i + 2]
			skipflag = true
		end

		local b = bucket('sound_effect')
			.select('page_name')
			.where('id', tostring(id))
			.limit(1)
			.run()

		for _,p in pairs(b) do
			file = p.page_name
		end
		mw.log('name: ' .. name)
		mw.log('argname: ' .. args[i + 1])
		local fileformat = { '.wav', '.flac', '.ogg' }

		local row = { id = id, name = name, notes = notes, file = file }
		rows[#rows + 1] = row

		if mw.text.trim(args[i + 1]) and name and not file then
			for _, ext in ipairs(fileformat) do
				n = n + 1
				batch[n] = name .. ext
				owners[n] = row
			end
		end

		if skipflag then
			i = i + 3
		else
			i = i + 2
		end
	end

	if n > 0 then
		local titles = mw.title.newBatch(batch, 'File'):lookupExistence():getTitles()
		for i=1,n do
			local row, title = owners[i], titles[i]
			if not row.file and title and title.exists then
				row.file = title.fullText
			end
		end
	end

	for _, row in ipairs(rows) do
		ret:tag('tr')
			:tag('td'):wikitext( row.id ):done()
			:tag('td')
				:tag('code'):wikitext( row.name or "''No name specified''" ):done()
				:done()
			:tag('td'):wikitext(row.notes and row.notes or ''):done()
			:tag('td'):wikitext(row.file and '[[' .. tostring(row.file) .. ']]' ):done()
			:done()
	end
	return ret
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

return p