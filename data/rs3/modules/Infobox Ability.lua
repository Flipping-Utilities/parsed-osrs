local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean
local skillpic = require('Module:Skill clickpic')._main
local yesno = require('Module:Yesno')
local round = require('Module:Number')._round
local targetbucket, imgarg, damagearg, membersarg, skillothersarg, leveldisplay, typearg, typedisplay, typebucket
local targetarg, basicattackarg, animarg, sfxarg, adrenalinearg, cooldownarg, skilldisplay
local iddisp, idbucket, make_chisel_links, bucketarg, addcategories

local left = '8'
local right = '12'

local ability_types = {
	-- 0, 1
	basic = { display = 'Basic', bucket = 'Basic', category = 'Basic abilities' },
	-- 2
	enhanced = { display = 'Enhanced', bucket = 'Enhanced', category = 'Enhanced abilities' },
	-- 3
	threshold = { display = 'Threshold', bucket = 'Threshold', category = 'Threshold abilities' },
	-- 4
	ultimate = { display = 'Ultimate', bucket = 'Ultimate', category = 'Ultimate abilities' },
	-- 5
	special = { display = 'Special', bucket = 'Special', category = 'Special abilities' },
	-- 6
	passive = { display = 'Passive', bucket = 'Passive', category = 'Passive abilities' },
	-- 7
	utility = { display = 'Utility', bucket = 'Utility', category = 'Utility abilities' },
}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local ability = infobox.new(args)

	ability:defineParams {
		{ name = 'name', func = 'name' }, -- Module.Infobox default
		{ name = 'image', func = { name = imgarg, params = { 'image' }, flag = 'd' } },
		{ name = 'release', func = 'release' }, -- Module.Infobox default
		{ name = 'removal', func = 'removal' }, -- Module.Infobox default
		{ name = 'members', func = { name = membersarg, params = { 'members' }, flag = { 'p' } } },
		{ name = 'skill', func = { name = 'has_content', params = { 'skill' }, flag = { 'p' } } },
		{ name = 'skill_display', func = { name = skilldisplay, params = { 'skill' }, flag = { 'd' } } },
		{ name = 'level', func = 'numbers' },
		-- maximum 5 currently for all kinds of requirements
		{ name = 'skill1lvl', func = 'numbers' },
		{ name = 'skill2lvl', func = 'numbers' },
		{ name = 'skill3lvl', func = 'numbers' },
		{ name = 'skill4lvl', func = 'numbers' },
		{ name = 'skill5lvl', func = 'numbers' },
		{ name = 'skill_others', func = { name = skillothersarg, params = { 'skill1', 'skill1lvl', 'skill2', 'skill2lvl', 'skill3', 'skill3lvl', 'skill4', 'skill4lvl', 'skill5', 'skill5lvl' }, flag = 'd' } },
		{ name = 'level_display', func = { name = leveldisplay, params = { 'skill', 'level', 'skill_others' }, flag = { 'd' } } },
		{ name = 'requirements', func = 'has_content' },
		{ name = 'type', func = { name = typearg, params = { 'type' }, flag = { 'p' } } },
		{ name = 'type_display', func = { name = typedisplay, params = { 'type' }, flag = { 'd' } } },
		{ name = 'type_bucket', func = { name = typebucket, params = { 'type' }, flag = { 'd' } } },
		{ name = 'basic_attack', func = { name = basicattackarg, params = { 'basic_attack' }, flag = { 'p' } } },
		{ name = 'target_disp', func = { name = targetarg, params = { 'target' }, flag = { 'p' } } },
		{ name = 'target_bucket', func = { name = targetbucket, params = { 'target' }, flag = { 'd' } } },
		{ name = 'adrenaline', func = { name = adrenalinearg, params = { 'adrenaline' }, flag = { 'p' } } },
		{ name = 'equipment', func = 'has_content' },
		{ name = 'damage', func = { name = damagearg, params = { 'damage' }, flag = { 'p' } } },
		{ name = 'cooldown', func = { name = cooldownarg, params = { 'cooldown' }, flag = { 'p' } } },
		{ name = 'description', func = { name = 'has_content', params = { 'description' }, flag = { 'p' } } },
		{ name = 'anim', func = { name = animarg, params = { 'anim', 'animresize' }, flag = { 'p', 'p' } } },
		{ name = 'animresize', func = 'has_content' },
		{ name = 'sfx', func = { name = sfxarg, params = { 'sfx' }, flag = { 'p' } } },
		{ name = 'sfx2', func = { name = sfxarg, params = { 'sfx2' }, flag = { 'p' } } },
		{ name = 'buff', func = { name = buffarg, params = { 'buff' }, flag = { 'd' } } },
		{ name = 'id', func = { name = iddisp, params = { 'id' }, flag = 'p' } },
		{ name = 'id_bucket', func = { name = idbucket, params = { 'id' }, flag = 'p' } },
		{ name = 'chisel_links', func = { name = make_chisel_links, params = { 'id_bucket', 'name' }, flag = 'd' } },
		{ name = 'bucketarg', func = { name = bucketarg, params = {
			'name', 'image', 'members', 'skill', 'level', 'skill_others', 'requirements', 'type_bucket', 'basic_attack', 'target',
			'adrenaline', 'equipment', 'damage', 'cooldown', 'description', 'anim', 'sfx', 'id', 'removal', 'buff' },
			flag = 'd' } },
	}

	ability:useBucket('infobox_ability', {
		members = 'is_members_only',
		name = 'name',
		skill = 'skill',
		level = 'level',
		type_bucket = 'type',
		target_bucket = 'target',
		bucketarg = 'json',
		id_bucket = 'struct_id',
	})

	ability:useBucket('struct_id', {
		id_bucket = 'id',
	})

	ability:create()
	ability:cleanParams()
	ability:addButtonsCaption()

	ability:defineLinks()

	ability:defineName('Infobox Ability')
	ability:addClass('infobox-ability')

	-- PARAMETER: name
	ability:addRow {
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' },
	}
		:pad(20)

	-- PARAMETER: image
	ability:addRow {
		{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' },
	}
		:pad(20)

	-- PARAMETER: release
	-- (update included automatically by infobox)
	ability:addRow {
		{ tag = 'th', content = 'Release', colspan = left },
		{ tag = 'argd', content = 'release', colspan = right },
	}

	-- PARAMETER: removal
	-- (update included automatically by infobox)
	if ability:paramDefined('removal') then
		ability:addRow {
			{ tag = 'th', content = 'Removal', colspan = left },
			{ tag = 'argd', content = 'removal', colspan = right },
		}
	end

	-- PARAMETER: members
	ability:addRow {
		{ tag = 'th', content = '[[Members]]', colspan = left },
		{ tag = 'argd', content = 'members', colspan = right },
	}

	-- PARAMETER: skill
	ability:addRow {
		{ tag = 'th', content = '[[Abilities|Skill]]', colspan = left },
		{ tag = 'argd', content = 'skill_display', colspan = right },
	}

	-- PARAMETER: level
	ability:addRow {
		{ tag = 'th', content = 'Level', colspan = left },
		{ tag = 'argd', content = 'level_display', colspan = right },
	}

	-- PARAMETER: type
	ability:addRow {
		{ tag = 'th', content = 'Type', colspan = left },
		{ tag = 'argd', content = 'type_display', colspan = right },
	}

	if ability:param('basic_attack') == 'Yes' then
		ability:addRow {
			{ tag = 'th', content = '[[Basic attacks|Basic attack]]', colspan = left },
			{ tag = 'td', content = 'Yes', colspan = right },
		}
	end

	-- PARAMETER: target
	ability:addRow {
		{ tag = 'th', content = 'Target', colspan = left },
		{ tag = 'argd', content = 'target_disp', colspan = right },
	}

	-- PARAMETER: adrenaline
	ability:addRow {
		{ tag = 'th', content = '[[Adrenaline]]', colspan = left },
		{ tag = 'argd', content = 'adrenaline', colspan = right },
	}

	-- PARAMETER: equipment
	ability:addRow {
		{ tag = 'th', content = 'Equipment', colspan = left },
		{ tag = 'argd', content = 'equipment', colspan = right },
	}

	-- PARAMETER: damage
	ability:addRow {
		{ tag = 'th', content = '<span class="hover-text noprint" title="Average ability damage without any modifiers against a single target, including critical strikes where appropriate">Average damage</span>', colspan = left },
		{ tag = 'argd', content = 'damage', colspan = right },
	}

	-- PARAMETER: Cooldown
	ability:addRow {
		{ tag = 'th', content = '[[Abilities#Cooldown|Cooldown]]', colspan = left },
		{ tag = 'argd', content = 'cooldown', colspan = right },
	}
		:pad(20)

	-- Description subheader
	ability:addRow { { tag = 'th', content = 'Description', colspan = '20', class = 'description-header infobox-subheader' } }
	ability:addRow {
		{ tag = 'argd', content = 'description', colspan = '20' },
	}

	-- Requirements subheader
	if ability:paramDefined('requirements') then
		-- PARAMETER: requirements
		ability:addRow { { tag = 'th', content = 'Requirements', colspan = '20', class = 'description-header infobox-subheader' } }
		ability:addRow {
			{ tag = 'argd', content = 'requirements', colspan = '20' },
		}
	end

	-- Animation subheader
	if ability:paramDefined('anim') and (ability:param('anim') ~= "None") then
		ability:addRow { { tag = 'th', content = 'Animation', colspan = '20', class = 'animation-header infobox-subheader' } }
		ability:addRow {
			{ tag = 'argd', content = 'anim', class = 'infobox-image infobox-full-width-content', colspan = '20' },
		}
	end

	-- PARAMETER: sfx
	if ability:paramDefined('sfx') and (ability:param('sfx') ~= "None") then
		ability:addRow { { tag = 'th', content = 'Sound effect', colspan = '20', class = 'sfx-header infobox-subheader' } }
		ability:addRow {
			{ tag = 'argd', content = 'sfx', class = 'infobox-full-width-content infobox-media-player', colspan = '20' },
		}
		-- PARAMETER: sfx2
		if ability:paramDefined('sfx2') then
			ability:addRow {
				{ tag = 'argd', content = 'sfx2', class = 'infobox-full-width-content infobox-media-player', colspan = '20' },
			}
		end
	end

	-- Advanced data
	ability:addRow {
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
		meta = { addClass = 'advanced-data' },
	}
		:pad(20, 'advanced-data')
	-- PARAMETER: id
		:addRow {
			{ tag = 'th', content = 'Struct ID', colspan = left },
			{ tag = 'argd', content = 'id', colspan = right },
			meta = { addClass = 'advanced-data' },
		}
	-- PARAMETER: links
		:addRow {
			{ tag = 'th', content = 'Links', colspan = left },
			{ tag = 'argd', content = 'chisel_links', colspan = right },
			meta = { addClass = 'advanced-data' },
		}
		:pad(20)

	ability:finish()
	if onmain() then
		local a1 = ability:param('all')
		local a2 = ability:categoryData()
		ability:wikitext(addcategories(ability, a1, a2))
	end

	return ability:tostring()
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

function skilldisplay(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	return "[[" .. arg .. " abilities|" .. arg .. "]]"
end

function targetbucket(arg)
	if infobox.isDefined(arg) then
		return arg
	end

	return nil
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg { file = arg, width = 40, height = 40 }
	end
	return nil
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

function skillothersarg(skill1, level1, skill2, level2, skill3, level3, skill4, level4, skill5, level5)
	if not infobox.isDefined(skill1) or not infobox.isDefined(level1) then
		return nil
	end

	local skills = { { name = skill1, level = level1 } }

	if not infobox.isDefined(skill2) or not infobox.isDefined(level2) then
		return skills
	end
	table.insert(skills, { name = skill2, level = level2 })

	if not infobox.isDefined(skill3) or not infobox.isDefined(level3) then
		return skills
	end
	table.insert(skills, { name = skill3, level = level3 })

	if not infobox.isDefined(skill4) or not infobox.isDefined(level4) then
		return skills
	end
	table.insert(skills, { name = skill4, level = level4 })

	if not infobox.isDefined(skill5) or not infobox.isDefined(level5) then
		return skills
	end
	table.insert(skills, { name = skill5, level = level5 })
end

local function skillothersdisp(skill_pics, skills)
	for _, v in ipairs(skills) do
		skill_pics = skill_pics .. '<li>' .. skillpic(v.name, v.level, true) .. '</li>'
	end
end

function leveldisplay(main_skill, main_level, skills)
	if not infobox.isDefined(main_skill) then
		return nil
	end

	if main_skill == 'Melee' then
		main_skill = 'Attack'
	end

	-- One main skill is required
	if not infobox.isDefined(skills) then
		return skillpic(main_skill, main_level, true)
	end

	if infobox.isDefined(main_level) then
		local skill_pics = '<ul><li>' .. skillpic(main_skill, main_level, true) .. '</li>'
		skillothersdisp(skill_pics, skills)
		return skill_pics .. '</ul>'
	elseif #skills == 1 then
		local skill1 = skills[1]
		return skillpic(skill1.name, skill1.level, true)
	else
		local skill_pics = '<ul>'
		skillothersdisp(skill_pics, skills)
		return skill_pics .. '</ul>'
	end
end

function typearg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	local type = ability_types[string.lower(arg)]
	if type == nil then
		return nil
	end

	return type
end

function typedisplay(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	return arg.display
end

function typebucket(type)
	if not infobox.isDefined(type) then
		return nil
	end

	return type.bucket
end

function basicattackarg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	if yesno(arg, false) then
		return 'Yes'
	else
		return nil
	end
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

function iddisp(id)
	if infobox.isDefined(id) then
		if id:lower() ~= 'no' and id:lower() ~= 'none' then
			local r = string.gsub(id, ', *', ', ')
			return r
		elseif id:lower() == 'no' or id:lower() == 'none' then
			return 'None'
		end
	end
	return nil
end

function idbucket(id)
	if infobox.isDefined(id) and id:lower() ~= 'no' and id:lower() ~= 'none' then
		local r = string.gsub(id, ', *', infobox.splitpoint)
		return r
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
function bucketarg(name, image, members, skill, level, skill_others, requirements, ability_type, basic_attack, target, adrenaline, equipment, damage, cooldown, description, anim, sfx, id, removal, buff)
	local toJSON = {
		name = to_json_value(name),
		image = to_json_value(image),
		members = to_json_value(members),
		skill = to_json_value(skill),
		level = to_json_value(level),
		skill_others = to_json_value(skill_others),
		requirements = to_json_value(requirements),
		type = to_json_value(ability_type),
		basic_attack = basic_attack == 'Yes',
		target = to_json_value(target),
		adrenaline = to_json_value(adrenaline),
		equipment = to_json_value(equipment),
		damage = to_json_value(damage),
		cooldown = to_json_value(cooldown),
		description = to_json_value(description),
		anim = to_json_value(anim),
		sfx = to_json_value(sfx),
		id = to_json_value(id),
		removal = to_json_value(removal),
		buffs = to_json_value(buff, nil)
	}

	return mw.text.killMarkers(mw.text.jsonEncode(toJSON))
end

function addcategories(ibox, args, catargs)
	local ret = { 'Abilities' }

	local cat_map = {
		-- Added if the parameter has content
		defined = {},
		-- Added if the parameter has no content
		notdefined = {
			id = 'Abilities missing id',
			anim = 'Abilities missing animation',
			sfx = 'Abilities missing sound effect',
			damage = 'Abilities missing damage',
			cooldown = 'Abilities missing cooldown',
			type = 'Abilities missing type',
			skill = 'Abilities missing skill',
			level = 'Abilities missing level',
		},
		notdefined_notexclusive = {
			release = 'Needs release date',
		},
		-- Parameters that have text
		-- map a category to a value
		grep = {
			basic_attack = { yes = 'Basic attacks' },
		},
	}

	if args.type.d then
		table.insert(ret, args.type.d.category)
	end

	if string.find(string.lower(args.name.d), "conjure") then
		table.insert(ret, "Conjuration abilities")
	end

	table.insert(ret, (args.skill.d:gsub("^%l", string.upper)) .. " abilities")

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