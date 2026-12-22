local arr = require('Module:Array')
local chart = require('Module:Chart data')

local p = {}

local perk_sets = {}

local fish_gain = {}
perk_sets.fish_gain = fish_gain
fish_gain.title = "Percentage increase in fish obtained"
fish_gain.combos = { 
	["Naturalist 5"] = function (x) 
		return 37.5 * (1/3) * (((x/100) * 0.1/60) + ((math.min((x * 1.1), 100) - x)/100/60)) end,
	["Naturalist 5 Fortune 2"] = function (x)
		return 37.5 * (1/3) * (((x/100) * 0.1/60) + ((math.min((x * 1.1), 100) - x)/100/60)) + 0.010 end,
	["Naturalist 3 Fortune 3"] = function (x)
		return 37.5 * (1/5) * (((x/100) * 0.1/60) + ((math.min((x * 1.1), 100) - x)/100/60)) + 0.015 end,
	["Fortune 3"] = function (x)
		return 0.015 end
}

local log_gain = {}
perk_sets.log_gain = log_gain
log_gain.title = "Percentage increase in logs obtained"
log_gain.combos = {
	["Naturalist 5"] = function (x)
		return 37.5 * (1/5) * (((x/100)/60) + ((x/100) * 0.1/60) + ((math.min((x * 1.1), 100) - x)/100/60)) end,
	["Naturalist 5 Fortune 2"] = function (x)
		return 37.5 * (1/5) * (((x/100)/60) + ((x/100) * 0.1/60) + ((math.min((x * 1.1), 100) - x)/100/60)) + 0.010 end,
	["Naturalist 3 Fortune 3"] = function (x)
		return 37.5 * (3/25) * (((x/100)/60) + ((x/100) * 0.1/60) + ((math.min((x * 1.1), 100) - x)/100/60)) + 0.015 end,
	["Fortune 3"] = function (x)
		return 0.015 end
}

local fish_xp_gain = {}
perk_sets.fish_xp_gain = fish_xp_gain
fish_xp_gain.title = "Percentage increase in Fishing XP"
fish_xp_gain.combos = {
	["Naturalist 5"] = function (x)
		return 37.5 * (1/3) * (((x/100) * 0.05/60) + ((math.min((x * 1.1), 100) - x)/100/60)) end,
	["Naturalist 3"] = function (x)
		return 37.5 * (1/5) * (((x/100) * 0.05/60) + ((math.min((x * 1.1), 100) - x)/100/60)) end,
	["Wise 2"] = function (x)
		return 0.02	end
}

local wc_xp_gain = {}
perk_sets.wc_xp_gain = wc_xp_gain
wc_xp_gain.title = "Percentage increase in Woodcutting XP"
wc_xp_gain.combos = {
	["Naturalist 5"] = function (x)
		return 37.5 * (1/5) * (((x/100)/60) + ((x/100) * 0.05/60) + ((math.min((x * 1.1), 100) - x)/100/60)) end,
	["Naturalist 3"] = function (x)
		return 37.5 * (3/25) * (((x/100)/60) + ((x/100) * 0.05/60) + ((math.min((x * 1.1), 100) - x)/100/60)) end,
	["Wise 2"] = function (x)
		return 0.02	end
}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local variant = args.chart
	local variant_data = perk_sets[variant]
	local plot = chart.newChart { type = 'scatter' }
		:setTitle(args.label)
		:setDimensions('540px', '400px', '540px', '400px', true)
		:setXLabel('Success Chance (%)')
		:setYLabel('Percent gain')
		:setTitle(variant_data.title)


	plot:setYFormat('percent')
		:setXLimits(0, 100, 10)
		:setXFormat('percent')
		:setYLimits(nil, nil, 0.01)
		:setTooltipFormat('successToGain')
		
	plot.options.colorPalette = chart.colorPalettes.dutch_field
	
	for perk, perk_fn in pairs(variant_data.combos) do
		local set = plot:newDataSet(dataSet)
		set.label = perk
		set.data = chart.generateXYFromFunc(perk_fn, 0, 100, 1)
	end
	return plot
end

return p