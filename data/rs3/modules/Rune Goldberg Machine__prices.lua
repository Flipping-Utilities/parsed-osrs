local prices = mw.loadJsonData('Module:GEPrices/data.json')

local p = {}

local RUNES = {'Air', 'Water', 'Earth', 'Fire', 'Dust', 'Lava', 'Mist', 'Mud', 'Smoke', 'Steam', 'Mind', 'Body', 'Cosmic', 'Chaos', 'Nature', 'Law', 'Death', 'Astral', 'Blood', 'Soul'}
function p.main(frame)
	local out = mw.html.create('span')
	out:addClass('viscalc-prices hidden'):css('display', 'none')
	for i, v in ipairs(RUNES) do
		out:tag('span')
			:addClass('viscalc-prices-rune')
			:attr({
				['data-rune-name'] =  v,
				['data-rune-price'] = prices[v .. ' rune']
			})
	end
	out:tag('span')
		:addClass('viscalc-prices-wax')
		:attr({
			['data-wax-price'] = prices['Vis wax']
		})
	return out
end

return p