--------------------------
-- Module for [[Template:Infobox Special Attack]]
------------------------
local p = {}

local infobox = require('Module:Infobox')
local htmllist = require('Module:List wikitext to html').do_list
local paramtest = require('Module:Paramtest')
local cleanimg = require('Module:Clean image').clean

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)
	local categories = {}

	ret:defineParams{
		{ name = 'name', func = 'has_content' },
		{ name = 'weapon', func = { name = weaponarg, params = { 'weapon' }, flag = { 'd' } } },
		{ name = 'style', func = 'has_content' },
		{ name = 'cooldown', func = 'has_content' },
		{ name = 'adrenaline', func = 'has_content' },
		{ name = 'damage', func = listcontent },
		{ name = 'averagedamage', func = 'has_content' },
		{ name = 'description', func = listcontent },
		{ name = 'audio', func = { name = audioarg, params = { 'audio' }, flag = { 'p' } } },
		{ name = 'image', func = { name = imgarg, params = { 'image' }, flag = { 'd' } } }
	}

	ret:setMaxButtons(4)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	ret:defineLinks()
	ret:defineName('Infobox Special Attack')
	ret:addButtonsCaption()

	ret:addRow{
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
	}:pad(20)

	ret:addRow{
		{ tag = 'th', content = 'Weapon', colspan = '9' },
		{ tag = 'argd', content = 'weapon', colspan = '11' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Style', colspan = '9' },
		{ tag = 'argd', content = 'style', colspan = '11' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Cooldown', colspan = '9' },
		{ tag = 'argd', content = 'cooldown', colspan = '11' }
	}

	ret:addRow{
		{ tag = 'th', content = '[[Adrenaline]] cost', title='Special attack energy in Legacy Mode', colspan = '9' },
		{ tag = 'argd', content = 'adrenaline', colspan = '11' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Damage range', colspan = '9' },
		{ tag = 'argd', content = 'damage', colspan = '11' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Avg. total damage', colspan = '9' },
		{ tag = 'argd', content = 'averagedamage', colspan = '11' }
	}:pad(20)

	ret:addRow{
		{ tag = 'th', content = 'Description', class = 'infobox-subheader', colspan = '20' }
	}:pad(20)

	ret:addRow{
		{ tag = 'argd', content = 'description', colspan = '20' }
	}:pad(20)

	if ret:paramDefined('audio') then
		ret:addRow{
			{ tag = 'th', content = 'Sound effect', class = 'infobox-subheader', colspan = '20' }
		}
		ret:addRow{
			{ tag = 'argd', content = 'audio', class = 'infobox-full-width-content', colspan = '20' }
		}
	end

	if ret:paramDefined('image') then
		ret:addRow{
			{ tag = 'th', content = 'Animation', class = 'infobox-subheader', colspan = '20' }
		}
		ret:addRow{
			{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' }
		}
	end

	ret:finish()
	return ret:tostring()
end

function listcontent(arg)
	if infobox.isDefined(arg) then
		arg = mw.text.trim(arg)
		if string.find(arg, '%*') then
			return tostring(htmllist(arg))
		else
			return arg
		end
	end
	return nil
end

-- wikilink each weapon in comma-separated string
function weaponarg(arg)
	if infobox.isDefined(arg) then
		local links = {}
		for weapon in string.gmatch(arg, '[^,]+') do
			table.insert(links, '[[' .. weapon .. ']]')
		end
		return table.concat(links, ', ')
	end
	return nil
end

function audioarg(arg)
	if string.match(arg, "(%.ogg)$") or string.match(arg, "(%.mp3)$") then
		local frame = mw.getCurrentFrame()
		return frame:expandTemplate{ title = 'Listen inline', args = { filename = arg } }
	end
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg, width = 300, height = 300 }
	end
	return nil
end

return p