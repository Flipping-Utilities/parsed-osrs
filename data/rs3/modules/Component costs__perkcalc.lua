local matnames = mw.loadData('Module:Disassemble/mats')
local matcost = require('Module:Component costs')._main

local gizmos = {
	weapon = {
		blade = 10,
		crafted = 5,
		strong = 2
	},
	armour = {
		deflecting = 10,
		crafted = 5,
		protective = 2
	},
	tool = {
		head = 10,
		crafted = 5,
		precise = 2
	},
	['ancient weapon'] = {
		blade = 20,
		historic = 20,
		classic = 2,
		strong = 2
	},
	['ancient armour'] = {
		deflecting = 20,
		historic = 20,
		classic = 2,
		protective = 2
	},
	['ancient tool'] = {
		head = 20,
		historic = 20,
		classic = 2,
		precise = 2
	}
}

local p = {}

local function getMatCost(m)
	local x_good, x = pcall(matcost, m)
	if x_good then
		return x.price or 0
	end
	return 0
end

function p.main(frame)
	local out = mw.html.create('span')
	out:addClass('perkcalc-matcost hidden'):css('display', 'none')
	for _,v in pairs(matnames) do
		out:tag('span')
			:addClass('perkcalc-matcost-mat')
			:attr({
				['data-mat-name'] =  v,
				['data-mat-price'] = getMatCost(v)
			})
	end
	for k,v in pairs(gizmos) do
		local val = 0
		for k2,v2 in pairs(v) do
			val = val + getMatCost(k2) * v2
		end
		out:tag('span')
			:addClass('perkcalc-gizmocost')
			:attr({
				['data-gizmo'] = k,
				['data-gizmo-price'] = val
			})
	end
	return out
end

return p