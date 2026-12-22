local coins = require('Module:Coins')
local arr = require('Module:Array')

local p = {}

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	
	local results = bucket('storeline')
		.join('infobox_item', 'infobox_item.page_name_sub', 'sold_item')
		.select('page_name', 'sold_item', 'store_stock', 'infobox_item.high_alchemy_value', 'store_sell_price')
		.where('store_currency', 'coins')
		.where('is_historical', bucket.Null())
		.where('infobox_item.high_alchemy_value', '>', 100)
		.where('store_stock', '!=', bucket.Null())
		.where('store_stock', '!=', '0')
		.where('store_stock', '!=', 'N/A')
		.where('page_name', '!=', 'Thalmund\'s Wares') -- hardcoded
		.limit(5000)
		.run()
		
	results = arr.unique(results, function(result)
		return result.sold_item .. result.page_name
	end)

	for _, result in ipairs(results) do
		result.purchase = result.store_sell_price and result.store_stock and result.store_sell_price
		result.disassemble = result['infobox_item.high_alchemy_value'] and result.store_stock and result['infobox_item.high_alchemy_value'] * 3
		result.profit = result.disassemble and result.purchase and result.disassemble - result.purchase
		result.profitperhour = result.profit * 3600 / 3.6
	end
	table.sort(results,function(a,b) return a.profitperhour > b.profitperhour end)

	local out = mw.html.create('table')
		:addClass('wikitable sortable align-center-3')
		:tag('tr')
		:tag('th')	:attr{ colspan = '2' } :wikitext('Item')				:done()
		:tag('th')	:wikitext('Shops')				:done()
		:tag('th')	:wikitext('Stock')				:done()
		:tag('th')	:wikitext('Purchase')			:done()
		:tag('th')	:wikitext('Disassemble')		:done()
		:tag('th')	:wikitext('Profit')				:done()
		:tag('th')	:wikitext('Profit per hour')	:done()
		:done()

	for _,result in ipairs(results) do
		if result.profit > 0 then
			out:tag('tr')
				:tag('td')	
					:addClass( "plinkt-image" )
					:addClass( "no-border" )
					:wikitext('[[File:'..(result.sold_item or '')..'.png]]')					
				:done()
				:tag('td')	
					:addClass( "plinkt-link" )
					:addClass( "no-border" )
					:wikitext('[['..(result.sold_item or '')..']]')							
				:done()
				:tag('td')	
					:wikitext('[['..(result.page_name or '')..']]')					
				:done()
				:tag('td')	
					:wikitext(result.store_stock)					
				:done()
				:tag('td')	
					:wikitext(coins._amount(result.purchase,false))		
				:done()
				:tag('td')	
					:wikitext(coins._amount(result.disassemble or 0,false))	
				:done()
				:tag('td')	
					:wikitext(coins._amount(result.profit or 0,false))		
				:done()
				:tag('td')	
					:wikitext(coins._amount(result.profitperhour or 0,false))	
				:done()
			:done()
		end
	end

	return out
end

return p