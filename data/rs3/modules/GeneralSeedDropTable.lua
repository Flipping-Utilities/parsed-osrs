local p = {}

local data = {
	[485] = {
		{ item = 'Potato seed', quantity = 4, rate = '368/1000', f2p = true },
		{ item = 'Onion seed', quantity = 4, rate = '276/1000', f2p = true },
		{ item = 'Cabbage seed', quantity = 4, rate = '184/1000' },
		{ item = 'Tomato seed', quantity = 3, rate = '92/1000' },
		{ item = 'Sweetcorn seed', quantity = 3, rate = '46/1000' },
		{ item = 'Strawberry seed', quantity = 2, rate = '23/1000' },
		{ item = 'Watermelon seed', quantity = 2, rate = '11/1000' }
	},
	[728] = {
		{ item = 'Barley seed', quantity = 4, rate = '200/1000', f2p = true },
		{ item = 'Hammerstone seed', quantity = 3, rate = '200/1000' },
		{ item = 'Asgarnian seed', quantity = 3, rate = '200/1000' },
		{ item = 'Jute seed', quantity = 2, rate = '100/1000' },
		{ item = 'Grapevine seed', quantity = 4, rate = '100/1000' },
		{ item = 'Yanillian seed', quantity = 2, rate = '100/1000' },
		{ item = 'Krandorian seed', quantity = 2, rate = '50/1000' },
		{ item = 'Wildblood seed', quantity = 1, rate = '50/1000' }
	},
	[850] = {
		{ item = 'Marigold seed', quantity = 1, rate = '376/1000', f2p = true },
		{ item = 'Nasturtium seed', quantity = 1, rate = '249/1000' },
		{ item = 'Rosemary seed', quantity = 1, rate = '161/1000' },
		{ item = 'Woad seed', quantity = 1, rate = '119/1000' },
		{ item = 'Limpwurt seed', quantity = 1, rate = '95/1000' }
	},
	[947] = {
		{ item = 'Redberry seed', quantity = 1, rate = '400/1000', f2p = true },
		{ item = 'Cadavaberry seed', quantity = 1, rate = '280/1000' },
		{ item = 'Dwellberry seed', quantity = 1, rate = '200/1000' },
		{ item = 'Jangerberry seed', quantity = 1, rate = '80/1000' },
		{ item = 'Whiteberry seed', quantity = 1, rate = '29/1000' },
		{ item = 'Poison ivy seed', quantity = 1, rate = '11/1000' }
	},
	[995] = {
		{ item = 'Guam seed', quantity = 1, rate = '320/1068' },
		{ item = 'Marrentill seed', quantity = 1, rate = '218/1068' },
		{ item = 'Tarromin seed', quantity = 1, rate = '149/1068' },
		{ item = 'Harralander seed', quantity = 1, rate = '101/1068' },
		{ item = 'Ranarr seed', quantity = 1, rate = '69/1068' },
		{ item = 'Toadflax seed', quantity = 1, rate = '47/1068' },
		{ item = 'Irit seed', quantity = 1, rate = '32/1068' },
		{ item = 'Spirit weed seed', quantity = 1, rate = '69/1068' },
		{ item = 'Avantoe seed', quantity = 1, rate = '21/1068' },
		{ item = 'Kwuarm seed', quantity = 1, rate = '15/1068' },
		{ item = 'Snapdragon seed', quantity = 1, rate = '10/1068' },
		{ item = 'Cadantine seed', quantity = 1, rate = '7/1068' },
		{ item = 'Lantadyme seed', quantity = 1, rate = '5/1068' },
		{ item = 'Dwarf weed seed', quantity = 1, rate = '3/1068' },
		{ item = 'Torstol seed', quantity = 1, rate = '2/1068' },
	},
	[99999] = {
		{ item = 'Bittercap mushroom spore', quantity = 1, rate = '500/1000' },
		{ item = 'Cave nightshade seed', quantity = 1, rate = '300/1000' },
		{ item = 'Cactus seed', quantity = 1, rate = '200/1000' }
	}
}

function p.main(frame)
	local args = frame:getParent().args
	local dropRate = args[1]
	local combatCalculation = args.level * 10
	local orderedKeys = sortKeys(data)
	local seedList, coinsChance = groupSeeds(orderedKeys, combatCalculation, dropRate)
	local options = {
		f2p = args.f2p,
		members = args.members
	}
	local ret = {}
	if options.f2p then
		table.insert(ret, frame:expandTemplate{ title = 'DropsLine', args = { name = 'Coins', quantity = 5, rarity = '1/'..tostring(math.floor(10/coinsChance)/10), namenotes='<sub title="Free-to-play only" style="cursor:help; margin-left:3px;">(free-to-play only)</sub>', raritynotes='content=Replaces members-only seed drops in free-to-play.<separator2>' } })
	end
	for _, v in ipairs(seedList) do
		table.insert(ret, makeRow(v, frame, options))
	end
	
	return table.concat(ret, '\n')
end

function sortKeys(data)
	local orderedKeys = {}
	for k in pairs(data) do
	    table.insert(orderedKeys, k)
	end
	
	table.sort(orderedKeys)
	
	return orderedKeys
end

function groupSeeds(orderedKeys, combatCalculation, dropRate)
	local seeds = {}
	local rv1, rv2 = string.match(dropRate, '([%d%.]+)/([%d%.]+)')
	local dropRateRarityValue = rv1 / rv2
	local previousValue = 0
	local coinsChance = 0
	for i = 1, #orderedKeys do
	    local key, value = orderedKeys[i], data[orderedKeys[i]]
	    local tableRate
		
		if (key <= combatCalculation) then
			tableRate = (key - previousValue) / combatCalculation
			for _, seedData in ipairs(value) do
				local rv1, rv2 = string.match(seedData.rate, '([%d%.]+)/([%d%.]+)')
				local multipliedRate = 1 / (dropRateRarityValue * tableRate * (rv1 / rv2))
				table.insert(seeds, { item = seedData.item, quantity = seedData.quantity, rate = '1/' .. math.floor(multipliedRate*10)/10, f2p = seedData.f2p })
				if not seedData.f2p then
					coinsChance = coinsChance + 1/multipliedRate
				end
			end
		end
		
		if (key > combatCalculation) then
			tableRate = (combatCalculation - previousValue) / combatCalculation
			if tableRate == 0 then break end
			for _, seedData in ipairs(value) do
				local rv1, rv2 = string.match(seedData.rate, '([%d%.]+)/([%d%.]+)')
				local multipliedRate = 1 / (dropRateRarityValue * tableRate * (rv1 / rv2))
				table.insert(seeds, { item = seedData.item, quantity = seedData.quantity, rate = '1/' .. math.floor(multipliedRate*10)/10, f2p = seedData.f2p })
				if not seedData.f2p then
					coinsChance = coinsChance + 1/multipliedRate
				end
			end
			break
		end
		previousValue = key
	end
	
	return seeds, coinsChance
end

function makeRow(seed, frame, options)
	local members = (options['f2p'] ~= nil and seed.f2p ~= true) and 'yes' or ''
	if options['members'] ~= nil then
		members = 'yes'
	end
	local ret = frame:expandTemplate{ title = 'DropsLine', args = { name = seed.item, members = members, quantity = seed.quantity, rarity = seed.rate } }
	return ret
end

function p.simpleDropsLine(frame)
	local rl = tonumber(frame.args[1])
	frame = mw.getCurrentFrame()
	local tbl = data[rl]
	if not tbl then
		local s = {}
		error('Invalid argument `'..rl..'`, please use one of: '..table.concat(sortKeys(data), ', '))
	end
	local coinsChanceData = {
		[485] = '356/1000',
		[728] = '771/1000',
		[850] = '624/1000',
		[947] = '600/1000'
	}
	local coinsChance = coinsChanceData[rl] or '1/1'
	local out = {
		frame:expandTemplate{ title='DropsTableHead', args={bucket='no'}},
		frame:expandTemplate{ title = 'DropsLine', args = { name = 'Coins', quantity = 5, rarity = coinsChance, namenotes='<sub title="Free-to-play only" style="cursor:help; margin-left:3px;">(free-to-play only)</sub>', raritynotes='content=Replaces members-only seed drops in free-to-play.<separator2>' } }
	}
	for i,v in ipairs(tbl) do
		table.insert(out, makeRow(v, frame, {f2p=true}))
	end
	table.insert(out, frame:expandTemplate{title='DropsTableBottom'})
	return table.concat(out, '\n')
end

return p