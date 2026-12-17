local data = mw.loadData('Module:Sandbox/User:ThaFrenchFry/Module:Divination chance calculator/data')
local geprices = mw.loadJsonData('Module:GEPrices/data.json')
local yn = require('Module:Yesno')
local pt = require('Module:Paramtest')
local p = {}
local lang = mw.getContentLanguage()

function plink(link, image, text)
	if text == nil then
		text = link
	end
	if image == nil then
		image = link
	end
	return string.format('[[File:%s.png|link=%s]] [[%s|%s]]', image, link, link, text)
end

function plinkT(x)
	return plink(x.link, x.image, x.text)
end

function jagexInterpolation(hi, lo, lvl)
	return math.floor( ( (99 - lvl) * lo + (lvl - 1) * hi ) / 98 )
end

function multifloor(x, m)
	local _x = x
	for i, v in ipairs(m) do
		_x = math.floor( _x * v )
	end
	return _x
end

function gep(x)
	return geprices[x] or 0
end

function fnum(num, dp)
	local ret = math.pow(10, dp) * num + 0.5
	ret = math.floor(ret)
	ret = math.pow(10, -dp) * ret
	return lang:formatNum(ret)
end

function perc(x)
	local val = x * 100
	local s = string.format("%.2f", val)
	s = s:gsub("%.?0+$", "")
	return s .. "%"
end

local multipliers_list = {
	skillchompa = {
		cobalt = 1.01,
		viridian = 1.02,
		azure = 1.03,
		crimson = 1.04,
		crystal = 1.05
	},
	outfit = {
		diviner = 1.05,
		['elder divination'] = 1.07
	},
	-- Aura / scrimshaw / relic / buff multipliers on high chance
	aura = {
		['enrichment'] = 1.03,
		['greater enrichment'] = 1.05,
		['master enrichment'] = 1.07,
		['supreme enrichment'] = 1.10,
		['legendary enrichment'] = 1.15
	},
	scrimshaw = {
		['energy-gathering'] = 1.05,
		['superior energy-gathering'] = 1.07
	},
	guthixian_cache = 1.1,
	prism = 1.1,
	ring = 3, -- Ring of whispers (+3 invisible Divination boost)
	familiarlvl = {
		['light creature'] = 0,
		['nightmare muspah'] = 0
	},
	familiar = {
		['light creature'] = 1.05,
		['nightmare muspah'] = 1.05
	}
}

function p.makeSimpleTable()
	local t = mw.html.create('table')
	t:addClass('wikitable sortable mw-collapsible mw-collapsed align-center-1 align-center-3 align-center-4 align-right-6 align-right-7')
		:tag('caption'):wikitext('Divination high- and lowchances'):done()
		:tag('tr')
			:tag('th'):wikitext('Order'):done()
			:tag('th'):wikitext('Outcome'):done()
			:tag('th'):wikitext('Level'):done()
			:tag('th'):wikitext('Base XP'):done()
			:tag('th'):wikitext('Wisp / Spring'):done()
			:tag('th'):wikitext('Lowchance'):done()
			:tag('th'):wikitext('Highchance'):done()

	for i, v in ipairs(data) do
		t:newline()
		t:tag('tr')
			:tag('td'):wikitext(i):done()
			:tag('td'):wikitext(plinkT(v)):done()
			:tag('td'):wikitext(v.level):done()
			:tag('td'):wikitext(v.xp):done()
			:tag('td'):wikitext(lang:ucfirst(v.spot or v.text)):done()
			:tag('td'):wikitext(v.low):done()
			:tag('td'):wikitext(v.high):done()
	end
	t:newline()
	return t
end

function p.calculator(frame)
	return p._calculator(frame:getParent().args)
end

function p.calculator_notemplate(frame)
	return p._calculator(frame.args)
end

function p._calculator(args)
	local level = tonumber(args.level) or 99
	local spots = {}
	local spots_order = {}

	-- Setup multipliers that apply across wisps
	local hi_multipliers = {}
	local lo_multipliers = {}

	for i, v in ipairs({'skillchompa', 'outfit', 'familiar', 'aura', 'scrimshaw'}) do
		if pt.has_content(args[v]) then
			table.insert(hi_multipliers, multipliers_list[v][string.lower(args[v])])
		end
	end

	for i, v in ipairs({'prism', 'guthixian_cache'}) do
		if yn(args[v]) then
			table.insert(hi_multipliers, multipliers_list[v])
		end
	end

	-- Virtual / invisible level boosts
	local virtual_levels = 0
	if pt.has_content(args.familiar) then
		virtual_levels = virtual_levels + (multipliers_list.familiarlvl[string.lower(args.familiar)] or 0)
	end
	if yn(args.ring) then
		virtual_levels = virtual_levels + multipliers_list.ring
	end

	-- Optional spot-specific conditional multipliers
	local conditional_hi_multipliers = {}
	for i, v in ipairs(data) do
		local spotName = v.spot or v.name
		conditional_hi_multipliers[spotName] = {}
		if v.is_enriched and yn(args.enriched_boost) then
			table.insert(conditional_hi_multipliers[spotName], 1.1)
		end
	end

	-- Filter into wisp/spring groupings based on level
	for i, v in ipairs(data) do
		local addSpot = level >= v.level
		if addSpot then
			local spotName = v.spot or v.name
			if spots[spotName] == nil then
				spots[spotName] = { v }
				table.insert(spots_order, spotName)
			else
				table.insert(spots[spotName], v)
			end
		end
	end

	-- Construct output table
	local ret = mw.html.create('table')
	ret:addClass('wikitable sortable sticky-header align-right-3 align-right-4 align-right-5 align-right-6 align-right-7')
		:tag('tr')
			:tag('th'):wikitext('Wisp / Spring'):done()
			:tag('th'):wikitext('Outcome'):done()
			:tag('th'):wikitext('Base XP'):done()
			:tag('th'):wikitext('Chance'):done()
			:tag('th'):wikitext('Harvests/hr'):done()
			:tag('th'):wikitext('Overall XP/hr'):done()
			:tag('th'):wikitext('Overall GP/hr'):done()
	ret:newline()

	for i, v in ipairs(spots_order) do
		local tr = ret:tag('tr')
		tr:tag('td'):wikitext(lang:ucfirst(v))
		local info = { links = {}, xps = {}, rawchance = {}, actualchance = {}, hchance = {}, hph = {} }
		local rollingChance = 0
		local delay = spots[v][1].delay or 3
		local totalGPH = 0
		local totalXPH = 0

		for j, u in ipairs(spots[v]) do
			table.insert(info.links, plinkT(u))
			table.insert(info.xps, u.xp)

			local newHi = multifloor(u.high, hi_multipliers)
			local newLo = multifloor(u.low, lo_multipliers)
			newHi = multifloor(newHi, conditional_hi_multipliers[v])

			local rawchance = jagexInterpolation(newHi, newLo, level + virtual_levels)
			table.insert(info.rawchance, rawchance)

			local newRollingChance = (1 - rollingChance) * math.max(math.min(rawchance / 256, 1), 0)
			table.insert(info.actualchance, newRollingChance)
			table.insert(info.hchance, perc(newRollingChance))

			local hph = 3600 / ((u.delay or delay) * 0.6) * newRollingChance
			table.insert(info.hph, fnum(hph, 0))

			totalGPH = totalGPH + hph * gep(u.ge or u.link)
			totalXPH = totalXPH + hph * u.xp
			rollingChance = rollingChance + newRollingChance
		end

		if (1 - rollingChance) > 0 then
			table.insert(info.links, "''Energy only / Nothing''")
			table.insert(info.xps, "''0''")
			table.insert(info.rawchance, 255)
			table.insert(info.actualchance, string.format("''%s''", 1 - rollingChance))
			table.insert(info.hchance, string.format("''%s''", perc(1 - rollingChance)))
			table.insert(info.hph, string.format("''%s''", fnum(3600 / (delay * 0.6) * (1 - rollingChance), 0)))
		end

		tr:tag('td'):wikitext(table.concat(info.links, '<br>')):done()
			:tag('td'):wikitext(table.concat(info.xps, '<br>')):done()
			:tag('td'):wikitext(table.concat(info.hchance, '<br>')):done()
			:tag('td'):wikitext(table.concat(info.hph, '<br>')):done()
			:tag('td'):wikitext(fnum(totalXPH, 1)):done()
			:tag('td'):wikitext(fnum(totalGPH, 0)):done()
		ret:newline()
	end

	return ret
end

return p