require("strict");
local p = {}

local getArgs = require("Module:arguments").getArgs;
local hiscore = require('Module:Hiscores')
local tables = require('Module:Tables')
local commas = require('Module:Addcommas')._add
local level, xp;
do
	local _exp = require('Module:Experience');
	level = _exp._level_at_xp;
	xp = _exp._xp_at_level;
end

local function unpackedRange(count)
	local result = {};
	for v = 1, count do
		table.insert(result, v);
	end
	return unpack(result);
end
p._unpackedRange = unpackedRange;

local ATTACK, DEFENCE, STRENGTH, CONSTITUTION, RANGED, PRAYER, MAGIC, COOKING, WOODCUTTING, FLETCHING, FISHING, FIREMAKING, CRAFTING, SMITHING, MINING, HERBLORE, AGILITY, THIEVING, SLAYER, FARMING, RUNECRAFTING, HUNTER, CONSTRUCTION, SUMMONING, DUNGEONEERING, DIVINATION, INVENTION, ARCHAEOLOGY = unpackedRange(tonumber(require("Module:Globals").main("total skills")));
local SORTLARGE = 4294967295

local translateSkill, translateExp, parseXP;

function p.noValue(frame)
	local args = getArgs(frame);
    local currLv, currXP
    local skill = args.skill
    local skillNum = translateSkill(skill)
    
    local statsForNerds = args.statsfornerds
    
    -- These skills have protean items, Silverhawks are essentially a special tradeable protean uwu
    local haveProtean = 
    	{"Smithing", "Invention", "Crafting", "Firemaking", "Fletching", "Divination", "Construction", "Hunter", "Agility"}
    	
    local eliteSkills = {
    	['Invention'] = true
    }
    local isEliteSkill = eliteSkills[args.skill] or false
    
    currLv, currXP = translateExp(args.current, args.currToggle, isEliteSkill)
   
    local dataRet, data
    dataRet = require('Module:Oddment calc/data')
    data = dataRet(args.skill)
    
    local ret = mw.html.create('table'):addClass('wikitable sortable sticky-header align-center-1')
    
    local elts = {'', 'Name', {text = 'XP per Oddment', attr = {['data-sort-type'] = "number"}}}
    local additionalElts = {{text = 'XP', attr = {['data-sort-type'] = "number"}}, '[[Oddments|Oddment]] cost', 'Quantity', 'Max purchase per day', {text = 'Max XP per day', attr = {['data-sort-type'] = "number"}}}
    if (statsForNerds == 'true') then
    	for _,v in pairs(additionalElts) do
    		table.insert(elts,v)
    	end
    end
    
    tables._row(ret:tag('tr'), elts, true)
    
    for _, v in ipairs(data) do
        
        local name = v.name
        local qty = v.qty
        local limit = {text = v.limit, class = ""}
        local cost = v.cost
        
        local icon = "[[File:"..name..".png]]"
        
        local xpTemp = {}
        xpTemp = parseXP(name, qty, skill, isEliteSkill, currLv)
		local xp = xpTemp.xp
        
        --calculating xp limit per day
		local xpLimit = { text = nil, class = "" };
        if (type(limit.text) == "number" and type(xp) == "number" ) then
        	xpLimit = {text = commas(limit.text * xp), attr = {['data-sort-value'] = limit.text * xp}}
        elseif (type(limit.text) ~= "number") then
        	limit.text = 'N/A'
        	limit.class = 'table-na'
        	limit.attr = {['data-sort-value'] = SORTLARGE}
        	xpLimit.text = 'N/A'
        	xpLimit.class = 'table-na'
        	xpLimit.attr = {['data-sort-value'] = SORTLARGE}
        elseif (type(xp) ~= "number") then
        	xpLimit = {text = 'TBA', attr = {['data-sort-value'] = SORTLARGE-1}, class = 'table-na'}
        end
        
        --parsing name for output
        name = "[["..name.."]]"
        if v.note then
        	if (v.name == "Protean logs") then
        		if (skill == "Firemaking") then
        			name = name..frame:extensionTag("ref",v.note.Firemaking)
        		elseif (skill == "Fletching") then
        			name = name..frame:extensionTag("ref",v.note.Fletching)
        		elseif (skill == "Test") then
        			name = name..frame:extensionTag("ref","fm: "..v.note.Firemaking..", fl: "..v.note.Fletching)
        		end
        	elseif (v.name == "Protean trap") then
        		local nameTemp = v.note
        		if (xpTemp.name) then
	        		nameTemp = nameTemp..", Assuming catching [["..xpTemp.name.."]]s"
	        	end
        		if (xpTemp.location and nameTemp ~= v.note) then
        			nameTemp = nameTemp.." at [["..xpTemp.location.."]]"
        		end
        		
        		name = name..frame:extensionTag("ref",nameTemp)
        	else
        		name = name..frame:extensionTag("ref",v.note)
        	end
        end
        
        local xpPerCost
        
        if (type(xp) == "number") then
        	xpPerCost = math.floor(xp / cost * 10) / 10
        	xpPerCost = {text = commas(xpPerCost), attr = {['data-sort-value'] = xpPerCost}}
        	xp = {text = commas(xp), attr = {['data-sort-value'] = xp}}
        else
        	xpPerCost = {text = 'TBA', attr = {['data-sort-value'] = SORTLARGE-1}, class = 'table-na'}
        end
        
        --{icon, Name, XP/cost, XP, cost, qty, Max, Max XP}
        elts = {icon, name, xpPerCost}
        additionalElts = {xp, cost, qty, limit, xpLimit}
        if (statsForNerds == 'true') then
    	for _,v in ipairs(additionalElts) do
    			table.insert(elts,v)
    		end
		end
        
        tables._row(ret:tag('tr'), elts, false)
    end
    
    return tostring(ret)
end

--Translates skill name to highscore numbers, to be implemented when figured out to pull user data from hiscores
function translateSkill (skill)
	if skill == "Attack" then
		return ATTACK
	elseif skill == "Defence" then
		return DEFENCE
	elseif skill == "Strength" then
		return STRENGTH
	elseif skill == "Constitution" then
		return CONSTITUTION
	elseif skill == "Ranged" then
		return RANGED
	elseif skill == "Prayer" then
		return PRAYER
	elseif skill == "Magic" then
		return MAGIC
	elseif skill == "Cooking" then
		return COOKING
	elseif skill == "Woodcutting" then
		return WOODCUTTING
	elseif skill == "Fletching" then
		return FLETCHING
	elseif skill == "Fishing" then
		return FISHING
	elseif skill == "Firemaking" then
		return FIREMAKING
	elseif skill == "Crafting" then
		return CRAFTING
	elseif skill == "Smithing" then
		return SMITHING
	elseif skill == "Mining" then
		return MINING
	elseif skill == "Herblore" then
		return HERBLORE
	elseif skill == "Agility" then
		return AGILITY
	elseif skill == "Thieving" then
		return THIEVING
	elseif skill == "Slayer" then
		return SLAYER
	elseif skill == "Farming" then
		return FARMING
	elseif skill == "Runecrafting" then
		return RUNECRAFTING
	elseif skill == "Hunter" then
		return HUNTER
	elseif skill == "Construction" then
		return CONSTRUCTION
	elseif skill == "Summoning" then
		return SUMMONING
	elseif skill == "Dungeoneering" then
		return DUNGEONEERING
	elseif skill == "Divination" then
		return DIVINATION
	elseif skill == "Invention" then
		return INVENTION
	elseif skill == "Archaeology" then
		return ARCHAEOLOGY
	else
		return -1
	end
end

--Translates between current xp and lv
function translateExp(curr, curr_intent, isElite)
    local currLevel, currXP
    local elite = nil
    if isElite then
    	elite = '1'
    end
    
    if curr_intent == "Level" then
        currLevel = math.min(tonumber(curr), 120)
		currXP = xp(curr, elite);
    else
		currLevel = math.min(level(curr, elite), 120);
        currXP = tonumber(curr)
    end
    
    return currLevel, currXP
end

function parseXP(item, qty, skill, isEliteSkill, lv)
	local xp = 0
	local star = require('Module:Star')._level_to_xp
	local lamp = require('Module:Lamp')._level_to_xp
	--local pulse = require('Module:Pulse core')
	--local cinder = require('Module:Cinder core')
	local shd = mw.loadData('Module:Silverhawks/data')
	local bar = mw.loadData('Module:MS Data').protean
	local protean = mw.loadData('Module:Protean Data')

	local name, location

	if (item == "Medium prismatic fallen star") then
		xp = star(lv, 2)
	elseif (item == "Medium prismatic lamp") then
		xp = lamp(lv, 2)
	elseif (item == "Advanced pulse core") then
		xp = {text = 'TBA', attr = {['data-sort-value'] = SORTLARGE-1}, class = 'table-na'}
	elseif (item == "Cinder core") then
		xp = {text = 'TBA', attr = {['data-sort-value'] = SORTLARGE-1}, class = 'table-na'}
	elseif (item == "Silverhawk down") then
		xp = shd[math.min(lv, 99)]
	elseif (item == "Protean plank") then
		xp = 140
	elseif (item == "Protean bar") then
		for index,i in ipairs(bar) do
			if (lv >= i.level) then
				xp = i.xp
			end
		end
	elseif (item == "Protean trap") then
		for index,i in pairs(protean.Trap) do
			for index1,j in pairs(i) do
				if (lv >= j.level) then
					if (xp < j.xp) then
						xp = j.xp
						name = j.name
						location = j.location
					elseif (xp == j.xp) then
						name = name.." or "..j.name
						location = location.." or "..j.location
					end
				end
			end
		end
		
		xp = 1.25 * xp
	elseif (item == "Protean hide") then
		xp = {text = 'TBA', attr = {['data-sort-value'] = SORTLARGE-1}, class = 'table-na'}
	elseif (item == "Protean logs") then
		if (skill == "Firemaking") then
			xp = {text = 'TBA', attr = {['data-sort-value'] = SORTLARGE-1}, class = 'table-na'}
		elseif (skill == "Fletching" or skill == "Test") then
			for index,i in ipairs(protean.Logs.Fletch) do
				if (lv >= i.level) then
					xp = i.xp
				end
			end
		end
	elseif (item == "Protean memory") then
		for index,i in ipairs(protean.Memory) do
			if (lv >= i.level) then
				xp = i.xp * protean.Boon
			end
		end
	elseif (item == "Protean cog") then
		for index,i in ipairs(protean.Cog) do
			if (lv >= i.level) then
				xp = i.xp
			end
		end
	end
	
	if (type(xp) == "number") then
		xp = xp * qty
	end
	
	return {xp = xp, name = name, location = location}
end

return p