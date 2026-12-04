local p = {}

require("Module:Mw.html extension")
local members = require("Module:Members").icon
local yesno = require('Module:Yesno')

local leaguesArg

function leaguesArg(region)
	if region ~= nil and region ~= '' then
		local leagues = require('Module:LeagueRegion')
		return leagues.regionsForInfobox(region)
	end
end

local function shop_table(shops)
	local t = mw.html.create('table')
		:addClass('wikitable sortable')

	t:th('Name')
		:th('Members')
		:th('Location')
		:th('Owner')
		:th { 'League Region', attr = { 'class', 'leagues-global-flag' } }

	for _, dataLine in ipairs(shops) do
		local shop = mw.text.jsonDecode(dataLine.json)
		t:tr()
			:td("[[" .. dataLine.page_name .. "]]")
			:td { members(shop.members), attr = { 'style', "text-align:center" } }
			:td(shop.location)
			:td(shop.owner)
			:td { leaguesArg(shop.league_region), attr = { 'class', 'leagues-global-flag' } }
	end

	return t
end

function p.main(frame)
	local args = frame:getParent().args
	local shoptype = (args[1] ~= '' and args[1]) or args.shoptype
	local arg_removed = args[2] or args.removed
	local removed = yesno(arg_removed, true)

	local b = bucket('infobox_shop')
		.select('page_name', 'type', 'json')
		.orderBy('page_name', 'asc')
		.where(bucket.Not('Category:Removed content'))
		.where(bucket.Not('Category:Historical article'))

	if shoptype then
		b.where('type', shoptype)
	end

	local shops = b.run()

	local ret = ''
	if #shops > 0 then
		ret = tostring(shop_table(shops))
	end

	if removed then
		local rb = bucket('infobox_shop')
			.select('page_name', 'type', 'json')
			.orderBy('page_name', 'asc')
			.where(bucket.Or('Category:Removed content', 'Category:Historical article'))

		if shoptype then
			rb.where('type', shoptype)
		end

		local removed_shops = rb.run()

		if #removed_shops > 0 then
			if #shops > 0 then
				ret = ret .. '\n===Removed shops===\n'
			end

			ret = ret .. tostring(shop_table(removed_shops))
		end
	end

	-- Prevent empty output
	if ret == '' then
		ret = 'Failed to find shops - ensure it is spelled correctly.[[Category:Empty shop lists]]'
	end

	return ret
end

return p