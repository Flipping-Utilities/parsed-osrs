--------------------------
-- Module for [[Template:Infobox Bonuses Historical]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local signed = require('Module:Format eq stat').signed
local clean = require('Module:Clean image2').clean

local slots = {
	head = 'Head slot items',
	['main hand weapon'] = 'Main hand slot items',
	torso = 'Torso slot items',
	legs = 'Legs slot items',
	['off-hand'] = 'Off-hand slot items',
	back = 'Back slot items',
	['2h weapon'] = 'Two-handed slot items',
	hands = 'Hand slot items',
	feet = 'Feet slot items',
	neck = 'Neck slot items',
	ammo = 'Ammunition slot items',
	ring = 'Rings',
}

function p.main(frame)
	local args = frame:getParent().args
	
	return p._main(args)
end

function p._main(args)
	local ret = infobox.new(args)

	local signed_numeric_args = {
		'astab', 'aslash', 'acrush', 'amagic', 'arange',
		'dstab', 'dslash', 'dcrush', 'dmagic', 'drange', 'dsummon',
		'str', 'rangestr', 'prayer'
	}
	local signed_percent_args = {
		'absorbmelee', 'absorbmagic', 'absorbranged',
		'magicdamage'
	}
	for _, v in ipairs(signed_numeric_args) do
		ret:defineParams{
			{ name = v, func = { name = signednumericarg, params = { v, v }, flag = { 'd', 'r' } } },
		}
	end
	for _, v in ipairs(signed_percent_args) do
		ret:defineParams{
			{ name = v, func = { name = signedpercentnumericarg, params = { v, v }, flag = { 'd', 'r' } } },
		}
	end

	ret:defineParams{
		{ name = 'slot', func = 'has_content' },
		{ name = 'slot_image', func = { name = slotarg, params = { 'slot' } } },
		{ name = 'combatstyle', func = 'has_content' },
		{ name = 'image', func = { name = imagearg, params = { 'image', 'caption', 'image' }, flag = { 'd', 'd', 'r' } } },
		{ name = 'image_width', func = { name = image_width_arg, params = { 'image', 'image' }, flag = { 'd', 'r' } } },
		{ name = 'altimage', func = { name = imagearg, params = { 'altimage', 'altcaption', 'altimage' }, flag = { 'd', 'd', 'r' } } },
		{ name = 'altimage_width', func = { name = image_width_arg, params = { 'altimage', 'altimage' }, flag = { 'd', 'r' } } },
	}

	ret:defineLinks({ hide = true })

	ret:setMaxButtons(10)
	
	ret:create()
	ret:cleanParams()

	local any_is_weapon = ret:paramGrep('slot', function(x) return infobox.isDefined(x) and (string.lower(x) == 'main hand' or string.lower(x) == '2h') end)

	ret:customButtonPlacement(true)
	ret:addButtonsCaption()

	ret:defineName('Infobox Bonuses Historical')
	ret:addClass('infobox-bonuses-historical')

	local image_rowspan = 20

	local first_row = {
		{ tag = 'th', content = '[[File:Attack-icon.png|alt=|link=Combat Stats]]&nbsp;[[Combat Stats|Attack bonuses]]', colspan = '10', class = 'infobox-subheader', css = { width = '199px' } },
		{ tag = 'th', content = '[[Worn Equipment|Slot]]', colspan = '2', class = 'infobox-subheader', css = { width = '47px' } }
	}

	local image_defined = ret:paramGrep('image', function(x) return (infobox.isDefined(x) and x or 'N/A') ~= 'N/A' end)
	if image_defined then
		local all_widths = ret:param('image_width', 'f')
		local max_width = max_width(all_widths)
		local image_td = { tag = 'argd', content = 'image', class = 'infobox-bonuses-image', css = {width = max_width..'px'}, rowspan = image_rowspan }
		table.insert(first_row, image_td)
	end
	local altimage_defined = ret:paramGrep('altimage', function(x) return (infobox.isDefined(x) and x or 'N/A') ~= 'N/A' end)
	if altimage_defined then
		local altall_widths = ret:param('altimage_width', 'f')
		local altmax_width = max_width(altall_widths)
		local altimage_td = { tag = 'argd', content = 'altimage', class = 'infobox-bonuses-image', css = {width = altmax_width..'px'}, rowspan = image_rowspan }
		table.insert(first_row, altimage_td)
	end
	
	if not (image_defined or altimage_define) then
		ret:addClass('infobox-bonuses-noimage') -- for mobile skin purposes
	end
	
	ret:addRow(first_row)
	:pad(12)
	:addRow{
		{ tag = 'th', content = '[[File:Stab Attack Style.png|alt=Stab|link=Stab weapons]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Slash Attack Style.png|alt=Slash|link=Slash weapons]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Crush Attack Style.png|alt=Crush|link=Crush weapons]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Magic-icon.png|alt=Magic|link=Magic]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Ranged-icon.png|alt=Ranged|link=Ranged]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argh', content = 'slot_image', colspan = '2', rowspan = '2', class = 'infobox-nested' }
	}
	:addRow{
		{ tag = 'argd', content = 'astab', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'aslash', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'acrush', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'amagic', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'arange', colspan = '2', class = 'infobox-nested' }
	}
	:pad(12)
	:addRow{
		{ tag = 'th', content = '[[File:Defence-icon.png|alt=|link=Combat Stats]]&nbsp;[[Combat Stats|Defence bonuses]]', colspan = '12', class = 'infobox-subheader' }
	}
	:pad(12)
	:addRow{
		{ tag = 'th', content = '[[File:Stab Attack Style.png|alt=Stab|link=Stab weapons]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Slash Attack Style.png|alt=Slash|link=Slash weapons]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Crush Attack Style.png|alt=Crush|link=Crush weapons]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Magic-icon.png|alt=Magic|link=Magic]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Ranged-icon.png|alt=Ranged|link=Ranged]]', colspan = '2', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Summoning-icon.png|alt=Summoning|link=Summoning]]', colspan = '2', class = 'infobox-nested' }
	}
	:addRow{
		{ tag = 'argd', content = 'dstab', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'dslash', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'dcrush', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'dmagic', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'drange', colspan = '2', class = 'infobox-nested' },
		{ tag = 'argd', content = 'dsummon', colspan = '2', class = 'infobox-nested' }
	}
	:pad(12)
	:addRow{
		{ tag = 'th', content = '[[File:Blocked hitsplat old5.png|alt=|link=Damage soaking]]&nbsp;[[Damage soaking|Damage absorption]]', colspan = '12', class = 'infobox-subheader' }
	}
	:pad(12)
	:addRow{
		{ tag = 'th', content = '[[File:Attack-icon.png|alt=Absorb Melee|link=Damage soaking]]', colspan = '4', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Magic-icon.png|alt=Absorb Magic|link=Damage soaking]]', colspan = '4', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Ranged-icon.png|alt=Absorb Ranged|link=Damage soaking]]', colspan = '4', class = 'infobox-nested' }
	}
	:addRow{
		{ tag = 'argd', content = 'absorbmelee', colspan = '4', class = 'infobox-nested' },
		{ tag = 'argd', content = 'absorbmagic', colspan = '4', class = 'infobox-nested' },
		{ tag = 'argd', content = 'absorbranged', colspan = '4', class = 'infobox-nested' }
	}
	:pad(12)
	:addRow{
		{ tag = 'th', content = 'Other bonuses', colspan = '12', class = 'infobox-subheader' }
	}
	:pad(12)
	:addRow{
		{ tag = 'th', content = '[[File:Strength-icon.png|alt=Strength|link=]]', colspan = '3', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:RangeStrength.png|alt=Ranged Strength|link=Ranged Strength (historical)]]', colspan = '3', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Prayer-icon.png|alt=Prayer|link=Prayer]]', colspan = '3', class = 'infobox-nested' },
		{ tag = 'th', content = '[[File:Magic-icon.png|alt=Magic Damage|link=Magic Damage]]', colspan = '3', class = 'infobox-nested' }
	}
	ret:addRow{
		{ tag = 'argd', content = 'str', colspan = '3', class = 'infobox-nested' },
		{ tag = 'argd', content = 'rangestr', colspan = '3', class = 'infobox-nested' },
		{ tag = 'argd', content = 'prayer', colspan = '3', class = 'infobox-nested' },
		{ tag = 'argd', content = 'magicdamage', colspan = '3', class = 'infobox-nested' }
	}
	:pad(12)

	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

function numericarg(arg, arg_name)
	if not infobox.isDefined(arg) then
		return nil
	end
	return arg
end

-- If the arg is numeric, return the signed version (starts with + or -)
function signednumericarg(arg, arg_name)
	local _arg = numericarg(arg, arg_name)
	if tonumber(_arg) ~= nil then
		return signed(_arg)
	end
	return nil
end

-- Sign the arg and append a percent sign
function signedpercentnumericarg(arg, arg_name)
	local _arg = signednumericarg(arg, arg_name)
	if _arg ~= nil then
		return _arg..'%'
	end
	return nil
end


-- Images used for slot display
local slot_images = {
	head = '[[File:Head slot.png|link=Head slot]]',
	ammo = '[[File:Ammo slot.png|link=Ammunition slot]]',
	neck = '[[File:Neck slot.png|link=Neck slot]]',
	back = '[[File:Back slot.png|link=Back slot]]',
	['main hand weapon'] = '[[File:Main hand slot.png|link=Main hand slot]]',
	['2h weapon'] = '[[File:2h slot.png|link=Two-handed slot]]',
	torso = '[[File:Torso slot.png|link=Torso slot]]',
	['off-hand'] = '[[File:Off-hand slot.png|link=Off-hand slot]]',
	['off-hand weapon'] = '[[File:Off-hand slot.png|link=Off-hand slot]]',
	legs = '[[File:Legs slot.png|link=Legs slot]]',
	hands = '[[File:Gloves slot.png|link=Hands slot]]',
	feet = '[[File:Feet slot.png|link=Feet slot]]',
	ring = '[[File:Ring slot.png|link=Ring slot]]',
	aura = '[[File:Aura slot.png|link=Aura slot]]',
	pocket = '[[File:Pocket slot.png|link=Pocket slot]]',
	sigil = '[[File:Sigil slot.png|link=Sigil slot]]',
	e = 'None'
}

-- Return the appropriate slot image
function slotarg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end
	local _arg = string.lower(arg)
	if slots[_arg] ~= nil then
		_arg = mw.language.getContentLanguage():ucfirst(_arg)
		if _arg == "Main hand weapon" then
			return string.format('[[File:Main hand slot.png|link=Main hand slot]]')
		elseif _arg == "2h weapon" or _arg == "2H weapon" then
			return string.format('[[File:2h slot.png|link=Two-handed slot]]')
		end
		return string.format('[[File:%s slot.png|alt=%s slot|link=Worn Equipment#%s slot]]', _arg, _arg, _arg)
	end

	return '<strong ' ..
			'title="The &quot;slot&quot; parameter should be a valid slot name." ' ..
			'class="error"' ..
			'style="cursor:help; border-bottom:1px dotted;">' ..
			'ERR</strong>'
end

function imagearg(image, caption, argname)
	if not infobox.isDefined(image) then
		return nil
	end
	if string.lower(image) == 'no' then
		return 'N/A'
	end
	local clean_result = clean({file=image, maxW = 300, maxH = 350})
	if clean_result == nil then
		return image..'[[Category:Needs equipped image]]'
	end
	local image_string, width, height = unpack(clean_result)
	local caption_string = ''
	if infobox.isDefined(caption) and string.lower(caption) ~= 'no' then
		caption_string = '<br /><span class="infobox-bonuses-image-caption">' .. caption .. '</span>'
	end
	return image_string..caption_string
end

function image_width_arg(image, argname)
	if not infobox.isDefined(image) then
		return nil
	end
	local clean_result = clean({file=image, maxW = 300, maxH = 350})
	if clean_result == nil then
		return image..'[[Category:Needs equipped image]]'
	end
	local image_string, width, height = unpack(clean_result)
	return width
end

-- Get the max width from all versions, minimum 100
function max_width(all_widths)
	local res = tonumber(all_widths.d) or 100
	for i, width in ipairs(all_widths.switches or {100}) do
		res = math.max(res, tonumber(width) or 100)
	end
	return math.max(res, 100)
end

function addcategories(args, catargs)
	local ret = { 'Equipment' }

	if args['slot'] then
		local slot_d = args['slot'].d
		if slots[slot_d] then
			table.insert(ret, slots[slot_d])
		end
		if args['slot'].switches then
			for _, slot_i in ipairs(args['slot'].switches) do
				if slots[slot_i] then
					table.insert(ret, slots[slot_i])
				end
			end
		end
	end

	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end

	return table.concat(ret, '')
end

--[=[ DEBUG COPYPASTA
= p._main({astab = 7, aslash = 45, acrush = -2, amagic = 0, arange = 0, dstab = 0, dslash = 1, dcrush = 0, dmagic = 0, drange = 0, dsummon = 0, str = 44, rangestr = 0, magicdamage = 0, prayer = 0, slot = 'main hand', speed = 4, attackrange = 1, combatstyle = 'hacksword', image = '[[File:Rune scimitar equipped.png|100px]]', caption = 'A total chad wielding a ROOONE SKIMMAY.'})
--]=]

return p