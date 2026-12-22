-- <nowiki>

local p = {}

local coinsf = require('Module:Currency')._coins
local herbFarming = require('Module:HerbFarming')

local function determine_yield_threshold(harvest_lives)
	-- adjust this calculation to alter the amount of data points displayed.
	return harvest_lives * 4
end

local function get_or_default(data, index)
	if data[index] == nil
	then
		data[index] = {
			seeds = '',
			grimy_profit = '',
			clean_profit = ''
		}
	end
	return data[index]
end

local function add_row(tbl, data, index, interval)
	local dat1 = get_or_default(data, index)
	local dat2 = get_or_default(data, index + interval)
	local dat3 = get_or_default(data, index + interval * 2)

	tbl:tag("tr")
		:tag("td"):wikitext(dat1.seeds)
		:tag("td"):wikitext(dat1.grimy_profit)
		:tag("td"):wikitext(dat1.clean_profit)

		:tag("td"):wikitext(dat2.seeds)
		:tag("td"):wikitext(dat2.grimy_profit)
		:tag("td"):wikitext(dat2.clean_profit)

		:tag("td"):wikitext(dat3.seeds)
		:tag("td"):wikitext(dat3.grimy_profit)
		:tag("td"):wikitext(dat3.clean_profit)
end

local function fill_table(data)
	local tbl = mw.html.create("table")
		:addClass("wikitable sticky-header")

	local interval = math.ceil((#data) / 3)

	tbl:tag("tr")
		:tag("th"):wikitext("Herb yield")
		:tag("th"):wikitext("Profit/loss (grimy)")
		:tag("th"):wikitext("Profit/loss (clean)")
		:tag("th"):attr("rowspan", interval + 1)

		:tag("th"):wikitext("Herb yield")
		:tag("th"):wikitext("Profit/loss (grimy)")
		:tag("th"):wikitext("Profit/loss (clean)")
		:tag("th"):attr("rowspan", interval + 1)

		:tag("th"):wikitext("Herb yield")
		:tag("th"):wikitext("Profit/loss (grimy)")
		:tag("th"):wikitext("Profit/loss (clean)")

	for i = 1, interval, 1
	do
		add_row(tbl, data, i, interval)
	end

	return tbl
end

function p.main(frame)
	local args = frame:getParent().args
	local plantpowerInfo = herbFarming.getPlantPowerInfo(args.plant_power_used)
	local herbInfo = herbFarming.getHerbInfo(args.herb_name)

	local amount = determine_yield_threshold(plantpowerInfo.lives)

	local data = {}
	for i = plantpowerInfo.lives, amount, 1
	do
		data[#data + 1] = {
			seeds = i,
			grimy_profit = coinsf(i * herbInfo.grimyPrice - plantpowerInfo.seeds * herbInfo.seedPrice),
			clean_profit = coinsf(i * herbInfo.herbPrice - plantpowerInfo.seeds * herbInfo.seedPrice)
		}
	end

	local tbl = fill_table(data)
	return tostring(tbl)
end

return p
--</nowiki>