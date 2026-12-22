-- <nowiki>
local data = require("Module:Porter items/data")
local prices = mw.loadJsonData("Module:GEPrices/data.json")
local coins = require("Module:Coins")._amount
require("Module:Mw.html extension")
local p = {}

function p.main()
	local info = {
		--[[
		Porter     Energy             Necklace      Num
		 Lvl     Qty  Name                          Charges ]]
		{"I",     30, "Pale",         "Sapphire",     5},
		{"II",    35, "Bright",       "Sapphire",    10},
		{"III",   40, "Sparkling",    "Emerald",     15},
		{"IV",    45, "Vibrant",      "Emerald",     20},
		{"V",     60, "Radiant",      "Ruby",        25},
		{"VI",    80, "Luminous",     "Diamond",     30},
		{"VII",  120, "Incandescent", "Dragonstone", 50},
	}

	local cost = {}
	for i, v in ipairs(info) do
		local c = (v[2] * prices[v[3] .. " energy"] + prices[v[4] .. " necklace"]) / v[5]
		table.insert(cost, c)
	end

	local container = mw.html.create("")
	local numCols = #info + 4

	for i, category in ipairs(data.categories) do
		container:wikitext("\n==" .. category .. "==\n")
		local t = container:tag("table")
			:addClass("wikitable mw-collapsible text-align-right align-center-1 align-left-2 sticky-header sortable")
			:tr()
				:th{"Item", attr={"colspan", 3}}
				:th{"Porter", attr={"colspan", #info}}
			:tr()
				:th{"Name", attr={"colspan", 2}}
				:th{"[[Grand Exchange|GE]] price", attr={"data-sort-type", "number"}}
				for _, porter in ipairs(info) do
					t:th{string.format("[[Sign of the porter %s|%s]]", porter[1], porter[1]), attr={"data-sort-type", "number"}}
				end

		for _, item in ipairs(data.items[i]) do
			t = t
				:tr()
					:td(string.format("[[File:%s.png|link=%s]]", item, item))
					:td(string.format("[[%s]]", item))
					:td(prices[item] and coins(prices[item]) or "Untradeable")
					:IF(prices[item])
						for j = 1, #info do
							local p = prices[item]
							t:td(p and coins(math.floor(p - cost[j])) or "Untradeable")
						end
					t = t:ELSE()
						:td{ "<small>N/A</small>", attr = { colspan = #info, ["data-sort-value"] = 0, class = "table-na" } }
					:END()
		end
	end

	return container:allDone()
end

return p