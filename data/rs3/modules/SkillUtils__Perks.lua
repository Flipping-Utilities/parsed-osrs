local p = {}

local fish_gain = {}
p.fish_gain = fish_gain
fish_gain.ylabel = "Percent gain"
fish_gain.title = "Fishing resource gain"
fish_gain.combos = { 
	["Naturalist 5"] = function (x) 
		return (37.5 * (1/3) * x * ((0.1/60) + (math.ceil(x * 1.1) - x)/(60 * x)))/100
	end,
	["Naturalist 5 Fortune 2"] = function (x)
		return (37.5 * (1/3) * x * ((0.1/60) + (math.ceil(x * 1.1) - x)/(60 * x)) + 0.010)/100
	end,
	["Naturalist 3 Fortune 3"] = function (x)
		return (37.5 * (1/5) * x * ((0.1/60) + (math.ceil(x * 1.1) - x)/(60 * x)) + 0.015)/100
	end,
	["Fortune 3"] = function (x)
		return 0.015
	end
}

local log_gain = {}
p.log_gain = log_gain
log_gain.ylabel = "Percent gain"
log_gain.title = "Log resource gain"
log_gain.combos = {
	["Naturalist 5"] = function (x)
		return (37.5 * (1/5) * x * ((0.1/60) + (math.ceil(x * 1.1) - x)/(60 * x)))/100
	end,
	["Naturalist 5 Fortune 2"] = function (x)
		return (37.5 * (1/5) * x * ((1/60) + (0.1/60) + (math.ceil(x * 1.1) - x)/(60 * x)) + 0.010)/100
	end,
	["Naturalist 3 Fortune 3"] = function (x)
		return (37.5 * (3/25) * x * ((1/60) + (0.1/60) + (math.ceil(x * 1.1) - x)/(60 * x)) + 0.015)/100
	end,
	["Fortune 3"] = function (x)
		return 0.015
	end
}

local fish_xp_gain = {}
p.fish_xp_gain = fish_xp_gain
fish_xp_gain.ylabel = "Percent gain"
fish_xp_gain.title = "Fishing XP gain"
fish_xp_gain.combos = {
	["Naturalist 5"] = function (x)
		return (37.5 * (1/3) * x * ((0.05/60) + (math.ceil(x * 1.1) - x)/(60 * x)))/100
	end,
	["Naturalist 3"] = function (x)
		return (37.5 * (1/5) * x * ((0.05/60) + (math.ceil(x * 1.1) - x)/(60 * x)))/100
	end,
	["Wise 2"] = function (x)
		return 0.02
	end
}

local wc_xp_gain = {}
p.wc_xp_gain = wc_xp_gain
wc_xp_gain.ylabel = "Percent gain"
wc_xp_gain.title = "Woodcutting XP gain"
wc_xp_gain.combos = {
	["Naturalist 5"] = function (x)
		return (37.5 * (1/5) * x * ((0.05/60) + (math.ceil(x * 1.1) - x)/(60 * x)))/100
	end,
	["Naturalist 3"] = function (x)
		return (37.5 * (3/25) * x * ((0.05/60) + (math.ceil(x * 1.1) - x)/(60 * x)))/100
	end,
	["Wise 2"] = function (x)
		return 0.02
	end
}

return p