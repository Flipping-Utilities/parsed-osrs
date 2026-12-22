local htmlext = require( "Module:Mw.html extension" )
local round = require( "Module:Round" ).round
local scp = require( "Module:Skill clickpic" )._main
local Array = require( "Module:Array" )
local p = {}

-- :plinkt() func to generate two table cells in mw.html objects
htmlext.addFunction( function( self, output )
	self
		:td{ "[[File:".. (output.image_raw or output.image or "??") .. "]]", class = "plinkt-image no-border" }
		:td{ string.format( "[[%s|%s]]",
			output.name_raw or output.name or "??",
			output.name or output.name_raw or "??"
		), class = "plinkt-link no-border" }
	return self
end, "plinkt" )

-- :tdOrNA() func to generate a table cell if the text is not nil or empty, :na() otherwise
htmlext.addFunction( function( self, settings )
	local txt = settings and ( type( settings ) ~= "table" and settings or settings[1] or settings["wikitext"] )
	if ( type( txt ) == "string" and #txt > 0 ) or txt ~= nil then
		self:td( settings )
	else
		self:na()
	end
	return self
end, "tdOrNA" )

local function getCookingData( skills )
	if skills and type( skills ) == "table" then
		for _, skill in ipairs( skills ) do
			if skill.name == "Cooking" then
				return skill
			end
		end
	end

	return {}
end

local function hasNote( txt, noteRef )
	if txt then
		local txtstripped = txt:gsub( "%c?'\"`UNIQ%-[%w-]-%-QINU`\"'%c?", "")
		if txtstripped ~= txt then
			if not noteRef[1] then
				noteRef[1] = mw.getCurrentFrame():extensionTag{
					name = "ref",
					content = "There is further information available in the item's article.",
					args = { group = "N" },
				}
			end

			txtstripped = txtstripped .. noteRef[1]
		end


		return txtstripped
	end

	return txt
end

--TODO: Previous table (inconsistently) stripped some prefixes ("Cooked", "Unfinished") and suffixes ("meat", ?) of item names.
--      Have not yet implemented that... should it be? Initial thought is no; could impede Ctrl+F'ing and/or just look weird
--TODO: Previous table had (some?) quest req notations.
--      Should those be added? This isn't meant to be a general cooking guide, doesn't seem necessary.
--TODO: No-burn level notes (references) aren't carried over here (technical limitation - they're just strip markers in Bucket)
--      Took the lazy way out and just detected and replaced them with a generic "see its article" note.
--      Should this be changed? Easiest would probably be to invent new "|<burn_param_name>note = Lorem ipsum.." params and store the text separately
function p.main( frame )
	local ret = mw.html.create()
	local tbl = ret:tag( "table" )
		:addClass( "wikitable sticky-header sortable text-align-right align-left-1 align-left-2" )

	-- table headers
	tbl
		:tr()
			:th{ "Raw food item", attr = { colspan = 2, rowspan = 2 } }
			:th{ "Food item", attr = { colspan = 2, rowspan = 2 } }
			:th{ scp( "Cooking" ) .. " level", attr = { rowspan = 2 } }
			:th{ "No-burn Cooking levels", attr = { colspan = 5 } }
			:th{ scp( "Cooking" ) .. " XP", attr = { rowspan = 2 } }
		:tr()
			:th( "[[Range]]")
			:th( "[[Fire]]" )
			:th( "[[Cooking range (Lumbridge Castle)|Cook-o-<br>matic 25]]" )
			:th( "[[Cooking gauntlets|Gauntlets<br>(range)]]")
			:th( "[[Cooking gauntlets|Gauntlets<br>(fire)]]")

	local query = bucket('recipe')
		.where('Category:Food with conditional burn immunity')
		.select('production_json')
		.run()
	local data = Array.map(query, function (line) return mw.text.jsonDecode(line['production_json']) end)
	mw.logObject(data)
	local noteRef = {}
	local prev_item = ""
	for _, food in ipairs( data ) do
		local cookData = getCookingData( food.skills )
		-- skip recipes that don't involve cooking, and only process the first cooking recipe for a given item
		if cookData.name == "Cooking" then--and food.output.name_raw ~= prev_item then
			--prev_item = food.output.name_raw
			tbl:tr()
				:plinkt( food.materials and food.materials[1] or {} )
				:plinkt( food.outputs[1] or {} )
				:tdOrNA( cookData.level )
				:tdOrNA( hasNote( food.noburnlevel, noteRef ) )
				:tdOrNA( hasNote( food.fireburn or food.noburnlevel, noteRef ) )
				:tdOrNA( hasNote( food.cookmatic, noteRef ) )
				:tdOrNA( hasNote( food.gauntlets, noteRef ) )
				:tdOrNA( hasNote( food.firegaunt or food.gauntlets, noteRef ) )
				:tdOrNA( round( cookData.experience, 1, true ) )
		end
	end

	if #noteRef > 0 then
		ret:node( frame:extensionTag{ name = "references", args = { group = "N" } } )
	end
	return ret:allDone()
end

return p