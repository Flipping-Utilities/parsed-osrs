local p = {}

local itemdata = mw.loadData('Module:Smithing profit calculator/Data')
local ucf = require('Module:Paramtest').ucfirst
local _exchange = require('Module:Exchange')
local gep = _exchange._price
local volume = _exchange._volume
local coins = require('Module:Coins')._amount
local gevalue = _exchange._value
local f_gealch = _exchange._highalch
local lang = mw.getContentLanguage()

function p.main(frame)
	return p._main(frame:getParent().args[1], frame)
end

function p._main(metal, frame)
	frame = frame or mw.getCurrentFrame()
	metal = mw.text.trim((metal or ''):lower())
	local itemtbl = itemdata[metal]
	if not itemtbl then
		error('Data set not found for: '..metal)
		return
	end
	local bar = ucf(metal)..' bar'

	local bar_img = '[[File:'..bar..'.png|link='..bar..']]'
	local bar_link = bar_img .. '&nbsp;[['..bar..']]'
	local bar_price = gep(bar)
	local ret = 'The cost of 1 '..bar_link..' is '..coins(bar_price)..'.'
	local ret_tbl = mw.html.create('table')
		:addClass('wikitable sticky-header sortable align-center-1 align-right-6 align-right-7 align-right-8 align-right-9 align-right-10 align-right-11 align-right-12')
		:tag('tr')
			:tag('th')
				:attr('colspan', '2')
				:wikitext('Item')
			:done()
			:tag('th')
				:wikitext('Level')
			:done()
			:tag('th')
				:wikitext('# Bars')
			:done()
			:tag('th')
				:wikitext('XP')
			:done()
			:tag('th')
				:wikitext('GE Price')
			:done()
			:tag('th')
				:wikitext('Profit/XP')
			:done()
			:tag('th')
				:wikitext('Profit/XP 2')
			:done()
			:tag('th')
				:wikitext('Profit/Item')
			:done()
			:tag('th')
				:wikitext('Profit/Item 2')
			:done()
			:tag('th')
				:wikitext('High Alchemy Value')
			:done()
			:tag('th')
				:wikitext('High Alchemy Profit')
			:done()
			:tag('th')
				:wikitext('GE volume')
			:done()
		:done()
	for i, itbl in ipairs(itemtbl) do
		local item = itbl.name
		local item_price_1 = gep(item)
		item_price_1 = coins(item_price_1)
		local item_price = gep(item) * (itbl.amount or 1)
		local item_before = (itbl.name_before or '')
		local item_before_price = 0
		if item_before ~= '' then
			item_before_price = gep(item_before) * (itbl.amount or 1)
		end
		local hgealch = gevalue(item)
		local hgealchmodifier = 0.6
		local High_Alchemy_Value = coins( math.floor( hgealch * hgealchmodifier ) )
		local High_Alchemy_Profit = coins( math.floor( hgealch * hgealchmodifier ) - item_price )

		-- According to https://runescape.wiki/w/Scroll_of_efficiency, it's like this now:
		local scroll_modifier = 0.02
		local bars_scroll = itbl.bars - (itbl.bars * scroll_modifier)

		local profit1 = coins( ( item_price - item_before_price - bar_price * itbl.bars) / itbl.xp .. 'round2' )
		local profit2 = coins( ( item_price - item_before_price - bar_price * bars_scroll) / itbl.xp ..'round2' )

		-- Adding absolute profit numbers per item made
		local profit3 = coins( ( item_price - item_before_price - bar_price * itbl.bars) .. 'round2' )
		local profit4 = coins( ( item_price - item_before_price - bar_price * bars_scroll) .. 'round2' )
		
		local volume = volume(item)

		ret_tbl
			:tag('tr')
				:tag('td')
					:wikitext('[[File:'..item..'.png|link='..item..']]')
				:done()
				:tag('td')
					:wikitext('[['..item..']]', itbl.ref and frame:extensionTag("ref", itbl.ref) or '')
				:done()
				:tag('td')
					:wikitext(itbl.level)
				:done()
				:tag('td')
					:wikitext(itbl.bars)
				:done()
				:tag('td')
					:wikitext(itbl.xp)
				:done()
				:tag('td')
					:wikitext(item_price_1)
				:done()
				:tag('td')
					:wikitext(profit1)
				:done()
				:tag('td')
					:wikitext(profit2)
				:done()
				:tag('td')
					:wikitext(profit3)
				:done()
				:tag('td')
					:wikitext(profit4)
				:done()
				:tag('td')
					:wikitext(High_Alchemy_Value)
				:done()
				:tag('td')
					:wikitext(High_Alchemy_Profit)
				:done()
				:tag('td')
					:wikitext(lang:formatNum(volume))
				:done()
			:done()
	end
	ret = ret..'\n\nIn the table below, "Profit/XP" and "Profit/Item" assume default usage of bars, "Profit/XP 2" and "Profit/Item 2" assume the [[scroll of efficiency]] to be unlocked. The GE Price given is that of 1 item; not the entire stack produced. For example, 50 dart tips are made with 1 bar, the price given is that of 1 tip.\nPlease note that some items have a very low trade volume and their "real" price may be far below what the GE actually shows.\n'..tostring(ret_tbl)

	return ret
end

return p