-- Thieving loot overview
-- Lists every Thieving drop (pickpocketing, stalls, chests, safes and other
-- thievable objects) in one sortable table per type, straight from the
-- dropsline bucket, so the overview stays up to date with the individual pages.
--
-- Usage:
--   {{#invoke:Sandbox/User:Woxene/Thieving loot|main}}
--       Full overview: one table per type, quest-only items last.
--   {{#invoke:Sandbox/User:Woxene/Thieving loot|search|search=bread|type=All|minlevel=1|maxlevel=120}}
--       Filtered results (used by the search form on the overview page).

local p = {}

local geprices = mw.loadJsonData('Module:GEPrices/data.json')
local coins_image = require('Module:Coins image')
local lang = mw.language.getContentLanguage()

local EXTRA_SOURCES = { 'Dragonkin guard', 'Loot (heists)' } -- thieving drops on pages outside Category:Thieving

-- archaeology NPCs, shown in their own table with a chance column per NPC
local ARCH_SOURCES = { 'Trainee archaeologist', 'Archaeologist', 'Archaeology professor' }
local ARCH_SET = {}
for _, n in ipairs(ARCH_SOURCES) do ARCH_SET[n] = true end

-- sources that get their own subsection; everything else stays in the
-- general table of its type
local SUBGROUPS = {
	farmer = { 'Farmer', 'Farmer (Marigold Farm)', 'Farmer Rachel', 'Farmer Sharon', 'Farmer Rowan',
		'Master Farmer', 'Master Farmer David', 'Master Farmer Lilah', 'Martin the Master Gardener' },
	ham = { 'H.A.M. Member (female)', 'H.A.M. Member (male)', 'Guard (H.A.M.)' },
	elf = { 'Arvel', 'Bronwyn', 'Goreu', 'Lady Ithell', 'Mawrth', 'Ysgawyn' },
	prif = { 'Iorwerth worker', 'Ithell worker', 'Cadarn worker', 'Amlodd worker',
		'Trahaearn worker', 'Hefin worker', 'Crwys worker', 'Meilyr worker' },
	zombie = { 'Zombie (New Varrock)' },
	heist = { 'Vault of Hereditas', 'Asuran Arsenal', 'Loot (heists)' },
	plunder = { 'Urn (Pyramid Plunder)', 'Sarcophagus (Pyramid Plunder)' },
}
local SUBGROUP_OF = {}
for key, list in pairs(SUBGROUPS) do
	for _, n in ipairs(list) do SUBGROUP_OF[n] = key end
end
for _, n in ipairs(ARCH_SOURCES) do SUBGROUP_OF[n] = 'arch' end

-- section = level 2 heading, title = level 3 heading (nil: no subheading),
-- type = the value of the Type field in the search form
local GROUPS = {
	{ key = 'npc', section = 'Pickpocketing', title = 'General', type = 'Pickpocketing' },
	{ key = 'farmer', section = 'Pickpocketing', title = 'Farmers', type = 'Pickpocketing',
		intro = 'Mostly seeds.' },
	{ key = 'ham', section = 'Pickpocketing', title = 'H.A.M.', type = 'Pickpocketing' },
	{ key = 'elf', section = 'Pickpocketing', title = 'Elves', type = 'Pickpocketing' },
	{ key = 'prif', section = 'Pickpocketing', title = 'Prifddinas workers', type = 'Pickpocketing',
		intro = 'Drops that all clan workers share are listed once.' },
	{ key = 'zombie', section = 'Pickpocketing', title = 'Zombies (New Varrock)', type = 'Pickpocketing' },
	{ key = 'arch', section = 'Pickpocketing', title = 'Archaeologists', type = 'Pickpocketing',
		intro = 'These three NPCs give almost the same loot, so their chances are shown side by side.' },
	{ key = 'stall', section = 'Stalls', type = 'Stalls' },
	{ key = 'chest', section = 'Chests', type = 'Chests' },
	{ key = 'safe', section = 'Safes', type = 'Safes' },
	{ key = 'other', section = 'Other sources', title = 'General', type = 'Other' },
	{ key = 'heist', section = 'Other sources', title = 'Heists', type = 'Other' },
	{ key = 'plunder', section = 'Other sources', title = 'Pyramid Plunder', type = 'Other' },
	{ key = 'quest', section = 'Quest items', type = 'Quest items',
		intro = 'Items that are only obtained during, or needed for, a [[Quests|quest]].' },
}
local GROUP_BY_KEY = {}
for i, g in ipairs(GROUPS) do
	g.order = i
	GROUP_BY_KEY[g.key] = g
end

-- display name / image for item pages that point at a section
local ITEM_OVERRIDES = {
	['Chocolate cake#slice'] = { name = 'Chocolate slice', image = 'Chocolate slice.png' },
	['Spring tokens'] = { noimage = true }, -- no image on the wiki
}

local NAMED_RARITIES = {
	always = { 'table-bg-blue', 1 },
	common = { 'table-bg-green', 1 / 16 },
	uncommon = { 'table-bg-yellow', 1 / 64 },
	rare = { 'table-bg-orange', 1 / 256 },
	['very rare'] = { 'table-bg-red', 1 / 1024 },
	varies = { 'table-bg-pink', 0 },
	random = { 'table-bg-pink', 0 },
	once = { 'table-bg-pink', 0 },
}

---------------------------------------------------------------------------
-- data
---------------------------------------------------------------------------

local function has_type(json, wanted)
	local dt = json['Drop type']
	if type(dt) == 'string' then return dt == wanted end
	if type(dt) == 'table' then
		for _, t in ipairs(dt) do if t == wanted then return true end end
	end
	return false
end

local function page_set(rows)
	local s = {}
	for _, r in ipairs(rows) do s[r.page_name] = true end
	return s
end

-- lowest Thieving level found in a drop's "Drop level" field
local function drop_level(json)
	local best
	local function scan(v)
		if type(v) == 'table' then
			for _, x in pairs(v) do scan(x) end
		else
			local n = tonumber(v)
			if n and (not best or n < best) then best = n end
		end
	end
	scan(json['Drop level'])
	return best
end

-- plain text of all notes on a drop
local function notes_plain(json)
	local out = {}
	for _, key in ipairs({ 'Rarity Notes', 'Quantity Notes' }) do
		if type(json[key]) == 'table' then
			for _, n in ipairs(json[key]) do
				local c = type(n) == 'table' and n.content or n
				if type(c) == 'string' then table.insert(out, c) end
			end
		end
	end
	return mw.ustring.lower(table.concat(out, ' '))
end

-- items that only drop while a quest (or caper) is in progress
local QUEST_ITEMS = { ['Dodgy flyer'] = true }
local function is_quest_drop(d)
	if QUEST_ITEMS[d.item] then return true end
	local n = notes_plain(d.json)
	return n:find('only during') ~= nil or n:find('only dropped during') ~= nil
end

local function collect()
	local fields = { 'page_name', 'item_name', 'drop_json' }
	local rows = bucket('dropsline').select(unpack(fields))
		.where('Category:Thieving').limit(5000).run()
	local extraConds = {}
	for _, n in ipairs(EXTRA_SOURCES) do table.insert(extraConds, { 'page_name', n }) end
	for _, r in ipairs(bucket('dropsline').select(unpack(fields))
		.where(bucket.Or(unpack(extraConds))).limit(5000).run()) do
		table.insert(rows, r)
	end

	-- pickpocket targets: thieving pages that are NPCs or monsters
	local npcs = page_set(bucket('dropsline').select('page_name')
		.where('Category:Thieving').where('Category:Non-player characters').limit(5000).run())
	for n in pairs(page_set(bucket('dropsline').select('page_name')
		.where('Category:Thieving').where('Category:Bestiary').limit(5000).run())) do npcs[n] = true end
	npcs['Dragonkin guard'] = true
	local questEntities = page_set(bucket('dropsline').select('page_name')
		.where('Category:Thievable quest entities').limit(5000).run())

	-- leave out event-only (recurring) and removed sources, such as the
	-- Easter spies, the Harvest Hollow coffins and the old Nest of eggs
	local excluded = {}
	for _, c in ipairs({ 'Category:Recurring content', 'Category:Removed content' }) do
		for n in pairs(page_set(bucket('dropsline').select('page_name')
			.where('Category:Thieving').where(c).limit(5000).run())) do excluded[n] = true end
	end

	local sources, order = {}, {}
	for _, r in ipairs(rows) do
		local ok, json = pcall(mw.text.jsonDecode, r.drop_json or '')
		if ok and type(json) == 'table' and has_type(json, 'thieving') and not excluded[r.page_name] then
			local src = sources[r.page_name]
			if not src then
				src = { name = r.page_name, drops = {}, seen = {} }
				sources[r.page_name] = src
				table.insert(order, r.page_name)
			end
			local item = json['Dropped item'] or r.item_name
			-- one drop per item per source; different quantities become variants
			-- of that drop, and versions of the source (for example per location)
			-- with another chance for the same quantity become a rarity range
			local lvl = drop_level(json)
			local d = src.seen[item]
			if not d then
				d = { item = item, json = json, level = lvl, variants = {}, byQty = {} }
				src.seen[item] = d
				table.insert(src.drops, d)
			elseif lvl and (not d.level or lvl < d.level) then
				d.level = lvl
			end
			local qk = tostring(json['Drop Quantity']) .. '|' .. tostring(json['Rolls'])
			local v = d.byQty[qk]
			if not v then
				v = { json = json, rarities = {}, seenRarity = {} }
				d.byQty[qk] = v
				table.insert(d.variants, v)
			end
			local rk = tostring(json['Rarity']) .. '|' .. tostring(json['Approx'])
			if not v.seenRarity[rk] then
				v.seenRarity[rk] = true
				table.insert(v.rarities, json)
			end
			if lvl and (not src.level or lvl < src.level) then src.level = lvl end
		end
	end

	-- classify every source
	for _, name in ipairs(order) do
		local src = sources[name]
		local questOnly = false
		if questEntities[name] then
			questOnly = true
			for _, d in ipairs(src.drops) do
				if d.json['Rarity'] ~= 'Always' or d.item == 'Coins' then questOnly = false break end
			end
		end
		local lname = mw.ustring.lower(name)
		if questOnly then src.group = 'quest'
		elseif npcs[name] then src.group = 'npc'
		elseif lname:find('stall') then src.group = 'stall'
		elseif lname:find('chest') then src.group = 'chest'
		elseif lname:find('safe') then src.group = 'safe'
		else src.group = 'other' end
	end

	-- flatten to one row per drop; drops that only exist during a quest go to
	-- the quest list, even when their source also has normal loot
	local list = {}
	for _, name in ipairs(order) do
		local src = sources[name]
		for _, d in ipairs(src.drops) do
			local ov = ITEM_OVERRIDES[d.item] or {}
			table.insert(list, {
				source = src.name,
				group = is_quest_drop(d) and 'quest'
					or ((src.group == 'npc' or src.group == 'other') and SUBGROUP_OF[src.name])
					or src.group,
				item = d.item,
				display = ov.name or d.item:gsub('#.*$', ''),
				image = ov.image,
				level = d.level or src.level or 1,
				json = d.json,
				variants = d.variants,
			})
		end
	end
	table.sort(list, function(a, b)
		local ga, gb = GROUP_BY_KEY[a.group].order, GROUP_BY_KEY[b.group].order
		if ga ~= gb then return ga < gb end
		if a.level ~= b.level then return a.level < b.level end
		if a.source ~= b.source then return a.source < b.source end
		return a.display < b.display
	end)
	return list
end

---------------------------------------------------------------------------
-- rendering
---------------------------------------------------------------------------

local function rarity_info(json)
	local r = mw.text.trim(tostring(json['Rarity'] or 'Unknown'))
	local named = NAMED_RARITIES[mw.ustring.lower(r)]
	local cls, val
	if named then
		cls, val = named[1], named[2]
	else
		local a, b = r:gsub(',', ''):match('^~?%s*([%d%.]+)%s*/%s*([%d%.]+)$')
		a, b = tonumber(a), tonumber(b)
		if a and b and b > 0 then
			val = a / b
			cls = val >= 1 and 'table-bg-blue'
				or val >= 1 / 16 and 'table-bg-green'
				or val >= 1 / 64 and 'table-bg-yellow'
				or val >= 1 / 256 and 'table-bg-orange'
				or 'table-bg-red'
		else
			cls, val = 'table-bg-grey', -1
		end
	end
	local text = r
	-- show fractions as "1/x", like the drop tables on the source pages
	if val and val > 0 and val < 1 and not named then
		local x = 1 / val
		local shown = x >= 100 and lang:formatNum(math.floor(x + 0.5))
			or tostring(tonumber(string.format('%.3g', x)))
		text = '<span title="' .. r .. '">1/' .. shown .. '</span>'
	end
	if (json['Approx'] == true or r:find('^~')) and not text:find('^~') then text = '~' .. text end
	local rolls = tonumber(json['Rolls'])
	if rolls and rolls > 1 then text = rolls .. ' × ' .. text end
	return text, cls, val
end

-- one rarity, or a range when versions of a source have different chances
local function rarity_cell(v)
	if #v.rarities <= 1 then return rarity_info(v.json) end
	local best, worst
	for _, j in ipairs(v.rarities) do
		local text, cls, val = rarity_info(j)
		local e = { text = text, cls = cls, val = val }
		if not best or val > best.val then best = e end
		if not worst or val < worst.val then worst = e end
	end
	if best.text == worst.text then return best.text, best.cls, best.val end
	return best.text .. ' – ' .. worst.text, best.cls, best.val
end

local function rarity_key(v)
	local t = {}
	for _, j in ipairs(v.rarities) do table.insert(t, tostring(j['Rarity']) .. tostring(j['Approx'])) end
	table.sort(t)
	return table.concat(t, ';')
end

-- everything that makes a drop different, for merging identical drops of different sources
local function variants_key(row)
	local t = {}
	for _, v in ipairs(row.variants) do
		table.insert(t, tostring(v.json['Drop Quantity']) .. '@' .. tostring(v.json['Rolls']) .. '@' .. rarity_key(v))
	end
	table.sort(t)
	return table.concat(t, '#')
end

local VERSION_NOTE = 'The chance differs between versions of this source (for example per location); see the source page for details.'

local function quantity_text(json)
	local q = tostring(json['Drop Quantity'] or 'Unknown')
	q = q:gsub(',%s+', '; ')
	q = q:gsub('%s*%(noted%)', ' <small>(noted)</small>')
	return q, tonumber(json['Quantity High']) or tonumber(json['Quantity Low']) or 0
end

local function notes_list(json)
	local out = {}
	local function add(list)
		if type(list) ~= 'table' then return end
		for _, n in ipairs(list) do
			local c = type(n) == 'table' and n.content or n
			if type(c) == 'string' and mw.text.trim(c) ~= '' then table.insert(out, mw.text.trim(c)) end
		end
	end
	if type(json['Name Notes']) == 'string' and json['Name Notes'] ~= '' then table.insert(out, json['Name Notes']) end
	add(json['Quantity Notes'])
	add(json['Rarity Notes'])
	return out
end

local function image_for(row)
	if row.item == 'Coins' then
		return coins_image(row.json['Quantity High'] or 1)
	end
	if (ITEM_OVERRIDES[row.item] or {}).noimage then return nil end
	return row.image or (row.item:gsub('#.*$', '') .. '.png')
end

local function price_cell(tr, row)
	local price = geprices[row.item] or geprices[row.display]
	if row.item == 'Coins' then price = 1 end
	local td = tr:tag('td'):css('text-align', 'right')
	if type(price) == 'number' and price >= 0 then
		td:attr('data-sort-value', price):wikitext(lang:formatNum(price))
	else
		td:attr('data-sort-value', -1):addClass('table-na'):wikitext('<small>Not sold</small>')
	end
end

-- merge rows that are the same drop (item, quantity, rarity, level) from
-- different sources into one row listing all those sources; their notes are combined
local function merge(rows)
	local out, byKey = {}, {}
	for _, r in ipairs(rows) do
		local key = table.concat({
			r.group, r.item, variants_key(r),
		}, '|')
		local m = byKey[key]
		if not m then
			m = {
				group = r.group, item = r.item, display = r.display, image = r.image,
				level = r.level, maxlevel = r.level, json = r.json, variants = r.variants, notes = {}, seenNote = {},
				sources = {}, seenSource = {},
			}
			byKey[key] = m
			table.insert(out, m)
		end
		if not m.seenSource[r.source] then
			m.seenSource[r.source] = true
			table.insert(m.sources, r.source)
		end
		if r.level < m.level then m.level = r.level end
		if r.level > m.maxlevel then m.maxlevel = r.level end
		local notes = {}
		for _, v in ipairs(r.variants) do
			for _, n in ipairs(notes_list(v.json)) do table.insert(notes, n) end
			if #v.rarities > 1 then table.insert(notes, VERSION_NOTE) end
		end
		for _, n in ipairs(notes) do
			if not m.seenNote[n] then
				m.seenNote[n] = true
				table.insert(m.notes, n)
			end
		end
	end
	return out
end

local function count_sources(rows)
	local s, n = {}, 0
	for _, r in ipairs(rows) do
		for _, src in ipairs(r.sources) do
			if not s[src] then s[src] = true n = n + 1 end
		end
	end
	return n
end

-- rows must be merged rows; prefix makes the note anchors unique on the page
local function render_table(rows, showType, prefix)
	local t = mw.html.create('table')
		:addClass('wikitable sortable sticky-header')
	local head = t:tag('tr')
	head:tag('th'):addClass('unsortable'):css('width', '32px')
	head:tag('th'):wikitext('Item')
	head:tag('th'):wikitext('Source')
	if showType then head:tag('th'):wikitext('Type') end
	head:tag('th'):attr('title', 'Thieving level required'):wikitext('Level')
	head:tag('th'):wikitext('Quantity')
	head:tag('th'):wikitext('Rarity')
	head:tag('th'):attr('title', 'Grand Exchange price per item'):wikitext('GE price')

	local noteIndex, noteOrder = {}, {}
	for _, row in ipairs(rows) do
		local tr = t:tag('tr')
		tr:tag('td'):addClass('inventory-image'):css('text-align', 'center')
			:wikitext(image_for(row) and ('[[File:' .. image_for(row) .. '|link=' .. row.item .. ']]') or '')

		local itemCell = '[[' .. row.item .. '|' .. row.display .. ']]'
		local marks = {}
		for _, n in ipairs(row.notes) do
			local i = noteIndex[n]
			if not i then
				table.insert(noteOrder, n)
				i = #noteOrder
				noteIndex[n] = i
			end
			table.insert(marks, '[[#' .. prefix .. '-note-' .. i .. '|' .. i .. ']]')
		end
		if #marks > 0 then
			itemCell = itemCell .. '<sup title="See the notes below the table">&#91;' .. table.concat(marks, ', ') .. '&#93;</sup>'
		end
		tr:tag('td'):attr('data-sort-value', row.display):wikitext(itemCell)

		local links = {}
		for _, src in ipairs(row.sources) do table.insert(links, '[[' .. src .. ']]') end
		tr:tag('td'):attr('data-sort-value', row.sources[1]):wikitext(table.concat(links, ', '))
		local lvl = row.level
		if row.maxlevel and row.maxlevel > row.level then lvl = row.level .. '–' .. row.maxlevel end
		tr:tag('td'):css('text-align', 'center'):attr('data-sort-value', row.level):wikitext(lvl)
		if #row.variants == 1 then
			local v = row.variants[1]
			local q, qsort = quantity_text(v.json)
			tr:tag('td'):css('text-align', 'center'):attr('data-sort-value', qsort):wikitext(q)
			local rtext, rcls, rval = rarity_cell(v)
			tr:tag('td'):addClass(rcls):css('text-align', 'center'):attr('data-sort-value', rval):wikitext(rtext)
		else
			-- several quantities of the same item: one line per quantity, most common first
			local lines = {}
			for _, v in ipairs(row.variants) do
				local q, qsort = quantity_text(v.json)
				local rtext, rcls, rval = rarity_cell(v)
				table.insert(lines, { q = q, qsort = qsort, rtext = rtext, rcls = rcls, rval = rval })
			end
			table.sort(lines, function(a, b)
				if a.rval ~= b.rval then return a.rval > b.rval end
				return a.qsort > b.qsort
			end)
			local qcell = tr:tag('td'):css('text-align', 'center'):css('padding', '0')
			local rcell = tr:tag('td'):css('text-align', 'center'):css('padding', '0')
			local qmax, rbest = 0, -1
			for i, l in ipairs(lines) do
				local border = i > 1 and '1px solid rgba(128,128,128,0.35)' or 'none'
				qcell:tag('div'):css('padding', '2px 6px'):css('border-top', border):wikitext(l.q)
				rcell:tag('div'):addClass(l.rcls):css('padding', '2px 6px'):css('border-top', border):wikitext(l.rtext)
				qmax = math.max(qmax, l.qsort)
				rbest = math.max(rbest, l.rval)
			end
			qcell:attr('data-sort-value', qmax)
			rcell:attr('data-sort-value', rbest)
		end
		price_cell(tr, row)
	end

	local out = tostring(t)
	if #noteOrder > 0 then
		local notes = mw.html.create('div'):css('font-size', '85%')
		notes:tag('div'):css('font-weight', 'bold'):wikitext('Notes')
		local ol = notes:tag('ol')
		for i, n in ipairs(noteOrder) do
			ol:tag('li'):attr('id', prefix .. '-note-' .. i):wikitext(n)
		end
		out = out .. '\n' .. tostring(notes)
	end
	return out
end

-- the archaeology NPCs share almost the same loot with different chances:
-- one table with a rarity column per NPC instead of three long lists
local function render_arch(rows, prefix)
	local levels, byItem, order = {}, {}, {}
	for _, r in ipairs(rows) do
		levels[r.source] = math.min(levels[r.source] or 999, r.level)
		local it = byItem[r.item]
		if not it then
			it = { item = r.item, display = r.display, image = r.image, json = r.json, per = {}, notes = {}, seenNote = {} }
			byItem[r.item] = it
			table.insert(order, it)
		end
		it.per[r.source] = r
		for _, v in ipairs(r.variants) do
			local notes = notes_list(v.json)
			if #v.rarities > 1 then table.insert(notes, VERSION_NOTE) end
			for _, n in ipairs(notes) do
				if not it.seenNote[n] then
					it.seenNote[n] = true
					table.insert(it.notes, n)
				end
			end
		end
	end
	table.sort(order, function(a, b) return a.display < b.display end)

	local cols = {}
	for _, s in ipairs(ARCH_SOURCES) do
		if levels[s] then table.insert(cols, s) end
	end

	local t = mw.html.create('table'):addClass('wikitable sortable sticky-header')
	local head = t:tag('tr')
	head:tag('th'):addClass('unsortable'):css('width', '32px')
	head:tag('th'):wikitext('Item')
	for _, s in ipairs(cols) do
		head:tag('th'):wikitext('[[' .. s .. ']]<br><small>Level ' .. levels[s] .. '</small>')
	end
	head:tag('th'):attr('title', 'Grand Exchange price per item'):wikitext('GE price')

	local noteIndex, noteOrder = {}, {}
	for _, it in ipairs(order) do
		local tr = t:tag('tr')
		local img = image_for(it)
		tr:tag('td'):addClass('inventory-image'):css('text-align', 'center')
			:wikitext(img and ('[[File:' .. img .. '|link=' .. it.item .. ']]') or '')
		local itemCell = '[[' .. it.item .. '|' .. it.display .. ']]'
		local marks = {}
		for _, n in ipairs(it.notes) do
			local i = noteIndex[n]
			if not i then
				table.insert(noteOrder, n)
				i = #noteOrder
				noteIndex[n] = i
			end
			table.insert(marks, '[[#' .. prefix .. '-note-' .. i .. '|' .. i .. ']]')
		end
		if #marks > 0 then
			itemCell = itemCell .. '<sup title="See the notes below the table">&#91;' .. table.concat(marks, ', ') .. '&#93;</sup>'
		end
		tr:tag('td'):attr('data-sort-value', it.display):wikitext(itemCell)

		for _, s in ipairs(cols) do
			local r = it.per[s]
			local td = tr:tag('td'):css('text-align', 'center')
			if not r then
				td:addClass('table-na'):attr('data-sort-value', -1):wikitext('–')
			else
				local best = -1
				local lines = {}
				for _, v in ipairs(r.variants) do
					local rtext, rcls, rval = rarity_cell(v)
					local q = quantity_text(v.json)
					if q ~= '1' then rtext = rtext .. ' <small>(×' .. q .. ')</small>' end
					table.insert(lines, { text = rtext, cls = rcls, val = rval })
					best = math.max(best, rval)
				end
				td:attr('data-sort-value', best)
				if #lines == 1 then
					td:addClass(lines[1].cls):wikitext(lines[1].text)
				else
					td:css('padding', '0')
					for i, l in ipairs(lines) do
						td:tag('div'):addClass(l.cls):css('padding', '2px 6px')
							:css('border-top', i > 1 and '1px solid rgba(128,128,128,0.35)' or 'none')
							:wikitext(l.text)
					end
				end
			end
		end
		price_cell(tr, it)
	end

	local out = tostring(t)
	if #noteOrder > 0 then
		local notes = mw.html.create('div'):css('font-size', '85%')
		notes:tag('div'):css('font-weight', 'bold'):wikitext('Notes')
		local ol = notes:tag('ol')
		for i, n in ipairs(noteOrder) do
			ol:tag('li'):attr('id', prefix .. '-note-' .. i):wikitext(n)
		end
		out = out .. '\n' .. tostring(notes)
	end
	return out, #order
end

local function render_group(g, rows, prefix)
	if g.key == 'arch' then return render_arch(rows, prefix) end
	local merged = merge(rows)
	return render_table(merged, false, prefix), #merged
end

---------------------------------------------------------------------------
-- entry points
---------------------------------------------------------------------------

-- full overview: one table per type
function p.main(frame)
	local list = collect()
	local byGroup = {}
	for _, r in ipairs(list) do
		byGroup[r.group] = byGroup[r.group] or {}
		table.insert(byGroup[r.group], r)
	end
	local out, lastSection = {}, nil
	for _, g in ipairs(GROUPS) do
		local rows = byGroup[g.key]
		if rows then
			if g.section ~= lastSection then
				table.insert(out, '\n== ' .. g.section .. ' ==\n')
				lastSection = g.section
			end
			if g.title then table.insert(out, '\n=== ' .. g.title .. ' ===\n') end
			if g.intro then table.insert(out, g.intro .. '\n\n') end
			table.insert(out, (render_group(g, rows, 'tl-' .. g.key)))
			table.insert(out, '\n')
		end
	end
	return table.concat(out)
end

-- filtered results for the search form
function p.search(frame)
	local args = frame.args
	local term = mw.ustring.lower(mw.text.trim(args.search or ''))
	local typ = mw.ustring.lower(mw.text.trim(args.type or 'all'))
	local minlevel = tonumber(args.minlevel) or 1
	local maxlevel = tonumber(args.maxlevel) or 120
	local anyType = typ == '' or typ == 'all'

	local rows = {}
	for _, r in ipairs(collect()) do
		local inGroup = anyType or mw.ustring.lower(GROUP_BY_KEY[r.group].type) == typ
		if inGroup and r.level >= minlevel and r.level <= maxlevel then
			if term == ''
				or mw.ustring.find(mw.ustring.lower(r.display), term, 1, true)
				or mw.ustring.find(mw.ustring.lower(r.item), term, 1, true)
				or mw.ustring.find(mw.ustring.lower(r.source), term, 1, true) then
				table.insert(rows, r)
			end
		end
	end
	if #rows == 0 then
		return "'''No Thieving loot found.''' Try a shorter search term, another type or a wider level range."
	end

	local srcs, nsrc = {}, 0
	for _, r in ipairs(rows) do
		if not srcs[r.source] then srcs[r.source] = true nsrc = nsrc + 1 end
	end

	-- one table per type, each under its own subheading
	local byGroup = {}
	for _, r in ipairs(rows) do
		byGroup[r.group] = byGroup[r.group] or {}
		table.insert(byGroup[r.group], r)
	end
	local parts, total = {}, 0
	for _, g in ipairs(GROUPS) do
		local grows = byGroup[g.key]
		if grows then
			local html, count = render_group(g, grows, 'tl-search-' .. g.key)
			total = total + count
			table.insert(parts, string.format('\n<div style="font-size:115%%;font-weight:bold;margin:1em 0 0.3em;">%s <span style="font-weight:normal;font-size:85%%;opacity:0.8;">(%d %s)</span></div>\n',
				g.title and (g.section .. ': ' .. g.title) or g.section, count, count == 1 and 'result' or 'results'))
			table.insert(parts, html)
			table.insert(parts, '\n')
		end
	end
	return string.format("'''%d %s from %d %s.'''\n",
		total, total == 1 and 'result' or 'results',
		nsrc, nsrc == 1 and 'source' or 'sources') .. table.concat(parts)
end

return p