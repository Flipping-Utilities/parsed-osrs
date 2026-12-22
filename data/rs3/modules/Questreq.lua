--
-- Part of [[Template:Questreq]]'s implementation
-- For information on how to update this page, please see [[Module talk:Questreq]]
-- <nowiki>
--

local p = {}
local yesno = require('Module:Yesno')

-- Load data from quest list
local quests = mw.loadData('Module:Questreq/data')

local function shallow_copy(from, to)
    local orig_type = type(from)
    if orig_type == 'table' then
        local copy = to or {}
        for orig_key, orig_value in pairs(from) do
            copy[orig_key] = orig_value
        end
        return copy
    else -- number, string, boolean, etc
        return from
    end
end

-- Main function
function p.main(frame)
	local args = frame:getParent().args
	local quest = args[1]
	local limit = tonumber(args[2]) or 9
	local closed = args[3] == 'closed'
	local quick = args.quick
	if quick ~= nil then
		quick = yesno(quick)
	end
	return p._main(quest, limit, closed, quick)
end

function p._main(quest, limit, closed, quick)
	if quick == nil then
		quick = string.find(mw.title.getCurrentTitle().text, 'Quick guide')
	else
		quick = yesno(quick)
	end

	local requirement = p.recursive_requirement(quest, 1, limit, false)

	local table = mw.html.create('table')
		:addClass('mw-collapsible questreq')
		:css('background', 'none')

	if closed then
		table:addClass('mw-collapsed')
	else
		table:addClass('mw-open')
	end

	table
		:tag('tr')
		:tag('th'):css('text-align', 'left'):wikitext('[[File:Quest.png|21px|link=]] Quests:')

	local showed = { full = {}, requires = {} }
	local cell = table
		:tag('tr')
		:tag('td'):css('padding-left', '25px')

    if requirement.has_reqs then
        cell:tag('ul'):node(p.recursive_render(showed, requirement, quick))
    else
        cell:tag('ul'):node(p.render_no_reqs(requirement))
    end

	return table:allDone()
end

local function has_showed(showed, requirement)
	if requirement.misc then
		return false
	end

	local name = requirement.name
	if requirement.full then
		if showed.full[name] then
			return true
		else
			showed.full[name] = true
			showed.requires[name] = true
			return false
		end
	else
		if showed.full[name] or showed.requires[name] then
			return true
		else
			showed.requires[name] = true
			return false
		end
	end
end

local tidy_link

function p.recursive_render(showed, requirement, quick)
	local node = mw.html.create('li')

	if requirement.partial then
		node:wikitext('Partial completion of ' .. tidy_link(requirement.name, quick))
	elseif requirement.full then
		if requirement.name:find('(saga)') then
			node:wikitext('Unabridged ' .. tidy_link(requirement.name, quick) .. ' with 100%')
		else
			node:wikitext('Full completion of ' .. tidy_link(requirement.name, quick))
		end
	elseif requirement.follows then
		node:wikitext(tidy_link(requirement.name, quick))
	elseif requirement.misc then
		node:wikitext(requirement.name)
	else
		node:wikitext(tidy_link(requirement.name, quick))
	end

	if requirement.has_deeper_reqs or has_showed(showed, requirement) then
		if (
			requirement.has_deeper_reqs
			or (requirement.quests and #requirement.quests > 0)
		) then
			-- Only include ellipsis when the quest has requirements
			node:wikitext('…');
		end
		return node:allDone()
	end

	local reqs = requirement.quests
	if reqs then
		local sub = node:tag('ul')
		for _, q in ipairs(reqs) do
			sub:node(p.recursive_render(showed, q, quick))
		end
	end
	return node:allDone()
end

function p.render_no_reqs(requirement)
	local node = mw.html.create('li')

    node:wikitext(tidy_link(requirement.name))
    node:tag('ul'):tag('li'):wikitext("''None''")

	return node:allDone()
end

--
-- Recursive list function
-- Level determines how deep the indentation is
-- Replaces 'Partial:' modifier
-- If the quest just listed was found in the big list and the limit for level is not reached
-- the quest's requirements will be listed as a sublist 1 level deeper
--
function p.recursive_requirement(quest, level, limit, follows)
	local node = {}

	-- Look for the 'Partial:' modifier and replace it
	-- If found, set boolean to true
	if quest:find('Partial:') then
		local name = quest:sub(9)
		node.name = name
		node.partial = true
		quest = name
	elseif quest:find('Follows:') then
		local name = quest:sub(9)
		node.name = name
		node.follows = true
		follows = true
	elseif quest:find('Full:') then
		node.name = quest:sub(6)
		node.full = true
	elseif quest:find('Misc:') then
		node.name = quest:sub(6)
		node.misc = true
		return node
	else
		node.name = quest
	end

	-- Look for quest in the list
	local subreqs = shallow_copy(quests[quest])
	if subreqs == nil then
		node.has_reqs = false
		return node
	end

	if follows then
		local follows_reqs = quests['Follows:' .. quest]
		if follows_reqs ~= nil then
			for _, q in ipairs(follows_reqs) do
				table.insert(subreqs, q)
			end
		end
	end

	if subreqs[1] == nil then
		node.has_reqs = false
		return node
	else
		node.has_reqs = true
	end

	-- For every requirement, call this function again
	-- Handled the same, but 1 level deeper
	-- If limit is reached, denote extra requirements exist with ellipses
	if level <= limit then
		node.quests = {}
		for _, q in ipairs(subreqs) do
			local sub_list = p.recursive_requirement(q, level + 1, limit, follows)
			table.insert(node.quests, sub_list)
		end
	else
		node.has_deeper_reqs = true
	end

	return node
end

function p.has_reqs(quest)
	if quest then
		local subreqs = quests[quest]
		if subreqs and subreqs[1] then
			return true
		end
	end

	return false
end

--
-- Function to tidy quest names into links
-- Any parenthetical (e.g. '(quest)') will be removed from the text except for miniquests and sagas where they are actually part of the name in-game, but remain in the link
-- Returns a link
--
function tidy_link(name, quick)
	local alt = name
	if name:find('(miniquest)') or name:find('(saga)') then
		--nothing
	else
		alt = name:match('(.*)%(.*%)') or name
	end

	local page = quick and string.format('%s/Quick_guide', name) or name

	return string.format('[[%s|%s]]', page, alt)
end

return p