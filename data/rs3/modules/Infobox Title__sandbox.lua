local onmain = require( "Module:Mainonly" ).on_main
local infobox = require( "Module:Infobox" )
local editbutton = require('Module:Edit button')
local edit = editbutton("'''?''' (edit)")
local p = {}

local COL_L = 6
local COL_R = 14
local COL_BOTH = COL_L + COL_R

function p.main( frame )
	local args = frame:getParent().args
	local ret = infobox.new( args )

	ret:defineParams{
		{ name = "version", func = "has_content" },
		{ name = "name", func = "name" },
		{ name = "release", func = "release" },
		{ name = "release_disp", func = { name = releasedisp, params = { "release" } } },
		{ name = "release_bucket", func = { name = releasebucket, params = { "release" }, flag = "p" } },
		{ name = "removal", func = "removal" },
		{ name = "update", func = "update" },
		{ name = "members", func = "has_content" },
		{ name = "title", func = "has_content" },
		{ name = "title_disp", func = { name = titledisp, params = { "title" } } },
		{ name = "male", func = "has_content" },
		{ name = "female", func = "has_content" },
		{ name = "position", func = "has_content" },
		{ name = "notes", func = "has_content" },
		{ name = "source", func = "has_content" },
		{ name = "source_disp", func = { name = sourcearg, params = { "source", "notes" } } },
		{ name = "category", func = catarg },
		{ name = "category_disp", func = { name = catdisp, params = { "category" } } },
		{ name = "hint", func = "has_content" },
		{ name = "hint_disp", func = { name = hintdisp, params = { "hint" } } },
		{ name = "hidden", func = "has_content" },
		{ name = "hidden_disp", func = { name = hiddendisp, params = { "hidden" } } },
		-- advanced data
		{ name = "id", func = { name = iddisp,  params = { "id" } } },
		{ name = "id_bucket", func = { name = idbucket, params = { "id" } } },
		{ name = "is_defver", func = { name = defverbucket, params = { "version", "defver", ret.rargs }, flag = { "p", "p", "r" } } },
		{ name = "chisel_links", func = { name = make_chisel_links, params = { "id_bucket" } } },
		{ name = "json_bucket", func = { 
			name = json_bucket, 
			params = { "name", "title", "male", "female", "members", "position", "source", "notes", "category", "hidden", "version", "id", "release" },
			flag = {'p', 'p', 'p', 'p', 'p', 'p', 'p', 'p', 'p', 'p', 'p', 'p', 'p'} 
			} 
		},
	}
	
	ret:useBucket('infobox_title', {
		id_bucket = "struct_id",
		is_defver = "is_default_version",
		members = "is_members_only",
		json_bucket = 'json'
	})
	ret:useBucket('struct_id', {
		id_bucket = 'id'
	})

	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement( true )
	ret:defineLinks()
	ret:defineName( "Infobox Title" )
	ret:addClass( "infobox-title" )
	ret:addButtonsCaption()
	
	-- output
	ret:addRow{
		{ tag = "argh", content = "name", class="infobox-header", colspan = COL_BOTH }
	}
	:pad( COL_BOTH )

	if ret:paramDefined( "male" ) or ret:paramDefined( "female" ) then
		ret:addRow{
			{ tag = "th", content = "Masculine", colspan = COL_L },
			{ tag = "argd", content = "male", colspan = COL_R }
		}
		:addRow{
			{ tag = "th", content = "Feminine", colspan = COL_L },
			{ tag = "argd", content = "female", colspan = COL_R }
		}
	else
		ret:addRow{
			{ tag = "th", content = "Title", colspan = COL_L },
			{ tag = "argd", content = "title_disp", colspan = COL_R }
		}
	end
	
	ret:addRow{
		{ tag = "th", content = "Release", colspan = COL_L },
		{ tag = "argd", content = "release_disp", colspan = COL_R }
	}
	
	if ret:paramDefined( "removal" ) then
		ret:addRow{
			{ tag = "th", content = "Removal", colspan = COL_L },
			{ tag = "argd", content = "removal", colspan = COL_R }
		}
	end
	
	ret:addRow{
		{ tag = "th", content = "Members", colspan = COL_L },
		{ tag = "argd", content = "members", colspan = COL_R }
	}
	
	ret:addRow{
		{ tag = "th", content = "Position", colspan = COL_L },
		{ tag = "argd", content = "position", colspan = COL_R }
	}
	
	ret:addRow{
		{ tag = "th", content = "Source", colspan = COL_L },
		{ tag = "argd", content = "source_disp", colspan = COL_R }
	}
	
	ret:addRow{
		{ tag = "th", content = "Category", colspan = COL_L },
		{ tag = "argd", content = "category_disp", colspan = COL_R }
	}
	
	if ret:paramGrep( "hint", function(p) return infobox.isDefined(p) and p:lower() ~= "no" and p:lower() ~= "none" end ) then
		ret:addRow{
			{ tag = "th", content = "Unlock hint", colspan = COL_L },
			{ tag = "argd", content = "hint_disp", colspan = COL_R }
		}
	end
	
	if ret:paramDefined( "hidden_disp", "all" ) then
		ret:addRow{
			{ tag = "th", content = "Visibility", colspan = COL_L },
			{ tag = "argd", content = "hidden_disp", colspan = COL_R }
		}
	end
	
	ret
		:pad(COL_BOTH, "advanced-data")
		:addRow{
			{ tag = "th", content = "Advanced data", class = "infobox-subheader", colspan = COL_BOTH },
			meta = { addClass = "advanced-data" }
		}
		:pad(COL_BOTH, "advanced-data")
		:addRow{
			{ tag = "th", content = "Struct ID", colspan = COL_L },
			{ tag = "argd", content = "id", colspan = COL_R },
			meta = { addClass = "advanced-data" }
		}
		:addRow{
			{ tag = "th", content = "Links", colspan = COL_L },
			{ tag = "argd", content = "chisel_links", colspan = COL_R },
			meta = { addClass = "advanced-data" }
		}
		:pad(COL_BOTH, "advanced-data")
	-- end output

	ret:finish()
	if onmain() then
		local a1 = ret:param( "all" )
		local a2 = ret:categoryData()
		ret:wikitext( addcategories( a1, a2 ) )
	end

	return ret:tostring()
end

function catarg( cat )
	if infobox.isDefined( cat ) then
		local catlower = string.lower( cat or "" )
		if catlower == "unknown" then
			return nil
		elseif catlower == "titles not on interface" then
			return "Titles not on interface"
		elseif #cat > 0 then
			return cat
		end
	end
	
	return nil
end

-- give me ̶l̶i̶b̶e̶r̶t̶y defined values or give me ̶d̶e̶a̶t̶h nil
function dn( val )
	return infobox.isDefined( val ) and val or nil
end

function catdisp( cat )
	if infobox.isDefined( cat ) then
		if cat ~= "Titles not on interface" then
			return string.format( "[[Titles/%s|%s]]", cat, cat )
		elseif #cat > 0 then
			return cat
		end
	end
	
	return nil
end

function hiddendisp( hidden )
	hidden = string.lower( hidden or "" )
	if hidden == "yes" then
		return "Hidden until unlocked"
	elseif hidden == "event" then
		return "Hidden outside of a related event if not unlocked"
	elseif hidden == "no" or hidden == "none" then
		return "Always visible"
	end
	
	return nil
end

function hintdisp( hint )
	if infobox.isDefined( hint ) then
		local hintlower = hint:lower()
		if hintlower == "no" or hintlower == "none" then
			return "''None''"
		end
		
		return hint
	end
	
	return nil
end

function iddisp( id )
	if infobox.isDefined(id) then
		local idlower = id:lower()
		if idlower ~= 'no' and idlower ~= 'none' then
			local r = string.gsub(id, ', *', ', ')
			return r
		elseif idlower == 'no' then
			return 'None'
		end
	end
	return nil
end

function idbucket( id )
	if infobox.isDefined(id) then
		local idlower = id:lower()
		if idlower ~= 'no' and idlower ~= 'none' then
			local r = string.gsub(id, ', *', infobox.splitpoint)
			return r
		end
	end
	return nil
end

function defverbucket( version, defver, rargs )
	if rargs.version.switches then
		local idx = infobox.isDefined( defver ) and tonumber( defver ) or 1
		return version == rargs.version.switches[idx]
	end
	
	return true
end

function releasedisp(arg)
	if string.lower(arg or "") == "no" then
		return "''Not released in-game''"
	end
	if arg == "" then
		return edit	
	end
	return arg
end

function releasebucket( arg )
	if infobox.isDefined( arg ) then
		return arg:gsub("[[%]]", "")
	end
	return nil
end

function json_bucket( name, title, male, female, members, position, source, notes, category, hidden, version, id, release )
	local jsonObject = {
		name = name,
		title = title,
		male = male,
		female = female,
		members = members,
		position = position,
		source = source,
		notes = notes,
		category = category,
		hidden = hidden,
		version = version,
		id = id,
		release = release
	}
	local good, json = pcall(mw.text.jsonEncode, jsonObject)
	if good then
		return json
	end
	return "Error saving json"
end

function sourcearg( source, notes )
	if infobox.isDefined( source ) then
		if infobox.isDefined( notes ) and #notes > 0 then
			return string.format( "%s<br>(%s)", source, notes )
		else
			return source
		end
	end
	return nil
end

function titledisp( title )
	-- {{TitleAnchor}} wraps titles in a <span> that disables wrapping
	-- undo that so that long titles don't overflow the infobox
	if infobox.isDefined( title ) then
		return title:gsub( "white%-space:nowrap;", "" )
	end
	return title
end

function make_chisel_links( id )
	if infobox.isDefined( id ) then
		local links = {}
		for _, id_val in ipairs( mw.text.split( id, infobox.splitpoint ) ) do
			table.insert( links, string.format( "[https://chisel.weirdgloop.org/structs_rs3/index.html?type=structs&id=%d Struct%d]", id_val, id_val ) )
		end
		
		return table.concat( links, ", " )
	end
	return id
end

function addcategories( args, catargs )
	local ret = { "Titles" }
	local cat_map = {
		-- Added if the parameter has content
		defined = {
		},
		-- Added if the parameter has no content
		notdefined = {
			update = "Needs update added",
			members = "Needs members status",
			category = "Titles without category",
			id = "Titles without ID",
		},
	}
	
	-- defined
	for param, cat in pairs( cat_map.defined ) do
		if catargs[param] and catargs[param].one_defined then
			table.insert( ret, cat )
		end
	end
	
	-- notdefined
	for param, cat in pairs( cat_map.notdefined ) do
		if catargs[param] and not catargs[param].all_defined then
			table.insert( ret, cat )
		end
	end
	
	-- category: use title's category as category name
	if args.category.switches then
		for _, titlecat in ipairs( args.category.switches ) do
			titlecat = dn( titlecat ) or dn( args.category.d )
			if titlecat then
				table.insert( ret, titlecat )
			end
		end
	else
		if dn( args.category.d ) and args.category.d:lower() ~= "none" then
			table.insert( ret, args.category.d )
		end
	end

	return "[[Category:" .. table.concat( ret, "]][[Category:" ) .. "]]"
end

return p