local arr = require('Module:Array')
local tree_data = require('Module:SkillUtils/TreeData')
local hatchet_data = require('Module:SkillUtils/HatchetData')
local primary_tier_hatchets = hatchet_data.hatchets
local ssc = require('Module:Skilling success chart')

local WOODCUTTING_MULT = 10000

local p = {}

local function woodcutting_low_high(chop_chance, tool_power, chop_ratio)
    local low = chop_chance + math.floor(math.floor(chop_chance / 2) * (tool_power - 100) / 100)
    local high = math.floor(low * chop_ratio / WOODCUTTING_MULT)
    return low, high
end

local function match_ignore_case(base, search)
    local function generic_str(pattern)
        local subbed = pattern:gsub("(%a)",
            function(letter)
                return string.format("[%s%s]", letter:lower(), letter:upper())
            end):gsub(" ", "[ _]")
        return subbed
    end
    return base:match(generic_str(search))
end

local function get_record(array, search_field, thing)
    local item, _ = arr.find(array,
        function(search)
            return match_ignore_case(search[search_field], thing)
        end
    )
    return item
end

local function woodcuttingInputParse(args)
    local regimes = { highLevel = 110, label=args.label or 'Cut chance' }
    local tree = get_record(tree_data, "name", args.tree or "tree")
    local cutChance = ((tonumber(args.chance) or tree.chance) or 0) * WOODCUTTING_MULT
    local treeLevel = (tonumber(args.lowLevel) or tree.level) or 1
    local showupto = false
    if args.showupto then
    	showupto = string.lower(args.showupto)
    end
    regimes.showbefore = args.showbefore
    local ratio = (tonumber(args.ratio) or tree.ratio) or nil

    for idx, hatchet in ipairs(primary_tier_hatchets) do
        local low, high = woodcutting_low_high(cutChance, hatchet.power, ratio)
        regimes["label" .. idx] = hatchet.label
        regimes["low" .. idx] = low
        regimes["high" .. idx] = high
        regimes["req" .. idx] = math.max(treeLevel, hatchet.level)
        regimes["image" .. idx] = hatchet.image
        regimes["mult" .. idx] = WOODCUTTING_MULT

		local proficiency = hatchet.proficiency
		if proficiency then
			local altLow, altHigh = woodcutting_low_high(
				cutChance, hatchet.power + proficiency.power, ratio)
			regimes["altlow" .. idx] = altLow
			regimes["althigh" .. idx] = altHigh
			regimes["altreq" .. idx] = math.max(treeLevel, proficiency.level)
		end
		if showupto then
			if showupto == hatchet.short  then
				break
			end
		end
    end
    return regimes
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local ssc_args = woodcuttingInputParse(args)
	-- This sets the tiers color palette
	ssc_args.skill = "woodcutting"
	return ssc._main(ssc_args)
end

return p