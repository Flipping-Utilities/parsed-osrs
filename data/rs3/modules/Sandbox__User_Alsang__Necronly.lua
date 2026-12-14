require 'strict'
local rqsr = require('Module:RecursiveQuestSkillReq')._main
local sc = require('Module:Skill clickpic')

local p = {}

function p.main(frame)

	-- get list of quests 
	local quest_list = bucket('infobox_quest')
        .join('quest', 'page_name', 'quest.page_name')
		.select('page_name','name','quest.json')
		.where(bucket.Not('Category:Removed content'))
		.run()
		
	for _, quest in ipairs(quest_list) do 
		if type(quest['quest.json'])=='string' then
			local json = mw.text.jsonDecode(quest['quest.json'])
			quest.reqs = json.requirements or ''
		else
			quest.reqs = ''
		end
		quest.recursive_reqs = rqsr(quest.name)
	end

	return p.make_table(quest_list)

end

function p.make_table(quest_list)
	
    -- Display table header
    local tbl = mw.html.create('table')
        :addClass('wikitable sortable qc-active lighttable sticky-header')

    local tr = tbl:tag('tr')

    -- Table headers
    tr:tag('th'):wikitext('Name')
    tr:tag('th'):wikitext('Requirements')
    tr:tag('th'):wikitext('Recursive')
    tr:tag('th'):wikitext('Doable')


    -- Table content
    for _, quest in pairs(quest_list) do
        tr = tbl:tag('tr')

        -- Name
        tr:tag('td'):wikitext('[[' .. quest.page_name .. '|' .. quest.name .. ']]')
        
        local blocked = '[[File:Yes check.svg|20px|link=]]'
        
        local blocks = {'Attack','Strength','Ranged','Magic'}
        for _,block in ipairs(blocks) do
        	if string.find(quest.reqs,block) or string.find(quest.recursive_reqs,block) then
        		blocked = '[[File:X mark.svg|20px|link=]]'
        	end
        end
        tr:tag('td'):node(quest.reqs)
        tr:tag('td'):node(quest.recursive_reqs)
        tr:tag('td'):wikitext(blocked)

    end
    
    return tbl
	
end
	
return p