require("strict");

local p = {} -- p stands for package
local skillreq = require('Module:Skill clickpic')._req
local questreq = require('Module:Questreq')

-- Skill name, parameter name, Bucket property level
local skilllist = {
    { "agility", "require_agility", "Agility level", "Agility" },
    { "archaeology", "require_archaeology", "Archaeology level", "Archaeology" },
    { "attack", "require_attack", "Attack level", "Attack" },
    { "constitution", "require_constitution", "Constitution level", "Constitution" },
    { "construction", "require_construction", "Construction level", "Construction" },
    { "cooking", "require_cooking", "Cooking level", "Cooking" },
    { "crafting", "require_crafting", "Crafting level", "Crafting" },
    { "defence", "require_defence", "Defence level", "Defence" },
    { "divination", "require_divination", "Divination level", "Divination" },
    { "dungeoneering", "require_dungeoneering", "Dungeoneering level", "Dungeoneering" },
    { "farming", "require_farming", "Farming level", "Farming" },
    { "firemaking", "require_firemaking", "Firemaking level", "Firemaking" },
    { "fishing", "require_fishing", "Fishing level", "Fishing" },
    { "fletching", "require_fletching", "Fletching level", "Fletching" },
    { "herblore", "require_herblore", "Herblore level", "Herblore" },
    { "hunter", "require_hunter", "Hunter level", "Hunter" },
    { "invention", "require_invention", "Invention level", "Invention" },
    { "magic", "require_magic", "Magic level", "Magic" },
    { "mining", "require_mining", "Mining level", "Mining" },
    { "necromancy", "require_necromancy", "Necromancy level", "Necromancy" },
    { "prayer", "require_prayer", "Prayer level", "Prayer" },
    { "ranged", "require_ranged", "Ranged level", "Ranged" },
    { "runecrafting", "require_runecrafting", "Runecrafting level", "Runecrafting" },
    { "slayer", "require_slayer", "Slayer level", "Slayer" },
    { "smithing", "require_smithing", "Smithing level", "Smithing" },
    { "strength", "require_strength", "Strength level", "Strength" },
    { "summoning", "require_summoning", "Summoning level", "Summoning" },
    { "thieving", "require_thieving", "Thieving level", "Thieving" },
    { "woodcutting", "require_woodcutting", "Woodcutting level", "Woodcutting" },
}

function p.get_all_quests_for_calc()
	local quests = mw.loadData('Module:Questreq/data')
	local out = {}
	for i, v in pairs(quests) do
		table.insert(out, i)
	end
	table.sort(out)
	return ',' .. table.concat(out, ',')
end

local function getQuestRequirements(questname)
	local qb = bucket('quest')
		.select('page_name', 'requirements')
		.where('page_name', questname)

	local result = qb.run()
	local skillsTable = {}
	local otherTable = {}

	if #result == 0 then -- No such quest
		return skillsTable, otherTable
	end

	local quest = result[1]
	local requirements = quest.requirements or ''

	requirements = mw.text.split(requirements, '\n', true)
	for index, requirement in ipairs(requirements) do
		if requirement == '' then
			---empty, skip
		elseif (requirement:find('questreq')) then
			-- recursive quest requirements, but we already get those from Module:Questreq
		elseif (requirement:find('skillreq')) then
			local data_skill_name = requirement:match('data%-skill=\"([a-zA-Z %-]+)\"')
			local data_skill_level = requirement:match('data%-level=\"(%d+)\"')
			local level = tonumber(data_skill_level)
			if data_skill_name and level ~= nil then
				skillsTable[data_skill_name] = level
			end
		else
			requirement = requirement:gsub('^%** *', '') -- trim off leading "* "
			otherTable[requirement] = true
		end
	end
	return skillsTable, otherTable
end

function p.getSkillsDirect(frame)
	local questname = frame.args['name']
	local skillsOnly = frame.args['skillonly'] == 'true'

	local skillsTable, otherTable = getQuestRequirements(questname)

	if not skillsOnly then
		for req, _ in pairs(otherTable) do
			table.insert(skillsTable, req)
		end
	end

	return skillsTable
end

local function requirement_to_list(list, quest)
	list[quest.name] = quest

	local subquests = quest.quests
	if subquests then
		for _, subquest in ipairs(subquests) do
			requirement_to_list(list, subquest)
		end
	end
end

function p.get_requirements(quest_name)
	local quest = questreq.recursive_requirement(quest_name, 1, 10, false);

	local list = {}
	requirement_to_list(list, quest)
	return list
end

function p.getSkills(questname)
	local lvlret = {}
	local otherret = {}
	local questret = {}
	local qpReq = -1

	for _, subquest in pairs(p.get_requirements(questname)) do
		if subquest.misc then
			local found = string.match(subquest.name, '^(%d+) %[%[quest points%]%]$')
			if found then --not a quest, but rather QP data
				local qpnum = tonumber(found)
				qpReq = math.max(qpReq, qpnum)
			else --not a quest, but rather some other activity
				table.insert(otherret, subquest.name)
			end
		else
			local lvlreqs, otherreq = getQuestRequirements(subquest.name)

			for skill, lvl in pairs(lvlreqs) do
				if (lvlret[skill] == nil) or (lvlret[skill] < lvl) then
					lvlret[skill] = lvl
				end
				
				if skill == 'Quest points' and lvlreqs['Quest points'] then
					local qpnum = tonumber(lvl)
					qpReq = math.max(qpReq, qpnum)
				end
			end

			for other, _ in pairs(otherreq) do
				table.insert(otherret, other)
			end

			--record the quest, unless it's actually this quest already
			if subquest.name ~= questname then
				table.insert(questret, '[[' .. subquest.name .. ']]')
			end
		end
	end

	if qpReq > 0 then
		table.insert(questret, qpReq .. ' [[quest points]]')
	end

	table.sort(questret)
	table.sort(otherret)

	return lvlret, otherret, questret
end

function p.renderSkills(frame)
	local questname = frame.args['name']
	local lvlreqs, otherreqs, subquests = p.getSkills(questname)

	local ret = mw.html.create('div')

	--All skill requirements
	local skilltable = ret:tag('table')
		:tag('tr')
		:tag('th')
		:css('text-align', 'left')
		:wikitext('Level requirements:')
		:done()
		:done()
		:tag('tr')
		:tag('td')
		:addClass('qc-active')
		:tag('ul')

	for _, skill in ipairs(skilllist) do
		skill = skill[4]
		if lvlreqs[skill] then
			skilltable:tag('li')
				:wikitext(skillreq(skill, lvlreqs[skill]))
			:done()
		end
	end

	-- All quests required
	local questtable = ret:tag('table')
		:addClass('mw-collapsible')
		:css('background', 'none')
		:tag('tr')
		:tag('th')
		:css('text-align', 'left')
		:wikitext('Quests required:')
		:done()
		:done()
		:tag('tr')
		:tag('td')
		:addClass('qc-active')
		:tag('ul')

	for _, subquest in ipairs(subquests) do
		questtable:tag('li'):wikitext(subquest):done()
	end

	-- All other miscellaneous requirements
	local othertable = ret:tag('table')
		:addClass('mw-collapsible')
		:css('background', 'none')
		:tag('tr')
		:tag('th')
		:css('text-align', 'left')
		:wikitext('Other:')
		:done()
		:done()
		:tag('tr')
		:tag('td')
		:tag('ul')

	for _, otherreq in ipairs(otherreqs) do
		othertable:tag('li'):wikitext(otherreq):done()
	end

	return tostring(ret)
end

return p