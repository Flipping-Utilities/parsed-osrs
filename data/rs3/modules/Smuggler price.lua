--<nowiki>
local p = {}
local coins = require('Module:Currency')._amount

function p.main(frame)
	local args = frame:getParent().args
	local item = args['item'] or args[1]
	local img = false
	if args['image'] or args[2] then
		img = true
	end
	
	return p._price(item, img)
end

function p._price(item, image)
	if not item then error('No item given') end
	
	local data = bucket('storeline')
		.select('store_sell_price')
		.where('page_name', 'Shop (Smuggler)')
		.where('sold_item', item)
		.limit(1)
		.run()
	
	local value
	if #data > 0 then
		value = data[1].store_sell_price
	end
	
	if not tonumber(value) then
		error("Invalid price")
	end
	
	if image then
		return coins(value, 'rusty')
	end
	return value
end

return p