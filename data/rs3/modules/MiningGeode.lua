local p = {}

local gemw = require( "Module:ExchangeLite" ).price
local coins = require( "Module:Coins" )._amount
require( "Module:Mw.html extension" )

local lang = mw.language.getContentLanguage()
local commas = function( n ) return lang:formatNum( n ) end

local geodes = {
	sedimentary = {
		{ "Spirit shards",		prob = 100/200 },
		{ "Uncut opal",			prob =  40/200 },
		{ "Uncut jade",			prob =  25/200 },
		{ "Uncut red topaz",	prob =  15/200 },
		{ "Uncut sapphire",		prob =  10/200 },
		{ "Uncut emerald",		prob =   5/200 },
		{ "Uncut ruby",			prob =   3/200 },
		{ "Uncut diamond",		prob =   2/200 },
	},
	igneous = {
		{ "Spirit shards",		prob = 50/100 },
		{ "Uncut opal",			prob =  5/100 },
		{ "Uncut jade",			prob =  6/100 },
		{ "Uncut red topaz",	prob =  7/100 },
		{ "Uncut sapphire",		prob =  8/100 },
		{ "Uncut emerald",		prob =  9/100 },
		{ "Uncut ruby",			prob =  8/100 },
		{ "Uncut diamond",		prob =  5/100 },
		{ "Uncut dragonstone",	prob =  2/100 },
	},
	metamorphic = {
		{ "Uncut onyx",						number = 1 },
		{ "Onyx dust",						low = 5, high = 15 },
		{ "Crystal triskelion fragment",	image = "Crystal triskelion fragment 1", number = 1 },
		{ "Dragon equipment", 				image = "Dragon full helm", number = 1 },
		{ "Concentrated alloy bar",			low = 1, high = 10 },
		{ "Enriched alloy bar",				number = 1 },
		{ "Sealed clue scroll (elite)",		number = 1 },
		{ "Starved ancient effigy",			number = 1 },
		{ "Corrupted ore",					low = 100, high = 300 },
		{ "First Age coin",					number = 1, alchvalue = 1000000 },
		{ "Hydrix bolt tips",				low = 25, high = 50 },
		{ "Banite stone spirit",			low = 25, high = 75 },
		{ "Dark animica stone spirit",		low = 10, high = 30 },
		{ "Light animica stone spirit",		low = 10, high = 30 },
		{ "Primal stone spirit",			low = 10, high = 30 },
	}
}

function p.geode( frame )
	local ref_args = { group = "G" }
	local refs = {}
	local function ref( key )
		local function _ref( text ) return frame:extensionTag{ name = "ref", content = text, args = ref_args } end
		
		if key == "novalue" then
			refs[key] = refs[key] or _ref( "This item cannot be traded on the [[Grand Exchange]] or [[High Level Alchemy|alchemised]] and has no applicable value to display." )
		elseif key == "alchvalue" then
			refs[key] = refs[key] or _ref( "This is the [[High Level Alchemy]] value; this item cannot be traded on the [[Grand Exchange]]." )
		elseif key == "avgcalc" then
			refs[key] = refs[key] or _ref( "Average value is calculated based on an equal 6.25% chance for each reward; rewards that have a range of quantities use the average of the lowest and highest possible value for that reward." )
		end
		
		return refs[key]
	end
	
	-- Initialise misc. variables
	local geodetype = string.lower( frame:getParent().args[1] or '' )
	local geodedata = geodes[geodetype] or error( 'Unrecognized geode type. Use: "sedimentary", "igneous", or "metamorphic".' )
	local t = mw.html.create( "table" ):addClass( "wikitable sortable" )
	local average = 0

	-- Create table headers
	if geodetype == "metamorphic" then
		t:tr()
			:th( "Item" )
			:th( "Quantity" )
			:th( "Value" )
	else
		--Sed/Ign
		t:tr()
			:th( "Item" )
			:th( "Chance" )
			:th( "GE price" )
	end
	
	-- Fill table rewards
	for index, i in ipairs( geodedata ) do
		local geprice = gemw( i[1] )
		local price
		local priceSort
		local prob = i.prob or 1 / #geodedata
		local msg = ""

		if i[1] == "Dragon equipment" then
			-- This drops line can be multiple things; select one from array below
			local dragonequip = {
				-- Includes dragon equipment specced by Mod Breezy on Discord 22-Jan-19
				gemw( "Dragon battleaxe" ),
				gemw( "Off-hand dragon battleaxe" ),
				gemw( "Dragon claw" ),
				gemw( "Off-hand dragon claw" ),
				gemw( "Dragon longsword" ),
				gemw( "Off-hand dragon longsword" ),
				gemw( "Dragon mace" ),
				gemw( "Off-hand dragon mace" ),
				gemw( "Dragon scimitar" ),
				gemw( "Off-hand dragon scimitar" ),
				gemw( "Dragon warhammer" ),
				gemw( "Off-hand dragon warhammer" ),
				gemw( "Dragon hasta" ),
				gemw( "Dragon 2h sword" ),
				gemw( "Dragon halberd" ),
				gemw( "Dragon spear" ),
				gemw( "Dragon full helm" ),
				gemw( "Dragon helm" ),
				gemw( "Dragon chainbody" ),
				gemw( "Dragon kiteshield" ),
				gemw( "Dragon sq shield" ),
				gemw( "Dragon platelegs" ),
				gemw( "Dragon plateskirt" ),
				gemw( "Dragon boots" ),
			}
			
			local minprice = math.min( unpack( dragonequip ) )		
			local maxprice = math.max( unpack( dragonequip ) )
			price = coins( minprice ) .. "–" .. coins( maxprice )
			priceSort = minprice
			average = average + ( minprice + maxprice ) / 2 * prob
		elseif geprice then
			if i.low and i.high then
				-- Shows range of prices from min to max qty
				local minprice = geprice * i.low
				local maxprice = geprice * i.high
				price = coins( minprice ) .. "–" .. coins( maxprice )
				priceSort = minprice
				average = average  + ( minprice + maxprice ) / 2 * prob
			else
				-- Shows single quantity GE
				price = coins( geprice * ( i.number or 1 ) )
				priceSort = geprice * ( i.number or 1 )
				average = average + geprice * ( i.number or 1 ) * prob
			end
		else
			if i.alchvalue then
				-- Display a High Alch value
				msg = ref( "alchvalue" )
				price = "[[File:High Level Alchemy icon.png|link=|frameless|30px]] " .. commas( i.alchvalue )
				priceSort = i.alchvalue
				average = average + i.alchvalue * prob
			else
				-- No price data at all
				msg = ref( "novalue" )
				priceSort = 0
			end
		end

		-- Build table row
		t:tr()
			:td( string.format( "[[File:%s.png|link=%s]] [[%s]]", i.image or i[1], i[1], i[1] ) )
			:td()
				:IF( geodetype == "metamorphic" )
					-- Quantity column
					:wikitext( ( i.low and i.high and i.low .. "–" .. i.high ) or i.number )
				:ELSE()
					-- Chance column
					:wikitext( i.prob and i.prob * 100 .. "%" )
				:END()
			:td{ ( price or "''Not sold''" ) .. msg, attr = { ["data-sort-value"] = priceSort } }
	end
	
	-- Append average value row
	t:tr()
		:th{ attr = { colspan = "2" } }
			:wikitext( "Average value:" .. ( geodetype == "metamorphic" and ref( "avgcalc" ) or "" ) )
		:th( coins( math.floor( average ) ) )
	
	return tostring( t:allDone() ) .. ( next( refs ) and frame:extensionTag{ name = "references", args = ref_args } or "" )
end

return p