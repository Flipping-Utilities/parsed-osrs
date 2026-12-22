local p = {}

local htmlExtension = require('Module:Mw.html extension')
local plinkt = require('Module:Plink')._plinkt
local userError = require("Module:User error")

local unknown = "''Unknown''"

local function na2(self)
	self:tag('td'):attr('data-sort-value', 0):attr('class', 'table-na'):attr("colspan", "2"):wikitext(
	'<small>N/A</small>'):done()
	return self
end
htmlExtension.addFunction(na2, 'na2')

local function check_plant(switchable_plant, arg)
	if switchable_plant[arg] == false then
		switchable_plant[arg] = true
		return arg
	elseif switchable_plant[arg] == true then
		-- may be duplicated
		switchable_plant[arg] = 'duplicated'
		return unknown
	else
		return unknown
	end
end

local function print_plant(row, plant)
	if plant == unknown then
		row:td(unknown):attr("colspan", "2")
	else
		row:node(plinkt(plant))
	end
end

function p.main(frame)
	local args = frame.args

	local switchable_plant = {
		['Fever grass'] = false,
		['Primweed'] = false,
		['Tansymum'] = false,
		['Stinkbloom'] = false,
		['Lavender'] = false,
	}

	local yellow = check_plant(switchable_plant, args.yellow)
	local red = check_plant(switchable_plant, args.red)
	local green = check_plant(switchable_plant, args.green)
	local purple = check_plant(switchable_plant, args.purple)

	local orange, maybe_duplicated
	for plant, v in pairs(switchable_plant) do
		if v == false then
			if orange == nil then
				orange = plant
			else
				-- not the only unknown
				orange = unknown
			end
		end

		if v == 'duplicated' then
			maybe_duplicated = true
		end
	end

	local tbl = mw.html.create('table'):addClass('wikitable')

	tbl:tr()
		:th("Spa pool"):attr("colspan", "2")
		:th("1"):attr("colspan", "2")
		:th("2"):attr("colspan", "2")
		:th("3"):attr("colspan", "2")
		:th("4"):attr("colspan", "2")

	-- Thermal bath
	-- a pile of long brown and yellow egg-shaped stones
	local row = tbl:tr()
		:node(plinkt("Thermal bath", { size = "30" }))
		:node(plinkt("Eucalyptus logs"))
	print_plant(row, yellow)
	row
		:na2()
		:na2()

	-- Mud bath
	-- a pile of long brown, red sphere and yellow egg-shaped stones
	row = tbl:tr()
		:node(plinkt("Mud bath", { size = "30" }))
		:node(plinkt("Eucalyptus logs"))
	print_plant(row, red)
	print_plant(row, yellow)
	row
		:na2()

	-- Salt-water spring
	-- a pile of long brown, red sphere and green gumdrop stones
	row = tbl:tr()
		:node(plinkt("Salt-water spring", { size = "30" }))
		:node(plinkt("Eucalyptus logs"))
	print_plant(row, red)
	print_plant(row, green)
	row
		:na2()

	-- Sulphur spring
	-- a pile of long brown, purple tall and green gumdrop stones
	row = tbl:tr()
		:node(plinkt("Sulphur spring", { size = "30" }))
		:node(plinkt("Eucalyptus logs"))
	print_plant(row, purple)
	print_plant(row, green)
	row
		:na2()

	-- Bandos pool
	-- a pile of long brown, red sphere, purple tall and orange squarish stones
	row = tbl:tr()
		:node(plinkt("Bandos pool", { size = "30" }))
		:node(plinkt("Eucalyptus logs"))
	print_plant(row, red)
	print_plant(row, purple)
	print_plant(row, orange)

	if maybe_duplicated then
		return userError("Duplicate plants are found. Please check the input.") .. tostring(tbl)
	else
		return tbl:allDone()
	end
end

return p