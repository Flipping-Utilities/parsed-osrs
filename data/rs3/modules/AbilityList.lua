local yesno = require('Module:Yesno')
local hc = require('Module:Paramtest').has_content
local skillpic = require('Module:Skill clickpic')._main
require("Module:Mw.html extension")

local p = {}

local mems_icons = {
	[false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
	[true] = "[[File:P2P icon.png|30px|center|link=Members|Members]]",
}

local function get_abilities(ability_cat, ability_type, ability_custom_cat, include_removed)
	local b = bucket('infobox_ability')
		.select('page_name', 'json', 'level')
		.where(bucket.Not('Category:Betas'))
		.orderBy('level', 'ASC')

	if not include_removed then
		b.where(bucket.Not('Category:Removed content'))
	end

	if hc(ability_cat) then
		b.where('Category:' .. ability_cat .. " abilities")
	end

	if hc(ability_type) then
		b.where('type', ability_type)
	end

	if hc(ability_custom_cat) then
		b.where('Category:' .. ability_custom_cat)
	end

	local data = b.run()

	local returnData = {}
	for _, result in ipairs(data) do
		local ability_data = mw.text.jsonDecode(result.json)
		local ability = {
			page = result["page_name"],
			name = ability_data["name"],
			image = ability_data["image"],
			members = ability_data["members"],
			skill = ability_data["skill"],
			level = ability_data["level"],
			skill_others = ability_data["skill_others"],
			type = ability_data["type"],
			target = ability_data["target"],
			adrenaline = ability_data["adrenaline"],
			equipment = ability_data["equipment"],
			damage = ability_data["damage"],
			cooldown = ability_data["cooldown"],
			description = ability_data["description"],
			sfx = ability_data["sfx"],
		}
		table.insert(returnData, ability)
	end

	table.sort(returnData, function(a1, a2)
		if a1.level == a2.level then
			return a1.name < a2.name
		elseif a1.level ~= nil and a2.level~=nil then
			return a1.level < a2.level
		else
			return a1.level==nil
		end
	end)

	return returnData
end

local function skillothersdisp(skill_pics, sort_values, skills)
	for _, v in ipairs(skills) do
		skill_pics = skill_pics .. '<li>' .. skillpic(v.name, v.level, true) .. '</li>'
		table.insert(sort_values, v.name)
		table.insert(sort_values, v.level)
	end
end

local function leveldisplay(main_skill, main_level, skills)
	if not main_skill == nil then
		return ''
	end

	if main_skill == 'Melee' then
		main_skill = 'Attack'
	end

	-- One main skill is required
	if skills == nil then
		return { skillpic(main_skill, main_level, true), attr = { ['sort-value'] = main_skill .. ' ' .. main_level } }
	end

	if main_level ~= nil then
		local skill_pics = '<ul><li>' .. skillpic(main_skill, main_level, true) .. '</li>'
		local sort_values = { main_skill, main_level }
		skillothersdisp(skill_pics, sort_values, skills)
		return { skill_pics .. '</ul>', attr = { ['sort-value'] = table.concat(sort_values, '') } }
	elseif #skills == 1 then
		local skill1 = skills[1]
		return { skillpic(skill1.name, skill1.level, true), attr = { ['sort-value'] = skill1.name .. ' ' .. skill1.level } }
	else
		local skill_pics = '<ul>'
		local sort_values = {}
		skillothersdisp(skill_pics, skills)
		return { skill_pics .. '</ul>', attr = { ['sort-value'] = table.concat(sort_values, '') } }
	end
end

local function build_table(frame, abilities, ability_type)
	local t = mw.html.create('table')

	t:addClass('wikitable sortable sticky-header')

	if not hc(ability_type) then
		t:addClass('align-right-1 align-left-2 align-center-3 align-left-4 align-center-5 align-left-6 align-center-7 align-center-8 align-left-9 align-left-10')
	else
		t:addClass('align-right-1 align-left-2 align-center-3 align-center-4 align-left-5 align-center-6 align-center-7 align-left-8 align-left-9')
	end

	local row = t:tr()
		:th { "Ability", attr = { colspan = 2 } }
		:th("Level")

	if not hc(ability_type) then
		row:th("Type")
	end

	row:th("Adrenaline")
		:th("Target")
		:th('Damage<sup class="hover-text noprint" style="border: 0;" title="Average ability damage without any modifiers against a single target">[?]</sup>')
		:th("Cooldown")
		:th("Equipment")
		:th("Description")
		:th("Members")

	for _, ability in ipairs(abilities) do
		local members = yesno(ability.members, nil)
		row = t:tr()
			:td(frame:expandTemplate { title = "Clean image", args = { file = ability.image, width = 30, height = 30 } })
			:td(string.format("[[%s|%s]]", ability.page, ability.name))

		local level_disp = leveldisplay(ability.skill, ability.level, ability.skill_others)
		row:td(level_disp)

		if not hc(ability_type) then
			row:td(ability.type)
		end

		row:td(ability.adrenaline)
			:td(ability.target)
			:IF(ability.damage and (ability.damage ~= "None"))
			:td(ability.damage)
			:ELSE()
			:na()
			:END()
			:td(ability.cooldown)
			:td(ability.equipment)
			:tdl(ability.description)
			:td(members ~= nil and mems_icons[members] or 'Unknown')
	end
	return t:allDone()
end

function p.main(frame)
	local args = frame:getParent().args
	local ability_cat = args[1]
	local ability_type = args.type
	local ability_custom_cat = args.cat
	local include_removed = yesno(args.removed, false)
	local abilities = get_abilities(ability_cat, ability_type, ability_custom_cat, include_removed)
	return build_table(frame, abilities, ability_type)
end

function p.all_table(frame)
	local abilities = get_abilities()
	return build_table(frame, abilities)
end

return p