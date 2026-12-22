
local arr = require( "Module:Array" )
local calc = require( "Module:Calcvalue" )._get
local data = require( "Module:Rotations/Thalmund/data" )
local prices = mw.loadJsonData( "Module:GEPrices/data.json" )
local purge = require( "Module:Purge" )._purge
local storeTableHead = require( "Module:StoreTableHead" ).main
local storeLine = require( "Module:StoreLine" )._main
require( "Module:Mw.html extension" )
local p = {}

-- the offsets in the data module are relative to the shop's release on 14 February 2024
local ROT_START = os.time{ year = 2024, month = 2, day = 14, hour = 0 }
local SECS_IN_DAY = 60 * 60 * 24

local function inTable(t, target)
	local crossCheckTable = {}
	for _, value in ipairs(t) do
		crossCheckTable[value] = true
	end
	if crossCheckTable[target] then
		return true
	else
		return false
	end
end

local function getSlot( num, index )
	local slot = data[num] or error( "Invalid slot number specified: " .. num )
	index = index + slot.offset
	local item

	-- use manual sequence if specified, else use order of entries from the data module
	index = ( slot.seq and slot.seq[index % #slot.seq + 1] or index % #slot + 1 ) -- add one since Lua arrays start at 1 :(
	local item = slot[index] or error( "Slot number " .. num .. " has invalid sequence value(s)" )

	return item
end

local function getStoreLine( slot, frame, useDesc )
	local opts = { name = slot[1], stock = slot.qty, sell = slot.price }

	if useDesc then
		opts.description = slot.desc
	end
	if slot.altvalue then
		opts.altvalue = slot.altvalue:lower() == "calcvalue" and calc( slot[1] ) or frame:preprocess( slot.altvalue )
	end

	return storeLine( opts )
end

-- On Wednesdays, mostRecentIndex() == nextOrCurrentIndex()
-- On every other day, mostRecentIndex() + 1 == nextOrCurrentIndex()
-- (mostRecentIndex() is the index of the last time Thalmund appeared)
local function mostRecentIndex()
	local day_diff = (os.time() - ROT_START) / SECS_IN_DAY
	return math.floor(day_diff / 7)
end
local function nextOrCurrentIndex()
	local day_diff = (os.time() - ROT_START) / SECS_IN_DAY
	return math.floor((day_diff - 1) / 7) + 1
end

local function getDates( rot_index )
	local stock_date = os.date( "[[%d %B]] [[%Y]]", ROT_START + rot_index * SECS_IN_DAY * 7 ):gsub( "%[0", "[" )
	return {rot_index = rot_index, stock_date = stock_date}
end

function p.current( frame )
	local dates = getDates(mostRecentIndex())
	local rot_index = dates.rot_index
	local stock_date = dates.stock_date

	-- build store table, no Bucket or buy column
	local ret = { storeTableHead{ bucket = "no", hidebuy = "yes" } }
	for i = 1, 4 do
		table.insert( ret, getStoreLine( getSlot( i, rot_index ), frame ) )
	end
	table.insert( ret, frame:expandTemplate{ title = "StoreTableBottom" } )

	-- output
	return string.format( "This is the stock for %s.\n%s", stock_date, table.concat( ret, "\n" ) )
end

local function plink(img, page)
	local link = page or string.format("[[%s]]", img)
	return string.format("[[File:%s.png|link=%s]]&nbsp;%s", img, img, link)
end

local function makeShortRow(index, item_list)
	item_list = item_list or {}

	local stock_date = getDates(index).stock_date

	local tr = mw.html.create("tr")

	tr:tag("td"):wikitext(stock_date):done()

	for i = 1, 4 do
		local td = mw.html.create("td")
		local slot_item = getSlot(i, index)[1]

		td:wikitext(plink(slot_item)):addClass("inventory-image"):done()
		if inTable(item_list, slot_item) then
			td:addClass("table-bg-green"):done()
		end

		tr:node(td)
	end
	return tr
end

function p.future(frame)
	local args = frame:getParent().args
	local s = args.start or args[1] or 0
	local e = args["end"] or args[2] or 5
	return p._future(s, e)
end

function p._future(startOffset, endOffset)
	-- enforce numbers
	startOffset = tonumber(startOffset or 0) or 0
	endOffset = tonumber(endOffset or 5) or 5
	-- switch around if start/end mixed
	if startOffset > endOffset then
		startOffset, endOffset = endOffset, startOffset
	end
	local function parseOffsetsToString()
		local start_s = math.abs(startOffset) > 1 and "s" or ""
		local end_s = math.abs(endOffset) > 1 and "s" or ""
		if startOffset == endOffset then
			if startOffset > 0 then
				return string.format("%s week%s after this week", startOffset, start_s)
			elseif startOffset < 0 then
				return string.format("%s week%s before this week", startOffset * -1, start_s)
			elseif startOffset == 0 then
				return "this week"
			end
		else
			local s = ""
			if startOffset > 0 then
				s = string.format("%s%s week%s after this week", s, startOffset, start_s)
			elseif startOffset < 0 then
				s = string.format("%s%s week%s before this week", s, startOffset * -1, start_s)
			elseif startOffset == 0 then
				s = string.format("%sthis week", s)
			end
			s = string.format("%s to ", s)
			if endOffset > 0 then
				s = string.format("%s%s week%s after this week", s, endOffset, end_s)
			elseif endOffset < 0 then
				s = string.format("%s%s week%s before this week", s, endOffset * -1, end_s)
			elseif endOffset == 0 then
				s = string.format("%sthis week", s)
			end
			return s
		end
		return "(error: start and/or end not numbers)"
	end

	local t = mw.html.create("table")
	t:addClass("wikitable sticky-header")
		:tag("tr")
		:tag("th")
		:wikitext("Date")
		:done()
		:tag("th")
		:wikitext("Slot 1")
		:done()
		:tag("th")
		:wikitext("Slot 2")
		:done()
		:tag("th")
		:wikitext("Slot 3")
		:done()
		:tag("th")
		:wikitext("Slot 4")
		:done()

	local dates = getDates(mostRecentIndex())
	for i = dates.rot_index + startOffset, dates.rot_index + endOffset, 1 do
		t:node(makeShortRow(i))
	end
	return string.format(
		"This table is the stock for %s (%s)<sup>%s</sup>\n%s",
		parseOffsetsToString(),
		dates.stock_date,
		purge(),
		tostring(t)
	)
end

function p.nextItem( frame )
	local args = frame:getParent().args
	local item = args.item
	if not item then
		item = mw.title.getCurrentTitle().text
	end
	local item_list = mw.text.split(item,",%s*")
	return p._nextItem(item_list, tonumber(args.number))
end

function p._nextItem(item_list, n)
	local list = {}
	for slot, items in ipairs(data) do
	    for item, info in pairs(items) do
			if type(item) == "number" then
				table.insert(list, info[1])
	        end
	    end
	end

	if not n then
		n = 5
	end

	local unrecognised_item = ""
	for _, item in ipairs(item_list) do
		if not inTable(list, item) then
			unrecognised_item = unrecognised_item .. "Unrecognised item ''"..item.."''. Please enter the item name exactly.<br>"
		end
	end
	if unrecognised_item ~= "" then
		return unrecognised_item:sub(1, -5)
	end

	local t = mw.html.create('table')
	t	:addClass('wikitable sticky-header')
		:tag('tr')
			:tag('th')
				:wikitext('Date')
			:done()
			:tag('th')
				:wikitext('Slot 1')
			:done()
			:tag('th')
				:wikitext('Slot 2')
			:done()
			:tag('th')
				:wikitext('Slot 3')
			:done()
			:tag('th')
				:wikitext('Slot 4')
			:done()

	local rot_index = getDates(nextOrCurrentIndex()).rot_index

	local count = 0

	while count < n do
		local slots = {}
		for i = 1, 4 do
			table.insert(slots, getSlot(i, rot_index)[1])
		end

		local itemFound = false
		for _, value in ipairs(slots) do
			if inTable(item_list, value) then
				itemFound = true
			end
		end

		if itemFound then
			local r = makeShortRow(rot_index, item_list)
			t:node(r)
			count = count + 1
		end

		rot_index = rot_index + 1
	end

	return tostring(t)
end

function p.stock( frame )
	local ret = {}
	local storeLineBottom = frame:expandTemplate{ title = "StoreTableBottom" } -- refs aren't used, okay to cache this

	for _, slot in ipairs( data ) do
		table.insert( ret, string.format( "====%s====", slot.title ) )
		table.insert( ret, storeTableHead( slot.storetable_opts ) )

		-- if slot has manual sequence, extract unique indices and sort them; otherwise, use order from data module
		local indices = slot.seq and arr.unique( slot.seq ) or arr.range( #slot )
		table.sort( indices)
		for _, index in ipairs( indices ) do
			local item = slot[index]
			table.insert( ret, getStoreLine( slot[index], frame, true ) )
		end
		table.insert( ret, storeLineBottom )
	end

	return table.concat( ret, "\n" )
end

return p