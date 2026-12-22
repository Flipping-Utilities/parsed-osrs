require("strict")
local recipeBox = require( "Module:Infobox Recipe" ).main
local switchfo = require( "Module:Switch infobox" )._main
local lang = mw.language.getContentLanguage()
local p = {}

-- order and contents taken from struct 14982
local FEATHERS = {
	"Feather",
	"Yellow feather",
	"Red feather",
	"Blue feather",
	"Stripy feather",
	"Orange feather",
	"Wimpy feather",
}

local function fakeFrame( frame, args )
	-- create fake frame object to pass to recipeBox
	-- easier to do this in order to take advantage of its main()'s pre-processing of args
	function frame.getParent()
		frame.args = args
		return frame
	end
	return frame
end

local function createRecipes( frame, args, mats, members, useFullSwitchNames, namesOutTbl, recipeOutTbl )
	-- passthru our args to Infobox Recipe's
	-- if any Infobox Recipe param isn't working, it likely needs to be added here
	local recipeArgs = {
		members = members,
		ticks = args.ticks,
		ticks2 = args.ticks2,
		ticksnote = args.ticksnote,
		method = args.method,
		output1 = args.output or args.output1,
		output1qty = args.outputqty or args.output1qty,
		output1cost = args.outputcost or args.output1cost,
		tool = args.tool,
		process = args.process,
		facility = args.facility,
		misc1 = args.misc1,
		misc2 = args.misc2,
		misc3 = args.misc3,
		skill1 = "Fletching",
		skill1lvl = args.lvl,
		skill1boostable = args.boostable,
		skill1exp = args.xp,
		quest = args.quest,
		instructions = args.instructions,
	}
	for i = 1, #mats do
		recipeArgs["mat" .. i] = mats[i]
		recipeArgs["mat" .. i .. "qty"] = args["mat" .. i .. "qty"]
		recipeArgs["mat" .. i .. "cost"] = args["mat" .. i .. "cost"]
	end

	for i = 1, #FEATHERS do
		local feather = FEATHERS[i]
		local switchName = feather
		if useFullSwitchNames then
			switchName = string.format( "%s, %s", mats[1], lang:lcfirst( feather ) )
		end
		
		-- these feathers are mems objects, so force the recipe to be mems
		if feather == "Stripy feather" or feather == "Wimpy feather" then
			recipeArgs.members = "Yes"
		else
			recipeArgs.members = members
		end

		recipeArgs["mat" .. ( #mats + 1 )] = feather
		recipeArgs["mat" .. ( #mats + 1 ) .. "qty"] = args["featherqty"] or args["mat1qty"] or args["matqty"] or 1

		table.insert( namesOutTbl, switchName )
		table.insert( recipeOutTbl, recipeBox( fakeFrame( frame, recipeArgs ) ) )
	end
end


function p.main( frame )
	local args = frame:getParent().args
	local mats = {}
	local mat1alt
	local recipes = {}
	local switchNames = {}

	for i = 1, 10 do
		if args["mat" .. i] then
			table.insert( mats, args["mat" .. i] )
			if i == 1 and args["mat1alt"] then
				mat1alt = args["mat1alt"]
			end
		elseif i == 1 and args["mat"] then
			table.insert( mats, args["mat"] )
			if args["matalt"] then
				mat1alt = args["matalt"]
			end
		else
			break
		end
	end

	createRecipes( frame, args, mats, args.members, mat1alt and true or false, switchNames, recipes )
	if mat1alt then
		mats[1] = mat1alt
		createRecipes( frame, args, mats, args.membersalt, true, switchNames, recipes )
	end

	local switchArgs = {}
	for i = 1, #switchNames do
		switchArgs["text" .. i] = switchNames[i]
		switchArgs["item" .. i] = recipes[i]
	end
	return switchfo( switchArgs )
end

-- for docs page
function p.listFeathers()
	local plink = require( "Module:Plink" )._plink
	local list = {}

	for _, feather in ipairs( FEATHERS ) do
		table.insert( list, "* " .. plink( feather ) )
	end

	return table.concat( list, "\n" )
end

return p