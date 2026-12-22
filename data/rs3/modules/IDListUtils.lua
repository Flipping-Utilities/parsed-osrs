local IDListUtils = {}

function IDListUtils.fetchQuery(bucket_query, primary_key)
	local results = {}
	local batchSize = 5000
	local offset = 0
	-- Pre-allocate reusable table to avoid allocations in hot path
	local result_except_pk = {}

	while true do
		local baseQuery = bucket(bucket_query.bucket_name)
		for _, field in ipairs(bucket_query.fields) do
			baseQuery.select(field)
		end
		baseQuery.where(bucket.And(bucket_query.wheres))
		local batchResults = baseQuery
			.offset(offset)
			.limit(batchSize)
			.run()
		for _, result in ipairs(batchResults) do
			local result_key = result[primary_key]
			if result_key then
				if type(result_key) == "table" then
					-- Clear and reuse the table instead of creating new ones
					for k in pairs(result_except_pk) do
						result_except_pk[k] = nil
					end
					-- Copy all fields except primary key
					for key, value in pairs(result) do
						if key ~= primary_key then
							result_except_pk[key] = value
						end
					end

					for _, field_content in ipairs(result_key) do
						result_except_pk[primary_key] = field_content
						local temp_table = {}
						for k, v in pairs(result_except_pk) do
							temp_table[k] = v
						end
						results[mw.text.jsonEncode(temp_table)] = true
					end
				else
					results[mw.text.jsonEncode(result)] = true
				end
			end
		end
		offset = offset + batchSize

		if #batchResults < batchSize then
			break;
		end
	end

	return results
end

function IDListUtils.fetchResults(bucketName, primary_key, fields)
	local results = {}
	local batchSize = 5000
	local offset = 0
	while true do
		local b = bucket(bucketName)
		for field, _ in pairs(fields) do
			b.select(field)
		end
		local batchResults = b
			.offset(offset)
			.limit(batchSize)
			.run()
			
		for _, result in ipairs(batchResults) do
			local result_key = result[primary_key]
			if result_key then
				-- This only applies to repeated fields
				if type(result_key) == "table" then
					for _, field_content in ipairs(result_key) do
						results[field_content] = true
					end
				else
					results[result_key] = true
				end
			end
		end
		offset = offset + batchSize
		
		if #batchResults < batchSize then
			break;
		end
	end
	
	return results
end

function IDListUtils.fetchMultiples(bucketName, field)
	local results = {}
	local batchSize = 5000
	local offset = 0
	while true do
		local b = bucket(bucketName)
			b.select("page_name", field)
		local batchResults = b
			.offset(offset)
			.limit(batchSize)
			.run()
			
		for _, result in ipairs(batchResults) do
			local result_key = result[field]
			if result_key and #result_key > 1 then
				for _, field_content in ipairs(result_key) do
					if not results[result.page_name] then results[result.page_name] = {} end
					table.insert(results[result.page_name], field_content)
				end
			end
		end
		offset = offset + batchSize
		
		if #batchResults < batchSize then
			break;
		end
	end
	
	return results
end

-- Given an uncertain list of IDs (either "1, 2" or ["1, 2", "3, 4"]),
-- return it as a flat string.
local function flatten(ids)
	if type(ids) ~= "table" then
		return ids or ''
	end
	return table.concat(ids, ", ")
end

-- Given an ID, return a URL that will open that exact version of the entity.
local baseUrl = mw.site.server .. mw.site.scriptPath
local function directUrl(idType, id)
	return baseUrl .. '/Special:Lookup?utm_source=wiki&type=' .. idType .. '&id=' .. id
end

-- Given a type (like "npc") and a list of IDs (like either "1, 2" or ["1, 2", "3, 4"]),
-- surround each ID with a link to their wiki page.
function IDListUtils.linkIds(idType, ids)
	local links = {}

	-- Split by commas and trim whitespace.
	for id in string.gmatch(flatten(ids), '%s*([^,%s]+)%s*') do
		table.insert(links, '[' .. directUrl(idType, id) .. ' ' .. id .. ']')
	end

	return table.concat(links, ', ')
end

function IDListUtils.setToList(set)
    local checkType = require('libraryUtil').checkType
    checkType('setToList', 1, set, 'table')
    
    local result = {}
    local resultIndex = 1
    
    for key, _ in pairs(set) do
        result[resultIndex] = key
        resultIndex = resultIndex + 1
    end
    
    return result
end

function IDListUtils.difference(left_set, right_set)
    local aa = {}
    for k,_ in pairs(left_set) do aa[k]=true end
    for k,_ in pairs(right_set) do aa[k]=nil end
    local ret = {}
    local n = 0
    for k,v in pairs(left_set) do
        if aa[k] then n=n+1 ret[n]=k end
    end
    return ret
end

return IDListUtils