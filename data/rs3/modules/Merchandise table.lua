require('Module:Mw.html extension')
local yesno = require('Module:Yesno')
local p = {}

local table_format = {
	standard = {
		{ param = "name", text = "Name" },
		{ param = "release", text = "Release date" },
		{ param = "price", text = "Price", align = "right" },
		{ param = "link", text = "Link", align = "center" }
	},
}

local function fixLists(l)
	l = tostring(l)
	if string.sub(l, 1, 1) == "*" then
		l = "\n"..l	
	end
	return l
end

local function formatLink(l)
	if l == nil then
		return ""
	end
	
	if string.len(l) > 0 then
		l = string.format("[%s Link]", l)
	end
	return l
end

local function makeTableRow(pd, pageName, table_format, t)
	local row = t:tr()
	
	for _, v in ipairs(table_format) do
		mw.logObject(pd)
		local param = v.param
		local text = ""

		if pd and pd[param] then
			text = fixLists(pd[param])
		end

		if param == "name" then
			text = string.format("[[%s|%s]]", pageName, text)
		end
		
		if param == "link" then
			text = formatLink(pd[param])
		end
		
		row:td(text)
	end

	return t	
end

local function processPage(pd, pageName, discontinued, table_format, t)
	local isDiscontinued = yesno(pd["discontinued"] or "")

	if discontinued then
		local isValid = false
		if isDiscontinued then
			isValid = true
		end
		
		if isValid then
			makeTableRow(pd, pageName, table_format, t)
		end
	else
		local isValid = true
		if isDiscontinued then
			isValid = false
		end
		
		if isValid then
			makeTableRow(pd, pageName, table_format, t)
		end
	end
end

local function makeTableHeader(table_format)
	local t = mw.html.create("table")
		:addClass('wikitable sticky-header sortable autosort=1,a mw-collapsible')
	local row = t:tr()

	for i, v in ipairs(table_format) do
		if v.align then t:addClass("align-"..v.align.."-"..i) end
		if v.width then
			row:th(v.text):css("width", v.width)
		else
			row:th(v.text)
		end
	end

	return t
end

function p.main(frame)
	local args = frame:getParent().args
	local cat = args["category"]
	local discontinued = yesno(args["discontinued"] or "")
	
	local b = bucket('infobox_merchandise')
		.select('page_name', 'json')
	
	if cat then
		b.where('Category:' .. cat)
	end
	if discontinued then
		b.where('Category:Discontinued merchandise')
	end
	
	local table_format = table_format.standard
	local data = b.run()

	local t = makeTableHeader(table_format)
	for _, v in pairs(data) do
		processPage(mw.text.jsonDecode(v.json), v.page_name, discontinued, table_format, t)
	end
	
	return t:allDone()
end

return p