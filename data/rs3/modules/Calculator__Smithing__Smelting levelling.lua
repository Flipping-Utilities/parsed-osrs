local coins = require( "Module:Currency" )._coins
local metals = mw.loadData( "Module:MS Data" ).metals
local plink = require( "Module:Plink" )._plink
local round = require( "Module:Round" ).round
local levelToLevel = require( "Module:Experience" )._level_to_level
require( "Module:Mw.html extension" )
local p = {}

local function minsToDuration( mins )
	if mins < 60 then
		return string.format( "%d minutes", mins )
	elseif mins < ( 60 * 10 ) then
		return round( mins / 60, 1 ) .. " hours"
	else
		return round( mins / 60, 0 ) .. " hours"
	end
end

function p.main( frame )
	local data = {}
	local maxlvl = 110

	-- collect data for desired metals
	for _, metal in ipairs( metals ) do
		if not metal.smelting_only then
			table.insert( data, {
				name = metal.metal .. " bar",
				lvl = metal.level,
				xp = metal.smelt,
				ores = metal.ores or error( "Module:MS Data missing ore information for " .. metal.metal ),
				smelt_rate_level = metal.smelt_rate_level or error( "Module:MS Data missing smelt rate information for " .. metal.metal ),
				double_smelt = metal.double_smelt,
				price = metal.price,
			} )
		end
	end
	
	-- build table header
	local tbl = mw.html.create( "table" )
		:addClass( "wikitable text-align-right align-left-1" )
		:tr()
			:th( "Product" )
			:th( "Levels" )
			:th( "Bars needed" )
			:th( "Time needed" )
			:th( "Profit" )
	
	-- build table rows
	local ttlMins = 0
	local ttlProfit = 0
	for i, metal in ipairs( data ) do
		local lvlStart = metal.lvl
		local lvlEnd = i < #data and data[i + 1].lvl or maxlvl
		
		-- calculate number of bars and smelting ticks needed, accounting for increases at given levels
		local numBars = math.ceil( levelToLevel( lvlStart, lvlEnd ) / metal.xp )
		local numTicks =
			math.ceil( levelToLevel( lvlStart, metal.smelt_rate_level[1] ) / metal.xp ) * 5 +
			math.ceil( levelToLevel( metal.smelt_rate_level[1], metal.smelt_rate_level[2] ) / metal.xp ) * 4 +
			math.ceil( levelToLevel( metal.smelt_rate_level[2], lvlEnd ) / metal.xp ) * 3
		local mins = numTicks * 0.6 / 60
		
		-- calculate profit
		local numExtraBars = math.floor( math.ceil( levelToLevel( metal.double_smelt, lvlEnd ) / metal.xp ) * 0.1 )
		local oreCost = 0
		for _, ore in ipairs( metal.ores ) do oreCost = oreCost + ( ore.ge * ore.count ) end
		local barQty = metal.name == "Primal bar" and 5 or 1 -- this isn't captured in MSData :(
		local profit = metal.price * barQty * ( numBars + numExtraBars ) - ( oreCost * numBars )

		-- output table row
		tbl
			:tr()
				:td( plink( metal.name ) .. (barQty > 1 and ( " x " .. barQty ) or "" ) )
				:td( string.format( "%d–%d", lvlStart, lvlEnd ) )
				:td( round( numBars, 0, true ) )
				:td( minsToDuration( mins ) )
				:td( coins( profit ) )

		ttlMins = ttlMins + mins
		ttlProfit = ttlProfit + profit
	end

	tbl
		:tr()
			:th{ "Total:", attr = { colspan = "3" } }
			:td{ minsToDuration( ttlMins ), css = { ["text-align"] = "right" } }
			:td{ coins( ttlProfit ), css = { ["text-align"] = "right" } }

	return tbl:allDone()
end

return p