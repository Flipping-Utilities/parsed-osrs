local data = mw.loadData('Module:Fishing chance calculator/data')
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
	return math.floor( ( (99-lvl)*lo + (lvl-1)*hi ) / 98 )
end

function multifloor(x, m)
	local _x = x
	for i,v in ipairs(m) do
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
		shark = 1.05,
		['fury shark'] = 1.07
	},
	rod = {
		['fishing rod-o-matic'] = 1.03,
		['enhanced fishing rod-o-matic'] = 1.04,
		['crystal rod'] = 1.08,
		["tavia's rod"] = 1.14,
		["tavia&#039;s rod"] = 1.14,
	},
	harpoon = {
		['fishing rod-o-matic'] = 1.03,
		['enhanced fishing rod-o-matic'] = 1.04,
		['dragon harpoon'] = 1.09,
	},
	cage = {
		['fishing rod-o-matic'] = 1.03,
		['enhanced fishing rod-o-matic'] = 1.04,
	},
	net = {
		['fishing rod-o-matic'] = 1.03,
		['enhanced fishing rod-o-matic'] = 1.04,
	},
	dsf = 1.1,
	juju = 1.10,
	menaphos = 1.1,
	ring = 3,
	familiarlvl = {
		['granite crab'] = 1,
		['ibis'] = 3,
		['granite lobster'] = 4
	},
	familiar = {
		['granite crab'] = 1.01,
		['ibis'] = 1.02,
		['granite lobster'] = 1.03
	}
	
}

function p.makeSimpleTable()
	local t = mw.html.create('table')
	t:addClass('wikitable sortable mw-collapsible mw-collapsed align-center-1 align-center-3 align-center-4 align-right-6 align-right-7')
		:tag('caption'):wikitext('Fish high- and lowchances'):done()
		:tag('tr')
			:tag('th'):wikitext('Order'):done()
			:tag('th'):wikitext('Fish'):done()
			:tag('th'):wikitext('Level'):done()
			:tag('th'):wikitext('Base XP'):done()
			:tag('th'):wikitext('Fishing spot'):done()
			:tag('th'):wikitext('Lowchance'):done()
			:tag('th'):wikitext('Highchance'):done()
	for i,v in ipairs(data) do
		t:newline()
		t:tag('tr')
			:tag('td')
				:wikitext(i)
			:done()
			:tag('td')
				:wikitext(plinkT(v))
			:done()
			:tag('td')
				:wikitext(v.level)
			:done()
			:tag('td')
				:wikitext(v.xp)
			:done()
			:tag('td')
				:wikitext(lang:ucfirst(v.spot or v.text))
			:done()
			:tag('td')
				:wikitext(v.low)
			:done()
			:tag('td')
				:wikitext(v.high)
			:done()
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
	
	-- setup multipliers that apply to all types of fish
	local hi_multipliers = {}
	local lo_multipliers = {}
	
	-- if table.insert(t, nil) is a noop
	for i,v in ipairs({'skillchompa', 'outfit', 'familiar'}) do
		if pt.has_content(args[v]) then
			table.insert(hi_multipliers, multipliers_list[v][string.lower(args[v])])
		end
	end
	for i,v in ipairs({'juju', 'dsf'}) do
		if yn(args[v]) then
			table.insert(hi_multipliers, multipliers_list[v])
		end
	end
	
	-- both hi and low
	local _h = tonumber(args.honed) or 0
	local honed = 0
	if _h > 0 then
		if yn(args.itemLevel20) then
			_h = _h * 1.1;
		end
		honed = 1 + 0.02 * _h
		table.insert(hi_multipliers, honed)
		table.insert(lo_multipliers, honed)
	end
	
	-- virtual level boosts
	local virtual_levels = 0
	if pt.has_content(args.familiar) then
		virtual_levels = virtual_levels + (multipliers_list.familiarlvl[string.lower(args.familiar)] or 0)
	end
	if yn(args.ring) then
		virtual_levels = virtual_levels + multipliers_list.ring
	end
	
	local is_gws_toggled = yn(args.gws_toggle)

	-- modifiers that only apply to certain types of fish
	local conditional_hi_multipliers = {}
	for i,v in ipairs(data) do
		local spotName = v.spot or v.name
		-- each fish at a spot has the same conditions,
		-- so it doesn't matter that conditional_hi_multipliers[spotName] is overwritten
		-- when a second fish at the spot is parsed
		conditional_hi_multipliers[spotName] = {}
		-- only applies to menaphos fish
		if v.is_menaphos then
			table.insert(conditional_hi_multipliers[spotName],multipliers_list.menaphos)
		end
		-- only applies to rod fish
		if (v.tool=='Fishing rod' or v.tool=='Fly fishing rod' or v.tool=='Barbarian rod') and pt.has_content(args.rod) then
			table.insert(conditional_hi_multipliers[spotName],multipliers_list.rod[string.lower(args.rod)])
		end
		-- only applies to harpoon fish
		if v.tool=='Harpoon' and pt.has_content(args.harpoon) then
			table.insert(conditional_hi_multipliers[spotName],multipliers_list.harpoon[string.lower(args.harpoon)])
		end
		-- only applies to cage fish
		if (v.tool=='Crayfish cage' or v.tool=='Lobster pot') and pt.has_content(args.cage) then
			table.insert(conditional_hi_multipliers[spotName],multipliers_list.cage[string.lower(args.cage)])
		end
		-- only applies to net fish
		if (v.tool=='Small fishing net' or v.tool=='Big fishing net') and pt.has_content(args.net) then
			table.insert(conditional_hi_multipliers[spotName],multipliers_list.net[string.lower(args.net)])
		end
	end
	
	-- filter into spot-groupings of the relevant things based on level
	for i,v in ipairs(data) do
		local addSpot = level >= v.level
		if v.is_gws_toggle then
			addSpot = addSpot and is_gws_toggled
		end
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
	
	-- construct output table
	local ret = mw.html.create('table')
	ret:addClass('wikitable sortable sticky-header align-right-3 align-right-4 align-right-5 align-right-6 align-right-7')
		:tag('tr')
			:tag('th'):wikitext('Spot'):done()
			:tag('th'):wikitext('Tool'):done()
			:tag('th'):wikitext('Available fish'):done()
			:tag('th'):wikitext('Fish XP'):done()
			:tag('th'):wikitext('Fish chance'):done()
			:tag('th'):wikitext('Fish/hr'):done()
			:tag('th'):wikitext('Overall XP/hr'):done()
			:tag('th'):wikitext('Overall GP/hr'):done()
	ret:newline()
	
	for i,v in ipairs(spots_order) do
		local tr = ret:tag('tr')
		tr:tag('td'):wikitext(lang:ucfirst(v))
		local info = { links={}, xps={}, rawchance={}, actualchance={}, fchance = {}, fph = {} }
		local rollingChance = 0
		local delay = spots[v][1].delay or 4
		local totalGPH = 0
		local totalXPH = 0
		for j,u in ipairs(spots[v]) do
			table.insert(info.links, plinkT(u))
			table.insert(info.xps, u.xp)
			local newHi = multifloor(u.high, hi_multipliers)
			local newLo = multifloor(u.low, lo_multipliers)
			local newHi = multifloor(newHi, conditional_hi_multipliers[v])
			local rawchance = jagexInterpolation(newHi, newLo, level + virtual_levels)
			table.insert(info.rawchance, rawchance)
			local newRollingChance = (1-rollingChance) *math.max(math.min(rawchance/256, 1), 0)
			table.insert(info.actualchance, newRollingChance)
			table.insert(info.fchance, perc(newRollingChance))
			local fph = 3600/((u.delay or 4) * 0.6) * newRollingChance
			table.insert(info.fph, fnum(fph, 0))
			totalGPH = totalGPH + fph * gep(u.ge or u.link)
			totalXPH = totalXPH + fph * u.xp
			rollingChance = rollingChance + newRollingChance
			info.tool = u.tool
		end
		if (1-rollingChance) > 0 then
			table.insert(info.links, "''Nothing''")
			table.insert(info.xps, "''0''")
			table.insert(info.rawchance, 255)
			table.insert(info.actualchance, string.format("''%s''", 1-rollingChance))
			table.insert(info.fchance, string.format("''%s''", perc(1-rollingChance)))
			table.insert(info.fph, string.format("''%s''", fnum(3600/((delay or 4) * 0.6) * (1-rollingChance), 0)))
		end
		
		
		tr:tag('td'):wikitext(('[[File:%s.png|link=%s]] [[%s]]'):format(info.tool,info.tool,info.tool)):done()
			:tag('td'):wikitext(table.concat(info.links, '<br>')):done()
			:tag('td'):wikitext(table.concat(info.xps, '<br>')):done()
			:tag('td'):wikitext(table.concat(info.fchance, '<br>')):done()
			:tag('td'):wikitext(table.concat(info.fph, '<br>')):done()
			:tag('td'):wikitext(fnum(totalXPH, 1)):done()
			:tag('td'):wikitext(fnum(totalGPH, 0)):done()
		ret:newline()
		
		mw.logObject(info)
	end
	
	return ret
end


return p