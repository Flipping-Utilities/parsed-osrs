-- <nowiki>
local arr = require 'Module:Array'
local prob = require 'Module:Probability'
local settings = require 'Module:Collection log calculator/Clue/Data'.collectionData
local iter = require 'Module:Iterator'
local spairs = iter.spairs
local opairs = iter.opairs

local floor = math.floor
local ceil = math.ceil
local min = math.min
local max = math.max

local handlers = {}

local function testHandler( args )
    args.colData = settings[args.colName]
    args.type = 'Clue'
    handlers.default = require 'Module:Collection log calculator'.defaultHandler

    for k, v in pairs( settings[args.colName].drops ) do
        local dropName = v
        if type( k ) == 'string' then
            dropName = k
        end
        if args[dropName] == nil then
            args[dropName] = false
        end
    end
    mw.log( handlers[settings[args.colName].handler]( args ) )
end

local function combineDrops(args, drops, filterList)
	local filteredDrops = {}
	for _, filter in pairs(filterList) do
		for k, v in pairs(drops) do
			if filter == k then
				filteredDrops[k] = v
			end
		end
	end
	local firstItem, _ = next(filteredDrops)
	if firstItem == nil then
		return nil
	end
	
	local alreadyHasDrop = false
	for k, v in pairs(args) do
		for _, filter in pairs(filterList) do
			if k == filter and v ~= nil and v ~= false then
				alreadyHasDrop = true
				break
			end
		end
	end
	
	if alreadyHasDrop then
		drops[firstItem] = nil
	else
		local sum = 0
		for k, v in pairs(filteredDrops) do
			sum = sum + v.droprate
		end
		drops[firstItem].droprate = sum
	end
	for k, v in pairs(filteredDrops) do
		if k ~= firstItem then
			drops[k] = nil
		end
	end
	
	return drops
end

local function modifyDropRates(drops, value)
	for k, v in pairs(drops) do
		v.droprate = v.droprate * value
	end
	return drops
end

function handlers.hard ( args )
	local chanceArrays = arr{}
	local drops = settings.Hard.drops
	-- There are several factors that apply to all drops:
	-- (1) The casket-level probability of reaching any given top level rare table slot exactly once. This is
	-- 5 * 100/1592 * 1/96 = 125/38208
	-- It is worth noting that this is really the expected value, _not_ the probability, so this is only really an approximation for collection log progress. Nevertheless we believe it is a very good approximation.
	-- (2) Account for automatic re-rolls (4/3). We do not account for re-roll tokens (hard) since the drop rate is unknown.
	-- (3) Account for T4 luck (1/0.99)
	-- (4) Account for 'pity' rolls + BLM (1.035837) (since they have a strong interaction with each other, we only use one factor to estimate the effects of both). This factor was estimated by the Clue Chasers discord using a simulation of 50m caskets.
	drops = modifyDropRates(drops, 125/38208 * 4/3 * 1/0.99 * 1.035837)

    if args["Golden title variant"] == false then
        drops = combineDrops(args, drops,
        	{"Explosive barrel", "Backstab cape", "Sack of effigies"})
        drops = combineDrops(args, drops,
        	{"Barrows dye", "Shadow dye"})
        drops = combineDrops(args, drops, {
        	"Third age full helmet", "Third age platebody", "Third age platelegs", "Third age kiteshield",
        	"Third age mage hat", "Third age robe top", "Third age robe", "Third age amulet",
        	"Third age ranger coif", "Third age ranger body", "Third age ranger chaps", "Third age vambraces"
    	})
    end
    
	return handlers.default( args, chanceArrays )
end

function handlers.elite ( args )
	local chanceArrays = arr{}
	
	local drops = settings.Elite.drops
	-- There are several factors that apply to all drops:
	-- (1) The casket-level probability of reaching any given top level rare table slot exactly once. This is
	-- 5 * 1/14 * 1/54 = 5/756
	-- It is worth noting that this is _not_ the expected value (it ignores the possibility of reaching a top-level rare table slot multiple times)
	-- but that's okay since we just care about collection log progress here.
	-- (2) Account for T4 luck (1/0.99)
	-- (3) Account for 'pity' rolls + BLM (1.125828). This was simulated by the clue chasers discord using 50m caskets. Pity and blm have a nonlinear interaction between themselves, so only a single factor comprising both is used:
	-- (4) Account for automatic re-rolls (4/3). We also account for re-roll tokens (elite), which are barrow dye misses (11x as common). Note that these interact synergistically with pity/blm/t4, and so are measured in the presence of those. The net drop rate is 1/162.033
	-- However, since each re-roll token has a chance when used to yield an additional re-roll token, we obtain a geometric series. Solving that gives a net factor of 162.033/161.033
	drops = modifyDropRates(drops, 5/756 * 1/0.99 * 1.125828 * 4/3 * 162.033/161.033)
	
    if args["Golden title variant"] == false then
        drops = combineDrops(args, drops,
        	{"Backstab cape", "Sack of effigies"})
        drops = combineDrops(args, drops,
        	{"Barrows dye", "Shadow dye", "Ice dye", "Third Age dye", "Blood dye"})
        drops = combineDrops(args, drops, {
        	"Third age druidic wreath", "Third age druidic robe top", "Third age druidic robe bottom",
        	"Third age druidic cloak", "Third age druidic staff"
    	})
    end
    
	return handlers.default( args, chanceArrays )
end

function handlers.master ( args )
	local chanceArrays = arr{}

	local drops = settings.Master.drops
	-- There are several factors that apply to all drops:
	-- (1) The casket-level probability of reaching any given top level rare table slot exactly once. This is
	-- 6 * 1/14 * 1/42 = 1/98
	-- It is worth noting that this is _not_ the expected value (it ignores the possibility of reaching a top-level rare table slot multiple times)
	-- but that's okay since we just care about collection log progress here.
	-- (2) Account for T4 luck (1/0.99)
	-- (3) BLM (1.024006). This is solved from the markov model, assuming t4 luck.
	-- (4) Account for automatic re-rolls (4/3). We also account for re-roll tokens (masters), which in the presence of t4 luck and BLM occur at a casket-level rate of 1/63.236. Similar to elites, that means we multiply by 63.236/62.236
	drops = modifyDropRates(drops, 1/98 * 1/0.99 * 1.024006 * 4/3 * 63.236/62.236)

    if args["Collection type"] == "Base title" then
        drops = combineDrops(args, drops,
        	{"Backstab cape", "Sack of effigies"})
        drops = combineDrops(args, drops, {
        	"Second-Age full helm", "Second-Age platebody", "Second-Age platelegs", "Second-Age sword",
        	"Second-Age mage mask", "Second-Age robe top", "Second-Age robe bottom", "Second-Age staff",
        	"Second-Age range coif", "Second-Age range top", "Second-Age range legs", "Second-Age bow",
        })
        drops["Orlando Smith's hat"] = nil
    elseif args["Collection type"] == "Golden title" then
        drops = combineDrops(args, drops, {
        	"Second-Age full helm", "Second-Age platebody", "Second-Age platelegs", "Second-Age sword"})
        drops = combineDrops(args, drops, {
        	"Second-Age mage mask", "Second-Age robe top", "Second-Age robe bottom", "Second-Age staff"})
        drops = combineDrops(args, drops, {
        	"Second-Age range coif", "Second-Age range top", "Second-Age range legs", "Second-Age bow"})
    end
    
	return handlers.default( args, chanceArrays )
end

return handlers
-- </nowiki>