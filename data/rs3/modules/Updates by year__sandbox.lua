local p = {}

local looporder = {
	{ 'December', 31 },
	{ 'November', 30 },
	{ 'October', 31 },
	{ 'September', 30 },
	{ 'August', 31 },
	{ 'July', 31 },
	{ 'June', 30},
	{ 'May', 31 },
	{ 'April', 30 },
	{ 'March', 31 },
	{ 'February', 29 },
	{ 'January', 31 }
}

local monthNames = {
    [1] = "January",
    [2] = "February",
    [3] = "March",
    [4] = "April",
    [5] = "May",
    [6] = "June",
    [7] = "July",
    [8] = "August",
    [9] = "September",
    [10] = "October",
    [11] = "November",
    [12] = "December"
}

local function clean_link(link_with_namespace)
    if not link_with_namespace or type(link_with_namespace) ~= "string" then
        return link_with_namespace
    end
    -- Check for "Update:" at the beginning of the string (case insensitive)
    -- and remove it along with any following whitespace
    local pattern = "^[Uu][Pp][Dd][Aa][Tt][Ee]:%s*"
    local stripped_link = link_with_namespace:gsub(pattern, "")
    local out_str = "[["..link_with_namespace.."|"..stripped_link.."]]"
    return out_str
end

local function bucket_dates(year)
	local data = bucket('update')
		.where({year = year})
		.select('page_name', 'month', 'day', 'type')
		.run()
	local out_data = {}
	for _, update in ipairs(data) do
		local update_title = update.page_name
		local month_name = monthNames[update.month]
		if not out_data[month_name] then out_data[month_name] = {} end
		if not out_data[month_name][update.day] then out_data[month_name][update.day] = {} end
		table.insert(out_data[month_name][update.day], {title=update_title, type=update.type})
	end
	return out_data
end

function p.year(frame)
	return p._year(frame:getParent().args)
end

function p._year(args)
	local year = args[1] or mw.title.getCurrentTitle().text
	local data = bucket_dates(year)
	local ret = {'Titles in bold indicate a [[Game updates|game update]].'}
	local update_month, update_day
	for _, month in ipairs(looporder) do
		update_month = data[month[1]]
		if update_month then
			table.insert(ret, '\n\n=='..month[1]..'==')
			for day = month[2], 1, -1 do
				update_day = update_month[day]
				if update_day then
					table.insert(ret, string.format('\n* [[%s %s]]', tostring(day), month[1]))
					for _, update in ipairs(update_day) do
                        local string_formatter = ""
                        if update.type ~= "Game update" then
                            string_formatter = '%s'
                        else
                            string_formatter = '\'\'\'%s\'\'\''
                        end
						table.insert(ret, "\n**" .. string.format(string_formatter, clean_link(update.title)))
                    end
				end
			end
		end
    end
	return mw.text.trim(table.concat(ret, ''))
end

return p