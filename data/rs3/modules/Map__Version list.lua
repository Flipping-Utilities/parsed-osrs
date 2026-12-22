-- <nowiki>
local versions = require( "Module:Map/versions/data" )
local opairs = require( "Module:TableTools" ).opairs
require( "Module:Mw.html extension")
local p = {}

function p.main()
	local ret = mw.html.create( "table" )
		:addClass( "wikitable" )
		:tr()
			:th( "Version" )
			:th( "Notes" )
			:th( "Aliases" )

	for ver, data in opairs( versions ) do
		ret:tr()
			:td( ver )
			:IF( data.notes and #data.notes > 0 ):td( data.notes ):ELSE():na():END()
			:IF( data.alias and #data.alias > 0 )
				:td( data.alias and ( "<code>" .. table.concat( data.alias, "</code>, <code>" ) .. "</code>" ) )
			:ELSE()
				:na()
			:END()
	end

	return ret:allDone()
end

return p