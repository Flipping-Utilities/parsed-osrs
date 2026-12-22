-- <nowiki>
local arr = require('Module:Array')
local chart = require('Module:Chart data')
local addCommas = require('Module:Addcommas')._add

local p = {}

local calc = require('Module:Form calculator')._main

local info = {
	-- time
	agility = { n = 'Dojo Mojo', t = 'time' },
	divination = { n = 'Willow', t = 'time' },
	firemaking = { n = 'Bernie', t = 'time' },
	fishing = { n = 'Bubbles', t = 'time' },
	hunter = { n = 'Ace', t = 'time' },
	mining = { n = 'Rocky', t = 'time' },
	thieving = { n = 'Ralph', t = 'time' },
	woodcutting = { n = 'Woody', t = 'time' },
	-- xp
	construction = { n = 'Baby Yaga\'s House', t = 'xp', m = 30 },
	cooking = { n = 'Ramsay', t = 'xp', m = 25 },
	crafting = { n = 'Gemi', t = 'xp', m = 20 },
	dungeoneering = { n = 'Gordie', t = 'xp', m = 25 },
	farming = { n = 'Brains', t = 'xp', m = 12 },
	fletching = { n = 'Flo', t = 'xp', m = 20 },
	herblore = { n = 'Herbert', t = 'xp', m = 45 },
	invention = { n = 'Malcolm', t = 'xp', m = 180 },
	runecrafting = { n = 'Rue', t = 'xp', m = 28 },
	smithing = { n = 'Smithy', t = 'xp', m = 20 },
	archaeology = { n = 'Archie', t = 'xp', m = 40 },
	
	attack = { n = 'Sifu', t = 'xp', m = 48 },
	constitution = { n = 'Morty', t = 'xp', m = 16 },
	defence = { n = 'Wallace', t = 'xp', m = 48 },
	magic = { n = 'Newton', t = 'xp', m = 48 },
	prayer = { n = 'Ghostly', t = 'xp', m = 40 },
	ranged = { n = 'Sparky', t = 'xp', m = 48 },
	slayer = { n = 'Crabbe', t = 'xp', m = 42 },
	strength = { n = 'Kangali', t = 'xp', m = 48 },
	summoning = { n = 'Shamini', t = 'xp', m = 23 },
	necromancy = { n = 'Omen', t = 'xp', m = 48 },
}

local chance = {
	time = function(levelval, ticks, _)
		return ticks * levelval / 50000000 * 100
	end,
	xp = function(levelval, xp, modifier)
		return levelval * xp / (50000000 * modifier) * 100
	end
}
local modif200m = { xp = 200, time = 50 }

local function round( num, dp )
    dp = dp or 0
    return math.floor( num * 10^dp + 0.5 ) / 10^dp
end

local function generateChart( chancePercent, action, type )
	
	local action = tonumber(action) or 0
	
    if chancePercent == 0 then
        return 'Your pet chance is zero.'
    end
    
    local chance = chancePercent / 100

    local countFor50 = math.ceil(-math.log(0.5)/chance)
    local countFor90 = math.ceil(-math.log(0.1)/chance)
    local countFor99 = math.ceil(-math.log(0.01)/chance)
    local countFor9999 = math.ceil(-math.log(0.0001)/chance)
    
    local numFor50 = countFor50*action
    local numFor90 = countFor90*action
    local numFor99 = countFor99*action
    if type=='tick' then
    	numFor50 = round( numFor50 / 6000, 2)
    	numFor90 = round( numFor90 / 6000, 2)
    	numFor99 = round( numFor99 / 6000, 2)
    	type = 'hours'
    end
    
    local stepsize = math.ceil( countFor9999 / 1000 )
    local xAxis = arr.range( 1, countFor9999, stepsize )
    local yAxis = {}
    for i,x in ipairs(xAxis) do
    	yAxis[i] = 1-math.exp(-x*chance)
    end
    table.insert( xAxis, 1, 0 )
    table.insert( yAxis, 1, 0 )

    local average = round( 1/chance, 1 )

    local plot = chart.newChart{ type='scatter' }
        :setTitle( 'Chance vs action count' )
        :setXLabel( 'Additional action count' )
        :setYLabel( 'Chance [%]' )
        :showLegend( false )
        :setDimensions( '700px', '300px' )

    plot:newDataSet{
        data = chart.convertToXYFormat( yAxis, xAxis ),
        pointRadius = 0,
    }

    return string.format( "Average action count: %s\n* 50%% at %s actions, a total of %s %s\n* 90%% at %s actions, a total of %s %s\n* 99%% at %s actions, a total of %s %s\n%s\nThese calculations do not account for the player\'s level increasing as a result of these actions.",
        addCommas( average ),
        addCommas( countFor50 ), addCommas(numFor50), type,
        addCommas( countFor90 ), addCommas(numFor90), type,
        addCommas( countFor99 ), addCommas(numFor99), type,
        tostring( plot )
    )
end

p.main = function(frame)
	local args = frame:getParent().args
	local skill = string.lower(args.skill or 'agility')
	local level = tonumber(args.level or 1)
	local action = tonumber(args.action or 1)
	local pet = info[skill]
	
	if info == nil then
		return 'Invalid skill name provided'
	end
	
	if skill == 'invention' then
		if level > 150 then
			level = 350
		end
	else
		if level > 120 then
			level = 120 + modif200m[pet.t]
		end
	end
	
	local chance = chance[pet.t](level, action, pet.m)
	local str = 'level '..level
	if level > 150 then
		str = '200m experience'
	end
	local str2 = 'experience'
	if pet.t == 'time' then
		str2 = 'tick'
	end
	skill = mw.getContentLanguage():ucfirst(skill)
	
	local chart = generateChart( chance, action, str2 )
	
	return string.format("The chance to get the [[%s]] pet, [[%s]], at %s, with a %s %s action is %4f%%.<br>%s", skill, pet.n, str, action, str2, chance, chart)
	
end

p.calc = function(frame)
	return p._calc(frame:getParent().args.skill)
end

p._calc = function(skill)
	local params = {
		form = 'skillpetcalc',
		result = 'skillpetcalc_out',
		template = 'Template:Skill pet calculator/t',
		outputtype = 'verticaltable',
		param1 = 'skill',
		label1 = 'Skill',
		param2 = 'level',
		label2 = 'Virtual level (enter 200 for 200m XP)',
		type2 = 'int',
		range2 = '1-200',
		default2 = '1',
		param3 = 'action',
		label3 = 'Action (XP/Ticks)',
		type3 = 'number',
		range3 = '0-',
		help3 = 'Skills which fall under the time-based method are: [[Agility]], [[Divination]], [[Firemaking]], [[Fishing]], [[Hunter]], [[Mining]], [[Thieving]], and [[Woodcutting]].<br /><br />Skills which fall under the experience based method are: [[Archaeology]], [[Attack]], [[Constitution]], [[Construction]], [[Cooking]], [[Crafting]], [[Defence]], [[Dungeoneering]], [[Farming]], [[Fletching]], [[Herblore]], [[Invention]], [[Magic]], [[Prayer]], [[Ranged]], [[Runecrafting]], [[Slayer]], [[Smithing]], [[Strength]], and [[Summoning]].'
	}
	
	if skill == nil or info[string.lower(skill)] == nil then
		params.type1 = 'select'
		params.range1 = 'Agility,Archaeology,Attack,Constitution,Construction,Cooking,Crafting,Defence,Divination,Dungeoneering,Farming,Firemaking,Fishing,Fletching,Herblore,Hunter,Invention,Magic,Mining,Necromancy,Prayer,Ranged,Runecrafting,Slayer,Smithing,Strength,Summoning,Thieving,Woodcutting'
		params.default1 = 'Agility'
	else
		params.default1 = skill
		params.type1 = 'hidden'
		if info[string.lower(skill)].t == 'time' then
			params.label3 = 'Ticks per action'
		else
			params.label3 = 'XP per action'
		end
	end
	
	return calc(params)
end

return p