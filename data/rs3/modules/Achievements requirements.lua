local p = {}

local achUtil = require("Module:Achievement util")
local arr_map = require("Module:Array").map
local arr_insert = require('Module:Array').insert
local arr_len = require("Module:Array").len
local yesno = require('Module:Yesno')
local userError = require("Module:User error")
local skillreq = require('Module:Skill clickpic')._req
local lang = mw.language.getContentLanguage()

p.skill_names = {
	agility = 'Agility',
	archaeology = 'Archaeology',
	attack = 'Attack',
	constitution = 'Constitution',
	construction = 'Construction',
	cooking = 'Cooking',
	crafting = 'Crafting',
	defence = 'Defence',
	divination = 'Divination',
	dungeoneering = 'Dungeoneering',
	farming = 'Farming',
	firemaking = 'Firemaking',
	fishing = 'Fishing',
	fletching = 'Fletching',
	herblore = 'Herblore',
	hunter = 'Hunter',
	invention = 'Invention',
	magic = 'Magic',
	mining = 'Mining',
	necromancy = 'Necromancy',
	prayer = 'Prayer',
	ranged = 'Ranged',
	runecrafting = 'Runecrafting',
	slayer = 'Slayer',
	smithing = 'Smithing',
	strength = 'Strength',
	summoning = 'Summoning',
	thieving = 'Thieving',
	woodcutting = 'Woodcutting',
}

p.non_skill_names = {
	['combat level'] = 'combat level',
	['total level'] = 'total level',
	['quest points'] = 'quest points',
}

-- Special cases where we don't want to append the suffix
local special_set = {
	achievement = {
		["Achievements with a RuneScore of 0"] = "Category:Achievements with a RuneScore of 0"
	},
	quest = {
	}
}

-- Define excluded categories by type
local excluded_categories = {
	achievement = {
		"Inactive achievements",
		"Milestone achievements"
	},
	quest = {
		"Removed content",
		"Future content",
		"Beta content",
	}
}

local bucket_sources = {
	achievement = {
		requirement = "achievement_requirement",
		main = "achievement",
	},
	quest = {
		requirement = "quest_requirement",
		main = "quest",
	},
}

local boostable_tmpl = (function()
	local frame = mw.getCurrentFrame()
	return {
		yes = frame:expandTemplate { title = 'Boostable', args = { 'yes' } },
		no = frame:expandTemplate { title = 'Boostable', args = { 'no' } },
	}
end)()

local function format_category(category_type, category_name)
	local set_cat = special_set[category_type][category_name]
	if set_cat ~= nil then
		return { set_cat }
	else
		return { string.format("Category:%s %ss", category_name, category_type) }
	end
end

local function get_category_queries(args, category_type)
	if args[1] == nil then
		return nil
	end

	local parsed_categories = {}
	for _, category_name in ipairs(args) do
		table.insert(parsed_categories, format_category(category_type, category_name))
	end

	return parsed_categories
end

local function get_name_queries(args)
	if args[1] == nil then
		return nil
	end

	local parsed_names = {}
	for _, name in ipairs(args) do
		table.insert(parsed_names, { page_name_sub = name })
	end

	return parsed_names
end

local function safe_decode_json(unit)
	if unit == nil then
		return nil
	end

	local jsg, content = pcall(mw.text.jsonDecode, unit)
	if not jsg then
		return {
			type = 'error',
			message = '`pcall(mw.text.jsonDecode, unit)` failed: ' .. content,
		}
	end
	return content
end

local function fetch_requirements(data_type, queries)
	if queries == nil then
		return {}
	end

	local excluded_cats_queries = {}
	for _, cat in ipairs(excluded_categories[data_type]) do
		table.insert(excluded_cats_queries, { bucket.Not("Category:" .. cat) })
	end

	local bucket_source = bucket_sources[data_type]
	local requirement_bucket = bucket_source.requirement
	local main_bucket = bucket_source.main
	local name_field = main_bucket .. '.name'
	local query = bucket(bucket_source.requirement)
		.select('page_name', 'regular', 'ironman', 'cgim', name_field)
		.join(main_bucket, main_bucket .. ".page_name_sub", requirement_bucket .. ".page_name_sub")
		.where(bucket.And(excluded_cats_queries))
		.where(bucket.Or(queries))
		.limit(5000)

	local requirements = query.run()
	return arr_map(requirements, function(requirement)
		return {
			page_name = requirement.page_name,
			name = requirement[name_field],
			regular = safe_decode_json(requirement.regular),
			ironman = safe_decode_json(requirement.ironman),
			cgim = safe_decode_json(requirement.cgim),
		}
	end)
end

local function flatten_requirement_unit(unit, page, skills, quests, achievements, intangible, or_units)
	unit.page = page

	if unit.type == 'and' then
		for _, subunit in ipairs(unit.units) do
			flatten_requirement_unit(subunit, page, skills, quests, achievements, intangible, or_units)
		end
	elseif unit.type == 'or' then
		table.insert(or_units, unit)
	elseif unit.type == 'skill' then
		unit.level = tonumber(unit.level) or 0
		table.insert(skills, unit)
	elseif unit.type == 'quest' then
		table.insert(quests, unit)
	elseif unit.type == 'achievement' then
		table.insert(achievements, unit)
	elseif unit.type == 'intangible' then
		-- free text
		table.insert(intangible, unit)
	end
end

local function include_same_requirement(unit, skills, quests, achievements)
	if unit.type == 'and' then
		local result = false
		for _, subunit in ipairs(unit.units) do
			result = result and include_same_requirement(subunit, skills, quests, achievements)
		end
	elseif unit.type == 'or' then
		local result = false
		for _, subunit in ipairs(unit.units) do
			result = result or include_same_requirement(subunit, skills, quests, achievements)
		end
	elseif unit.type == 'skill' then
		local skill = skills[unit.name]
		if skill ~= nil then
			if skill['false'] ~= nil and skill['false'].level >= unit.level then
				return true
			elseif skill['nil'] ~= nil and skill['nil'].level >= unit.level and unit.boostable ~= false then
				return true
			end
		end

		return false
	elseif unit.type == 'quest' then
		local quest = quests[unit.name]
		if quest ~= nil then
			if #quest[false] > 0 then
				return true
			elseif unit.partial and #quest[true] > 0 then
				return true
			end
		end

		return false
	elseif unit.type == 'achievement' then
		return achievements[unit.name] ~= nil
	elseif unit.type == 'intangible' then
		return false
	end
end

local function consolidate_requirements(requirements)
	local skill_units = {}
	local quest_units = {}
	local achievement_units = {}
	local intangible_units = {}
	local or_units = {}

	for _, requirement in ipairs(requirements) do
		local page = { link = requirement.page_name, display = requirement.name }

		if requirement.regular then
			flatten_requirement_unit(requirement.regular, page,
				skill_units, quest_units, achievement_units, intangible_units, or_units)
		end
	end

	local compacted_skills = {}
	for _, unit in ipairs(skill_units) do
		local skill_name = unit.name
		local skill_boostable = tostring(unit.boostable)
		local skill_level = unit.level

		local current_skill = compacted_skills[skill_name]
		if current_skill == nil then
			compacted_skills[skill_name] = {
				['true'] = { level = 0, page = {} },
				['false'] = { level = 0, page = {} },
				['nil'] = { level = 0, page = {} }
			}
			local cs = compacted_skills[skill_name][skill_boostable]
			cs.page = { unit.page }
			cs.level = skill_level
		else
			local cs = current_skill[skill_boostable]
			if cs.level < skill_level then
				cs.page = { unit.page }
				cs.level = skill_level
			elseif cs.level == skill_level then
				table.insert(cs.page, unit.page)
			end
		end
	end

	for _, skill in pairs(compacted_skills) do
		local level_boostable = skill['true'].level
		local level_not_boostable = skill['false'].level
		local level_unknown = skill['nil'].level

		if level_unknown == level_not_boostable and level_unknown ~= 0 then
			-- merge unknown to not boostable
			arr_insert(skill['false'].page, skill['nil'].page, true)
		elseif level_unknown > level_not_boostable then
			-- delete not boostable
			skill['false'] = nil
		else
			-- delete unknown
			skill['nil'] = nil
		end

		if level_boostable <= level_not_boostable or level_boostable <= level_unknown then
			-- delete boostable
			skill['true'] = nil
		end
	end

	local compacted_quests = {}
	for _, unit in ipairs(quest_units) do
		local quest_name = unit.name
		local quest_partial = unit.partial

		local current_quest = compacted_quests[quest_name]
		if current_quest == nil then
			compacted_quests[quest_name] = { [true] = {}, [false] = {}, link = unit.page_name, icon = unit.icon }
			compacted_quests[quest_name][quest_partial] = { unit.page }
		else
			table.insert(current_quest[quest_partial], unit.page)
		end
	end

	local compacted_achievements = {}
	for _, unit in ipairs(achievement_units) do
		local achievement_name = unit.name
		local current_achievement = compacted_achievements[achievement_name]
		if current_achievement == nil then
			compacted_achievements[achievement_name] = { pages = { unit.page }, link = unit.page_name, icon = unit.icon }
		else
			table.insert(current_achievement.pages, unit.page)
		end
	end

	local compacted_intangible = {}
	for _, unit in ipairs(intangible_units) do
		local intangible_content = unit.content
		local current_intangible = compacted_intangible[intangible_content]
		if current_intangible == nil then
			compacted_intangible[intangible_content] = { unit.page }
		else
			table.insert(compacted_intangible, unit.page)
		end
	end

	local filtered_or_units = {}
	for _, unit in ipairs(or_units) do
		if not include_same_requirement(unit, compacted_skills, compacted_quests, compacted_achievements) then
			table.insert(filtered_or_units, unit)
		end
	end

	return compacted_skills, compacted_quests, compacted_achievements, compacted_intangible, filtered_or_units
end

local function display_requirement_content(unit)
	if unit.type == 'skill' then
		local content = skillreq(unit.name, unit.level)
		if unit.boostable == true then
			content = content .. ' ' .. boostable_tmpl.yes
		elseif unit.boostable == false then
			content = content .. ' ' .. boostable_tmpl.no
		end

		return content
	elseif unit.type == 'quest' then
		local link = '&nbsp;[[' .. unit.page_name .. '|' .. unit.name .. ']]'
		if unit.icon then
			link = '[[File:' .. unit.icon .. '|link=' .. unit.page_name .. '|21x21px]]' .. link
		end

		local content = mw.html.create('span')
			:addClass('achievement-req-quest')
			:attr('data-quest', unit.name)
			:wikitext(link)

		if unit.partial then
			content:attr('data-partial', 'true')
			content:wikitext(' (partial)')
		end

		return content
	elseif unit.type == 'achievement' then
		local link = '&nbsp;[[' .. unit.page_name .. '|' .. unit.name .. ']]'
		if unit.icon then
			link = '[[File:' .. unit.icon .. '|link=' .. unit.page_name .. '|21x21px]]' .. link
		end

		local content = mw.html.create('span')
			:addClass('achievement-req-achievement')
			:attr('data-achievement', unit.name)
			:wikitext(link)

		return content
	elseif unit.type == 'intangible' then
		local content = mw.html.create('span')
			:addClass('achievement-req-intangible')
			:wikitext(unit.content)
		return content
	end
end

local function display_requirement_unit(arg, parent_node, parent_type)
	if arg.type == 'and' then
		local ul = parent_node:tag('ul'):addClass('achievement-req-and')
		if parent_type == 'or' then
			ul:css('border-left', '1px dashed var(--transcript-border-color)')
		end
		for _, unit in ipairs(arg.units) do
			local li = ul:tag('li')
			display_requirement_unit(unit, li, arg.type)
		end
	elseif arg.type == 'or' then
		parent_node:wikitext('One of: ')
		local ul = parent_node:tag('ul'):addClass('achievement-req-or')
			:css('border-left', '1px dashed var(--transcript-border-color)')
		local unit_length = #arg.units
		for i, unit in ipairs(arg.units) do
			local li = ul:tag('li'):css('list-style', 'none')
			display_requirement_unit(unit, li, arg.type)
			if i < unit_length then
				li:wikitext(" ''or''")
			end
		end
	else
		parent_node:node(display_requirement_content(arg))
	end
end

local function get_requirements_by_type(args, data_type)
	local queries
	if yesno(args.category) == true then
		queries = get_category_queries(args, data_type)
	else
		queries = get_name_queries(args)
	end

	local requirements = fetch_requirements(data_type, queries)
	if arr_len(requirements) == 0 then
		return userError(string.format("No %s found matching these criteria.", data_type)) ..
			'[[Category:Erroneous parameter]]'
	end

	local skills, quests, achievements, intangible, or_units = consolidate_requirements(requirements)

	-- Build combined requirements list
	local ret = mw.html.create()
	local ul = ret:tag('ul')

	local skill_reqs = {}
	for name, skill in pairs(skills) do
		local content = {}
		if skill['nil'] ~= nil and skill['nil'].level > 0 then
			table.insert(content, skillreq(name, skill['nil'].level))
		end
		if skill['false'] ~= nil and skill['false'].level > 0 then
			table.insert(content, skillreq(name, skill['false'].level) .. ' ' .. boostable_tmpl.no)
		end
		if skill['true'] ~= nil and skill['true'].level > 0 then
			table.insert(content, skillreq(name, skill['true'].level) .. ' ' .. boostable_tmpl.yes)
		end

		table.insert(skill_reqs, { key = name, value = mw.text.listToText(content, ', ', ', and ') })
	end

	table.sort(skill_reqs, function(a, b)
		return a.key < b.key
	end)

	for _, req in ipairs(skill_reqs) do
		ul:tag('li'):node(req.value)
	end

	local quest_reqs = {}
	for name, quest in pairs(quests) do
		local link = '&nbsp;[[' .. quest.link .. '|' .. name .. ']]'
		if quest.icon then
			link = '[[File:' .. quest.icon .. '|link=' .. quest.link .. '|21x21px]]' .. link
		end

		local content = mw.html.create('span')
			:addClass('achievement-req-quest')
			:attr('data-quest', name)

		if #quest[false] == 0 and #quest[true] > 0 then
			link = link .. ' (partial)'
			content:attr('data-partial', 'true')
		end

		content:wikitext(link)
		table.insert(quest_reqs, { key = name, value = content })
	end

	table.sort(quest_reqs, function(a, b)
		return a.key < b.key
	end)

	for _, req in ipairs(quest_reqs) do
		ul:tag('li'):node(req.value)
	end

	local achievement_reqs = {}
	for name, achievement in pairs(achievements) do
		local link = '&nbsp;[[' .. achievement.link .. '|' .. name .. ']]'
		if achievement.icon then
			link = '[[File:' .. achievement.icon .. '|link=' .. achievement.link .. '|21x21px]]' .. link
		end

		local content = mw.html.create('span')
			:addClass('achievement-req-achievement')
			:attr('data-achievement', name)
			:wikitext(link)
		table.insert(achievement_reqs, { key = name, value = content })
	end

	table.sort(achievement_reqs, function(a, b)
		return a.key < b.key
	end)

	for _, req in ipairs(achievement_reqs) do
		ul:tag('li'):node(req.value)
	end

	for text, unit in pairs(intangible) do
		local content = mw.html.create('span')
			:addClass('achievement-req-intangible')
			:wikitext(text)

		ul:tag('li'):node(content)
	end

	for _, unit in ipairs(or_units) do
		local or_node = mw.html.create()
		or_node:wikitext('One of: ')

		local or_ul = or_node:tag('ul'):addClass('achievement-req-or')
			:css('border-left', '1px dashed var(--transcript-border-color)')
		local unit_length = #unit.units
		for i, subunit in ipairs(unit.units) do
			local li = or_ul:tag('li'):css('list-style', 'none')
			display_requirement_unit(unit, li, unit.type)
			if i < unit_length then
				li:wikitext(" ''or''")
			end
		end

		ul:tag('li'):node(or_node)
	end

	return tostring(ret)
end

function p.main(frame)
	local args = frame:getParent().args
	return get_requirements_by_type(args, "achievement")
end

return p