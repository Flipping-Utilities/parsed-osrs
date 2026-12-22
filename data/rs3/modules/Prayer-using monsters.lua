local p = {}

function p.main(frame)
	local args = frame:getParent().args
	
	local wheres = {}
	for _, v in ipairs(args) do
		table.insert(wheres, {'uses_prayer', '=', v})
	end
	
	if #wheres == 0 then
		table.insert(wheres, {'uses_prayer', '=', mw.title.getCurrentTitle().text})
	end
	
	local data = bucket('infobox_monster')
		.select('page_name')
		.where(bucket.Or(wheres))
		.limit(5000)
		.orderBy('page_name')
		.run()
	
	local ret = mw.html.create('ul'):css({
		['column-count'] = args["cols"] or 1
	})
	
	local seen = {}
	for key,value in ipairs(data) do
		if not seen[value.page_name] then
			seen[value.page_name] = true
			ret:tag('li'):wikitext('[[' .. value.page_name .. ']]')
		end
	end
	
	return ret
end

return p