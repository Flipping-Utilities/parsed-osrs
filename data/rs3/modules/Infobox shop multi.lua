local p = {}

local switchfo = require('Module:Switchfobox multi')

local infobox_params = {
	'name',
	'image',
	'imageext',
	'imageint',
	'release',
	'update',
	'removal',
	'removalupdate',
	'members',
	'icon',
	'location',
	'owner',
	'special',
	'map',
	'intmap'
}

function p.main(frame)
	local args = frame:getParent().args

	return switchfo.make_boxes( args, infobox_params, 'Infobox Shop' )
end


return p