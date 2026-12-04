local p = {}

local curr = require('Module:Currency')._amount
local dpl = require('Module:DPLlua')
local geprices = require('Module:Exchange')._price
local expr = mw.ext.ParserFunctions.expr

local function get_price(item, alchonly, alchprice, gemw)
	-- parse price
	if item:lower() == "coins" then
		-- Coins get a price of 1
		return 1
	elseif alchonly then
		-- Alchprice if alchable
		return alchprice or 0
	elseif gemw then
		-- GE price otherwise
		-- replace w/ a space for lookup; 'Prayer potion#(4)' to 'Prayer potion (4)'
		return geprices(item) or 0
	else
		return alchprice or 0
	end
end

-- pcall is inconvenient for me
local function pcall_wrapper(fn, arg)
	local worked, result = pcall(fn, arg)
	if worked then
		return result
	else
		return nil
	end
end

local function get_rarity(rarity_string)
	local rarity
	-- parse rarity
	if rarity_string:lower() == 'always' then
		-- Always has a rarity of 1
		rarity = 1
	else
		local rarity_val_result = pcall_wrapper(expr, rarity_string:gsub(',', ''))
		rarity = tonumber(rarity_val_result) or 0
	end

	return rarity
end

-- parse multiple values; e.g coins [2000; 3000] or coins [2000-2500].
-- returns: value, isError
local function calcValue(item, rawqty, rawrarity, rolls, alchprice, alchonly, gemw)
	rawqty = string.gsub(rawqty, ' %(noted%)', '') -- no need to handle (noted)

	local anyError = false

	local qty_total = 0
	local qty_group_count = 0

	for qty_group in mw.text.gsplit(rawqty, '%s*,%s*') do
		local qty_pair = mw.text.split(qty_group, '%s*–%s*')
		local x = tonumber(qty_pair[1])
		local y = tonumber(qty_pair[2])

		local avg_qty = 0
		if x and y then
			avg_qty = (x + y) / 2
		elseif x then
			avg_qty = x
		else
			mw.log("error determining quantity recorded for item: " .. item)
			anyError = true
		end

		qty_total = qty_total + avg_qty
		qty_group_count = qty_group_count + 1
	end

	local price = get_price(item, alchonly, alchprice, gemw)
	local rarity = get_rarity(rawrarity)

	if rarity == 0 then
		mw.log("error determining rarity recorded for item: " .. item)
		anyError = true
	end

	local average_qty = qty_total / qty_group_count
	local total_value = price * average_qty * rarity * rolls
	-- mw.log(string.format('ADV: %s %s', item, total_value))

	return total_value, anyError
end

local function dplContains(array, str)
	for _, value in ipairs(array) do
		if value == str then
			return true
		end
	end

	return false
end

function p.getDropData(mob)
	-- modified from loadData in [[Module:Bestiary]]
	local bucket_data = bucket("dropsline")
		.select("drop_json")
		.where("page_name_sub", mob)
		.limit(500)
		.run()

	if #bucket_data ~= 0 then
		return bucket_data -- drops were successfully retrieved for the mob
	end

	-- failed to retrieve drops for mob, fall back to mobroot (e.g. 'Barbarian' rather than 'Barbarian#level 8')
	local mobroot = mob:match('([^#]*)#?.*') -- not ideal that this is repeat code however it removes the need for the mobs table
	if mobroot ~= mob then
		bucket_data = bucket("dropsline")
			.select("drop_json")
			.where("page_name", mobroot)
			.run()

		if #bucket_data ~= 0 then
			return bucket_data -- data was successfully retrieved for the mobroot
		end
	end

	-- failed to retrieve drops for mob log error
	local errorstring = string.format("Failed to retrieve drops for %s%s", mob, mobroot ~= mob and ' or ' .. mobroot or '')
	mw.log(errorstring)

	return nil
end

function p.totalvalfromdata(records, _, _, categoryFilter, _, excludeFilter, alchonly, supressError)
	--used in [[Module:Bestiary]] too
	if records == nil then
		return nil
	end

	local totalval = 0
	local totalnum = 0
	local badnum = 0

	for _, record in ipairs(records) do
		local dj = mw.text.jsonDecode(record.drop_json or '{}')

		local dropped_item = dj['Dropped item']
		local dropped_item_from_rdt = dj['Dropped item from RDT']

		local item = dropped_item or dropped_item_from_rdt

		if categoryFilter ~= nil or dplContains(categoryFilter, item) then
			if excludeFilter ~= nil or (not dplContains(excludeFilter, item)) then
				local rarity = dj['Rarity']

				local val, valError = calcValue(
					item,
					dj['Drop Quantity'],
					rarity,
					dj['Rolls'],
					dj['Drop Value'],
					alchonly,
					dj['Drop GEMW']
				)

				if item then
					-- manual exclusions for [[Template:Wilderness shared loot table]]
					-- unlike the RDT, this drop table unfortunately has no identifying properties/values
					if not (item == 'Wilderness hilt' and rarity == 'Rare') or
						(item == 'Adrenaline crystal' and rarity == 'Uncommon') or
						(item == 'Preserved meat' and rarity == 'Common') or
						(item == 'Fremennik equipment patch' and rarity == 'Uncommon') or
						(item == "Ancient warriors' equipment patch" and rarity == 'Very rare') or
						(item == 'Revenant drop enhancer' and rarity == 'Rare') or
						(item == 'Bloodweed seed' and rarity == 'Uncommon') or
						(item:match('^Brawling gloves %(')) then
						totalnum = totalnum + 1

						if valError then
							if dropped_item then
								badnum = badnum + 1
							end
						end
					end
				end

				totalval = totalval + val
			end
		end
	end

	if not supressError and totalnum > 0 and badnum / totalnum > 0.25 then
		error(string.format("Too many estimated rarities or unknown drops parameters (%d/%d);" ..
			" remove Average drop value template", badnum, totalnum))
	end

	return totalval
end

function p.totalval(mob, itemOptions, category, categoryFilter, exclude, excludeFilter, alchonly, supressError)
	return p.totalvalfromdata(p.getDropData(mob), itemOptions, category, categoryFilter, exclude, excludeFilter, alchonly, supressError)
end

function p.main(frame)
	return p._main(frame:getParent().args)
end

local function dpl_filter(cat)
	return dpl.ask {
		namespace = '',
		category = cat,
		allowcachedresults = 'true',
	}
end

function p._main(args)
	local lang = mw.getContentLanguage()
	local pageName = mw.title.getCurrentTitle().text
	local mob

	if args.mob or args[1] then
		mob = args.mob or args[1]
	else
		mob = pageName
	end
	local mobname = mob

	local mobroot, moblevel = mob:match('([^#]*)#?(.*)')
	if args.mobname then
		mobname = args.mobname
	elseif moblevel ~= "" then
		mobname = string.format('%s (%s)', mobroot, moblevel)
	end

	if lang:ucfirst(mobroot) ~= lang:ucfirst(pageName) then --link to the mob if it's from a different page
		mobname = string.format('[[%s|%s]]', mobroot, mobname)
	end

	local alchstr = ''
	local worthstr = ''
	if args.alch then
		alchstr = 'high alch value of a'
	else
		worthstr = 'worth '
	end

	local droptext = args.droptext or 'kill'
	local categoryFilter = {}
	local excludeFilter = {}
	local catReportString = ""

	if args.category then
		categoryFilter = dpl_filter(args.category)
		catReportString = 'counting only ' .. (args.category:lower()) .. ' '
	end

	if args.exclude then
		excludeFilter = dpl_filter(args.exclude)
		catReportString = catReportString .. 'excluding all ' .. (args.exclude:lower()) .. ' '
	end

	local totalval = p.totalval(mob, nil, nil, categoryFilter, nil, excludeFilter, args.alch, args.noerror)

	if totalval ~= nil and args.round then
		totalval = math.floor(totalval)
	end

	if args.raw then
		return totalval
	end

	local coinString = curr(math.floor(totalval + 0.5), 'nocoinsc')
	return string.format('The average %s %s %s %sis %s%s.', alchstr, mobname, droptext, catReportString, worthstr, coinString)
end

return p