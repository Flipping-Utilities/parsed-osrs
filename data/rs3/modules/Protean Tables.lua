local data = mw.loadData('Module:Protean Data')
local yesno = require("Module:Yesno")
require('Module:Mw.html extension')

local lang = mw.getContentLanguage() -- Number format helper function.
local function fnum(x)
	if type(x) == 'number' then
		x = lang:formatNum(x)
		if not x:find('.', 1, true) then
			x = x .. '.0'
		end
	end
	return x
end

local p = {}

-- Table for Protean bars
function p.Bar(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Bar_hr .. ' bars smithed per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable align-left-2')
		:css('text-align', 'right')
		:tr()
			:th('Level')
			:th('Metal')
			:th('XP per bar')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Bar) do
		local name = unstable and ("Unstable " .. lang:lcfirst(i.name)) or i.name
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
	    t:tr()
		    :td(i.level)
		    :td(name)
		    :td(fnum(xp))
		    :td(fnum(xp * data.Bar_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean memories
function p.Memory(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Memory_hr .. ' memories released per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable align-left-2')
		:css('text-align', 'right')
		:tr()
			:th{'Level', attr = {'rowspan', '2'}}
			:th{'Colony', attr = {'rowspan', '2'}}
			:th{'Without [[Divination#Boons|boons]]', attr = {'colspan', '2'}}
			:th{'With [[Divination#Boons|boons]]', attr = {'colspan', '2'}}
		:tr()
			:th('XP per memory')
			:th('XP per hour' .. ref)
			:th('XP per memory')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Memory) do
		local xp
		if unstable then
			-- jamflex pls copy/paste or type better
			if i.name == "Pale" then
				xp = 22.0
			elseif i.name == "Elder" then
				xp = 261.5
			elseif i.name == "Incandescent" then
				xp = 353.0
			else
				xp = math.floor(10 * i.xp * 1.1) / 10
			end
		else
			xp = i.xp
		end

		local boonXP = math.floor(xp * data.Boon * 10) / 10
	    t:tr()
			:td(i.level)
			:td(string.format("[[%s wisp|%s]]", i.name, i.name))
			:td(fnum(xp))
			:td(fnum(xp * data.Memory_hr))
			:td(fnum(boonXP))
			:td(fnum(boonXP * data.Memory_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean cogs
function p.Cog(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Cog_hr .. ' cogs manufactured per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable')
		:css('text-align', 'right')
		:tr()
			:th('Level')
			:th('XP per cog')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Cog) do
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
	    t:tr()
			:td(i.level)
			:td(fnum(xp))
			:td(fnum(xp * data.Cog_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean logs fletching
function p.Logs_fletch(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Logs_Fletch_hr .. ' logs fletched per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable')
		:css('text-align', 'right')
		:tag('tr')
			:th{'Level', attr = {'rowspan', '2'}}
			:th{'Fletch and burn', attr = {'colspan', '2'}}
			:th{'Fletching', attr = {'colspan', '2'}}
		:tr()
			:th('XP per log')
			:th('XP per hour' .. ref)
			:th('XP per log')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Logs.Fletch) do
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
		t:tr()
			:td(i.level)
			:td(fnum(math.floor(10 * xp / 2) / 10))
			:td(fnum(math.floor(10 * xp / 2 * data.Logs_Fletch_hr) / 10))
			:td(fnum(xp))
			:td(fnum(xp * data.Logs_Fletch_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean shakes
function p.Shake(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Shake_hr .. ' shakes mixed per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable align-left-2')
		:css('text-align', 'right')
		:tr()
			:th('Level')
			:th('Potion')
			:th('XP per shake')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Shake) do
		local name = unstable and ("Unstable " .. lang:lcfirst(i.name)) or i.name
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
		t:tr()
			 :td(i.level)
			 :td(name)
			 :td(fnum(xp))
			 :td(fnum(xp * data.Shake_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean essence
function p.Essence(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Essence_hr .. ' essence crafted per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable align-left-2')
		:css('text-align', 'right')
		:tr()
			:th('Level')
			:th('Altar')
			:th('Members')
			:th('XP per essence')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Essence) do
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
		t:tr()
		     :td(i.level)
		     :td('[[' .. i.altar .. ' altar|' .. i.altar .. ']]')
             :td{i.members and '[[File:P2P icon.png|30px|link=Members|Members]]' or '[[File:F2P icon.png|30px|link=Free-to-play|Free-to-play]]', css={'text-align', 'center'}}
		     :td(fnum(xp))
		     :td(fnum(xp * data.Essence_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean protein
function p.Protein(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Protein_hr .. ' proteins cooked per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable align-left-2')
		:css('text-align', 'right')
		:tr()
			:th('Level')
			:th('Food')
			:th('XP per protein')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Protein) do
		local food = unstable and ("Unstable " .. lang:lcfirst(i.food)) or i.food
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
		t:tr()
		     :td(i.level)
		     :td(food)
		     :td(fnum(xp))
		     :td(fnum(xp * data.Protein_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean plank
function p.Plank(frame)
	local unstable = yesno(frame:getParent().args.unstable, false)
	local ref = frame:extensionTag('ref', 'Assumes a rate of ' .. data.Protein_hr .. ' planks built per hour', {group = "T"})
	local t = mw.html.create('table')
		:addClass('wikitable align-left-2')
		:css('text-align', 'right')
		:tr()
			:th('Level')
			:th('Furniture')
			:th('XP per plank')
			:th('XP per hour' .. ref)

	for _, i in ipairs(data.Plank) do
		local name
		if unstable then
			if i.name:sub(1, 5) == "Crude" then
				name = "Crude unstable " .. i.name:sub(7)
			else
				name = "Unstable " .. lang:lcfirst(i.name)
			end
		else
			name = i.name
		end
		local xp = unstable and (math.floor(10 * i.xp * 1.1) / 10) or i.xp
		t:tr()
		     :td(i.level)
		     :td(name)
		     :td(fnum(xp))
		     :td(fnum(xp * data.Plank_hr))
	end
	return tostring(t:allDone()) .. frame:extensionTag('references', nil, {group = "T"})
end

-- Table for Protean hide
function p.Hide(frame)
	local function xp( level, unstable )
		local ret
		local exact = false
		if data.Hide.xp[level] then
			ret = data.Hide.xp[level]
			exact = true
		elseif level < 80 then
			ret = 2.44358 * level + 27.3274
		else
			ret = 2.93187 * level + 32.7662
		end
		
		ret = unstable and ( math.floor( 10 * ret * 1.1 ) / 10 ) or ret
		return string.format( "%s%.1f%s", exact and "" or "'''''", ret, exact and "" or "'''''" )
	end
	
	local MAX_LEVEL = 99
	local NUM_COLS = 4 -- can be adjusted
	local NUM_ROWS = math.ceil( MAX_LEVEL / NUM_COLS )
	local unstable = yesno( frame:getParent().args.unstable, false )
	local t = mw.html.create( "table" )
		:addClass( "wikitable text-align-right" )
		:tr()

	-- repeated header columns
	for col = 1, NUM_COLS do
		t
			:th( "Level" )
			:th( "XP" )
			:IF( col < NUM_COLS ):th{ "", attr = { rowspan = NUM_ROWS + 1 } }:END()
	end

	-- data
	for row = 1, NUM_ROWS do
		t = t:tr()
		
		for col = 1, NUM_COLS do
			local level = row + ( col - 1 ) * NUM_ROWS
			t
				:td( level <= MAX_LEVEL and level or "" )
				:td( level <= MAX_LEVEL and xp( level, unstable ) or "" )
		end
	end

	return tostring( t:allDone() )
end

return p