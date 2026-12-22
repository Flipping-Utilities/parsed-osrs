local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean
local skillpic = require('Module:Skill clickpic')._main
local yesno = require('Module:Yesno')
local round = require('Module:Number')._round
local targetbucket, image_bucket, weapon_bucket, damagearg, membersarg 
local targetarg, animarg, sfxarg, adrenalinearg, cooldownarg, styledisplay
local make_chisel_links, bucketarg, addcategories

local left = '8'
local right = '12'

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local wsa = infobox.new(args)

	wsa:defineParams {
		{ name = 'name', func = 'name' }, -- Module.Infobox default
		{ name = 'image', func = 'image' },
		{ name = 'image_bucket', func = { name = image_bucket, params = { 'image' }, flag = 'p' } },
		{ name = 'release', func = 'release' }, -- Module.Infobox default
		{ name = 'removal', func = 'removal' }, -- Module.Infobox default
		{ name = 'members', func = { name = membersarg, params = { 'members' }, flag = { 'p' } } },
		{ name = 'style', func = { name = 'has_content', params = { 'style' }, flag = { 'p' } } },
		{ name = 'style_display', func = { name = styledisplay, params = { 'style' }, flag = { 'd' } } },
		{ name = 'requirements', func = 'has_content' },
		{ name = 'target_disp', func = { name = targetarg, params = { 'target' }, flag = { 'p' } } },
		{ name = 'target_bucket', func = { name = targetbucket, params = { 'target' }, flag = { 'd' } } },
		{ name = 'adrenaline', func = { name = adrenalinearg, params = { 'adrenaline' }, flag = { 'p' } } },
		{ name = 'weapon', func = 'has_content' },
		{ name = 'weapon_bucket', func = { name = weapon_bucket, params = { 'weapon' }, flag = 'p' } },
		{ name = 'damage', func = { name = damagearg, params = { 'damage' }, flag = { 'p' } } },
		{ name = 'cooldown', func = { name = cooldownarg, params = { 'cooldown' }, flag = { 'p' } } },
		{ name = 'description', func = { name = 'has_content', params = { 'description' }, flag = { 'p' } } },
		{ name = 'anim', func = { name = animarg, params = { 'anim', 'animresize' }, flag = { 'p', 'p' } } },
		{ name = 'animresize', func = 'has_content' },
		{ name = 'sfx', func = { name = sfxarg, params = { 'sfx' }, flag = { 'p' } } },
		{ name = 'sfx2', func = { name = sfxarg, params = { 'sfx2' }, flag = { 'p' } } },
		{ name = 'buff', func = { name = buffarg, params = { 'buff' }, flag = { 'd' } } },
		{ name = 'chisel_links', func = { name = make_chisel_links, params = { 'id_bucket', 'name' }, flag = 'd' } },
		{ name = 'bucketarg', func = { name = bucketarg, params = {
			'name', 'image', 'members', 'style', 'requirements', 'target_disp', 'adrenaline', 'weapon', 'damage', 'cooldown',
			'description', 'anim', 'sfx', 'removal', 'buff' },
			flag = 'd' } },
	}

	wsa:useBucket('infobox_weapon_special_attack', {
		members = 'is_members_only',
		name = 'name',
		image_bucket = 'image',
		weapon_bucket = 'weapon',
		style = 'style',
		target_bucket = 'target',
		bucketarg = 'json',
	})

	wsa:create()
	wsa:cleanParams()
	wsa:addButtonsCaption()

	wsa:defineLinks()

	wsa:defineName('Infobox Weapon Special Attack')
	wsa:addClass('infobox-special-attack')

	-- PARAMETER: name
	wsa:addRow {
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' },
	}
		:pad(20)

	-- PARAMETER: image
	wsa:addRow {
		{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' },
	}
		:pad(20)

	-- PARAMETER: release
	-- (update included automatically by infobox)
	wsa:addRow {
		{ tag = 'th', content = 'Release', colspan = left },
		{ tag = 'argd', content = 'release', colspan = right },
	}

	-- PARAMETER: removal
	-- (update included automatically by infobox)
	if wsa:paramDefined('removal') then
		wsa:addRow {
			{ tag = 'th', content = 'Removal', colspan = left },
			{ tag = 'argd', content = 'removal', colspan = right },
		}
	end

	-- PARAMETER: members
	wsa:addRow {
		{ tag = 'th', content = '[[Members]]', colspan = left },
		{ tag = 'argd', content = 'members', colspan = right },
	}

	-- PARAMETER: style
	wsa:addRow {
		{ tag = 'th', content = 'Style', colspan = left },
		{ tag = 'argd', content = 'style_display', colspan = right },
	}

	-- PARAMETER: target
	wsa:addRow {
		{ tag = 'th', content = 'Target', colspan = left },
		{ tag = 'argd', content = 'target_disp', colspan = right },
	}

	-- PARAMETER: adrenaline
	wsa:addRow {
		{ tag = 'th', content = '[[Adrenaline]]', colspan = left },
		{ tag = 'argd', content = 'adrenaline', colspan = right },
	}

	-- PARAMETER: weapon
	wsa:addRow {
		{ tag = 'th', content = '<span class="hover-text noprint" title="List does not include augmented and cosmetic dyed variants">Weapon(s)</span>', colspan = left },
		{ tag = 'argd', content = 'weapon', colspan = right },
	}

	-- PARAMETER: damage
	wsa:addRow {
		{ tag = 'th', content = '<span class="hover-text noprint" title="Average ability damage without any modifiers against a single target, including critical strikes where appropriate">Average damage</span>', colspan = left },
		{ tag = 'argd', content = 'damage', colspan = right },
	}

	-- PARAMETER: Cooldown
	wsa:addRow {
		{ tag = 'th', content = '[[Abilities#Cooldown|Cooldown]]', colspan = left },
		{ tag = 'argd', content = 'cooldown', colspan = right },
	}
		:pad(20)

	-- Description subheader
	wsa:addRow { { tag = 'th', content = 'Description', colspan = '20', class = 'description-header infobox-subheader' } }
	wsa:addRow {
		{ tag = 'argd', content = 'description', colspan = '20' },
	}

	-- Requirements subheader
	if wsa:paramDefined('requirements') then
		-- PARAMETER: requirements
		wsa:addRow { { tag = 'th', content = 'Requirements', colspan = '20', class = 'description-header infobox-subheader' } }
		wsa:addRow {
			{ tag = 'argd', content = 'requirements', colspan = '20' },
		}
	end

	-- Animation subheader
	if wsa:paramDefined('anim') and (wsa:param('anim') ~= "None") then
		wsa:addRow { { tag = 'th', content = 'Animation', colspan = '20', class = 'animation-header infobox-subheader' } }
		wsa:addRow {
			{ tag = 'argd', content = 'anim', class = 'infobox-image infobox-full-width-content', colspan = '20' },
		}
	end

	-- PARAMETER: sfx
	if wsa:paramDefined('sfx') and (wsa:param('sfx') ~= "None") then
		wsa:addRow { { tag = 'th', content = 'Sound effect', colspan = '20', class = 'sfx-header infobox-subheader' } }
		wsa:addRow {
			{ tag = 'argd', content = 'sfx', class = 'infobox-full-width-content infobox-media-player', colspan = '20' },
		}
		-- PARAMETER: sfx2
		if wsa:paramDefined('sfx2') then
			wsa:addRow {
				{ tag = 'argd', content = 'sfx2', class = 'infobox-full-width-content infobox-media-player', colspan = '20' },
			}
		end
	end

	-- Advanced data
	wsa:addRow {
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
		meta = { addClass = 'advanced-data' },
	}
		:pad(20, 'advanced-data')
	-- PARAMETER: links
		:addRow {
			{ tag = 'th', content = 'Links', colspan = left },
			{ tag = 'argd', content = 'chisel_links', colspan = right },
			meta = { addClass = 'advanced-data' },
		}
		:pad(20)

	wsa:finish()
	if onmain() then
		local a1 = wsa:param('all')
		local a2 = wsa:categoryData()
		wsa:wikitext(addcategories(wsa, a1, a2))
	end

	return wsa:tostring()
end

function damagearg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	if arg:lower() == "none" or arg:lower() == "no" then
		return "None"
	else
		return arg
	end
end

function styledisplay(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	return "[[Weapon Special Attack#" .. arg .. " special attacks|" .. arg .. "]]"
end

function targetbucket(arg)
	if infobox.isDefined(arg) then
		return arg
	end

	return nil
end

-- split items with multiple images for Bucket (e.g. [[File:Arrow 1.png]] [[File:Arrow 2.png]])
function image_bucket(arg)
	local _img = {}
	for i in string.gmatch(arg, "[Ff]ile:.-%.png") do
		table.insert(_img, i)
	end
	if #_img == 0 then
		return nil
	end
	return table.concat(_img, '&&SPLITPOINT&&')
end

-- split items with multiple weapons for Bucket (e.g. [[File:Arrow 1.png]] [[File:Arrow 2.png]])
function weapon_bucket(arg)
	local _wep = {}
	for i in string.gmatch(arg, "%[%[(.-)%]%]") do
		table.insert(_wep, i)
	end
	if #_wep == 0 then
		return nil
	end
	return table.concat(_wep, '&&SPLITPOINT&&')
end

function animarg(anim, animresize)
	local anim_lc = string.lower(anim or "")
	if anim_lc:match("(%.gif)$") then
		return string.format("[[File:%s|%spx|frameless]]", anim, infobox.isDefined(animresize) and animresize or "300")
	elseif anim_lc == "none" or anim_lc == "no" then
		return "None"
	end
	return nil
end

function sfxarg(arg)
	local arg_lc = string.lower(arg or "")
	if arg_lc:match("(%.ogg)$") or arg_lc:match("(%.mp3)$") or arg_lc:match("(%.wav)$") then
		local frame = mw.getCurrentFrame()
		return frame:expandTemplate{ title = 'Listen inline', args = { filename = arg } }
	elseif arg_lc == "none" or arg_lc == "no" then
		return "None"
	end
	return nil
end

function membersarg(arg)
	return (string.lower(arg) == 'yes' and 'Yes') or (string.lower(arg) == 'no' and 'No') or nil
end

function targetarg(arg)
	local target = string.lower(arg)
	if target == 'single' then
		return '[[File:Ability single-target.png|20px|Single-target ability]] Single-target'
	elseif target == 'multi' then
		return '[[File:Ability multi-target.png|20px|Multi-target ability]] Multi-target'
	elseif target == 'self' then
		return '[[File:Ability self-target.png|20px|Self-target ability]] Self-target'
	elseif target == 'area' then
		return '[[File:Ability area-target.png|20px|Area-target ability]] Area-target'
	elseif target == 'varies' then
		return 'Varies'
	else
		return nil
	end
end

function adrenalinearg(arg)
	if infobox.isDefined(arg) then
		if string.lower(arg) == "varies" then
			return "Varies"
		end

		local adr = tonumber(arg) or -math.huge
		return string.format(
			'<span class="text-%s">%s%s%%</span>',
			adr > 0 and "green" or adr == 0 and "blue" or "red",
			adr > 0 and "+" or "",
			adr ~= -math.huge and adr or arg
		)
	end

	return nil
end

function cooldownarg(arg)
	if infobox.isDefined(arg) and tonumber(arg) then
		return '[[File:Ability timer.png|20px]]' .. arg .. ' seconds (' .. round(arg / 0.6) .. ' ticks)'
	end
	return nil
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

-- Parsers to set relevant params in the json
local function channeledbucket(arg)
	if arg:find("[Cc]hannell?ed") then
		return true
	end
	return false
end

local function cancritbucket(arg)
	if arg:find("Cannot critically strike") then
		return false
	end
	return true
end

-- bucket JSON
local function to_json_value(value, default)
	if infobox.isDefined(value) then
		return value
	else
		return default
	end
end

function buffarg(arg)
	if infobox.isDefined(arg) then
		local b = bucket('infobox_buff').select('page_name', 'id')
		local pns = {}
		local orq = {}
		for pn in mw.text.gsplit(arg, ';') do
			pn = mw.text.trim(pn)
			table.insert(orq, {'page_name', pn})
			pns[pn] = -1
		end
		b.where(bucket.Or(orq))
		local res = b.run()
		for _,val in ipairs(res) do
			pns[val.page_name] = val.id
		end
		local out = {}
		for k,v in pairs(pns) do
			table.insert(out, {pagename=k, id=v})
		end
		return out
	end
	return nil
end

-- bucket JSON
function bucketarg(name, image, members, style, requirements, target, adrenaline, weapon, damage, cooldown, description, anim, sfx, removal, buff)
	local toJSON = {
		name = to_json_value(name),
		image = to_json_value(image),
		members = to_json_value(members),
		style = to_json_value(style),
		level = to_json_value(level),
		skill_others = to_json_value(skill_others),
		requirements = to_json_value(requirements),
		target = to_json_value(target),
		adrenaline = to_json_value(adrenaline),
		weapon = to_json_value(weapon),
		damage = to_json_value(damage),
		cooldown = to_json_value(cooldown),
		description = to_json_value(description),
		anim = to_json_value(anim),
		sfx = to_json_value(sfx),
		removal = to_json_value(removal),
		buffs = to_json_value(buff, nil)
	}

	return mw.text.killMarkers(mw.text.jsonEncode(toJSON))
end

function addcategories(ibox, args, catargs)
	local ret = { 'Weapon special attacks' }

	local cat_map = {
		-- Added if the parameter has content
		defined = {},
		-- Added if the parameter has no content
		notdefined = {
			anim = 'Weapon special attacks missing animation',
			sfx = 'Weapon special attacks missing sound effect',
			damage = 'Weapon special attacks missing damage',
			cooldown = 'Weapon special attacks missing cooldown',
		},
		notdefined_notexclusive = {
			release = 'Needs release date',
		},
		-- Parameters that have text
		-- map a category to a value
		grep = {
		}
	}

	table.insert(ret, (args.style.d:gsub("^%l", string.upper)) .. " special attacks")

	-- Run and add mapped categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret, v)
		end
	end
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret, v)
		end
	end

	-- searches
	for n, v in pairs(cat_map.grep) do
		for m, w in pairs(v) do
			if args[n] then
				local val = args[n].d
				if infobox.isDefined(val) and string.find(string.lower(tostring(val) or ''), m) then
					table.insert(ret, w)
				end
				if args[n].switches then
					for _, x in ipairs(args[n].switches) do
						if infobox.isDefined(x) and string.find(string.lower(tostring(x)), m) then
							table.insert(ret, w)
						end
					end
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

return p