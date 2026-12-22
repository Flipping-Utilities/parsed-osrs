local price = require('Module:Exchange')._price
local defaults = require('Module:Paramtest').defaults
local coins = require('Module:coins')._amount

local logInfo = {
	['logs'] = {sticks='Wooden incense sticks', stickxp=16, ashes='Impious ashes', ashy='Impious incense sticks', ashxp=16},
	['oak logs'] = {sticks='Oak incense sticks', stickxp=24, ashes='Impious ashes', ashy='Impious oak incense sticks', ashxp=24},
	['willow logs'] = {sticks='Willow incense sticks', stickxp=36, ashes='Impious ashes', ashy='Impious willow incense sticks', ashxp=36},
	['maple logs'] = {sticks='Maple incense sticks', stickxp=54.2, ashes='Accursed ashes', ashy='Accursed maple incense sticks', ashxp=54.2},
	['acadia logs'] = {sticks='Acadia incense sticks', stickxp=56, ashes='Accursed ashes', ashy='Accursed acadia incense sticks', ashxp=56},
	['yew logs'] = {sticks='Yew incense sticks', stickxp=81, ashes='Infernal ashes', ashy='Infernal yew incense sticks', ashxp=81},
	['magic logs'] = {sticks='Magic incense sticks', stickxp=121.5, ashes='Infernal ashes', ashy='Infernal magic incense sticks', ashxp=121.5},
}

local p = {}

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	-- Params and defaults
	local xpmake, namelog, nameherb, xpherb, nameproduct = defaults{
		{args[1], 0},
		{args[2], ''},
		{args[3], ''},
		{args[4], 0},
		{args[5], mw.title.getCurrentTitle().text}
	}
	nameherb = string.lower(nameherb)

	local t = mw.html.create('table')
	t	:addClass('wikitable sortable')
		:css('text-align', 'left')
		:tag('tr')
			:tag('th'):wikitext('Log'):done()
			:tag('th'):wikitext('Ash'):done()
			:tag('th'):wikitext('Herb'):done()
			:tag('th'):wikitext('Material cost'):done()
			:tag('th'):wikitext('Profit'):done()
			:tag('th'):wikitext('Profit/XP'):done()
		:done()

	-- common variables
	local herbC = 'Clean '..nameherb
	local herbG = 'Grimy '..nameherb
	local logData = logInfo[string.lower(namelog)]
	
	local productValue = price(nameproduct)
	
	local logCost = price(namelog) * 2
	local logPlink = '2 × '..plink(namelog)
	local stickCost = price(logData.sticks)
	local stickPlink = plink(logData.sticks)
	local ashCost = price(logData.ashes) * 2
	local ashPlink = '2 × '..plink(logData.ashes)
	local ashyCost = price(logData.ashy)
	local ashyPlink = plink(logData.ashy)
	local herbCost = price(herbC)
	local herbPlink = plink(herbC)
	local herbGCost = price(herbG)
	local herbGPlink = plink(herbG)
	
	local data = {
		{logs=logPlink, ash=ashPlink, herb=herbGPlink},
		{logs=logPlink, ash=ashPlink, herb=herbPlink},
		{logs=stickPlink, ash=ashPlink, herb=herbGPlink},
		{logs=stickPlink, ash=ashPlink, herb=herbPlink},
		{logs='N/A', class='table-na', ash=ashyPlink, herb=herbGPlink},
		{logs='N/A', class='table-na', ash=ashyPlink, herb=herbPlink},

	}
	data[1].cost = logCost+ashCost+herbGCost
	data[1].xp = xpmake + logData.stickxp + logData.ashxp
	data[2].cost = logCost+ashCost+herbCost
	data[2].xp = xpmake + logData.stickxp + logData.ashxp + xpherb
	
	data[3].cost = stickCost+ashCost+herbGCost
	data[3].xp = xpmake + logData.ashxp
	data[4].cost = stickCost+ashCost+herbCost
	data[4].xp = xpmake + logData.ashxp + xpherb
	
	data[5].cost = ashyCost+herbGCost
	data[5].xp = xpmake
	data[6].cost = ashyCost+herbCost
	data[6].xp = xpmake + xpherb
	
	for i, val in ipairs(data) do
		local profit = productValue - val.cost
		t:tag('tr')
			:tag('td'):wikitext(val.logs):addClass(val.class or ''):done()
			:tag('td'):wikitext(val.ash):done()
			:tag('td'):wikitext(val.herb):done()
			:tag('td'):wikitext(coins(val.cost)):done()
			:tag('td'):wikitext(coins(profit)):done()
			:tag('td'):wikitext(coins(profit / val.xp)):done()
		:done()
	end
	return tostring(t)
end

function plink(n)
	n = n:gsub("^%l", string.upper)
	short = n:gsub(" incense ", " ")
	return string.format('[[File:%s.png|link=%s]] [[%s|%s]]', n, n, n, short)
end

return p