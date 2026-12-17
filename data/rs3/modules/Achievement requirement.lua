local p = {}

local getArgs = require("Module:Arguments").getArgs
local yesno = require('Module:Yesno')
local arr_insert = require('Module:Array').insert
local has_content = require('Module:Paramtest').has_content
local userError = require("Module:User error")
local skillreq = require('Module:Skill clickpic')._req

local var = mw.ext.VariablesLua

local boostable_tmpl = (function()
	local frame = mw.getCurrentFrame()
	return {
		yes = frame:expandTemplate { title = 'Boostable', args = { 'yes' } },
		no = frame:expandTemplate { title = 'Boostable', args = { 'no' } },
		y = frame:expandTemplate { title = 'Boostable', args = { 'y' } },
		n = frame:expandTemplate { title = 'Boostable', args = { 'n' } },
	}
end)()

p.unit_id_pattern = '(AREQ%-%-.-%-QERA)'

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

-- Separate non-skill stat requirements handled via a dedicated whitelist
p.stat_names = {
	['combat level'] = 'combat level',
	['total level'] = 'total level',
	['quest points'] = 'quest points',
}

local function stat_unit(stat, level, notes)
	local found_stat = p.stat_names[stat:lower()]
	if found_stat == nil then
		return nil
	end

	level = tonumber(level)
	if level == nil then
		return nil
	end

	return {
		type = 'stat',
		name = found_stat,
		level = level,
		notes = has_content(notes) and mw.text.trim(notes) or nil,
	}
end

local function skill_unit(skill, level, boostable, notes)
	local found_skill = p.skill_names[skill:lower()]

	if found_skill == nil then
		return nil
	end

	level = tonumber(level)
	if level == nil then
		return nil
	end

	return {
		type = 'skill',
		name = found_skill,
		level = level,
		boostable = boostable,
		notes = has_content(notes) and mw.text.trim(notes) or nil,
	}
end

local function query_quest(name)
	local query = bucket("infobox_quest")
		.select('page_name', 'name', 'quest.icon')
		.join("quest", "quest.page_name_sub", "infobox_quest.page_name_sub")
		.where(bucket.Or({ 'page_name', name }, { 'name', name }))
		.where(bucket.Not('Category:Removed quests'))

	local bucketdata = query.run()
	if #bucketdata == 0 then
		return nil
	else
		return bucketdata[1]
	end
end

local function quest_unit(name, partial, notes)
	local quest = query_quest(name)
	if quest == nil then
		return nil
	end

	return {
		type = 'quest',
		name = quest.name,
		page_name = quest.page_name,
		icon = quest['quest.icon'],
		partial = partial,
		notes = has_content(notes) and mw.text.trim(notes) or nil,
	}
end

local function query_achievement(cheevo)
	local query = bucket("achievement")
		.select('page_name', 'name', 'icon', 'id')
		.where(bucket.Or({ 'page_name', cheevo }, { 'name', cheevo }))

	local bucketdata = query.run()
	if #bucketdata == 0 then
		return nil
	else
		return bucketdata[1]
	end
end

local function achievement_unit(cheevo, partial, notes)
	local achievement = query_achievement(cheevo)
	if achievement == nil then
		return nil
	end

	return {
		type = 'achievement',
		name = achievement.name,
		page_name = achievement.page_name,
		id = achievement.id,
		icon = achievement.icon,
		partial = partial,
		notes = has_content(notes) and mw.text.trim(notes) or nil,
	}
end

local function strip_link(arg)
	return string.gsub(string.gsub(arg, '%]%]', ''), '%[%[', '')
end

local function req_unit(args)
	local arg1 = args[1]
	if not has_content(arg1) then
		return nil
	end

	local req_name = strip_link(args.name or arg1)
	local req_num = tonumber(args.level) or tonumber(args[2]) or 1
	local req_boostable = yesno(args.boostable)
	if req_boostable == nil and args[3] ~= nil then
		req_boostable = args[3] == 'boostable'
	end
	local req_notes = args.notes or args[4]

	-- Check whether it is a stat first
	local ret = stat_unit(req_name, req_num, req_notes)
	if ret ~= nil then
		return ret
	end

	-- Check whether it is a skill
	ret = skill_unit(req_name, req_num, req_boostable, req_notes)
	if ret ~= nil then
		return ret
	end

	local req_partial = yesno(args.partial) or args[2] == 'partial'
	-- Check whether it is a quest
	ret = quest_unit(req_name, req_partial, req_notes)
	if ret ~= nil then
		return ret
	end

	-- Check whether it is an achievement
	ret = achievement_unit(req_name, req_partial, req_notes)
	if ret ~= nil then
		return ret
	end

	-- Potential free text
	return nil
end

local function save_unit(content)
	local ok, json_or_err = pcall(mw.text.jsonEncode, content)
	local json = json_or_err
	if not ok then
		json = mw.text.jsonEncode {
			type = 'error',
			message = '`pcall(mw.text.jsonEncode, content)` failed: ' .. tostring(json_or_err),
		}
	end

	local unit_id = 'AREQ--' .. mw.hash.hashValue('md5', json) .. '-QERA'
	var.vardefine(unit_id, json)
	return unit_id
end

local function parse_partial_completion(extra)
	if not has_content(extra) then
		return false, nil
	end

	-- Plain '(partial)'
	local idx, idx_end = extra:find('(partial)', 1, true)
	if idx ~= nil then
		return true, idx_end
	end

	-- Plain 'partial'
	idx, idx_end = extra:find('partial', 1, true)
	if idx ~= nil then
		return true, idx_end
	end

	-- Full completion (default)
	return false, nil
end

local function parse_quest_and_achievement_with_notes(name, extra)
	local partial, idx_end = parse_partial_completion(extra or '')
	local notes = (extra or ''):match('^%(? ?,? ?(.-)%)?$', idx_end and idx_end + 1 or nil)
	local ret = quest_unit(name, partial, notes)
	if ret ~= nil then
		return ret
	end

	return achievement_unit(name, partial, notes)
end

local function parse_skill_boostable(extra)
	if not has_content(extra) then
		return nil, nil
	end

	-- {{Boostable|yes}}
	local idx, idx_end = extra:find(boostable_tmpl.yes, 1, true)
	if idx ~= nil then
		return true, idx_end
	end

	-- {{Boostable|y}}
	idx, idx_end = extra:find(boostable_tmpl.y, 1, true)
	if idx ~= nil then
		return true, idx_end
	end

	-- {{Boostable|no}}
	idx, idx_end = extra:find(boostable_tmpl.no, 1, true)
	if idx ~= nil then
		return false, idx_end
	end

	-- {{Boostable|n}}
	idx, idx_end = extra:find(boostable_tmpl.n, 1, true)
	if idx ~= nil then
		return false, idx_end
	end

	-- Plain '(not boostable)'
	idx, idx_end = extra:find('(not boostable)', 1, true)
	if idx ~= nil then
		return false, idx_end
	end

	-- Plain 'not boostable'
	idx, idx_end = extra:find('not boostable', 1, true)
	if idx ~= nil then
		return false, idx_end
	end

	-- Plain '(boostable)'
	idx, idx_end = extra:find('(boostable)', 1, true)
	if idx ~= nil then
		return true, idx_end
	end

	-- Plain 'boostable'
	idx, idx_end = extra:find('boostable', 1, true)
	if idx ~= nil then
		return true, idx_end
	end

	-- (nb)
	idx, idx_end = extra:find('%([nN][bB]%)')
	if idx ~= nil then
		return false, idx_end
	end

	-- (b)
	idx, idx_end = extra:find('%([bB]%)')
	if idx ~= nil then
		return true, idx_end
	end

	-- Unknown
	return nil, nil
end

local function parse_skill_with_notes(level, skill, extra)
	local safe_extra = extra or ''
	local boostable, idx_end = parse_skill_boostable(safe_extra)
	local notes = safe_extra:match('^ ?,? ?(.-)$', idx_end and idx_end + 1 or nil)
	if notes ~= nil then
		notes = notes:gsub('^%( ?(.-) ?%)$', '%1')
	end
	return skill_unit(skill, level, boostable, notes)
end

local function parse_stat_with_notes(level, stat, extra)
	local notes = (extra or ''):match('^ ?,? ?(.-)$')
	if notes ~= nil then
		notes = notes:gsub('^%( ?(.-) ?%)$', '%1')
	end
	return stat_unit(stat, level, notes)
end

local function match_number_and_name(line)
	-- Attempt two-word names first (e.g. combat level, total level, quest points)
	local level, name, extra = line:match('^(%d+) ([a-zA-Z]+ [a-zA-Z]+) ?(.-)$')
	if level ~= nil and name ~= nil then
		local ret = parse_stat_with_notes(level, name, extra)
		if ret ~= nil then
			return ret
		end

		ret = parse_skill_with_notes(level, name, extra)
		if ret ~= nil then
			return ret
		end
	end

	-- Fall back to single-word skill matching and notes parsing
	level, name, extra = line:match('^(%d+) (%a+) ?(.-)$')
	if level ~= nil or name ~= nil then
		return parse_skill_with_notes(level, name, extra)
	end

	return nil
end

local function parse_req_unit(line)
	if not has_content(line) then
		return nil
	end

	-- Remove consecutive spaces
	line = line:gsub(' +', ' ')
	-- Remove '* ' pattern
	line = line:gsub('%* *', '')
	-- Remove bold pattern
	line = line:gsub("'''", '')
	-- Remove italic pattern
	line = line:gsub("''", '')

	-- Level stat or skill
	local ret = match_number_and_name(line)
	if ret ~= nil then
		return ret
	end

	-- {{Skillreq}}
	local level = line:match('data%-level=\"(%d+)\"')
	local skill = line:match('data%-skill=\"([a-zA-Z %-]+)\"')

	if level ~= nil and skill ~= nil then
		local skill_extra = line:match('</%a[%w%-]*> ?(.-)$')

		ret = parse_stat_with_notes(level, skill, skill_extra)
		if ret ~= nil then
			return ret
		end

		ret = parse_skill_with_notes(level, skill, skill_extra)
		if ret ~= nil then
			return ret
		end
	end

	-- Linked quest or achievement
	local link, link_extra = line:match('^%[%[([^|%[%]]*)|?[^%[%]]-%]%] ?(.-)$')
	if link ~= nil then
		ret = parse_quest_and_achievement_with_notes(link, link_extra)
		if ret ~= nil then
			return ret
		end
	end

	-- Quest or achievement (with notes)
	local partial_quest_name, partial_extra = line:match('^(.-) %((.-)%)$')
	if partial_quest_name ~= nil then
		ret = parse_quest_and_achievement_with_notes(partial_quest_name, partial_extra)
		if ret ~= nil then
			return ret
		end
	end

	-- Plain quest or achievement
	ret = quest_unit(line, false)
	if ret ~= nil then
		return ret
	end

	-- Check whether it is an achievement
	ret = achievement_unit(line)
	if ret ~= nil then
		return ret
	end

	-- Intangible
	return { type = 'intangible', content = line }
end

local function parse_req_units_from_string(arg)
	local units = {}

	-- Replace line breaks
	arg = arg:gsub('<br%s*/?>', '\n')
	for line in mw.text.gsplit(arg, '\n') do
		-- AREQ unit
		local unit_id = line:match(p.unit_id_pattern)
		if unit_id ~= nil then
			-- Retrieve the unit by ID
			local unit = p._get_unit(unit_id)
			table.insert(units, unit)
		else
			local unit = parse_req_unit(line)
			if unit ~= nil then
				table.insert(units, unit)
			end
		end
	end

	return units
end

local function parse_req_units_in_op(arg)
	local units = {}

	-- Replace line breaks
	arg = arg:gsub('<br%s*/?>', '\n')
	for line in mw.text.gsplit(arg, '\n') do
		-- AREQ unit
		local unit_id = line:match(p.unit_id_pattern)
		if unit_id ~= nil then
			-- Keep the unit ID
			table.insert(units, unit_id)
		else
			local unit = parse_req_unit(line)
			if unit ~= nil then
				table.insert(units, unit)
			end
		end
	end

	return units
end

local function req_op_or(args)
	local units = {}

	-- Group all content in an argument into an 'and' operator
	for _, arg in ipairs(args) do
		local subunits = parse_req_units_in_op(arg)

		local subunits_length = #subunits
		local content
		if subunits_length == 0 then
			-- Almost impossible
		elseif subunits_length == 1 then
			-- Fall back to single unit
			content = subunits[1]
		else
			-- Fall back to 'and' units
			content = {
				type = 'and',
				units = subunits,
			}
		end
		table.insert(units, content)
	end

	local unit_length = #units
	if unit_length == 0 then
		-- Almost impossible
		return nil
	elseif unit_length == 1 then
		-- Fall back to single unit
		return save_unit(units[1])
	else
		-- Multiple units
		local content = {
			type = 'or',
			units = units,
		}
		return save_unit(content)
	end
end

local function req_op_and(args)
	-- Potential single AREQ
	local unit = req_unit(args)
	if unit ~= nil then
		return save_unit(unit)
	end

	-- Potential free text
	local units = {}
	for _, arg in ipairs(args) do
		local subunits = parse_req_units_in_op(arg)
		arr_insert(units, subunits, true)
	end

	local unit_length = #units
	if unit_length == 0 then
		-- Almost impossible
		return nil
	elseif unit_length == 1 then
		-- Fall back to single unit
		return save_unit(units[1])
	else
		-- Multiple units
		local content = {
			type = 'and',
			units = units,
		}
		return save_unit(content)
	end
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	if yesno(args['or']) then
		return req_op_or(args)
	else
		return req_op_and(args)
	end
end

function p._get_unit(content)
	if type(content) == "string" then
		local unit = var.var(content)
		if not has_content(unit) then
			return {
				type = 'error',
				message = '`unit_id` is not found: ' .. content,
			}
		end

		local jsg
		jsg, content = pcall(mw.text.jsonDecode, unit)
		if not jsg then
			return {
				type = 'error',
				message = '`pcall(mw.text.jsonDecode, unit)` failed: ' .. content,
			}
		end
	end

	if content.type == 'or' or content.type == 'and' then
		for i, subunit in ipairs(content.units) do
			content.units[i] = p._get_unit(subunit)
		end
	end

	return content
end

function p._get_units_from_string(arg)
	local units = parse_req_units_from_string(arg)

	local unit_length = #units
	if unit_length == 0 then
		-- Almost impossible
		return nil
	elseif unit_length == 1 then
		-- Fall back to single unit
		return units[1]
	else
		-- Multiple units, fall back to 'and' unit
		return {
			type = 'and',
			units = units,
		}
	end
end

local function display_requirement_content(unit)
	if unit.type == 'skill' then
		local content = skillreq(unit.name, unit.level)
		if unit.boostable == true then
			content = content .. ' ' .. boostable_tmpl.y
		elseif unit.boostable == false then
			content = content .. ' ' .. boostable_tmpl.n
		end

		if unit.notes ~= nil then
			content = content .. ' (' .. unit.notes .. ')'
		end

		return content
	elseif unit.type == 'stat' then
		-- Follow standard skill requirement formatting
		local content = skillreq(unit.name, unit.level)
		if unit.notes ~= nil then
			content = content .. ' (' .. unit.notes .. ')'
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

		if unit.partial or unit.notes then
			content:attr('data-partial', 'true')

			if unit.partial and unit.notes ~= nil then
				content:wikitext(' (partial, ' .. unit.notes .. ')')
			elseif unit.partial then
				content:wikitext(' (partial)')
			elseif unit.notes ~= nil then
				content:wikitext(' (' .. unit.notes .. ')')
			end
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
			:attr('data-achievementid', unit.id)
			:wikitext(link)

		if unit.partial or unit.notes then
			content:attr('data-partial', 'true')

			if unit.partial and unit.notes ~= nil then
				content:wikitext(' (partial, ' .. unit.notes .. ')')
			elseif unit.partial then
				content:wikitext(' (partial)')
			elseif unit.notes ~= nil then
				content:wikitext(' (' .. unit.notes .. ')')
			end
		end
		return content
	elseif unit.type == 'intangible' then
		local content = mw.html.create('span')
			:addClass('achievement-req-intangible')
			:wikitext(unit.content)
		return content
	elseif unit.type == 'error' then
		local content = userError(unit.message)
		return content .. '[[Category:Erroneous parameter]]'
	end
end

local function create_requirement_ul(parent_node, class)
	return parent_node:tag('ul')
		:addClass(class)
		:css('margin-left', '1.6ch'):css('padding-left', '.9ch')
end

local function display_requirement_unit(arg, parent_node, parent_type)
	if arg.type == 'and' then
		local ul = create_requirement_ul(parent_node, 'achievement-req-and')
		if parent_type == 'or' then
			ul:css('border-left', '1px dashed var(--transcript-border-color)')
		end
		for _, unit in ipairs(arg.units) do
			local li = ul:tag('li')
			display_requirement_unit(unit, li, arg.type)
		end
	elseif arg.type == 'or' then
		parent_node:wikitext('One of: ')
		local ul = create_requirement_ul(parent_node, 'achievement-req-or')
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

function p.display_top_level_requirement(arg)
	if arg.type == 'intangible' then
		-- free text
		local ret = mw.html.create()
		ret:tag('ul'):tag('li'):wikitext(arg.content)
		return ret
	elseif arg.type == 'and' or arg.type == 'or' then
		local node = mw.html.create()
		display_requirement_unit(arg, node)
		return node
	else
		local ret = mw.html.create()
		local ul = create_requirement_ul(ret)
		ul:tag('li'):node(display_requirement_content(arg))
		return ret
	end
end

local function should_qc_active_for_content(unit)
	if unit.type == 'skill' then
		return true
	elseif unit.type == 'stat' then
		return true
	elseif unit.type == 'quest' then
		return true
	elseif unit.type == 'achievement' then
		return true
	elseif unit.type == 'intangible' then
		return false
	elseif unit.type == 'error' then
		return false
	end

	return false
end

local function should_qc_active_for_unit(arg)
	if arg.type == 'and' or arg.type == 'or' then
		local shouldQcActive = false
		for _, unit in ipairs(arg.units) do
			shouldQcActive = shouldQcActive or should_qc_active_for_unit(unit)
		end
		return shouldQcActive
	else
		return should_qc_active_for_content(arg)
	end
end

function p.should_qc_active(arg)
	if arg.type == 'intangible' then
		-- free text
		return false
	elseif arg.type == 'and' or arg.type == 'or' then
		return should_qc_active_for_unit(arg)
	else
		return should_qc_active_for_content(arg)
	end
end

function p.format_requirements(frame)
	local args = getArgs(frame)
	return p._format_requirements(args[1])
end

-- See [[Module:Infobox Achievement#requirements_arg]]
local function parse_requirements(arg)
	if not has_content(arg) then
		return nil
	end

	arg = mw.text.trim(arg):gsub(' +', ' ')
	local req = arg:lower()
	if req == 'no' or req == 'none' or req == '* none' then
		return nil
	end

	return p._get_units_from_string(arg)
end

function p._format_requirements(reqs)
	local parsed = parse_requirements(reqs)
	if type(parsed) ~= 'table' then
		return parsed
	end

	return p.display_top_level_requirement(parsed)
end

return p