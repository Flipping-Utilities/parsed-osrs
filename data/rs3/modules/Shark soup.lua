local p = {}

local plink = require("Module:Plink")._plink
local currencies = require("Module:Currencies")._amount

local mushroomAreas = {
	{
		key = "Goshima",
		label = "Goshima",
		toggle = "UseGoshimaMushrooms",
		mushrooms = {
			{ key = "Corpsebloom", name = "Corpsebloom", ratio = 5 },
			{ key = "Immorel", name = "Immorel", ratio = 5 },
			{ key = "Snufftruffle", name = "Snufftruffle", ratio = 5 },
			{ key = "GoshimaWushroom", name = "Wushroom", ratio = 5 },
			{ key = "Buttercap", name = "Buttercap", ratio = 1 },
		},
	},
	{
		key = "Turtles",
		label = "The Islands That Once Were Turtles",
		toggle = "UseTurtlesMushrooms",
		mushrooms = {
			{ key = "Lactarius", name = "Lactarius", ratio = 5 },
			{ key = "Paraspore", name = "Paraspore", ratio = 5 },
			{ key = "PurpleBellow", name = "Purple bellow", ratio = 5 },
			{ key = "TurtlesWushroom", name = "Wushroom", ratio = 5 },
			{ key = "Toastool", name = "Toastool", ratio = 1 },
		},
	},
	{
		key = "Uncharted",
		label = "Uncharted Isles",
		toggle = "UseUnchartedMushrooms",
		mushrooms = {
			{ key = "ArcPuffball", name = "Arc puffball", ratio = 2 },
			{ key = "Blushroom", name = "Blushroom", ratio = 2 },
			{ key = "Honeyfungus", name = "Honeyfungus", ratio = 2 },
			{ key = "InkyCap", name = "Inky cap", ratio = 2 },
			{ key = "Sporcini", name = "Sporcini", ratio = 2 },
			{ key = "Russula", name = "Russula", ratio = 1 },
			{ key = "Summertwirl", name = "Summertwirl", ratio = 1 },
		},
	},
}

local function getNumber(value)
	if value == nil or value == "" then
		return 0
	end

	local number = tonumber(value)

	if number == nil then
		return 0
	end

	number = math.floor(number)

	if number < 0 then
		return 0
	end

	return number
end

local function getBoolean(value)
	if type(value) == "boolean" then
		return value
	end

	value = tostring(value or ""):lower()

	return value == "true" or value == "1" or value == "yes" or value == "on"
end

local function getBooleanDefault(value, default)
	if value == nil or value == "" then
		return default
	end

	return getBoolean(value)
end

local function floorDiv(value, divisor)
	value = tonumber(value) or 0

	if value <= 0 then
		return 0
	end

	return math.floor(value / divisor)
end

local function ceilDiv(value, divisor)
	value = tonumber(value) or 0

	if value <= 0 then
		return 0
	end

	return math.ceil(value / divisor)
end

local function formatNumber(value)
	if value == nil then
		return "0"
	end

	if type(value) ~= "number" then
		return tostring(value)
	end

	if value == math.floor(value) then
		return tostring(value)
	end

	local formatted = string.format("%.2f", value)
	formatted = formatted:gsub("0+$", ""):gsub("%.$", "")
	return formatted
end

local function formatMissing(value)
	if type(value) ~= "number" then
		return tostring(value)
	end

	return formatNumber(value)
end

local function itemName(name, noPlink)
	if noPlink then
		return name
	end

	return plink(name)
end

local function missing(required, available)
	return required - available
end

local function getUpgradeMultiplier(upgrade)
	if upgrade == "None" then
		return "No", 85
	elseif upgrade == "Level I" then
		return upgrade, 93
	elseif upgrade == "Level II" then
		return upgrade, 102
	end

	return error("Invalid commodity sell price upgrade level.")
end

local function getEnergy(args)
	if args.Energy ~= nil and args.Energy ~= "" then
		return getNumber(args.Energy)
	end

	-- Backwards compatibility with the original calculator.
	return getNumber(args.EnergyBowl)
end

local function getOptimizeTransmutation(args)
	if args.OptimizeTransmutation ~= nil and args.OptimizeTransmutation ~= "" then
		return getBoolean(args.OptimizeTransmutation)
	end

	if args.TransmuteOptimal ~= nil and args.TransmuteOptimal ~= "" then
		return getBoolean(args.TransmuteOptimal)
	end

	-- Backwards compatibility with the original calculator.
	return getBoolean(args.TransmuteBowl)
end

local function getUseBowlTransmutation(args)
	-- Missing Shiny tortle shell bowls default to being calculated from oil-to-bowl transmutation.
	return getBooleanDefault(args.UseBowlTransmutation, true)
end

local function getCookingBonuses(args)
	local portableRange = getBoolean(args.PortableRangeWaikoGrill)
	local brooch = getBoolean(args.BroochOfTheGods)
	local toque = getBoolean(args.ModifiedSousChefsToque)

	local activeBonuses = 0

	if portableRange then
		activeBonuses = activeBonuses + 1
	end

	if toque then
		activeBonuses = activeBonuses + 1
	end

	-- Brooch of the gods only applies while Portable Range/Waiko Grill is used.
	if portableRange and brooch then
		activeBonuses = activeBonuses + 1
	end

	return {
		portableRange = portableRange,
		brooch = brooch,
		toque = toque,
		activeBonuses = activeBonuses,
		percent = activeBonuses * 5,
		numerator = 100 + (activeBonuses * 5),
		denominator = 100,
	}
end

local function expectedOutputFromActions(actions, bonuses)
	return (actions * bonuses.numerator) / bonuses.denominator
end

local function actionsNeededForExpectedOutput(outputAmount, bonuses)
	return ceilDiv(outputAmount * bonuses.denominator, bonuses.numerator)
end

local function expectedOilFromRawWobbegong(rawWobbegong, bonuses)
	-- Base recipe is 2 Raw wobbegong -> 1 Wobbegong oil.
	-- Output bonuses are chance-based, so this is expected output.
	local cookingActions = floorDiv(rawWobbegong, 2)
	return expectedOutputFromActions(cookingActions, bonuses)
end

local function rawWobbegongNeededForOil(oilAmount, bonuses)
	-- Base recipe is 2 Raw wobbegong -> 1 Wobbegong oil.
	-- Raw wobbegong must be consumed in complete pairs, so calculate the
	-- required oil-cooking actions first, then multiply by 2.
	local cookingActions = actionsNeededForExpectedOutput(oilAmount, bonuses)
	return cookingActions * 2
end

local function mushroomAreaEnabled(args, area)
	-- Mushroom source areas default to disabled. They are counted only when explicitly toggled on.
	return getBooleanDefault(args[area.toggle], false)
end

local function getMushroomData(args)
	local directSliced = getNumber(args.Mushroom)
	local sourceRawTotal = 0
	local sourceSlicedTotal = 0
	local enabledAreaLabels = {}

	for _, area in ipairs(mushroomAreas) do
		local enabled = mushroomAreaEnabled(args, area)

		for _, mushroom in ipairs(area.mushrooms) do
			local rawAmount = getNumber(args[mushroom.key])
			local slicedAmount = floorDiv(rawAmount, mushroom.ratio)

			sourceRawTotal = sourceRawTotal + rawAmount

			if enabled then
				sourceSlicedTotal = sourceSlicedTotal + slicedAmount
			end
		end

		if enabled then
			enabledAreaLabels[#enabledAreaLabels + 1] = area.label
		end
	end

	return {
		directSliced = directSliced,
		sourceRaw = sourceRawTotal,
		sourceSliced = sourceSlicedTotal,
		totalSliced = directSliced + sourceSlicedTotal,
		enabledAreaLabels = enabledAreaLabels,
	}
end

local function getResources(args, bonuses)
	local mushrooms = getMushroomData(args)
	local rawWobbegong = getNumber(args.Fish)

	local resources = {
		bambooBundle = getNumber(args.BambooBundle),
		goldenBamboo = getNumber(args.Bamboo),

		bowl = getNumber(args.Bowl),
		bowlShard = getNumber(args.BowlShard),
		useBowlTransmutation = getUseBowlTransmutation(args),

		slicedMushroom = getNumber(args.Mushroom),
		sourceMushroomRaw = mushrooms.sourceRaw,
		sourceMushroomSliced = mushrooms.sourceSliced,
		enabledMushroomAreas = mushrooms.enabledAreaLabels,

		oil = getNumber(args.Oil),
		rawWobbegong = rawWobbegong,
		oilFromRawWobbegong = expectedOilFromRawWobbegong(rawWobbegong, bonuses),

		salt = getNumber(args.Salt),
		energy = getEnergy(args),
	}

	resources.bundleFromGoldenBamboo = floorDiv(resources.goldenBamboo, 2)
	resources.bowlFromChippings = resources.useBowlTransmutation and 0 or floorDiv(resources.bowlShard, 4)

	resources.totalBambooBundle = resources.bambooBundle + resources.bundleFromGoldenBamboo
	resources.totalBowl = resources.bowl + resources.bowlFromChippings
	resources.totalMushroom = mushrooms.totalSliced
	resources.totalOil = resources.oil + resources.oilFromRawWobbegong

	return resources
end

function p.equivalentTarget(target, targetType, upgrade, upgradeMultiplier)
	target = getNumber(target)
	targetType = targetType or "Shark Soup"

	local equivalentTargetAmount = 0
	local sharkSoupOutput = target

	if targetType == "Shark Soup" then
		targetType = "Shark soup"
	end

	local equivalentTargetString = currencies(target, targetType)

	if targetType == "Shark soup" then
		equivalentTargetString = "<strong>" .. equivalentTargetString .. "</strong>"
	end

	equivalentTargetString = equivalentTargetString .. " is equivalent to "

	if targetType == "Shark soup" then
		equivalentTargetAmount = target * upgradeMultiplier
		equivalentTargetString = equivalentTargetString .. currencies(equivalentTargetAmount, "Chimes") .. "."
	elseif targetType == "Chimes" then
		equivalentTargetAmount = math.ceil(target / upgradeMultiplier)
		equivalentTargetString = equivalentTargetString
			.. "<strong>"
			.. currencies(equivalentTargetAmount, "Shark soup")
			.. "</strong>."
		sharkSoupOutput = equivalentTargetAmount
	else
		return error("Invalid target type.")
	end

	return { amount = sharkSoupOutput, str = equivalentTargetString }
end

local function emptyPlan(cookingActions, resources)
	return {
		canCraft = cookingActions <= 0,
		cookingActions = cookingActions,

		saltToOilBatches = 0,
		oilToBowlBatches = 0,

		saltConsumedForOil = 0,
		oilCreatedFromSalt = 0,
		oilConsumedForBowls = 0,
		bowlsCreatedFromOil = 0,
		energyConsumed = 0,

		finalSalt = resources.salt,
		finalOil = resources.totalOil,
		finalBowl = resources.totalBowl,
		finalEnergy = resources.energy,
	}
end

local function canCraftActionsWithTransmutation(cookingActions, resources)
	cookingActions = getNumber(cookingActions)

	local plan = emptyPlan(cookingActions, resources)

	if cookingActions <= 0 then
		plan.canCraft = true
		return plan
	end

	if cookingActions > resources.totalBambooBundle then
		return plan
	end

	if cookingActions > resources.totalMushroom then
		return plan
	end

	-- Salt is required directly by Shark soup, so final salt must stay >= cooking actions.
	if cookingActions > resources.salt then
		return plan
	end

	-- 10 Wobbegong oil + 10 Ancestral energy -> 10 shiny tortle shell bowls.
	local oilToBowlBatches = resources.useBowlTransmutation and ceilDiv(cookingActions - resources.totalBowl, 10) or 0

	-- After making bowls, enough Wobbegong oil must remain for the Shark soups.
	-- 20 Alaea sea salt + 20 Ancestral energy -> 10 Wobbegong oil.
	local oilRequiredBeforeOilToBowl = cookingActions + (oilToBowlBatches * 10)
	local saltToOilBatches = ceilDiv(oilRequiredBeforeOilToBowl - resources.totalOil, 10)

	local finalSalt = resources.salt - (saltToOilBatches * 20)
	local finalOil = resources.totalOil + (saltToOilBatches * 10) - (oilToBowlBatches * 10)
	local finalBowl = resources.totalBowl + (oilToBowlBatches * 10)
	local finalEnergy = resources.energy - (saltToOilBatches * 20) - (oilToBowlBatches * 10)

	if finalSalt < cookingActions then
		return plan
	end

	if finalOil < cookingActions then
		return plan
	end

	if finalBowl < cookingActions then
		return plan
	end

	if finalEnergy < 0 then
		return plan
	end

	plan.canCraft = true
	plan.saltToOilBatches = saltToOilBatches
	plan.oilToBowlBatches = oilToBowlBatches

	plan.saltConsumedForOil = saltToOilBatches * 20
	plan.oilCreatedFromSalt = saltToOilBatches * 10
	plan.oilConsumedForBowls = oilToBowlBatches * 10
	plan.bowlsCreatedFromOil = oilToBowlBatches * 10
	plan.energyConsumed = (saltToOilBatches * 20) + (oilToBowlBatches * 10)

	plan.finalSalt = finalSalt
	plan.finalOil = finalOil
	plan.finalBowl = finalBowl
	plan.finalEnergy = finalEnergy

	return plan
end

local function maxCraftableActionsWithTransmutation(resources)
	local low = 0
	local high = math.min(resources.totalBambooBundle, resources.totalMushroom, resources.salt)

	if not resources.useBowlTransmutation then
		high = math.min(high, resources.totalBowl)
	end

	local bestAmount = 0
	local bestPlan = canCraftActionsWithTransmutation(0, resources)

	while low <= high do
		local mid = math.floor((low + high) / 2)
		local plan = canCraftActionsWithTransmutation(mid, resources)

		if plan.canCraft then
			bestAmount = mid
			bestPlan = plan
			low = mid + 1
		else
			high = mid - 1
		end
	end

	return {
		amount = bestAmount,
		plan = bestPlan,
	}
end

local function maxCraftableActionsWithoutTransmutation(resources)
	local amount = math.floor(math.min(
		resources.totalBambooBundle,
		resources.totalMushroom,
		resources.salt,
		resources.totalOil,
		resources.totalBowl
	))

	return {
		amount = amount,
		plan = emptyPlan(amount, resources),
	}
end

local function planForTable(cookingActions, resources, optimizeTransmutation)
	if not optimizeTransmutation then
		return emptyPlan(cookingActions, resources), maxCraftableActionsWithoutTransmutation(resources)
	end

	local selectedTargetPlan = canCraftActionsWithTransmutation(cookingActions, resources)
	local maxCraftable = maxCraftableActionsWithTransmutation(resources)

	if selectedTargetPlan.canCraft then
		return selectedTargetPlan, maxCraftable
	end

	-- Keep the selected target as the target. The plan only affects the "after transmutation" columns.
	return maxCraftable.plan, maxCraftable
end

local function addRow(rows, row)
	rows[#rows + 1] = row
end

local function buildRows(cookingActions, resources, plan, optimizeTransmutation, bonuses)
	local rows = {}

	local missingBundleBefore = math.max(0, cookingActions - resources.bambooBundle)
	local missingOilBeforeDirect = math.max(0, cookingActions - resources.oil)
	local missingBowlBeforeDirect = math.max(0, cookingActions - resources.bowl)
	local bowlNotes = resources.useBowlTransmutation
		and "Counts direct bowls before transmutation. Missing bowls are calculated from Wobbegong oil and Ancestral energy."
		or "Includes bowls from Shiny shell chippings."

	addRow(rows, {
		name = "Bundle of bamboo",
		available = resources.totalBambooBundle,
		needed = cookingActions,
		missingBefore = missing(cookingActions, resources.totalBambooBundle),
		availableAfter = resources.totalBambooBundle,
		missingAfter = missing(cookingActions, resources.totalBambooBundle),
		notes = "Includes bundles from Golden bamboo.",
	})

	addRow(rows, {
		name = "Golden bamboo",
		available = resources.goldenBamboo,
		needed = missingBundleBefore * 2,
		missingBefore = (missingBundleBefore * 2) - resources.goldenBamboo,
		availableAfter = resources.goldenBamboo,
		missingAfter = (missingBundleBefore * 2) - resources.goldenBamboo,
		notes = "2 Golden bamboo = 1 Bundle of bamboo.",
	})

	addRow(rows, {
		name = "Wobbegong oil",
		available = resources.totalOil,
		needed = cookingActions,
		missingBefore = missing(cookingActions, resources.totalOil),
		availableAfter = plan.finalOil,
		missingAfter = missing(cookingActions, plan.finalOil),
		notes = "Includes expected oil from Raw wobbegong.",
	})

	addRow(rows, {
		name = "Raw wobbegong",
		available = resources.rawWobbegong,
		needed = rawWobbegongNeededForOil(missingOilBeforeDirect, bonuses),
		missingBefore = rawWobbegongNeededForOil(missingOilBeforeDirect, bonuses) - resources.rawWobbegong,
		availableAfter = resources.rawWobbegong,
		missingAfter = "N/A",
		notes = "2 raw fish cook into 1 oil before active output bonuses.",
	})

	addRow(rows, {
		name = "Alaea sea salt",
		available = resources.salt,
		needed = cookingActions,
		missingBefore = missing(cookingActions, resources.salt),
		availableAfter = plan.finalSalt,
		missingAfter = missing(cookingActions, plan.finalSalt),
		notes = optimizeTransmutation and "May be consumed by salt-to-oil transmutation." or "Direct Shark soup ingredient.",
	})

	addRow(rows, {
		name = "Sliced mushrooms (The Arc)",
		available = resources.totalMushroom,
		needed = cookingActions,
		missingBefore = missing(cookingActions, resources.totalMushroom),
		availableAfter = resources.totalMushroom,
		missingAfter = missing(cookingActions, resources.totalMushroom),
		notes = "Includes direct sliced mushrooms and counted mushroom conversions.",
	})

	addRow(rows, {
		name = "Shiny tortle shell bowl",
		available = resources.totalBowl,
		needed = cookingActions,
		missingBefore = missing(cookingActions, resources.totalBowl),
		availableAfter = plan.finalBowl,
		missingAfter = missing(cookingActions, plan.finalBowl),
		notes = bowlNotes,
	})

	if resources.useBowlTransmutation then
		addRow(rows, {
			name = "Shiny shell chippings",
			available = resources.bowlShard,
			needed = "N/A",
			missingBefore = "N/A",
			availableAfter = resources.bowlShard,
			missingAfter = "N/A",
			notes = "Not used while missing bowls are calculated from transmutation.",
		})
	else
		addRow(rows, {
			name = "Shiny shell chippings",
			available = resources.bowlShard,
			needed = missingBowlBeforeDirect * 4,
			missingBefore = (missingBowlBeforeDirect * 4) - resources.bowlShard,
			availableAfter = resources.bowlShard,
			missingAfter = "N/A",
			notes = "4 Shiny shell chippings = 1 bowl.",
		})
	end

	addRow(rows, {
		name = "Ancestral energy",
		available = resources.energy,
		needed = optimizeTransmutation and plan.energyConsumed or 0,
		missingBefore = "N/A",
		availableAfter = plan.finalEnergy,
		missingAfter = "N/A",
		notes = optimizeTransmutation and "Used only by transmutation." or "Enable optimized transmutation to use energy.",
	})

	return rows
end

local function renderTable(rows, optimizeTransmutation, neededHeader)
	local t = mw.html.create("table")
	t:addClass("wikitable lighttable sticky-header sortable autosort=1,a")

	local header = t:tag("tr")
	header:tag("th"):wikitext("Resource"):done()
	header:tag("th"):wikitext("Available before transmutation"):done()
	header:tag("th"):wikitext(neededHeader or "Needed for target"):done()
	header:tag("th"):wikitext("Missing before transmutation"):done()

	if optimizeTransmutation then
		header:tag("th"):wikitext("Available after optimized transmutation"):done()
		header:tag("th"):wikitext("Missing after optimized transmutation"):done()
	end

	header:tag("th"):wikitext("Notes"):done()
	header:done()

	for _, row in ipairs(rows) do
		local missingBeforeStyle = row.missingBefore == "N/A" and "table-na" or ""
		local missingAfterStyle = row.missingAfter == "N/A" and "table-na" or ""

		local tr = t:tag("tr")
		tr:tag("td"):wikitext(itemName(row.name, row.noPlink)):done()
		tr:tag("td"):wikitext(formatNumber(row.available)):done()
		tr:tag("td"):wikitext(formatNumber(row.needed)):done()
		tr:tag("td"):wikitext(formatMissing(row.missingBefore)):addClass(missingBeforeStyle):done()

		if optimizeTransmutation then
			tr:tag("td"):wikitext(formatNumber(row.availableAfter)):done()
			tr:tag("td"):wikitext(formatMissing(row.missingAfter)):addClass(missingAfterStyle):done()
		end

		tr:tag("td"):wikitext(row.notes):done()
		tr:done()
	end

	return tostring(t)
end

local function renderBonusSummary(bonuses)
	local active = {}

	if bonuses.portableRange then
		active[#active + 1] = "Portable Range/Waiko Grill"
	end

	if bonuses.toque then
		active[#active + 1] = "Modified sous chef's toque"
	end

	if bonuses.brooch and bonuses.portableRange then
		active[#active + 1] = "Brooch of the gods"
	end

	if #active == 0 then
		return "No cooking output bonuses are active."
	end

	return "Cooking output bonuses: "
		.. table.concat(active, ", ")
		.. " ("
		.. tostring(bonuses.percent)
		.. "% expected extra output)."
end

local function renderTransmutationSummary(plan, maxCraftable, cookingActions, bonuses, optimizeTransmutation)
	if not optimizeTransmutation then
		return ""
	end

	local expectedMaxSoupOutput = expectedOutputFromActions(maxCraftable.amount, bonuses)
	local text = ""

	text = text
		.. "Maximum craftable from owned resources after optimized transmutation: <strong>"
		.. formatNumber(maxCraftable.amount)
		.. "</strong> cooking action"
		.. (maxCraftable.amount == 1 and "" or "s")
		.. ", producing about <strong>"
		.. formatNumber(expectedMaxSoupOutput)
		.. "</strong> Shark soup"
		.. (expectedMaxSoupOutput == 1 and "" or "s")
		.. " on average.<br>"

	if plan.canCraft and cookingActions <= maxCraftable.amount then
		text = text .. "The selected target can be reached with the entered resources after optimized transmutation.<br>"
	else
		text = text
			.. "The selected target cannot be fully reached with the entered resources. Missing values still compare against the selected target.<br>"
	end

	if plan.saltToOilBatches > 0 or plan.oilToBowlBatches > 0 then
		text = text
			.. "Optimized transmutation plan: "
			.. tostring(plan.saltToOilBatches)
			.. " salt-to-oil batch"
			.. (plan.saltToOilBatches == 1 and "" or "es")
			.. " and "
			.. tostring(plan.oilToBowlBatches)
			.. " oil-to-bowl batch"
			.. (plan.oilToBowlBatches == 1 and "" or "es")
			.. ". This consumes "
			.. tostring(plan.saltConsumedForOil)
			.. " Alaea sea salt, "
			.. tostring(plan.oilConsumedForBowls)
			.. " Wobbegong oil, and "
			.. tostring(plan.energyConsumed)
			.. " Ancestral energy, creating "
			.. tostring(plan.oilCreatedFromSalt)
			.. " Wobbegong oil and "
			.. tostring(plan.bowlsCreatedFromOil)
			.. " shiny tortle shell bowls.<br>"
	else
		text = text .. "No transmutation is used by the optimized plan.<br>"
	end

	return text
end

local function renderOptimizedPlanSummary(plan)
	if plan.saltToOilBatches > 0 or plan.oilToBowlBatches > 0 then
		return "Optimized transmutation path: "
			.. tostring(plan.saltToOilBatches)
			.. " salt-to-oil batch"
			.. (plan.saltToOilBatches == 1 and "" or "es")
			.. " and "
			.. tostring(plan.oilToBowlBatches)
			.. " oil-to-bowl batch"
			.. (plan.oilToBowlBatches == 1 and "" or "es")
			.. ". This consumes "
			.. tostring(plan.saltConsumedForOil)
			.. " Alaea sea salt, "
			.. tostring(plan.oilConsumedForBowls)
			.. " Wobbegong oil, and "
			.. tostring(plan.energyConsumed)
			.. " Ancestral energy, creating "
			.. tostring(plan.oilCreatedFromSalt)
			.. " Wobbegong oil and "
			.. tostring(plan.bowlsCreatedFromOil)
			.. " shiny tortle shell bowls.<br>"
	end

	return "No transmutation is used by the optimized path.<br>"
end

local function renderResourcesMode(args, displayUpgrade, upgradeMultiplier, resources, bonuses)
	local maxCraftable = maxCraftableActionsWithTransmutation(resources)
	local plan = maxCraftable.plan
	local cookingActions = maxCraftable.amount
	local expectedSoupOutput = expectedOutputFromActions(cookingActions, bonuses)
	local expectedChimes = expectedSoupOutput * upgradeMultiplier
	local rows = buildRows(cookingActions, resources, plan, true, bonuses)

	local text = ""
	text = text
		.. "With "
		.. displayUpgrade
		.. " [[Waiko_Reward_Shop#Upgrades|Commodity sell price increase]],<br>"
		.. "Resource mode ignores the target amount and calculates the maximum output from the resources entered.<br>"
		.. renderBonusSummary(bonuses)
		.. "<br>"
		.. "Maximum optimized output from owned resources: <strong>"
		.. formatNumber(cookingActions)
		.. "</strong> cooking action"
		.. (cookingActions == 1 and "" or "s")
		.. ", producing about <strong>"
		.. formatNumber(expectedSoupOutput)
		.. "</strong> Shark soup"
		.. (expectedSoupOutput == 1 and "" or "s")
		.. " on average. This is equivalent to about <strong>"
		.. formatNumber(expectedChimes)
		.. " Chimes</strong>.<br>"
		.. renderOptimizedPlanSummary(plan)

	if not resources.useBowlTransmutation then
		text = text .. "Bowl transmutation is disabled, so Shiny shell chippings are counted as the bowl source.<br>"
	end

	return text .. renderTable(rows, true, "Needed for maximum output")
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local displayUpgrade, upgradeMultiplier = getUpgradeMultiplier(args.Upgrade)
	local bonuses = getCookingBonuses(args)
	local resources = getResources(args, bonuses)
	local targetType = args.SoupChimeToggle or "Shark Soup"

	if targetType == "Resources" then
		return renderResourcesMode(args, displayUpgrade, upgradeMultiplier, resources, bonuses)
	end

	local optimizeTransmutation = getOptimizeTransmutation(args) or resources.useBowlTransmutation

	local equivalentTargetReturn = p.equivalentTarget(args.SharkSoup, targetType, displayUpgrade, upgradeMultiplier)
	local targetSoupOutput = equivalentTargetReturn.amount
	local cookingActions = actionsNeededForExpectedOutput(targetSoupOutput, bonuses)
	local expectedSoupOutput = expectedOutputFromActions(cookingActions, bonuses)

	local plan, maxCraftable = planForTable(cookingActions, resources, optimizeTransmutation)
	local rows = buildRows(cookingActions, resources, plan, optimizeTransmutation, bonuses)

	local text = ""
	text = text
		.. "With "
		.. displayUpgrade
		.. " [[Waiko_Reward_Shop#Upgrades|Commodity sell price increase]],<br>"
		.. equivalentTargetReturn.str
		.. "<br>"
		.. renderBonusSummary(bonuses)
		.. "<br>"
		.. "Required cooking actions for the target: <strong>"
		.. formatNumber(cookingActions)
		.. "</strong>. These actions are expected to produce about <strong>"
		.. formatNumber(expectedSoupOutput)
		.. "</strong> Shark soup"
		.. (expectedSoupOutput == 1 and "" or "s")
		.. ".<br>"
		.. renderTransmutationSummary(plan, maxCraftable, cookingActions, bonuses, optimizeTransmutation)

	return text .. renderTable(rows, optimizeTransmutation)
end

return p