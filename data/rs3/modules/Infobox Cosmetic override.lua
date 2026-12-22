-- <nowiki>
--[=[
-- Implements [[Template:Infobox Cosmetic override]]
--]=]

local p = {}
local infobox = require('Module:Infobox')
local onmain = require('Module:Mainonly').on_main
local paramtest = require('Module:Paramtest')
local yesno = require('Module:Yesno')
local commas = require('Module:Addcommas')._add
local tables = require('Module:Tables')

-- Slot names as per wardrobe filter
local slotMap = {
	['aura'] = 'Aura', ['auras'] = 'Aura',
	['head'] = 'Head',
	['cape'] = 'Back', ['back'] = 'Back',
	['neck'] = 'Neck',
	['wings'] = 'Wings', ['wing'] = 'Wings',
	['body'] = 'Torso', ['torso'] = 'Torso',
	['mainhand'] = 'Main hand', ['main-hand'] = 'Main hand', ['main hand'] = 'Main hand',
	['2h'] = 'Two-handed', ['2h weapon'] = 'Two-handed', ['two-handed'] = 'Two-handed', ['twohanded'] = 'Two-handed',
	['offhand'] = 'Off-hand', ['off-hand'] = 'Off-hand', ['off hand'] = 'Off-hand',
	['shield'] = 'Shield',
	['legs'] = 'Legs',
	['hands'] = 'Hands', ['gloves'] = 'Hands',
	['feet'] = 'Feet',
	['outfit'] = 'Set', ['set'] = 'Set'
}

-- Images used for slot display
local slot_images = {
	aura = '[[File:Visual effects slot.png|link=Category:Aura overrides]]',
	head = '[[File:Head slot.png|link=Category:Head overrides]]',
	back = '[[File:Back slot.png|link=Category:Back overrides]]',
	neck = '[[File:Neck slot.png|link=Category:Neck overrides]]',
	wings = '[[File:Wings slot.png|link=Category:Wings overrides]]',
	torso = '[[File:Torso slot.png|link=Category:Torso overrides]]',
	['main hand'] = '[[File:Main hand slot.png|link=Category:Weapon overrides]]',
	mainhand = '[[File:Main hand slot.png|link=Category:Weapon overrides]]',
	['2h'] = '[[File:2h slot.png|link=Category:Weapon overrides]]',
	['two-handed'] = '[[File:2h slot.png|link=Category:Weapon overrides]]',
	['off-hand'] = '[[File:Off-hand slot.png|link=Category:Weapon overrides]]',
	offhand = '[[File:Off-hand slot.png|link=Category:Weapon overrides]]',
	shield = '[[File:Off-hand slot.png|link=Category:Shield overrides]]',
	legs = '[[File:Legs slot.png|link=Category:Legs overrides]]',
	hands = '[[File:Gloves slot.png|link=Category:Hands overrides]]',
	feet = '[[File:Feet slot.png|link=Category:Feet overrides]]',
	set = '[[File:Full Outfit icon.png|link=Category:Set overrides]]',
	e = 'None'
}

-- Classes with images
local class_img = {
	melee = '[[File:Attack.png|x24px|link=]]',
	ranged = '[[File:Ranged.png|x24px|link=]]',
	magic = '[[File:Magic.png|x24px|link=]]',
	necromancy = '[[File:Necromancy.png|x24px|link=]]',
	shield = '[[File:CombatSwords.png|x24px|link=]]',
	none = ''
}

local classes = { 
	['melee'] = 'melee', ['dagger'] = 'melee', ['sword'] = 'melee',
	['mace'] = 'melee', ['axe'] = 'melee', ['claw'] = 'melee', ['halberd'] = 'melee',
	['claws'] = 'melee', ['whip'] = 'melee', ['2h sword'] = 'melee',
	['spear'] = 'melee', ['maul'] = 'melee', ['maul/spear'] = 'melee',
	['ranged'] = 'ranged', ['crossbow'] = 'ranged', ['thrown'] = 'ranged',
	['bow'] = 'ranged', ['2h crossbow'] = 'ranged',
	['magic'] = 'magic', ['wand'] = 'magic', ['staff'] = 'magic',
	['orb'] = 'magic', ['book'] = 'magic', ['magic off-hand'] = 'magic',
	['magic off-hands'] = 'magic',
	['armguard'] = 'necromancy', ['lantern'] = 'necromancy',
	['shield'] = 'Shield',
}

local weaponTypeMap = {
	['melee'] = 'Melee', ['dagger'] = 'Dagger', ['sword'] = 'Sword',
	['mace'] = 'Mace', ['axe'] = 'Axe', ['claw'] = 'Claw', ['halberd'] = 'Halberd',
	['claws'] = 'Claw', ['whip'] = 'Whip', ['2h sword'] = '2h Sword',
	['spear'] = 'Spear', ['maul'] = 'Maul', ['maul/spear'] = 'Maul/Spear',
	['ranged'] = 'Ranged', ['crossbow'] = 'Crossbow', ['thrown'] = 'Thrown',
	['bow'] = 'Bow', ['2h crossbow'] = '2h Crossbow',
	['magic'] = 'Magic', ['wand'] = 'Wand', ['staff'] = 'Staff', ['armguard'] = 'Armguard',
	['orb'] = 'Magic Off-hand', ['book'] = 'Magic Off-hand', ['magic off-hands'] = 'Magic Off-hand',
	['magic off-hand'] = 'Magic Off-hand', ['lantern'] = 'Lantern',
	['shield'] = 'Shield',
	['no'] = 'No',
}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'maleimage', func = { name = imagearg, params = { 'maleimage' }, flag = 'p' } },
		{ name = 'femaleimage', func = { name = imagearg, params = { 'femaleimage' }, flag = 'p' } },
		{ name = 'image', func = { name = imageargmain, params = { 'image', 'maleimage', 'femaleimage' }, flag = 'd' } },
		{ name = 'altimage', func = { name = imageargalt, params = { 'altimage', 'maleimage', 'femaleimage' }, flag = 'd' } },
		{ name = 'slot', func = { name = lookuparg, params = { slotMap, 'slot' }, flag = { 'r', 'd' } } },
		{ name = 'slotimg', func = { name = lookuparg, params = { slot_images, 'slot' }, flag = { 'r', 'd' } } },
		{ name = 'type', func = { name = lookuparg, params = { weaponTypeMap, 'type' }, flag = { 'r', 'd' } } },
		{ name = 'class', func = { name = lookupargoverride, params = { classes, 'type', 'class' }, flag = { 'r', 'd', 'p' } } },
		{ name = 'isweapon', func = { name = isweaponarg, params = { 'slot', 'type' }, flag = 'd' } },
		{ name = 'typestr', func = { name = typestrarg, params = { 'type', 'isweapon' }, flag = 'd' } },
		{ name = 'layouttype', func = { name = layoutarg, params = { 'image', 'altimage', 'maleimage', 'femaleimage' }, flag ='d' } },
		{ name = 'bucketarg', func = { name = bucketarg, params = { 'image', 'altimage', 'slotimg', 'typestr' }, flag = 'd' } },
	}
	
	local comps = {'aura', 'head', 'neck', 'torso', 'legs', 'hands', 'feet', 'back', 'wings', 'mainhand', '2h', 'offhand'}
	local comps2 = {}
	for i,v in ipairs(comps) do
		table.insert(comps2, v)
		table.insert(comps2, v .. '_male')
		table.insert(comps2, v .. '_female')
	end
	for i,v in ipairs(comps2) do
		ret:defineParams{
			{ name = v, func = 'hasContent', flag = 'd' }
		}
	end
	ret:defineParams{
		{ name = 'comps_bucket', func = { name = comps_bucket, params = comps2, flag = 'p' } }
	}

	ret:setMaxButtons(7)
	ret:setAddRSWInfoboxClass(false)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)

	ret:useBucket('infobox_cosmetic_override', {
		comps_bucket = 'components',
		bucketarg = 'json'
	})
	
	ret:defineLinks({
		hide = true
	})
	local layout = ret:param('layouttype', 'r')
	ret:css({
		width = (layout == 'B1' and '225px') or '450px',
		float = 'left',
		margin = '0.8em 0'
	})
	
	ret:addButtonsCaption()

	ret:defineName('Infobox Cosmetic override')
	ret:addClass('databox-cosmetic-override wikitable')
	
	p['_main'..layout](ret)
	
	local comps_table = ''
	local slot = ret:param('slot', 'r')
	if slot == 'Set' then
		comps_table = mw.html.create('table')
			:attr('id', 'overrideComponentsTable')
			:addClass('wikitable')
			:css('margin', '0.8em 0')
		local comps_data = {}
		local na_cell = { tag = 'td', text = 'N/A', attr = { class = 'table-na' } }
		for i,v in ipairs(comps) do
			local defgen = ret:paramDefined(v)
			local defmale = ret:paramDefined(v .. '_male')
			local deffemale = ret:paramDefined(v .. '_female')
			if defgen or defmale or deffemale then
				local comp_row = {
					{ tag = 'td', text = slot_images[v] },
					(defgen and { tag = 'td', text = '[[' .. ret:param(v, 'r') .. ']]', attr = { colspan = 2 } }),
					(not defgen and defmale and { tag = 'td', text = '[[' .. ret:param(v .. '_male', 'r') .. ']] (♂)', attr = { colspan = 1 } } or (not defgen and na_cell)),
					(not defgen and deffemale and { tag = 'td', text = '[[' .. ret:param(v .. '_female', 'r') .. ']] (♀)', attr = { colspan = 1 } } or (not defgen and na_cell)),
			    }
			    table.insert(comps_data, comp_row)
			end
		end
		tables._table(comps_table, comps_data)
	end
	
	local parent = ''
	local data = bucket('infobox_cosmetic_override')
		.select('page_name')
		.where('components', mw.title.getCurrentTitle().fullText)
		.run()
	if #data > 0 then
		parent = 'This component is part of the following sets:'
		for i,v in ipairs(data) do
			parent = parent .. '\n* [[' .. v.page_name .. ']]'
		end
	end

	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		local cats = addcategories(ret,a1,a2)
		ret._categories_test = cats
		ret:wikitext(cats)
	end

	return '<span style="display: inline-block;">' .. ret:tostring() .. tostring(comps_table) .. '</span>' .. parent

end

-- 1 or 2 images
function p._mainB(ret, hasAltImage)
	ret:addRow{
		{ tag = 'td', content = '', attr = { width = '20%' } },
		{ tag = 'td', content = '', attr = { width = '30%' } },
		{ tag = 'td', content = '', attr = { width = '50%' } }
	}
	if hasAltImage then
		ret:addRow{
			{ tag = 'argd', content = 'image', colspan = 2 },
			{ tag = 'argd', content = 'altimage', colspan = 1 }
		}
	else
		ret:addRow{
			{ tag = 'argd', content = 'image', colspan = 3 }
		}
	end
	
	ret:addRow{
		-- slot, type headers
		{ tag = 'th', content = 'Slot', colspan = 1 },
		{ tag = 'th', content = 'Type', colspan = 2 }
	}
	:addRow{
		-- slot, type
		{ tag = 'argd', content = 'slotimg', colspan = 1 },
		{ tag = 'argd', content = 'typestr', colspan = 2, class = ret:paramGrep('typestr', 'n/a') and 'table-na' }
	}

end
function p._mainB1(ret)
	return p._mainB(ret, false)
end
function p._mainB2(ret)
	return p._mainB(ret, true)
end

-- images
function imagearg(f)
	local height, width = 280, 220
	if not infobox.isDefined(f) then
		return nil
	end
	f = tostring(f)
	if string.lower(f) == 'no' then
		return nil
	end
	f = f:gsub('[Ff]ile:',''):gsub('{{!}}','|')
	f = mw.text.split(f, '|')
	f = f[1]

	return mw.ustring.format('[[File:%s|%sx%spx|frameless|alt=%s: %s equipped by a player]]', f, width, height, f, mw.title.getCurrentTitle().text)
end
function imageargmain(i, m, f)
	if not infobox.isDefined(i) then
		if infobox.isDefined(m) then
			return m
		end
		return nil
	end
	return imagearg(i)
end
function imageargalt(i, m, f)
	if not infobox.isDefined(i) then
		if infobox.isDefined(f) then
			return f
		end
		return nil
	end
	return imagearg(i)
end

--requirements
function requirementsarg(r)
	if infobox.isDefined(r) then
		return mw.getCurrentFrame():preprocess(r)
	end
	return nil
end

-- class style type slot
function lookuparg(t, c)
	return t[string.lower(c or '')]
end

-- same as lookuparg but passed argument overrides default lookup
function lookupargoverride(t, c, p)
	if infobox.isDefined(p) then
		return string.lower(p)
	end
	return lookuparg(t, c)
end

function lookupmultiarg(t, c)
	local out = {}
	if not infobox.isDefined(c) then
		return nil
	end
	c = string.lower(c)
	for i in mw.text.gsplit(c, ',') do
		table.insert(out, t[mw.text.trim(i)])
	end
	if #out == 0 then
		return nil
	end
	return table.concat(out, infobox.splitpoint)
end

function typestrarg(t, w)
	if t == 'No' or w ~= 'true' then
		return 'N/A'
	end
	if infobox.isDefined(t) then
		local categ = string.format('Category:%s overrides', t)
		if t == 'Magic Off-hand' then
			categ = 'Category:Off-hand magic weapon overrides'
		end
		if t == 'Maul/Spear' then
			local t1 = 'Maul'
			local t2 = 'Spear'
			local categ1 = string.format('Category:%s overrides', t1)
			local categ2 = string.format('Category:%s overrides', t2)
			return string.format('[[File:%s sprite.png|link=%s]] [[:%s|%s]]<br />[[File:%s sprite.png|link=%s]] [[:%s|%s]]', t1, categ1, categ1, t1, t2, categ2, categ2, t2)
		end
		return string.format('[[File:%s sprite.png|link=%s]] [[:%s|%s]]', t, categ, categ, t)
	end
	return nil
end

-- isWeapon boolean
function isweaponarg(s,t)
	local weapon_slots = {
		['Main hand'] = 'true',
		['Two-handed'] = 'true',
		['Off-hand'] = 'true'
	}
	return weapon_slots[s] or 'false'
end

-- layout
function layoutarg(img, alt, m, f)
	if infobox.isDefined(m) or infobox.isDefined(f) then
		-- 2 images
		return 'B2'
	end
	if infobox.isDefined(img) then
		if infobox.isDefined(alt) then
			return 'B2'
		end
	end
	-- 1 image
	return 'B1'
end

-- Removes all plus signs, commas, and percent signs
function clean(number)
	if not number then
		return nil
	else
		number = tostring(number)
		number = number:gsub('[+,%%]','')
		return tonumber(number,10)
	end
end

function comps_bucket(...)
	local args = {...}
	local ret = {}
	for i,v in ipairs(args) do
		if infobox.isDefined(v) then
			table.insert(ret, v)
		end
	end
	return table.concat(ret, infobox.splitpoint)
end

function bucketarg(image, altimage, slotimg, typestr)
	local toJSON = {
		image = string.sub(string.gmatch(image or '', '[^%|]+')() or '', 8),
		altimage = string.sub(string.gmatch(altimage or '', '[^%|]+')() or '', 8),
		slotimg = slotimg,
		typestr = typestr,
	}
	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		end
	end
	return mw.text.jsonEncode(toJSON)
end

-- categories
function addcategories(ibox, args, catargs)
	local cats = {'Cosmetic overrides'}
	local versions = ibox.versions
	function forAllSwitches(func, param1, param2, param3, param4)
		local r = {}
		param2 = param2 or {}
		param3 = param3 or {}
		param4 = param4 or {}
		local p1,p2,p3,p4
		p1 = param1.d
		p2 = param2.d
		p3 = param3.d
		p4 = param4.d
		if versions == 0 or not (param1.switches or param2.switches or param3.switches or param4.switches) then
			table.insert(r, func(p1,p2,p3,p4))
		else
			local p1s,p2s,p3s,p4s
			for i = 1,versions,1 do
				p1s = p1
				if param1.switches then
					p1s = param1.switches[i]
					if p1s == infobox.nil_param then
						p1s = p1
					end
				end
				p2s = p2
				if param2.switches then
					p2s = param2.switches[i]
					if p2s == infobox.nil_param then
						p2s = p2
					end
				end
				p3s = p3
				if param3.switches then
					p3s = param3.switches[i]
					if p3s == infobox.nil_param then
						p3s = p3
					end
				end
				p4s = p4
				if param4.switches then
					p4s = param4.switches[i]
					if p4s == infobox.nil_param then
						p4s = p4
					end
				end
				local ret = func(p1s, p2s, p3s, p4s)
				if type(ret) == 'table' then
					for ir,vr in ipairs(ret) do
						table.insert(r, vr)
					end
				else
					table.insert(r, ret)
				end
			end
		end
		return r
	end
	function append(a)
		if type(a) == 'table' then
			for i,v in ipairs(a) do
				table.insert(cats, v)
			end
		else
			table.insert(cats,a)
		end
	end
	
	-- slot missing
	if not catargs.slot.all_defined then
		append('Missing slot information')
	end
	
	-- override categories
	append(forAllSwitches(function(s,w,t,wep_class)
		local slot_cat = lookuparg(slotMap, s)
		if slot_cat then
			if w == 'true' then
				if not infobox.isDefined(wep_class) and t ~= 'No' then
					return 'Needs equipment type'
				end
				if t == 'Shield' then
					return 'Shield overrides'
				end
				local slot_class_cat = slot_cat .. ' ' .. wep_class .. ' weapon overrides'
				if t == 'Magic Off-hand' then
					return slot_class_cat
				end
				if t == 'Maul/Spear' then
					return { slot_class_cat, 'Maul overrides', 'Spear overrides' }
				end
				if t == 'No' then
					if not infobox.isDefined(wep_class) then
						return 'Needs equipment type'
					end
					return slot_class_cat
				end
				return { slot_class_cat, t .. ' overrides' }
			end
			return slot_cat .. ' overrides'
		end
		return 'Missing slot information'
	end, args.slot, args.isweapon, args.type, args.class))
	
	-- equipped image
	append(forAllSwitches(function(i, m, f, w)
		if infobox.isDefined(n) then
			return nil
		end
		if w ~= 'true' then
			if infobox.isDefined(i) and not infobox.isDefined(m) and not infobox.isDefined(f) then
				return nil
			end
			local mcat, fcat = '', ''
			if not infobox.isDefined(m) then
				mcat = 'Needs male override image'
			end
			if not infobox.isDefined(f) then
				fcat = 'Needs female override image'
			end
			return {mcat, fcat}
		else
			if not infobox.isDefined(i) then
				return 'Needs override image'
			end
		end
		return nil
	end, args.image, args.maleimage, args.femaleimage, args.isweapon))
	
	local _cats = {}
	for i,v in ipairs(cats) do
		if type(v) == 'table' then
			for j,u in ipairs(v) do
				if paramtest.has_content(u) then
					table.insert(_cats, string.format('[[Category:%s]]', u))
				end
			end
		elseif paramtest.has_content(v) then
			table.insert(_cats, string.format('[[Category:%s]]', v))
		end
	end
	return table.concat(_cats, '')
end

return p
-- </nowiki>