-- Bucket queries for updates of a particular type, then serves the wikitext.

local arr = require('Module:Array')
local p = {}
require("Module:Mw.html extension")

local columns = {"Date", "Update"}

local months = {
	January=1,
	February=2,
	March=3,
	April=4,
	May=5,
	June=6,
	July=7,
	August=8,
	September=9,
	October=10,
	November=11,
	December=12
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

local function ucfirst(str)
    return str:gsub("^%l", string.upper)
end

local function split(s)
	if not s then return nil end
	local words = {}
	for word in s:gmatch("%w+") do table.insert(words, word) end
	return words
end

local function build_time(year, month, day)
	return os.time{year=year, month=month, day=day}
end

local function get_updates(update_type, year)
	local updates = bucket('update')
		.where('Category:'..update_type)
		.where('Category:'..year..' updates')
		.select("page_name", "year", "month", "day")
	local data = updates.run()
	return data
end

local function parse_update(json)
	return {
		year = json.year,
		month = json.month,
		day = json.day,
		update = json.page_name,
		seconds_since_epoch = build_time(json.year, json.month, json.day)
	}
end

local function nicedate(year, month, day)
	local monthname = monthNames[month]
	return tostring(day) .. " " .. monthname .. " " .. tostring(year)
end

local function build_table(updates)
	local t = mw.html.create('table'):addClass('wikitable')
	for _, column_header in ipairs(columns) do
		t:th(column_header)
	end
	for _, update in ipairs(updates) do
		t:tr()
			:td(nicedate(update.year, update.month, update.day))
			:td("[["..update.update.."]]")
	end
	return tostring(t)
end

local function build_year(update_type, year)
	local bucket_response = get_updates(update_type, year)
	if not next(bucket_response) then
		return 'There are no recorded ' .. update_type:lower() .. ' for ' .. year .. '.', false
	else
		local updates = arr.map(bucket_response, parse_update)
		table.sort(updates, function (a,b) return a.seconds_since_epoch > b.seconds_since_epoch end)
		return build_table(updates), true
	end
end

function p.main(frame)
	local args = frame:getParent().args
	local update_type = ucfirst(args[1])
	update_type = update_type.. (args["type"] ~= "byname" and " updates" or "")
	local rs_start = 2001
	local current_year = tonumber(os.date("%Y")) or 3000
	local start_year = math.max((args.startyear and tonumber(args.startyear)) and tonumber(args.startyear) or rs_start)
	local end_year = math.min((args.endyear and tonumber(args.endyear)) and tonumber(args.endyear) or current_year)
	local out_tbl = {}
	local has_content = false
	for year = start_year, end_year do
		local year_updates, year_has_content = build_year(update_type, year)
		has_content = has_content or year_has_content
		if has_content then
			table.insert(out_tbl, 1, year_updates)
			table.insert(out_tbl, 1, frame:expandTemplate{title = "Heading", args = {tostring(year), level = 3}})
		end
	end

	return table.concat(out_tbl, "")
end

return p