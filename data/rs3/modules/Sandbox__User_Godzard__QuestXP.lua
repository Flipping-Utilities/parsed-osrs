-- Module:Sandbox/User:Godzard/QuestXP
-- Sortable quest table: length, skill reqs, quest reqs, fixed XP,
-- lamp XP, scaling XP, unlocks. WikiSync highlighting via qc-active.
--
-- Usage on a page:
--   <div class="qc-input"></div>
--   {{#invoke:Sandbox/User:Godzard/QuestXP|main|data=Module:Sandbox/User:Godzard/QuestXP/data}}

require('strict')
local lengths = require('Module:QuestDetails').lengths
local questreq = mw.loadData('Module:Questreq/data')
local lang = mw.language.getContentLanguage()

local p = {}

-- Rewards tagged with these "skills" are choose-a-skill lamps, not fixed XP
local CHOICE = { Skill = 'any skill', Combat = 'combat skill' }

-- Bucket returns a string for one value, a table for several, nil for none
local function list(v)
	if v == nil then return {} end
	if type(v) == 'table' then return v end
	return { v }
end

local function icon(skill)
	return string.format('[[File:%s-icon.png|21x21px|link=%s|alt=%s]]', skill, skill, skill)
end

local function fmt(n)
	return lang:formatNum(n)
end

-- Split "Mining:15,300 experience" into fixed XP, choice lamps and
-- level-scaled lamps ("Agility:Medium experience")
local function readXP(row)
	local fixed, lamps, scaled = {}, {}, {}
	for _, s in ipairs(list(row['quest_rewards.rewards_skill_xp'])) do
		local skill, rest = s:match('^%s*([^:]+):%s*(.*)$')
		if skill then
			skill = mw.text.trim(skill)
			local num = rest:match('^([%d,%.]+)')
			local n = num and tonumber((num:gsub(',', '')))
			if n then
				if CHOICE[skill] then
					table.insert(lamps, { skill = skill, xp = n })
				else
					table.insert(fixed, { skill = skill, xp = n })
				end
			else
				local size = rest:match('^(%a+)')
				if size then
					table.insert(scaled, size .. ' ' .. skill .. ' lamp')
				end
			end
		end
	end
	return fixed, lamps, scaled
end

-- "Agility:10" -> list of {skill, level}, highest level
local function skillReqs(row)
	local out, maxLevel = {}, 0
	for _, s in ipairs(list(row['quest.requirement_skill_level'])) do
		local skill, lvl = s:match('^%s*([^:]+):%s*(%d+)')
		lvl = tonumber(lvl)
		if skill and lvl then
			table.insert(out, { skill = mw.text.trim(skill), level = lvl })
			if lvl > maxLevel then maxLevel = lvl end
		end
	end
	return out, maxLevel
end

-- Direct quest prerequisites only (from Module:Questreq/data)
local function questReqs(pageName)
	local out = {}
	for _, q in ipairs(questreq[pageName] or {}) do
		if not q:find('^Misc:') then
			local name = q:gsub('^Partial:', ''):gsub('^Follows:', ''):gsub('^Full:', '')
			local label = name:match('^(.-) %(quest%)$') or name
			table.insert(out, string.format('[[%s|%s]]', name, label))
		end
	end
	return out
end

-- Does the rewards text mention XP we could not read?
local function hasOtherXP(rewards)
	local r = (rewards or ''):lower()
	r = r:gsub('%[%[[^%]]-xp lamp[^%]]-%]%]', '')
	return r:find('lamp') or r:find('prismatic') or r:find('tome of')
		or r:find('book of knowledge')
end

-- Cut a bullet at its first sentence end, but never inside a link or span
local function firstSentence(text)
	local depth, spans = 0, 0
	local i = 1
	while i <= #text do
		local two = text:sub(i, i + 1)
		if two == '[[' then depth = depth + 1; i = i + 2
		elseif two == ']]' then depth = depth - 1; i = i + 2
		elseif text:sub(i, i + 4) == '<span' then spans = spans + 1; i = i + 5
		elseif text:sub(i, i + 6) == '</span>' then spans = spans - 1; i = i + 7
		else
			if depth == 0 and spans == 0 and (two == '. ' or two == '; ') then
				return text:sub(1, i - 1)
			end
			i = i + 1
		end
	end
	return text
end

-- Short auto summary: up to 3 top-level reward bullets that read like unlocks
local unlockWords = { 'access to', 'ability to', 'able to', 'unlock', 'permission',
	'can now', 'can use', 'free passage', 'free travel', 'teleport' }

local function autoUnlocks(rewards)
	local out = {}
	for line in (rewards or ''):gmatch('[^\n]+') do
		if #out >= 3 then break end
		if line:match('^%*[^%*]') and not line:find('xpreward', 1, true) then
			local lower = line:lower()
			for _, w in ipairs(unlockWords) do
				if lower:find(w, 1, true) then
					table.insert(out, firstSentence(mw.text.trim(line:sub(2))))
					break
				end
			end
		end
	end
	return out
end

local function cell(tr, text, sort)
	local td = tr:tag('td'):wikitext(text)
	if sort ~= nil then td:attr('data-sort-value', sort) end
	return td
end

local function naCell(tr, sort)
	return tr:tag('td'):addClass('table-na'):attr('data-sort-value', sort or 0):wikitext('–')
end

-- Write an XP cell, adding this column's post-quest rewards underneath,
-- each marked with POST. Post-quest XP is included in the sort value.
local POST = "<span title=\"Post-quest reward\">'''†'''</span>"

local function xpCell(tr, text, sort, post, col)
	local lines = {}
	if text then table.insert(lines, text) end
	for _, pq in ipairs(post) do
		if pq.col == col then
			local t = POST .. ' '
			if pq.skill then
				t = t .. icon(pq.skill) .. ' ' .. fmt(pq.xp)
			else
				t = t .. pq.text
			end
			if pq.note then t = t .. " <small>(" .. pq.note .. ")</small>" end
			table.insert(lines, t)
			if col == 'scaling' then
				sort = sort + (pq.count or 1)
			else
				sort = sort + (pq.xp or 0)
			end
		end
	end
	if #lines == 0 then
		return naCell(tr, 0)
	end
	return cell(tr, table.concat(lines, '<br>'), sort):css('white-space', col == 'fixed' and 'nowrap' or nil)
end

local function xpList(items)
	table.sort(items, function(a, b) return a.xp > b.xp end)
	local parts, total = {}, 0
	for _, x in ipairs(items) do
		table.insert(parts, icon(x.skill) .. ' ' .. fmt(x.xp))
		total = total + x.xp
	end
	local text = table.concat(parts, '<br>')
	if #items > 1 then
		text = "'''" .. fmt(total) .. "'''<br>" .. text
	end
	return text, total
end

function p.main(frame)
	local args = frame.args
	local manual = {}
	if args.data and args.data ~= '' then
		local ok, d = pcall(mw.loadData, args.data)
		if ok then manual = d end
	end

	local query = bucket('infobox_quest')
		.join('quest', 'page_name', 'quest.page_name')
		.join('quest_rewards', 'page_name', 'quest_rewards.page_name')
		.select(
			'page_name',
			'page_name_sub',
			'name',
			'quest.official_length',
			'quest.requirement_skill_level',
			'quest_rewards.rewards',
			'quest_rewards.rewards_skill_xp'
		)
		.limit(5000)
		.orderBy('name', 'asc')
	query.where(bucket.Not('Category:Removed content'))
	query.where('id', '>', 0)
	query.where('quest_type', '!=', 'subquest')
	local quests = query.run()

	local tbl = mw.html.create('table')
		:addClass('wikitable sortable qc-active lighttable sticky-header')
		:attr('data-tableid', 'QuestXP')

	local head = tbl:tag('tr')
	for _, h in ipairs({ 'Quest', 'Length', 'Skill reqs', 'Quest reqs',
			'Fixed XP', 'Lamp XP', 'Scaling XP', 'Unlocks' }) do
		head:tag('th'):wikitext(h)
	end

	for _, row in ipairs(quests) do
		local m = manual[row.page_name] or manual[row.name] or {}
		local rewards = row['quest_rewards.rewards']
		local tr = tbl:tag('tr'):attr('data-rowid', row.name)

		-- Quest
		cell(tr, string.format('[[%s|%s]]', row.page_name_sub or row.page_name, row.name), row.name)

		-- Length
		local len = row['quest.official_length']
		if len then
			local l = lengths[len:lower()] or { 0, len }
			cell(tr, l[2], l[1])
		else
			cell(tr, '?', 999)
		end

		-- Skill reqs (sorts by highest level)
		local reqs, maxLevel = skillReqs(row)
		if #reqs == 0 then
			naCell(tr, 0)
		else
			local parts = {}
			for _, r in ipairs(reqs) do
				-- skillreq spans get a WikiSync tick or cross, like on quest pages
				table.insert(parts, string.format(
					'<span class="skillreq" data-skill="%s" data-level="%d" style="white-space:nowrap">%s %d</span>',
					r.skill, r.level, icon(r.skill), r.level))
			end
			cell(tr, table.concat(parts, '<br>'), maxLevel):css('white-space', 'nowrap')
		end

		-- Quest reqs (sorts by number of direct prerequisites)
		local qreqs = questReqs(row.page_name)
		if #qreqs == 0 then
			naCell(tr, 0)
		else
			cell(tr, table.concat(qreqs, '<br>'), #qreqs)
		end

		local fixed, lamps, scaled = readXP(row)

		-- Fixed XP (sorts by total); m.fixed replaces wiki data where it double-counts
		if m.fixed then
			fixed = {}
			for _, f in ipairs(m.fixed) do
				table.insert(fixed, { skill = f[1], xp = f[2] })
			end
		end
		local post = m.post or {}
		local hasPost = false
		for _ in ipairs(post) do hasPost = true break end

		if #fixed == 0 then
			xpCell(tr, nil, 0, post, 'fixed')
		else
			local text, total = xpList(fixed)
			xpCell(tr, text, total, post, 'fixed')
		end

		-- Lamp XP: manual text ('' = none), else choose-a-skill lamps from wiki data
		if m.lamp and m.lamp ~= '' then
			xpCell(tr, m.lamp, m.lamp_xp or 0, post, 'lamp')
		elseif not m.lamp and #lamps > 0 then
			local parts, total = {}, 0
			for _, x in ipairs(lamps) do
				table.insert(parts, fmt(x.xp) .. ' (' .. CHOICE[x.skill] .. ')')
				total = total + x.xp
			end
			xpCell(tr, table.concat(parts, '<br>'), total, post, 'lamp')
		elseif not m.lamp and not hasPost and #scaled == 0 and not m.scaling
				and hasOtherXP(rewards) then
			cell(tr, "''check rewards''", -1)
		else
			xpCell(tr, nil, 0, post, 'lamp')
		end

		-- Scaling XP: manual text, else Small/Medium/Large lamps from wiki data
		if m.scaling then
			xpCell(tr, m.scaling, m.scaling_sort or 1, post, 'scaling')
		elseif #scaled > 0 then
			xpCell(tr, table.concat(scaled, '<br>'), #scaled, post, 'scaling')
		else
			xpCell(tr, nil, 0, post, 'scaling')
		end

		-- Unlocks: manual summary, else auto from rewards
		if m.unlocks then
			cell(tr, m.unlocks)
		else
			local u = autoUnlocks(rewards)
			if #u == 0 then
				naCell(tr)
			else
				cell(tr, table.concat(u, '<br>')):css('font-size', '90%')
			end
		end
	end

	return string.format("%d quests.\n", #quests) .. tostring(tbl)
end

return p