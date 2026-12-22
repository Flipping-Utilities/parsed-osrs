local p = {}

local data = {
	{ item = 'Magic seed', quantity = 1, drop_value = 220000 },
	{ item = 'Yew seed', quantity = 1, drop_value = 82000 },
	{ item = 'Maple seed', quantity = 1, drop_value = 33000 }
}

local totalRarity = 0

function p.main(frame)
	local args = frame:getParent().args
	local dropRate = args[1]
	local dropValue = tonumber(args[2])
	local rv1, rv2 = string.match(dropRate, '([%d%.]+)/([%d%.]+)')
	local dropRateRarityValue = rv1 / rv2

	local ret = mw.html.create('tr')
	
	for _, v in ipairs(data) do
		ret:node(makeRow(v, frame, dropRateRarityValue, dropValue))
	end
	
	local ret_wm = mw.html.create('tr')
	ret_wm:wikitext(frame:expandTemplate{ title = 'DropsLine', args = { name = 'Watermelon seed', quantity = 1, rarity = '1/' .. math.floor((1/(dropRateRarityValue * (1 - totalRarity) ) * 10)/10) } })
	ret:node(ret_wm)
	
	return tostring(ret)
end

function makeRow(seed, frame, drop_rate, custom_drop_value)
	local rate = 1/3 * 1/(math.floor(seed.drop_value/custom_drop_value))
	totalRarity = totalRarity + rate
	rate = math.floor(1/(drop_rate * rate) * 10 / 10)
	local ret
	ret = mw.html.create('tr')
	ret:wikitext(frame:expandTemplate{ title = 'DropsLine', args = { name = seed.item, quantity = seed.quantity, rarity = '1/' .. rate } })
	return ret
end

return p