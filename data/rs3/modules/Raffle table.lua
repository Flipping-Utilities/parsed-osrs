-- <pre>
local p = {}

local coins = require('Module:Coins')._amount
local gep = require('Module:ExchangeLite').price
local commas = require('Module:Addcommas')._add
require('Module:Mw.html extension')

function p.main(frame)
	local args = frame:getParent().args
	local items = {}
	for _, v in ipairs(args) do
		local amt, itm = string.match(mw.text.trim(v),'%s*(%d+)%s*%*%s*(.*)')
		table.insert(items,{ n = itm, x = amt }) 
	end
	local ret = mw.html.create('table')
							:addClass('wikitable')
							:addClass('sortable')
							:addClass('mw-collapsible')
							:css('text-align','right')

	ret:tag('caption'):wikitext('Raffle prize pool')
	ret:tr()
		:th('Prize'):addClass('unsortable')
		:th('GE value')

	local total_value = 0
	for _, v in ipairs(items) do
		local item_ge
		if string.lower(v.n) == 'coins' then
			item_ge = 1
		else
			item_ge = gep(v.n) or 0
		end
		local row = ret:tr()
		row:td(commas(v.x) .. ' × ' .. plinkp(v.n))
		if item_ge > 0 then
			row:td(coins(item_ge * v.x))
		else
			row:na()
		end
		total_value = total_value + item_ge * v.x
	end

	ret:tag('b')
		:wikitext('Total value: ' .. coins(total_value))

	return ret
end
function plinkp(item)
	local item_img
	if string.lower(item) == 'coins' then
		item_img = 'Coins 1000'
	else
		item_img = item
	end
	return string.format('[[File:%s.png|link=%s]]',item_img,item)
end

return p