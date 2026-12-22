-- <nowiki>
--------------------------
-- Module for [[Template:Infobox Prayer]]
-- Please test changes to this module at [[Module:Infobox Prayer/sandbox]] first
------------------------

--[[
{{Infobox Prayer
|name    = Name of prayer
|image   = Image of prayer.
|release = Date of release
|update  = Update of release
|members = Is the prayer members only? Yes or No.
|level   = Level required to use prayer.
|book    = Prayer book containing prayer.
|drain   = Drain rate in prayer points per minute with 0 prayer bonus.
|effect  = Prayer's effect.
|anim = Prayer activation animation.
|sfx = Prayer sound effect file.
|id = Struct ID.
}}
]]--

local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean
local round = require('Module:Number')._round
local namesmwarg, imgarg, membersarg, bookarg, drainarg, animarg, sfxarg, getdrain2
local booksmw, sfxsmw
local make_chisel_links, SMWarg, addcategories

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local prayer = infobox.new(args)

	prayer:defineParams{
		{ name = 'name', func = 'name' }, -- Module.Infobox default
		{ name = 'name_smw', func = { name = namesmwarg, params = { 'name' }, flag = { 'p' } } },
		{ name = 'image', func = { name = imgarg, params = { 'image' }, flag = 'd'} },
		{ name = 'release', func = 'release' }, -- Module.Infobox default
		{ name = 'removal', func = 'removal' }, -- Module.Infobox default
		{ name = 'members', func = { name = membersarg, params = { 'members' }, flag = { 'p' } } },
		{ name = 'level', func = 'numbers'},
		{ name = 'requirements', func = 'has_content' },
		{ name = 'book', func = { name = bookarg, params = { 'book' }, flag = { 'p' } } },
		{ name = 'booksmw', func = { name = booksmw, params = { 'book' }, flag = { 'p' } } },
		{ name = 'effect', func = 'has_content' },
		{ name = 'drain', func = { name = drainarg, params = { 'drain' }, flag = { 'p' } } },
		{ name = 'drain2', func = { name = getdrain2, params = { 'drain' }, flag = { 'p' } } },
		{ name = 'drainstr', func = { name = drainstrarg, params = { 'drain', 'drain2' }, flag = { 'd', 'd' } } },
		{ name = 'anim', func = { name = animarg, params = { 'anim' }, flag = { 'p' } } },
		{ name = 'sfx', func = { name = sfxarg, params = { 'sfx' }, flag = { 'p' } } },
		{ name = 'sfxsmw', func = { name = sfxsmw, params = { 'sfx' }, flag = { 'p' } } },
		{ name = 'id', func = 'has_content' },
		{ name = 'chisel_links', func = { name = make_chisel_links, params = { 'id', 'name' }, flag = 'd' } },
		{ name = 'SMWarg', func = { name = SMWarg, params = {
			'name_smw', 'image', 'members', 'level', 'requirements', 'booksmw', 'effect',
			'drain', 'drain2', 'anim', 'sfxsmw', 'id',
			flag = 'd' } } }
	}

	prayer:create()
	prayer:cleanParams()
	prayer:addButtonsCaption()

	prayer:defineLinks()

	prayer:defineName('Infobox Prayer')
	prayer:addClass('infobox-prayer')

	-- PARAMETER: name
	prayer:addRow{
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
	}
	:pad(20)

	-- PARAMETER: image
	prayer:addRow{
		{ tag = 'argd', content = 'image', class='infobox-image infobox-full-width-content', colspan = '20' }
	}
	:pad(20)

	-- PARAMETER: release
	-- (update included automatically by infobox)
	prayer:addRow{
		{ tag = 'th', content = 'Release', colspan = '6' },
		{ tag = 'argd', content = 'release', colspan = '14' }
	}

	-- PARAMETER: removal
	-- (update included automatically by infobox)
	if prayer:paramDefined('removal') then
		prayer:addRow{
			{ tag = 'th', content = 'Removal', colspan = '6' },
			{ tag = 'argd', content = 'removal', colspan = '14' }
		}
	end

	-- PARAMETER: members
	prayer:addRow{
		{ tag = 'th', content = '[[Members]]', colspan = '6' },
		{ tag = 'argd', content = 'members', colspan = '14' }
	}

	-- PARAMETER: level
	prayer:addRow{
		{ tag = 'th', content = 'Prayer Level', colspan = '6' },
		{ tag = 'argd', content = 'level', colspan = '14' }
	}

	if prayer:paramDefined('requirements') then
		-- PARAMETER: requirements
		prayer:addRow{
			{ tag = 'th', content = 'Other Levels', colspan = '6' },
			{ tag = 'argd', content = 'requirements', colspan = '14' }
		}
	end

	-- PARAMETER: book
	prayer:addRow{
		{ tag = 'th', content = 'Book', colspan = '6' },
		{ tag = 'argd', content = 'book', colspan = '14' }
	}

	-- PARAMETER: drainstr (drain, drain2)
	prayer:addRow{
		{ tag = 'th', content = 'Drain', colspan = '6' },
		{ tag = 'argd', content = 'drainstr', colspan = '14' }
	}

	-- PARAMETER: effect
	prayer:addRow{
		{ tag = 'th', content = 'Effect', colspan = '6' },
		{ tag = 'argd', content = 'effect', colspan = '14' }
	}

	-- Animation subheader
	prayer:addRow{ { tag = 'th', content = 'Animation', colspan = '20', class = 'animation-header infobox-subheader' } }
	prayer:addRow{
		{ tag = 'argd', content = 'anim', class='infobox-image infobox-full-width-content', colspan = '20' }
	}

	-- PARAMETER: sfx
	prayer:addRow{ { tag = 'th', content = 'Sound effect', colspan = '20', class = 'sfx-header infobox-subheader' } }
	prayer:addRow{
		{ tag = 'argd', content = 'sfx', class = 'infobox-full-width-content infobox-media-player', colspan = '20' }
	}

	if prayer:paramDefined('id') then
		-- Advanced data
		prayer:addRow{
			{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
			meta = { addClass = 'advanced-data' }
		}
		-- PARAMETER: id
		:addRow{
			{ tag = 'th', content = 'Struct ID', colspan = '6' },
			{ tag = 'argd', content = 'id', colspan = '14' },
			meta = { addClass = 'advanced-data' }
		}
		-- PARAMETER: links
		:addRow{
			{ tag = 'th', content = 'Links', colspan = '6' },
			{ tag = 'argd', content = 'chisel_links', colspan = '14' },
			meta = { addClass = 'advanced-data' }
		}
	end

	prayer:finish()
	if onmain() then
		local cats = prayer:categoryData()
		prayer:wikitext( addcategories( prayer, cats ) )
	end

	return prayer:tostring()
end

function drainarg(arg)
	if infobox.isDefined(arg) and tonumber(arg) and tonumber(arg) > 0 then
		return tonumber(arg)
	end
	return nil
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg, width = 30, height = 30 }
	end
	return nil
end

function imgsmw(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg, width = 30, height = 30 }
	end
	return nil
end

function namesmwarg(arg)
	if not infobox.isDefined(arg) then
		arg = mw.title.getCurrentTitle().text
	end
	return arg
end

function animarg(arg)
	if string.match(arg, "(%.gif)$") then
		return "[[File:"..arg.."|File:]]"
	end
	return nil
end

function sfxarg(arg)
	if string.match(arg, "(%.ogg)$") or string.match(arg, "(%.mp3)$") then
		local frame = mw.getCurrentFrame()
		return frame:expandTemplate{ title = 'Listen inline', args = { filename = arg } }
	end
	return nil
end

function sfxsmw(arg)
	if string.match(arg, "(%.ogg)$") or string.match(arg, "(%.mp3)$") then
		return "[[File:"..arg.."|File:]]"
	end
	return nil
end

function membersarg(arg)
	return (string.lower(arg) == 'yes' and 'Yes') or (string.lower(arg) == 'no' and 'No') or nil
end

function bookarg(arg)
	return (string.lower(arg) == "standard" and "[[Prayer#Prayers|Standard]]") or
	(string.lower(arg) == "curses" and "[[Ancient Curses]]") or nil
end

function booksmw(arg)
	return (string.lower(arg) == "standard" and "Standard") or
	(string.lower(arg) == "curses" and "Ancient Curses") or nil
end

function getdrain2(arg)
	if arg and tonumber(arg) then
		return 1/(tonumber(arg)/60)
	end
	return nil
end

function drainstrarg(drain, drain2)
	if infobox.isDefined(drain) then
		return string.format(
			"%s points per minute<br>(1 point per %s second%s)",
			drain,
			drain2,
			drain2 == 1 and "" or "s"
		)
	end
	return "N/A"
end

function make_chisel_links(id)
	local link1 = 'https://chisel.weirdgloop.org/structs_rs3/'
	if infobox.isDefined(id) then
		link1 = link1 .. "index.html?type=structs&id=" .. id
		return string.format('[%s Struct%s]', link1, id)
	else
		return nil
	end
end

-- SMW JSON
function SMWarg(name, image, members, level, requirements, book, effect, drain, drain2, anim, sfx, id)
	local toJSON = {
		name = name,
		image = image,
		members = members,
		level = level,
		requirements = requirements,
		book = book,
		effect = effect,
		drain = drain,
		drain2 = drain2,
		anim = anim,
		sfx = sfx,
		id = id
	}

	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		end
	end

	return mw.text.killMarkers(mw.text.nowiki(mw.text.jsonEncode(toJSON)))
end

function addcategories( ibox, catargs )
	local args = ibox.args
	local ret = { 'Prayers' }

	local cat_map = {
		-- Added if the parameter has content
		defined = {},
		-- Added if the parameter has no content
		notdefined = {
			id = 'Prayers missing id',
			anim = 'Needs animation added',
			sfx = 'Needs sound effect added'
		},
		notdefined_notexclusive = {
			release = 'Needs release date'
		}
	}

	if args.book == "standard" then
		table.insert( ret, "Standard Prayers")
	elseif args.book == "curses" then
		table.insert( ret, "Ancient Curses" )
	end

	-- Run and add mapped categories
	for n, v in pairs( cat_map.defined ) do
		if catargs[n] and catargs[n].one_defined then
			table.insert( ret, v )
		end
	end
	for n, v in pairs( cat_map.notdefined ) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert( ret, v )
		end
	end

	-- combine table and format category wikicode
	for i, v in ipairs( ret ) do
		if ( v ~= '' ) then
			ret[i] = string.format( '[[Category:%s]]', v )
		end
	end

	return table.concat( ret, '' )
end

return p