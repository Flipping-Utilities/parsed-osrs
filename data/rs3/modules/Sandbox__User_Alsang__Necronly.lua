local quest_reqs = mw.loadData('Module:Questreq/data')
local sc = require('Module:Skill clickpic')

local p = {}

p.quest_names = {}
p.direct_skills = {}
p.resolved = {}
p.resolving = {}

function p.main(frame)

	local skill_reqs = bucket('quest').select('page_name','requirement_skill_level').run()
	for quest_name in pairs(quest_reqs) do
		p.quest_names[quest_name] = true
	end

	for _, row in ipairs(skill_reqs) do
		local quest_name = row.page_name
		p.quest_names[quest_name] = true
		local requirements = p.direct_skills[quest_name] or {}
		for _, requirement in ipairs(row.requirement_skill_level or {}) do
			local skill, level = requirement:match("^(.+):(%d+)$")
				assert(skill, "Invalid skill requirement: " .. tostring(requirement))
			local level = tonumber(level)
			requirements[skill] = math.max(requirements[skill] or 0, level)
		end
		p.direct_skills[quest_name] = requirements
	end

	local all_requirements = {}
	for quest_name in pairs(p.quest_names) do
		all_requirements[quest_name] = p.recurse(quest_name)
	end
	
--	return mw.text.jsonEncode(all_requirements,mw.text.JSON_PRETTY)
	return p.make_table(all_requirements)

end

function p.recurse(quest_name)
	if p.resolved[quest_name] then
		return p.resolved[quest_name]
	end
	assert(not p.resolving[quest_name], "Cycle in quest prerequisites at " .. quest_name)
	p.resolving[quest_name] = true

	local requirements = {}
	for skill, level in pairs(p.direct_skills[quest_name] or {}) do
		requirements[skill] = level
	end

	for _, prerequisite in ipairs(quest_reqs[quest_name] or {}) do
		for skill, level in pairs(p.recurse(prerequisite)) do
			requirements[skill] = math.max(requirements[skill] or 0, level)
		end
	end

	p.resolving[quest_name] = nil
	p.resolved[quest_name] = requirements
	return requirements
end

function p.make_table(all_requirements)
	
    -- Display table header
    local tbl = mw.html.create('table')
        :addClass('wikitable sortable qc-active lighttable sticky-header')

    local tr = tbl:tag('tr')

    -- Table headers
    tr:tag('th'):wikitext('Name')
    tr:tag('th'):wikitext('Requirements')
    tr:tag('th'):wikitext('Denials')


    -- Table content
    for name, reqs in pairs(all_requirements) do
        tr = tbl:tag('tr')

        -- Name
        tr:tag('td'):wikitext('[[' .. name .. ']]')

		local allows = mw.html.create('ul')
		local denies = mw.html.create('ul')
		for skill,lvl in pairs(reqs) do
			if skill=='Attack' or skill=='Strength' or skill=='Ranged' or skill=='Magic' then
				denies:tag('li'):wikitext(sc._req(skill,lvl))
			else
				allows:tag('li'):wikitext(sc._req(skill,lvl))
			end
		end

        -- reqs
        tr:tag('td'):node(allows)
        tr:tag('td'):node(denies)

    end
    
    return tbl
	
end
	
return p