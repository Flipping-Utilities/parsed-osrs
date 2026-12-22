local price = require('Module:Exchange')._price
local defaults = require('Module:Paramtest').defaults
local coins = require('Module:coins')._amount

local p = {}

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	-- Params and defaults
	local xpherb, xpmake, nameherb, 
	namesec, namevial, nameproduct, secqty = defaults{
		{args[1], 0},
		{args[2], 0},
		{args[3], ''},
		{args[4], ''},
		{args[5], 'Vial of water'},
		{args[6], mw.title.getCurrentTitle().text .. ' (3)'},
		{args.secqty, 1},
	}
	nameherb = string.lower(nameherb)

	local t = mw.html.create('table')
	t	:addClass('wikitable align-left-1')
		:css('text-align', 'left')
		:tag('tr')
			:tag('th'):wikitext('Herb'):done()
			:tag('th'):wikitext('Secondary'):done()
			:tag('th'):wikitext('Vial'):done()
			:tag('th'):wikitext('Material cost'):done()
			:tag('th'):wikitext('Profit'):done()
			:tag('th'):wikitext('Profit/XP'):done()
		:done()

	-- common variables
	local secCost = secqty * price(namesec)
	local secPlink = plink(namesec)
	if secqty ~= 1 then secPlink = tostring(secqty) .. ' × ' .. secPlink end
	local vialCost = price(namevial)
	local vialPlink = plink(namevial)
	local productValue = price(nameproduct)

	local data = {
		unf = {vial=nameherb..' potion (unfinished)', class='table-na'},
		grimy = {herb='Grimy '..nameherb},
		clean = {herb='Clean '..nameherb}
	}
	data.clean.cost = price(data.clean.herb) + secCost + vialCost
	data.clean.xp = xpmake + 1 -- +1 for mixing unf
	
	data.grimy.cost = price(data.grimy.herb) + secCost + vialCost
	data.grimy.xp = xpherb + xpmake + 1

	if namevial == 'Coconut milk' then
		data.unf.vial = nameproduct:gsub('%(%d%)$', '(unfinished)')
		data.unf.cost = data.clean.cost -- unf antipoison not tradeable
	else
		data.unf.cost = secCost + price(data.unf.vial)
	end
	data.unf.xp = xpmake

	for i, val in ipairs({data.clean, data.grimy, data.unf}) do
		local profit = productValue - val.cost
		t:tag('tr')
			:tag('td'):wikitext(val.herb and plink(val.herb) or 'N/A'):addClass(val.class or ''):done()
			:tag('td'):wikitext(secPlink):done()
			:tag('td'):wikitext(val.vial and plink(val.vial) or vialPlink):done()
			:tag('td'):wikitext(coins(val.cost)):done()
			:tag('td'):wikitext(coins(profit)):done()
			:tag('td'):wikitext(coins(profit / val.xp)):done()
		:done()
	end
	return tostring(t)
end


function plink(n)
	n = n:gsub("^%l", string.upper)
	return string.format('[[File:%s.png|link=%s]] [[%s]]', n, n, n)
end

return p