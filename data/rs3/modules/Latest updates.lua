local p = {}

local function clean_link(link_with_namespace)
    if not link_with_namespace or type(link_with_namespace) ~= "string" then
        return link_with_namespace
    end
    -- Check for "Update:" at the beginning of the string (case insensitive)
    -- and remove it along with any following whitespace
    local pattern = "^[Uu][Pp][Dd][Aa][Tt][Ee]:%s*"
    return link_with_namespace:gsub(pattern, "")
end

local function epoch_to_date(epoch_time)
    if not epoch_time or type(epoch_time) ~= "number" then
        return nil
    end
    
    -- Convert epoch to date components using os.date
    -- %d = day of month (01-31)
    -- %B = full month name
    local dateString = os.date("%d %B", epoch_time)
    
    -- Remove leading zero from day number if present
    dateString = dateString:gsub("^0(%d)", "%1")
    
    return dateString
end

function p.main(frame)
	local args = frame:getParent().args
	local b = bucket('update')
		.where('Category:Updates by date')
		.select('page_name', 'date')
		.orderBy('date', 'desc')
		.limit(6)
		.run()
	local out_table = {}
	for _, update in ipairs(b) do
		local update_date = update.date and epoch_to_date(update.date) or "Date missing"
		local update_link = update.page_name and "[["..update.page_name .. "|" .. clean_link(update.page_name).."]]" or "Link missing"
		local update_string =  "* '''" .. update_date .. "''' – " .. update_link
		table.insert(out_table, update_string)
	end
	return table.concat(out_table, "\n")
end

return p