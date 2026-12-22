-- <nowiki>
-- Module for [[Template:Infobox Set]]
-- Test changes using [[Module:Infobox set/sandbox]] [[Template:Infobox Set/sandbox]]
local p = {}

-- "imports"
local infobox = require('Module:Infobox')
local onmain = require('Module:Mainonly').on_main
local exchange = require('Module:Exchange')
local calcvalue = require('Module:Calcvalue')._get
local storeprice = require('Module:Store price')._main
local paramtest = require('Module:Paramtest')
local chart = require('Module:ExchangeData')._chart
local commas = require('Module:Addcommas')
local currency_img = require('Module:Currency Image')

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	-- Parameter definitions
	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'aka', func = 'has_content' },
		
		-- Generates a array style table of the set item names
		{ name = 'itemtbl', func = { name = ittable, params = { 'geset', 'head', 'headalt', 'back', 'neck', 'body', 'bodyalt', 'shield', 'legs', 'legsalt', 'hands', 'feet', 'ring', '2hand', 'mhand', 'ohand' }, flag = 'p' } },
		
		{ name = 'image', func = { name = imgparam, params = { 'image', 'itemtbl' }, flag = { 'p', 'd' } } },
		
		-- release and removal
		-- removal only shown if it exists
		{ name = 'release', func = 'release' },
		{ name = 'removal', func = 'removal' },

		{ name = 'members', func = 'has_content' },
		{ name = 'quest', func = 'has_content' },
		{ name = 'tradeable', func = tradeablearg },
		
		{ name = 'geset', func = geset },
		{ name = 'setshort', func = { name = setshort, params = { 'geset' }, flag = 'd' } },
		{ name = 'setprice', func = { name = setprice, params = { 'geset', 'setprice' }, flag = { 'd', 'p' } } },
		
		-- price types
		{ name = 'prices', func = pricesarg },
		-- currency types
		{ name = 'currency', func = 'has_content' },
		-- ge graph
		{ name = 'graph', func = { name = gemwgraph, params = { 'prices', 'itemtbl' } }, flag = {'p', 'd'} },
		
		-- items in set
		-- head, headalt, back, neck, body, bodyalt, shield, legs, legsalt, hands, feet, ring
		{ name = 'head', func = { name = setitem, params = { 'head', 'Head', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'headprice', func = { name = setitemprice, params = { 'head', 'prices', 'headprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'headalt', func = { name = setitem, params = { 'headalt', 'Head 2', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'headaltprice', func = { name = setitemprice, params = { 'headalt', 'prices', 'headaltprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'back', func = { name = setitem, params = { 'back', 'Back', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'backprice', func = { name = setitemprice, params = { 'back', 'prices', 'backprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'neck', func = { name = setitem, params = { 'neck', 'Neck', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'neckprice', func = { name = setitemprice, params = { 'neck', 'prices', 'neckprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'body', func = { name = setitem, params = { 'body', 'Torso', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'bodyprice', func = { name = setitemprice, params = { 'body', 'prices', 'bodyprice' }, flag = { 'p', 'd' } } },
		{ name = 'bodyalt', func = { name = setitem, params = { 'bodyalt', 'Torso 2', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'bodyaltprice', func = { name = setitemprice, params = { 'bodyalt', 'prices', 'bodyaltprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'shield', func = { name = setitem, params = { 'shield', 'Shield', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'shieldprice', func = { name = setitemprice, params = { 'shield', 'prices', 'shieldprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'legs', func = { name = setitem, params = { 'legs', 'Legs', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'legprice', func = { name = setitemprice, params = { 'legs', 'prices', 'legsprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'legsalt', func = { name = setitem, params = { 'legsalt', 'Legs 2', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'legaltprice', func = { name = setitemprice, params = { 'legsalt', 'prices', 'legsaltprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'hands', func = { name = setitem, params = { 'hands', 'Hands', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'handprice', func = { name = setitemprice, params = { 'hands', 'prices', 'handsprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'feet', func = { name = setitem, params = { 'feet', 'Feet', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'feetprice', func = { name = setitemprice, params = { 'feet', 'prices', 'feetprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'ring', func = { name = setitem, params = { 'ring', 'Ring', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'ringprice', func = { name = setitemprice, params = { 'ring', 'prices', 'ringprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = '2hand', func = { name = setitem, params = { '2hand', '2-Hand', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = '2handprice', func = { name = setitemprice, params = { '2hand', 'prices', '2handprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'mhand', func = { name = setitem, params = { 'mhand', 'M-Hand', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'mhandprice', func = { name = setitemprice, params = { 'mhand', 'prices', 'mhandprice' }, flag = { 'p', 'd', 'p' } } },
		{ name = 'ohand', func = { name = setitem, params = { 'ohand', 'O-Hand', 'prices' }, flag = { 'p', 'r', 'd' } } },
		{ name = 'ohandprice', func = { name = setitemprice, params = { 'ohand', 'prices', 'ohandprice' }, flag = { 'p', 'd', 'p' } } },
		
		{ name = 'total', func = { name = totprice, params = { 'headprice', 'headaltprice', 'backprice', 'neckprice', 'bodyprice', 'bodyaltprice', 'shieldprice', 'legprice', 'legaltprice', 'handprice', 'feetprice', 'ringprice', '2handprice', 'mhandprice', 'ohandprice' }, flag = 'd' } },
		
		{ name = 'pricenote', func = { name = noteparam, params = { 'itemtbl', 'prices', 'currency', 'total', }, flag = { 'd', 'd', 'd', 'd' } } },
		{ name = 'itemlist', func = { name = itemlinks, params = { 'itemtbl' }, flag = { 'd' } } },
	}
	
	ret:create()
	ret:cleanParams()

	ret:defineLinks({ links = {{ 'Template:%s', 'Infobox' }, { 'Template talk:%s', 'Talk page' }}, colspan = 2 })
	ret:defineName('Infobox Set')
	ret:addClass('infobox-set')
	
	-- TODO: set image and image of each item in set
	ret:addRow{
		{ tag = 'argd', content = 'image', class = 'infobox-image inventory-image bordered-image', colspan = '2' }
	}

	:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header', colspan = '2' }
	}

	:addRow{
		{ tag = 'th', content = 'Release' },
		{ tag = 'argd', content = 'release' }
	}

	if ret:paramDefined('removal') then
		ret:addRow{
			{ tag = 'th', content = 'Removal' },
			{ tag = 'argd', content = 'removal' }
		}
	end

	if ret:paramDefined('aka') then
		ret:addRow{
			{ tag = 'th', content = '[[Slang dictionary|AKA]]' },
			{ tag = 'argd', content = 'aka' }
		}
	end

	ret:addRow{
		{ tag = 'th', content = '[[Members|Members items]]' },
		{ tag = 'argd', content = 'members' }
	}
	:addRow{
		{ tag = 'th', content = '[[Quest items|Quest items]]' },
		{ tag = 'argd', content = 'quest' }
	}
	:addRow{
		{ tag = 'th', content = '[[Items#Tradeability|Tradeable]]' },
		{ tag = 'argd', content = 'tradeable' }
	}
	
	if ret:paramDefined('geset') then
		ret:addRow{
			{ tag = 'th', content = '[[Item set|GE Set]]' },
			{ tag = 'argd', content = 'geset' }
		}
	end
	
	-- Values
	-- ge graph of all items, or calcvals for each
	if ret:paramDefined('prices') and not ret:paramGrep('prices','no') then
	--if ret:paramDefined('prices') then
		ret:addRow{
			{ tag = 'th', content = 'Values', class = 'infobox-subheader', colspan = '2' }
		}
		
		-- Set
		if ret:paramDefined('geset') and ret:paramDefined('setprice') then
			ret:addRow{
				{ tag = 'argh', content = 'setshort' },
				{ tag = 'argd', content = 'setprice' }
			}
		end
		
		-- Slot items
		if ret:paramDefined('head') then
			ret:addRow{
				{ tag = 'argh', content = 'head' },
				{ tag = 'argd', content = 'headprice' }
			}
		end
		if ret:paramDefined('headalt') then
			ret:addRow{
				{ tag = 'argh', content = 'headalt' },
				{ tag = 'argd', content = 'headaltprice' }
			}
		end
		if ret:paramDefined('back') then
			ret:addRow{
				{ tag = 'argh', content = 'back' },
				{ tag = 'argd', content = 'backprice' }
			}
		end
		if ret:paramDefined('neck') then
			ret:addRow{
				{ tag = 'argh', content = 'neck' },
				{ tag = 'argd', content = 'neckprice' }
			}
		end
		if ret:paramDefined('body') then
			ret:addRow{
				{ tag = 'argh', content = 'body' },
				{ tag = 'argd', content = 'bodyprice' }
			}
		end
		if ret:paramDefined('bodyalt') then
			ret:addRow{
				{ tag = 'argh', content = 'bodyalt' },
				{ tag = 'argd', content = 'bodyaltprice' }
			}
		end
		if ret:paramDefined('shield') then
			ret:addRow{
				{ tag = 'argh', content = 'shield' },
				{ tag = 'argd', content = 'shieldprice' }
			}
		end
		if ret:paramDefined('legs') then
			ret:addRow{
				{ tag = 'argh', content = 'legs' },
				{ tag = 'argd', content = 'legprice' }
			}
		end
		if ret:paramDefined('legsalt') then
			ret:addRow{
				{ tag = 'argh', content = 'legsalt' },
				{ tag = 'argd', content = 'legaltprice' }
			}
		end
		if ret:paramDefined('hands') then
			ret:addRow{
				{ tag = 'argh', content = 'hands' },
				{ tag = 'argd', content = 'handprice' }
			}
		end
		if ret:paramDefined('feet') then
			ret:addRow{
				{ tag = 'argh', content = 'feet' },
				{ tag = 'argd', content = 'feetprice' }
			}
		end
		if ret:paramDefined('ring') then
			ret:addRow{
				{ tag = 'argh', content = 'ring' },
				{ tag = 'argd', content = 'ringprice' }
			}
		end
		if ret:paramDefined('2hand') then
			ret:addRow{
				{ tag = 'argh', content = '2hand' },
				{ tag = 'argd', content = '2handprice' }
			}
		end
		if ret:paramDefined('mhand') then
			ret:addRow{
				{ tag = 'argh', content = 'mhand' },
				{ tag = 'argd', content = 'mhandprice' }
			}
		end
		if ret:paramDefined('ohand') then
			ret:addRow{
				{ tag = 'argh', content = 'ohand' },
				{ tag = 'argd', content = 'ohandprice' }
			}
		end
		
		ret:addRow{
			{ tag = 'th', content = 'Total' },
			{ tag = 'argd', content = 'total' }
		}
		
		-- Calcvalue or store note
		if ret:paramGrep('prices','calcvalue') then
			ret:addRow{
				{ tag = 'td', colspan = '2', content = "''Values calculated based on GE prices of materials''", css = { ['text-align'] = 'center' } }
			}
		elseif ret:paramGrep('prices','store') then
			ret:addRow{
				{ tag = 'argd', colspan = '2', content = 'pricenote', css = { ['text-align'] = 'center' } }
			}
		elseif ret:paramGrep('prices','manual') then
			ret:addRow{
				{ tag = 'argd', colspan = '2', content = 'pricenote', css = { ['text-align'] = 'center' } }
			}
		end
		
		-- GE Graph
		if ret:paramGrep('prices','gemw') then
			ret:addRow{
				{ tag = 'argd', content = 'graph', colspan = '2', css = { ['text-align'] = 'center', ['padding'] = '0' } }
			}
		end
	else
		ret:addRow{
			{ tag = 'th', content = 'Items', class = 'infobox-subheader', colspan = '2' }
		}
		
		-- Set
		if ret:paramDefined('geset') and ret:paramDefined('setprice') then
			ret:addRow{
				{ tag = 'th', content = 'Set' },
				{ tag = 'argd', content = 'geset' }
			}
		end
		
		-- Slot items
		if ret:paramDefined('head') then
			ret:addRow{
				{ tag = 'th', content = 'Head' },
				{ tag = 'argd', content = 'head' }
			}
		end
		if ret:paramDefined('headalt') then
			ret:addRow{
				{ tag = 'th', content = 'Head 2' },
				{ tag = 'argd', content = 'headalt' }
			}
		end
		if ret:paramDefined('back') then
			ret:addRow{
				{ tag = 'th', content = 'Back' },
				{ tag = 'argd', content = 'back' }
			}
		end
		if ret:paramDefined('neck') then
			ret:addRow{
				{ tag = 'th', content = 'Neck' },
				{ tag = 'argd', content = 'neck' }
			}
		end
		if ret:paramDefined('body') then
			ret:addRow{
				{ tag = 'th', content = 'Body' },
				{ tag = 'argd', content = 'body' }
			}
		end
		if ret:paramDefined('bodyalt') then
			ret:addRow{
				{ tag = 'th', content = 'Body 2' },
				{ tag = 'argd', content = 'bodyalt' }
			}
		end
		if ret:paramDefined('shield') then
			ret:addRow{
				{ tag = 'th', content = 'Shield' },
				{ tag = 'argd', content = 'shield' }
			}
		end
		if ret:paramDefined('legs') then
			ret:addRow{
				{ tag = 'th', content = 'Legs' },
				{ tag = 'argd', content = 'legs' }
			}
		end
		if ret:paramDefined('legsalt') then
			ret:addRow{
				{ tag = 'th', content = 'Legs 2' },
				{ tag = 'argd', content = 'legsalt' }
			}
		end
		if ret:paramDefined('hands') then
			ret:addRow{
				{ tag = 'th', content = 'Hands' },
				{ tag = 'argd', content = 'hands' }
			}
		end
		if ret:paramDefined('feet') then
			ret:addRow{
				{ tag = 'th', content = 'Feet' },
				{ tag = 'argd', content = 'feet' }
			}
		end
		if ret:paramDefined('ring') then
			ret:addRow{
				{ tag = 'th', content = 'Ring' },
				{ tag = 'argd', content = 'ring' }
			}
		end
		if ret:paramDefined('2hand') then
			ret:addRow{
				{ tag = 'th', content = '2-Hand' },
				{ tag = 'argd', content = '2hand' }
			}
		end
		if ret:paramDefined('mhand') then
			ret:addRow{
				{ tag = 'th', content = 'M-Hand' },
				{ tag = 'argd', content = 'mhand' }
			}
		end
		if ret:paramDefined('ohand') then
			ret:addRow{
				{ tag = 'th', content = 'O-Hand' },
				{ tag = 'argd', content = 'ohand' }
			}
		end
	end
	
	ret:addRow{
		{ tag = 'th', content = 'Template links', class = 'infobox-subheader', colspan = '2' }
	}
	
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(ret, a1,a2))
	end

	return ret:tostring()
end

-- items table argument
function ittable(geset, head, headalt, back, neck, body, bodyalt, shield, legs, legsalt, hands, feet, ring, twohand, mhand, ohand)
	local items = {}
	if paramtest.has_content(geset) then
		table.insert(items, geset)
	end
	if paramtest.has_content(head) then
		table.insert(items, head)
	end
	if paramtest.has_content(headalt) then
		table.insert(items, headalt)
	end
	if paramtest.has_content(back) then
		table.insert(items, back)
	end
	if paramtest.has_content(neck) then
		table.insert(items, neck)
	end
	if paramtest.has_content(body) then
		table.insert(items, body)
	end
	if paramtest.has_content(bodyalt) then
		table.insert(items, bodyalt)
	end
	if paramtest.has_content(shield) then
		table.insert(items, shield)
	end
	if paramtest.has_content(legs) then
		table.insert(items, legs)
	end
	if paramtest.has_content(legsalt) then
		table.insert(items, legsalt)
	end
	if paramtest.has_content(hands) then
		table.insert(items, hands)
	end
	if paramtest.has_content(feet) then
		table.insert(items, feet)
	end
	if paramtest.has_content(ring) then
		table.insert(items, ring)
	end
	if paramtest.has_content(twohand) then
		table.insert(items, twohand)
	end
	if paramtest.has_content(mhand) then
		table.insert(items, mhand)
	end
	if paramtest.has_content(ohand) then
		table.insert(items, ohand)
	end
	return items
end

-- image
function imgparam(img, itemtbl)
	if paramtest.has_content(img) then
		return img
	else
		local imgs = {}
		for _,v in ipairs(itemtbl) do
			table.insert(imgs, string.format('[[File:%s.png]]', v) )
		end
		return table.concat(imgs, '')
	end
end

-- tradeable
-- tradeablearg(value)
function tradeablearg(v)
	v = string.lower(v or '')
	if v == 'yes' or v == 'no' then
		v = mw.text.split(v,'')
		v[1] = string.upper(v[1])
		return table.concat(v,'')
	elseif v == 'restricted' then
		return '[[Restricted trade items|Restricted]]'
	else
		return nil
	end
end

-- GE set args
function geset(arg)
	if paramtest.has_content(arg) then
		local str = string.gsub(arg or '','%[%[','')
		str = string.gsub(str,'%]%]','')
		return '[['..str..']]'
	end
	return nil
end
function setshort(arg)
	if paramtest.has_content(arg) then
		local str = string.gsub(arg or '','%[%[','')
		str = string.gsub(str,'%]%]','')
		return string.format('[[File:%s.png|link=%s]] [[%s|Set]]', str, str, str)
	end
	return nil
end
function setprice(item, ptype)
	if paramtest.has_content(item) then
		if paramtest.has_content(ptype) then
			local str = string.lower(ptype)
			local it = string.gsub(item or '','%[%[','')
			it = string.gsub(it,'%]%]','')
			if str == 'gemw' then
				if exchange._exists(it) then
					return commas._add( tonumber(exchange._price(it),10) )
				else
					error('No GE price could be found for: '..it)
				end
			elseif str == 'calcval' or str == 'calcvalue' then
				return commas._add( calcvalue(it) )
			elseif str == 'store' or str == 'shop' then
				local sp = storeprice(it)
				return commas._add( sp[1] )
			end
		end
	end
	return nil
end

-- prices
function pricesarg(arg)
	if paramtest.has_content(arg) then
		local str = string.lower(arg)
		if str == 'gemw' then
			return str
		elseif str == 'calcval' or str == 'calcvalue' then
			return 'calcvalue'
		elseif str == 'store' or str == 'shop' then
			return 'store'
		elseif str == 'manual' then
			return 'manual'
		elseif str == 'no' then
			return 'no'
		end
	end
	return nil
end

-- GE graph
function gemwgraph(ptype, itemtbl)
	if string.lower(ptype or '') ~= 'gemw' then
		return nil
	end

	local itstring = table.concat(itemtbl, ', ')
	return chart{itstring, size = 'small'}
end

-- item args
function setitem(item, slot, price)
	if paramtest.has_content(item) then
		if 	price == 'calcvalue' or price == 'gemw' or price == 'store' or price == 'manual' then
			return string.format('[[File:%s.png|link=%s]] [[%s|%s]]', item, item, item, slot)
		else
			return string.format('[[File:%s.png|link=%s]] [[%s]]', item, item, item)
		end
	end
	return nil
end
function setitemprice(item, ptype, mprice)
	if not ptype then
		return nil
	end
	if paramtest.has_content(item) then
		local price
		if ptype == 'gemw' then
			if exchange._exists(item) then
				price = tonumber(exchange._price(item),10)
			else
				error('No GE price could be found for: '..item)
			end
		elseif ptype == 'calcvalue' then
			price = calcvalue(item)
		elseif ptype == 'store' then
			local sp = storeprice(item)
			price = commas._add(sp[1])
		elseif ptype == 'manual' then
			local numprice = commas._strip( mprice )
			if tonumber(numprice) then
				return commas._add( numprice )
			end
			return '0'
		else
			return nil
		end
		return commas._add(price)
	end
	return nil
end

-- Total price (without set)
function totprice(headprice, headaltprice, backprice, neckprice, bodyprice, bodyaltprice, shieldprice, legsprice, legsaltprice, handsprice, feetprice, ringprice, twohandprice, mhandprice, ohandprice)
	local prices = {}
	table.insert(prices, headprice)
	table.insert(prices, headaltprice)
	table.insert(prices, backprice)
	table.insert(prices, neckprice)
	table.insert(prices, bodyprice)
	table.insert(prices, bodyaltprice)
	table.insert(prices, shieldprice)
	table.insert(prices, legsprice)
	table.insert(prices, legsaltprice)
	table.insert(prices, handsprice)
	table.insert(prices, feetprice)
	table.insert(prices, ringprice)
	table.insert(prices, twohandprice)
	table.insert(prices, mhandprice)
	table.insert(prices, ohandprice)
	
	local tot = 0
	for _,v in ipairs(prices) do
		local pr = tonumber(commas._strip(v), 10)
		if pr then
			tot = tot + pr
		end
	end
	
	if tot > 0 then
		return commas._add(tot)
	end
	return nil
end

-- long item names and links
function itemlinks(itemtbl)
	local plinks = {}
	for _,v in ipairs(itemtbl) do
		table.insert(plinks, string.format('[[File:%s.png|link=%s]] [[%s]]', v, v, v) )
	end
	return table.concat(plinks, '<br>')
end

-- 
function noteparam(itemtbl, ptype, currency, total)
	if ptype == 'store' and itemtbl[1] then
		local stinfo = storeprice( itemtbl[1] )
		return string.format("''Values based on prices in %s from [[%s]].''", stinfo[2], stinfo[3])
	elseif ptype == 'manual' then
		local tot = commas._strip( total )
		if tonumber(tot) and tonumber(tot) > 0 then
			tot = tonumber(tot)
		else
			tot = 1000
		end
		local img = currency_img( string.gsub(string.gsub(currency, '%[%[', ''), '%]%]', '') , tot)
		local cur = 'Coins'
		if paramtest.has_content(currency) then
			cur = currency
		end
		if not img then
			return string.format("''All prices in %s.''", cur)
		end
		return string.format("''All prices in [[File:%s|25x25px|link=]] %s.''", img, cur)
	end
	return nil
end

-- Categories
-- oman this is still blatant copy pasta
function addcategories(ibox, args, catargs)
	local ret = { 'Equipment sets' }
	local cat_map = {
		-- Added if the parameter has content
		defined = {
			aka = 'Pages with AKA',
		},
		notdefined = {
			image = 'Needs image',
			members = 'Needs members status',
			prices = 'Needs price'
		},
	}
	
	-- defined categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret,v)
		end
	end
	-- undefined categories
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret,v)
		end
	end
	
	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		ret[i] = string.format('[[Category:%s]]',v)
	end
	return table.concat(ret,'')
end

return p
--</nowiki>