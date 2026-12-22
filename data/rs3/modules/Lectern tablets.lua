local _plinkt = require( "Module:Plink" )._plinkt
local pt = require( "Module:Paramtest" )
require( "Module:Mw.html extension" )
local p = {}

local data = {
	{ 'Imperial district teleport', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Merchant district teleport', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Port district teleport', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Worker district teleport', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Sophanem Slayer Dungeon teleport', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Menaphos shifting tombs teleport', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Varrock teleport (item)', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Wendlewick teleport (item)', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Lumbridge teleport (item)', oak=false, eagle=true, teakeagle=true, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Falador teleport (item)', oak=false, eagle=true, teakeagle=true, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Camelot teleport (item)', oak=false, eagle=false, teakeagle=true, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Ardougne teleport (item)', oak=false, eagle=false, teakeagle=true, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Watchtower teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Teleport to house', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'God wars teleport', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Mazcab teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'North-western anachronia teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Eastern anachronia teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Northern lost grove teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'The Heart teleport', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Paddewwa teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Senntisten teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Kharyrll teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Lassar teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Dareeyak teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Carrallangar teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Annakarl teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Ghorrock teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Bones to bananas (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Bones to peaches (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=false, teakdemon=false, mahogdemon=true },
	{ 'Lvl-1 enchant (item)', oak=true, eagle=true, teakeagle=true, mahogeagle=true, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Lvl-2 enchant (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=true, teakdemon=true, mahogdemon=true },
	{ 'Lvl-3 enchant (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=false, teakdemon=true, mahogdemon=true },
	{ 'Lvl-4 enchant (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=false, teakdemon=true, mahogdemon=true },
	{ 'Lvl-5 enchant (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=false, teakdemon=false, mahogdemon=true },
	{ 'Lvl-6 enchant (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=false, demon=false, teakdemon=false, mahogdemon=true },
	{ 'Moonclan teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Ourania teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'South falador teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Waterbirth teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Barbarian teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'North ardougne teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Western kharazi jungle teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Mountain camp teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Khazard teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Fishing guild teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Catherby teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Ice plateau teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
	{ 'Trollheim farm teleport (item)', oak=false, eagle=false, teakeagle=false, mahogeagle=true, demon=false, teakdemon=false, mahogdemon=false },
}


local function plinkt( item )
	return _plinkt( item, { txt = item:gsub( " %(item%)", "" ), border = "no" } )
end

local function okay( bool )
	return bool and '[[File:Yes check.svg|20px|link=]]' or ''
end

function p.main( frame )
	return p._main( frame:getParent().args )
end

function p._main( args )
	local types = { 'oak', 'eagle', 'demon', 'teakeagle', 'teakdemon', 'mahogeagle', 'mahogdemon' }
	local lectern = pt.default_to( args[1], "all" ):lower()
	if not ( lectern == "all" or data[1][lectern] ) then
		error( "Invalid lectern input, please use one of: all, " .. table.concat( types, ", " ) )
	end
	
	local t = mw.html.create( "table" )
		:addClass( "wikitable sticky-header text-align-center align-left-2" )
		:tr()
			:th{ "Tablet", attr = { colspan = "2" } }
			:th( "Oak" )
			:th( "Eagle" )
			:th( "Demon" )
			:th( "Teak<br>eagle" )
			:th( "Teak<br>demon" )
			:th( "Mahogany<br>eagle" )
			:th( "Mahogany<br>demon" )
	
	for _, entry in ipairs( data ) do
		if lectern == "all" or entry[lectern] then
			local r = t:tr()
			r:node( plinkt( entry[1] ) )
			
			for _, lect in ipairs( types ) do
				r:td( okay( entry[lect] ) )
			end
		end
	end
	
	return t:allDone()
end


return p