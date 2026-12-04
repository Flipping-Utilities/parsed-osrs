require('strict')

local p = {}

local skillreq = require('Module:Skill clickpic')._req
local quests = mw.loadData('Module:Questreq/data')

local SKILL_ORDER = {
	'Attack', 'Strength', 'Defence', 'Ranged', 'Prayer', 'Magic',
	'Runecrafting', 'Construction', 'Dungeoneering', 'Archaeology',
	'Constitution', 'Agility', 'Herblore', 'Thieving', 'Crafting',
	'Fletching', 'Slayer', 'Hunter', 'Divination', 'Necromancy',
	'Mining', 'Smithing', 'Fishing', 'Cooking', 'Firemaking',
	'Woodcutting', 'Farming', 'Summoning', 'Invention',
}
local SKILL_INDEX = {}
for i, s in ipairs(SKILL_ORDER) do SKILL_INDEX[s] = i end

local PREFIXES = { Partial = true, Full = true, Follows = true, Misc = true }
local CHUNK = 50
local BOOSTABLE = ' ' .. mw.getCurrentFrame():expandTemplate{ title = 'Boostable', args = { 'yes' } }

local function splitPrefix(raw)
	local prefix, rest = raw:match('^(%a+):(.*)$')
	if prefix and PREFIXES[prefix] then
		return prefix, rest
	end
	return nil, raw
end

local function getPrereqs(quest)
	local seenRaw = { [quest] = true }
	local seenName = { [quest] = true }
	local list = {}

	local function walk(key)
		local subreqs = quests[key]
		if type(subreqs) ~= 'table' then return end
		for _, raw in ipairs(subreqs) do
			local prefix, name = splitPrefix(raw)
			if prefix ~= 'Misc' and prefix ~= 'Follows' and not seenRaw[raw] then
				seenRaw[raw] = true
				if not seenName[name] then
					seenName[name] = true
					table.insert(list, name)
				end
				walk(prefix == 'Full' and raw or name)
			end
		end
	end

	walk(quest)
	return list
end

local function mergeReq(into, skill, level, boostable)
	local cur = into[skill]
	if not cur or level > cur.level then
		into[skill] = { level = level, boostable = boostable }
	elseif level == cur.level then
		cur.boostable = cur.boostable and boostable
	end
end

local function parseSkills(text)
	local out = {}
	if type(text) ~= 'string' or text == '' then return out end
	local tags = {}
	for s, tag, e in text:gmatch('()(<span[^>]*skillreq[^>]*>)()') do
		table.insert(tags, { s = s, tag = tag, e = e })
	end
	for i, t in ipairs(tags) do
		local skill = t.tag:match('data%-skill="([^"]+)"')
		local level = tonumber(t.tag:match('data%-level="(%d+)"'))
		if skill and level then
			local stop = tags[i + 1] and tags[i + 1].s - 1 or #text
			local lineEnd = text:find('\n', t.e, true)
			if lineEnd and lineEnd - 1 < stop then stop = lineEnd - 1 end
			local boostable = text:sub(t.e, stop):find('requirement is boostable', 1, true) ~= nil
			mergeReq(out, skill, level, boostable)
		end
	end
	return out
end

local function fetchQuests(names)
	local data = {}
	for i = 1, #names, CHUNK do
		local conds = {}
		for j = i, math.min(i + CHUNK - 1, #names) do
			table.insert(conds, { 'page_name', names[j] })
		end
		local rows = bucket('quest')
			.select('page_name', 'requirements')
			.where(bucket.Or(unpack(conds)))
			.limit(CHUNK * 2)
			.run()
		for _, row in ipairs(rows or {}) do
			local entry = data[row.page_name] or {}
			for skill, r in pairs(parseSkills(row.requirements)) do
				mergeReq(entry, skill, r.level, r.boostable)
			end
			data[row.page_name] = entry
		end
	end
	return data
end

local function addReq(best, skill, r, quest)
	local b = best[skill]
	if not b or r.level > b.level then
		best[skill] = { level = r.level, boostable = r.boostable, quests = { quest } }
	elseif r.level == b.level then
		b.boostable = b.boostable and r.boostable
		table.insert(b.quests, quest)
	end
end

local function sortEntries(entries)
	for _, e in ipairs(entries) do
		table.sort(e.quests)
	end
	table.sort(entries, function(a, b)
		if a.quests[1] ~= b.quests[1] then return a.quests[1] < b.quests[1] end
		local ia, ib = SKILL_INDEX[a.skill] or math.huge, SKILL_INDEX[b.skill] or math.huge
		if ia ~= ib then return ia < ib end
		return a.skill < b.skill
	end)
	return entries
end

local function renderList(entries)
	local ul = mw.html.create('ul')
	for _, e in ipairs(entries) do
		local links = {}
		for _, q in ipairs(e.quests) do
			table.insert(links, '[[' .. q .. ']]')
		end
		ul:tag('li'):wikitext(
			tostring(skillreq(e.skill, tostring(e.level)))
			.. (e.boostable and BOOSTABLE or '')
			.. ' for ' .. mw.text.listToText(links)
		)
	end
	return ul
end

function p._main(name)
	local prereqs = getPrereqs(name)
	if #prereqs == 0 then return '' end

	local names = { name }
	for _, q in ipairs(prereqs) do table.insert(names, q) end
	local data = fetchQuests(names)

	local own = data[name] or {}

	local best = {}
	for _, q in ipairs(prereqs) do
		for skill, r in pairs(data[q] or {}) do
			addReq(best, skill, r, q)
		end
	end

	local list = {}
	for skill, b in pairs(best) do
		if b.level > (own[skill] and own[skill].level or 0) then
			table.insert(list, { skill = skill, level = b.level, boostable = b.boostable, quests = b.quests })
		end
	end

	if #list == 0 then return '' end

	return tostring(renderList(sortEntries(list)))
end

function p.main(frame)
	local parent = frame:getParent()
	local pargs = parent and parent.args or {}
	local candidates = { frame.args.name, pargs.name, pargs[1] }
	local name
	for i = 1, 3 do
		local v = candidates[i]
		if v and mw.text.trim(v) ~= '' then
			name = mw.text.trim(v)
			break
		end
	end
	name = name or mw.title.getCurrentTitle().text
	return p._main(name)
end

return p