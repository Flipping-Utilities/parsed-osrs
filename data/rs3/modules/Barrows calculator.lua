local p = {}

local coins = require('Module:Coins')._amount
local gePrice = require('Module:Exchange')._price
local paramTest = require('Module:Paramtest')
local yesNo = require('module:Yesno')

local brothersOrder = { 'Ahrim', 'Dharok', 'Guthan', 'Karil', 'Torag', 'Verac', 'Akrisae' }
local barrowsEquipment = {
	['Ahrim'] = {"Ahrim's hood", "Ahrim's robe top", "Ahrim's robe skirt", "Ahrim's staff", "Ahrim's wand", "Ahrim's book of magic"},
	['Dharok'] = {"Dharok's helm", "Dharok's platebody", "Dharok's platelegs", "Dharok's greataxe"},
	['Guthan'] = {"Guthan's helm", "Guthan's platebody", "Guthan's chainskirt", "Guthan's warspear"},
	['Karil'] = {"Karil's coif", "Karil's top", "Karil's skirt", "Karil's crossbow", "Karil's pistol crossbow", "Karil's off-hand pistol crossbow"},
	['Torag'] = {"Torag's helm", "Torag's platebody", "Torag's platelegs", "Torag's hammer"},
	['Verac'] = {"Verac's helm", "Verac's brassard", "Verac's plateskirt", "Verac's flail"},
	['Akrisae'] = {"Akrisae's hood", "Akrisae's robe top", "Akrisae's robe skirt", "Akrisae's war mace"}
}
local linzaEquipment = {
	['Linza'] = {"Linza's helm", "Linza's cuirass", "Linza's greaves", "Linza's hammer", "Linza's shield"}
}
local brothersCombat = {
	['Ahrim'] = 150,
	['Dharok'] = 150,
	['Guthan'] = 150,
	['Karil'] = 150,
	['Torag'] = 150,
	['Verac'] = 150,
	['Akrisae'] = 115
}

local cryptCombat = {
	['bloodworm'] = 63,
	['cryptRat'] = 70,
	['giantCryptRat'] = 77,
	['cryptSpider'] = 63,
	['giantCryptSpider'] = 84,
	['skeleton1'] = 86,
	['skeleton2'] = 88
}

local lootBounds = {
	{item = "Coins", low = 1, high = 380, divisor = 0.5},
	{item = "Mind rune", low = 381, high = 505, divisor = 1.5, rune = true},
	{item = "Chaos rune", low = 506, high = 630, divisor = 4.5, rune = true},
	{item = "Death rune", low = 631, high = 755, divisor = 9, rune = true},
	{item = "Blood rune", low = 756, high = 880, divisor = 20, rune = true},
	{item = "Bolt rack", low = 881, high = 1005, divisor = 25},
	{item = "Loop half of a key", low = 1006, high = 1008, divisor = 1000},
	{item = "Tooth half of a key", low = 1009, high = 1011, divisor = 1000},
	{item = "Dragon helm", low = 1012, high = 1014, divisor = 1000}
}

function p.main(frame)
	local args = frame:getParent().args
	mw.logObject(args)

	local toggleUnitKill, toggleMorytaniaHard = paramTest.defaults{ {args.toggleUnitKill, 'no' }, {args.toggleMorytaniaHard, 'no'} }
	toggleUnitKill = yesNo(toggleUnitKill)
	toggleMorytaniaHard = yesNo(toggleMorytaniaHard)

	local bloodworm, cryptRat, giantCryptRat, cryptSpider, giantCryptSpider, skeleton1, skeleton2 = paramTest.defaults{ {args.bloodworm, 0 }, {args.cryptRat, 0 }, {args.giantCryptRat, 0 }, {args.cryptSpider, 0 }, {args.giantCryptSpider, 0 }, {args.skeleton1, 0 }, {args.skeleton2, 0 } }
	local cryptCombatLevels = paramTest.defaults{ {args.cryptCombatLevels, 0 } }

	local brothersKillList = {}
	local brothersCombatLevel = 0
	local cryptCombatLevel = 0
	local linzaCombatLevel = yesNo(args['Linza']) and 150 or 0
	for _, monster in ipairs(brothersOrder) do
		if(yesNo(args[monster])) then
			table.insert(brothersKillList, monster)
			brothersCombatLevel = brothersCombatLevel + brothersCombat[monster]
		end
	end
	if(toggleUnitKill) then
		cryptCombatLevel = cryptCombatLevel + (bloodworm * cryptCombat['bloodworm']) + (cryptRat * cryptCombat['cryptRat']) + (giantCryptRat * cryptCombat['giantCryptRat']) + (cryptSpider * cryptCombat['cryptSpider']) + (giantCryptSpider * cryptCombat['giantCryptSpider']) + (skeleton1 * cryptCombat['skeleton1']) + (skeleton2 * cryptCombat['skeleton2'])
	else
		cryptCombatLevel = cryptCombatLevels
	end

	local rewardPotential = math.min(1000, (brothersCombatLevel + cryptCombatLevel + linzaCombatLevel)) + (2 * #brothersKillList)
	local rewardRolls = math.min(1 + #brothersKillList, 7)
	local denominator = math.max(450 - (58 * #brothersKillList), 73)
	local barrowsItemExpectation = {}
	for _, monster in ipairs(brothersKillList) do
		barrowsItemExpectation[monster] = (1.0 * rewardRolls) / (denominator * #barrowsEquipment[monster] * #brothersKillList)
	end
	local totalEquipmentExpectation = 0.0
	local totalLootExpectation = 0.0

	--Each roll gives a 1/102 chance at a piece of Barrows equipment. There are 24 eligible pieces, so each is 1/2448 per roll. On average you will get 1/14.57 Barrows items per chest.
	--Barrots equipment table

	local rollsLine = 'Killing '
	if(rewardRolls == 1) then
		rollsLine = rollsLine .. 'no brothers gives a total of ' .. rewardRolls .. ' roll for the [[Chest (The Barrows Brothers)|Barrows chest]].'
	else
		for i, brother in ipairs(brothersKillList) do
			if(i > 1) then
				rollsLine = rollsLine .. ', '
			end
			rollsLine = rollsLine .. "'''" .. brother .. "'''"
		end
		rollsLine = rollsLine .. ' gives a total of ' .. rewardRolls .. ' rolls for the [[Chest (The Barrows Brothers)|Barrows chest]].'
	end

	local lootLine = ''
	lootLine = lootLine ..  "Killing an additional '''" .. cryptCombatLevel .. "''' combat levels worth of crypt monsters gives a total of '''" .. rewardPotential .. "''' reward points (" .. string.format('%.1f%%', (100 * rewardPotential) / 1014) .. " of maximum possible). That makes you eligible for the following rewards:\n"

	local lootTable = mw.html.create('table')
		lootTable:addClass('wikitable align-center-1')
			:tag('tr')
				:tag('th'):wikitext('Item'):attr('colspan', 2):done()
				:tag('th'):wikitext('Quantity per roll'):done()
				:tag('th'):wikitext('Price'):done()
				:tag('th'):wikitext('Chance per roll'):done()
				:tag('th'):wikitext('Expected per chest'):done()
				:tag('th'):wikitext('Expected value'):done()

	for _, loot in ipairs(lootBounds) do
		if(loot['low'] > rewardPotential) then
			break
		end
		local high = math.min(loot['high'], rewardPotential)
		local lowQty = math.floor(loot['low'] / loot['divisor'])
		local highQty = math.floor( (high - 1) / loot['divisor'])
		local chancePerRoll = ((1 - (1 / denominator)) * (high - loot['low'] + 1)) / rewardPotential
		local runesMultiplier = 1.0
		if(toggleMorytaniaHard and (loot['rune'])) then
			runesMultiplier = 2
			lowQty = math.floor(lowQty * 2)
			highQty = math.floor(highQty * 2)
		end
		local expectedCount = 0.0
		for i = loot['low'], high, 1 do
			expectedCount = expectedCount + math.floor(runesMultiplier * math.floor(i / loot['divisor']))
		end
		expectedCount = ((1 - (1 / denominator)) * rewardRolls * expectedCount) / rewardPotential
		local qtyRange = tostring(lowQty)
		if(lowQty ~= highQty) then
			qtyRange = lowQty .. '–' .. highQty
		end
		local item = loot['item']
		local price = 1
		if(item ~= "Coins") then
			price = gePrice(item)
		end
		totalLootExpectation = totalLootExpectation + (price * expectedCount)
		lootTable:tag('tr')
			:tag('td'):wikitext('[[File:' .. item .. '.png|link=' .. item .. ']]'):done()
			:tag('td'):wikitext('[[' .. item .. ']]'):done()
			:tag('td'):wikitext(qtyRange):done()
			:tag('td'):wikitext(coins(price)):done()
			:tag('td'):wikitext(string.format('%.3f%%', 100 * chancePerRoll)):done()
			:tag('td'):wikitext(string.format('%.2f', expectedCount)):done()
			:tag('td'):wikitext(coins(price * expectedCount)):done()
	end

	lootTable:tag('tr')
		:tag('th'):attr('colspan', 6):done()
		:tag('th'):wikitext(coins(totalLootExpectation)):done()

	lootLine = lootLine .. tostring(lootTable)

	local barrowsLootLine = ''
	if(rewardRolls == 1 and not yesNo(args['Linza'])) then
		barrowsLootLine = barrowsLootLine .. "No Barrows brothers were killed, so there is no chance for [[Barrows equipment]]."
	else
		local eligible_qty = 0
		for _, monster in ipairs(brothersKillList) do
			eligible_qty = eligible_qty + #barrowsEquipment[monster]
		end
		if not(rewardRolls == 1) then
			barrowsLootLine = barrowsLootLine .. "Each roll is a '''1/" .. denominator .. "''' chance to be one piece of [[Barrows equipment]]. There are '''" .. eligible_qty .. "''' eligible pieces, therefore each is '''1/" .. denominator * eligible_qty .. "''' per roll. On average you will get 1/" .. string.format('%.2f', denominator/rewardRolls) .. " Barrows items per chest.\n"
		end
		if(yesNo(args['Linza'])) then
			barrowsLootLine = barrowsLootLine .. "As Linza is killed, there is an independent '''1/96''' roll for a [[Linza the Disgraced's equipment|Linza's equipment]] piece.\n"
		end
		
		local barrowsTable = mw.html.create('table')
		barrowsTable:addClass('wikitable sticky-header align-center-1')
			:tag('tr')
				:tag('th'):wikitext('Item'):attr('colspan', 2):done()
				:tag('th'):wikitext('Price'):done()
				:tag('th'):wikitext('Expected per chest'):done()
				:tag('th'):wikitext('Expected value'):done()

		for _, brother in ipairs(brothersKillList) do
			for _, item in ipairs(barrowsEquipment[brother]) do
				local price = gePrice(item)
				totalEquipmentExpectation = totalEquipmentExpectation + (price * barrowsItemExpectation[brother])
				barrowsTable:tag('tr')
					:tag('td'):wikitext('[[File:' .. item .. '.png|link=' .. item .. ']]'):done()
					:tag('td'):wikitext('[[' .. item .. ']]'):done()
					:tag('td'):wikitext(coins(price)):done()
					:tag('td'):wikitext(string.format('%.3f%%', 100 * barrowsItemExpectation[brother])):done()
					:tag('td'):wikitext(coins(price * barrowsItemExpectation[brother])):done()
			end
		end
		if(yesNo(args['Linza'])) then
			for _, item in ipairs(linzaEquipment['Linza']) do
				local price = gePrice(item)
				totalEquipmentExpectation = totalEquipmentExpectation + (price * 1 / 480)
				barrowsTable:tag('tr')
					:tag('td'):wikitext('[[File:' .. item .. '.png|link=' .. item .. ']]'):done()
					:tag('td'):wikitext('[[' .. item .. ']]'):done()
					:tag('td'):wikitext(coins(price)):done()
					:tag('td'):wikitext(string.format('%.3f%%', 100 / 480)):done()
					:tag('td'):wikitext(coins(price * 1 / 480)):done()
			end
		end

		barrowsTable:tag('tr')
			:tag('th'):attr('colspan', 4):done()
			:tag('th'):wikitext(coins(totalEquipmentExpectation)):done()

		barrowsLootLine = barrowsLootLine .. tostring(barrowsTable)
	end

	rollsLine = rollsLine .. " This chest has an expected value of '''" .. coins(totalLootExpectation + totalEquipmentExpectation) .. "'''."

	return rollsLine .. '\n\n' .. lootLine .. '\n' .. barrowsLootLine
end

return p