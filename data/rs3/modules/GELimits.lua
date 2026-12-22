local p = {}
local data = mw.loadJsonData('Module:GELimits/data.json')

function p.main(frame)
	local args = frame:getParent().args[1]
	
	return data[args] or 0
end

function p.table(frame)
	local sectionString = "#ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	
	local bySection = {}
	for name, _ in pairs(data) do
		local letter = string.sub(name, 1, 1)
		if letter ~= '%' then
			if string.find(sectionString, letter) == nil then
				letter = "#"
			end
			if bySection[letter] == nil then
				bySection[letter] = {}
			end
			table.insert(bySection[letter], name)
		end
	end
	
	local ret = {}
	for i = 1, #sectionString do
	    local sectionHeader = sectionString:sub(i, i)
	    local limits = bySection[sectionHeader]
	    if limits ~= nil then
	    	table.sort(limits)
	    	table.insert(ret, '\n\n=='..sectionHeader..'==\n')
	    	local inner = mw.html.create('table')
		    	:addClass('wikitable')
				:addClass('sortable')
				:tag('tr')
					:tag('th')
						:wikitext('Item')
					:done()
					:tag('th')
						:wikitext('Limit')
					:done()
				:done()
	    	for _, name in ipairs(limits) do
	    		local limit = data[name]
	    		row = inner:tag('tr')
	    			:tag('td')
	    				:wikitext('[[Exchange:' .. name .. '|' .. name .. ']]')
	    			:done()
	    			:tag('td')
	    				:wikitext(limit)
	    			:done()
	    		:done()
	    	end
	    	inner:done()
	    	table.insert(ret, tostring(inner))
	    end
	end
	return mw.text.trim(table.concat(ret, ''))
end

return p