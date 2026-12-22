-- <nowiki>
-- Module for {{Music update history}} and {{Music update line}}

require('strict')
local editButton = require('Module:Edit button')('? edit')
local hc = require('Module:Paramtest').has_content
local p = {}

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	
	-- Create table with headers
	local tableRender = mw.html.create('table')
		:addClass('wikitable align-center-1 align-center-3')
		:css('table-layout', 'fixed')
		:css('width', '600px')
		:tag('tr')
			:tag('th')
				:css('width', '50px')
				:wikitext('Version')
			:done()
			:tag('th')
				:css('width', '250px')
				:wikitext('Release')
			:done()
			:tag('th')
				:css('width', '300px')
				:wikitext('Music track')
			:done()
		:done()
	
	-- Add row data from nested calls
	local versions = 0
	for _, v in ipairs( args ) do
		v = mw.text.jsonDecode(v)
		if v.file or v.release or v.update then
			versions = versions + 1
			tableRender
				:tag('tr')
					-- Version count cell
					:tag('td')
						:wikitext(versions)
					:done()
					:tag('td')
						:wikitext(v.release, v.update)
					:done()
					:tag('td')
						:wikitext(v.file)
					:done()
				:done()
		end
		
		if v.note then
			tableRender
				:tag('tr')
					:tag('td')
						:attr('colspan', 3)
						:css('text-align', 'left')
						:wikitext(v.note)
					:done()
				:done()
		end
	end
	
	return tableRender:allDone()
end

-- Setup row data for each nested call
function p.row(frame)
	local args = frame:getParent().args
	
	local file = hc(args.file) and args.file
	local update = hc(args.update) and args.update
	local release = hc(args.release) and args.release
	local note = hc(args.note) and args.note
	
	if file ~= nil or update ~= nil or release ~= nil then
		-- If both update and release are missing only show a single edit button
		if update ~= nil then
			update = ' ([[Update:' .. update .. '|update]])'
		elseif release ~= nil then
			update = ' (' .. editButton .. ')'
		end
		
		if release == nil then
			release = editButton
		end
		
		if file == nil then
			file = editButton
		end
	end
	
	local row = {
		release = release,
		update = update,
		file = file,
		note = note
	}
	
	return mw.text.jsonEncode(row)
end

return p
--</nowiki>