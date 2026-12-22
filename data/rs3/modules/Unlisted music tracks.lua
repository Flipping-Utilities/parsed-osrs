
local p = {}

function p.main()
	local results = p.fetchResults('file_ids')

	local output = {
		'<br>',
		'{| class="sortable wikitable"',
		'!Page',
		'!File',
		'!ID'
	}
	
	for _, result in ipairs(results) do
		for _,id in pairs(result.id) do
				table.insert(output, '|-')
				table.insert(output, '|[[:' .. result.page_name_sub..']]')
				table.insert(output, '|[[' .. result.page_name_sub..']]')
				table.insert(output, '|' .. id)
		end
	end

	table.insert(output, '|}')

	return table.concat(output, '\n')
end

function p.fetchResults(bucketName)
	local results = {}
	local batchSize = 5000
	local offset = 0
	
	while true do
		local batchResults = bucket(bucketName)
			.select('page_name', 'page_name_sub', 'id')
			.where('Category:Unlisted music tracks')
			.offset(offset)
			.limit(batchSize)
			.run()
			
			for _, result in ipairs(batchResults) do
				table.insert(results, result)
			end
			
			offset = offset + batchSize
			
			if #batchResults < batchSize then
				break;
			end
	end
	
	return results
end


return p