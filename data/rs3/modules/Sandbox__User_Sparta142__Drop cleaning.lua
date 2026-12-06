-- Module:Sandbox/User:Sparta142/Drop cleaning
-- Backend for [[User:Sparta142/Sandbox/Drop cleaning]].
-- Looks up a monster's drops from Bucket:Dropsline and lists which drop cleaners would act on them.
--
-- Layout of this module:
--   1. Item data (categories, sub-tables, Grimoire tiers)
--   2. Shared helpers
--   3. One function per drop cleaner          <- add/edit cleaners here
--   4. CLEANERS list (display order)          <- and register them here
--   5. Main: fetch drops, run every cleaner, combine and render the results

local p = {}

---------------------------------------------------------------------------
-- 1. Item data
-- Item names are compared lowercased, with any trailing "(...)" stripped,
-- e.g. "Bones (noted)" -> "bones", "Clue scroll (hard)" -> "clue scroll".
---------------------------------------------------------------------------
local function any(n, patterns)
	for _, pat in ipairs(patterns) do
		if n:find(pat) then return true end
	end
	return false
end

local function exact(set)
	local s = {}
	for _, v in ipairs(set) do s[v] = true end
	return function(n) return s[n] == true end
end

local function tierMap(groups)
	local m = {}
	for tier, names in ipairs(groups) do
		for _, n in ipairs(names) do m[n] = tier end
	end
	return m
end

-- Underworld Grimoire: lowest tier that can port each bone type.
local GRIMOIRE_PAGES = { 'Underworld Grimoire 1', 'Underworld Grimoire 2', 'Underworld Grimoire 3', 'Underworld Grimoire 4' }
local GRIMOIRE_TIER = tierMap{
	{ 'bones', 'big bones' },
	{ 'baby dragon bones', 'wyvern bones' },
	{ 'dragon bones', 'dagannoth bones', 'airut bones', 'ourg bones', 'hardened dragon bones', 'dragonkin bones' },
	{ 'dinosaur bones', 'frost dragon bones', 'reinforced dragon bones' },
}

-- Wood box: each tier also holds everything from lower tiers.
local WOOD_PAGES = {
	'Wood box', 'Oak wood box', 'Willow wood box', 'Teak wood box', 'Maple wood box', 'Acadia wood box',
	'Mahogany wood box', 'Yew wood box', 'Magic wood box', 'Elder wood box', 'Eternal magic wood box',
}
local WOOD_TIER = tierMap{
	{ 'logs', 'achey tree logs' },
	{ 'oak logs' },
	{ 'willow logs' },
	{ 'teak logs' },
	{ 'maple logs' },
	{ 'acadia logs', 'arctic pine logs', 'eucalyptus logs' },
	{ 'mahogany logs' },
	{ 'yew logs', 'blisterwood logs' },
	{ 'magic logs', 'cursed magic logs' },
	{ 'elder logs' },
	{ 'eternal magic logs' },
}

-- Ore box: each tier also holds everything from lower tiers (and matching stone spirits).
local ORE_PAGES = {
	'Bronze ore box', 'Iron ore box', 'Steel ore box', 'Mithril ore box', 'Adamant ore box', 'Rune ore box',
	'Orikalkum ore box', 'Necronium ore box', 'Bane ore box', 'Elder rune ore box', 'Primal ore box',
}
local ORE_TIER = tierMap{
	{ 'copper ore', 'tin ore' },
	{ 'iron ore' },
	{ 'coal', 'silver ore' },
	{ 'mithril ore' },
	{ 'adamantite ore', 'luminite', 'gold ore' },
	{ 'runite ore' },
	{ 'orichalcite ore', 'drakolith' },
	{ 'necrite ore', 'phasmatite' },
	{ 'banite ore' },
	{ 'light animica', 'dark animica' },
	{ 'novite ore', 'bathus ore', 'marmaros ore', 'kratonium ore', 'fractite ore', 'zephyrium ore',
	  'argonite ore', 'katagon ore', 'gorgonite ore', 'promethium ore', 'platinum ore' },
}

-- Ash urns: each urn also accepts the ashes of lower urns.
local URN_PAGES = { 'Impious urn', 'Accursed urn', 'Infernal urn' }
local ASH_TIER = tierMap{
	{ 'impious ashes' },
	{ 'accursed ashes' },
	{ 'infernal ashes', 'tortured ashes', 'searing ashes' },
}

-- Spring cleaner upgrades. Tier 2+ can be worn in the pocket slot (the form assumes backpack).
local SPRING_PAGES = {
	'Spring cleaner', 'Spring cleaner 2000', 'Spring cleaner 3000',
	'Spring cleaner 5000', 'Spring cleaner 9000', 'Spring cleaner 9001',
}
local SPRING_SALVAGE_TIER = 2 -- 2000: low alch salvage (3000 adds disassembly)
local SPRING_NOTED_TIER = 6   -- 9001: handles noted items

-- Items the spring cleaner dismantles (besides leather/d'hide armour, matched by prefix).
local DISMANTLE_ITEMS = {}
for _, n in ipairs{ 'air battlestaff', 'earth battlestaff', 'fire battlestaff', 'water battlestaff',
		'shortbow', 'longbow' } do
	DISMANTLE_ITEMS[n] = true
end
for _, wood in ipairs{ 'oak', 'willow', 'maple', 'yew', 'magic' } do
	DISMANTLE_ITEMS[wood .. ' shortbow'] = true
	DISMANTLE_ITEMS[wood .. ' longbow'] = true
end
for _, gem in ipairs{ 'gold', 'sapphire', 'emerald', 'ruby', 'diamond', 'dragonstone' } do
	for _, kind in ipairs{ 'ring', 'necklace', 'amulet', 'bracelet' } do
		DISMANTLE_ITEMS[gem .. ' ' .. kind] = true
	end
end

-- Stone spirits use the tier of their ore.
local function oreTier(n)
	if ORE_TIER[n] then return ORE_TIER[n] end
	local base = n:match('^(.-) stone spirit$')
	if base then return ORE_TIER[base] or ORE_TIER[base .. ' ore'] end
	return nil
end

-- Category name -> test on the normalised item name.
local CATEGORIES = {
	herb     = function(n) return n:find('^grimy ') ~= nil end,
	seed     = function(n) return any(n, { ' seeds?$', '^seeds?$' }) end,
	bones    = function(n) return any(n, { 'bones$' }) end,
	ashes    = function(n) return ASH_TIER[n] ~= nil end,
	infernal = exact{ 'infernal ashes' },
	coins    = function(n) return n:find('^coins') ~= nil end,
	charm    = function(n) return n:find(' charms?$') ~= nil end,
	gem      = function(n) return n:find('^uncut ') ~= nil end,
	-- Spirit gems ("Spirit sapphire" to "Spirit onyx") are separate items from uncut gems
	spiritgem = exact{ 'spirit sapphire', 'spirit emerald', 'spirit ruby', 'spirit diamond',
		'spirit dragonstone', 'spirit onyx' },
	salvage  = function(n) return n:find('salvage') ~= nil end,
	-- Spring cleaner dismantle mode: plain battlestaves, leather armour, bows, jewellery
	dismantle = function(n)
		return DISMANTLE_ITEMS[n] == true
			or n:find("d'hide ", 1, true) ~= nil
			or any(n, { '^snakeskin ', '^leather ', '^hard leather ' })
	end,
	clue     = function(n) return n:find('clue scroll', 1, true) ~= nil end,
	logs     = function(n) return WOOD_TIER[n] ~= nil or n:find(' logs$') ~= nil end,
	ore      = function(n) return oreTier(n) ~= nil end,
	-- Plain planks only; refined planks are not stored
	plank    = exact{ 'plank', 'oak plank', 'willow plank', 'teak plank', 'maple plank', 'acadia plank',
		'mahogany plank', 'yew plank', 'magic plank', 'elder plank', 'eternal plank' },
}

-- Drop sub-tables listed as a single DropsLine (e.g. "Herb drop table").
-- Keyword in the table name -> categories it can roll.
local SUBTABLES = {
	{ 'herb', { 'herb' } },
	{ 'seed', { 'seed' } },
	{ 'gem',  { 'gem' } },
	{ 'rare', { 'gem', 'coins' } },
	{ 'charm', { 'charm' } },
}

---------------------------------------------------------------------------
-- 2. Shared helpers
---------------------------------------------------------------------------
local function normalise(name)
	name = mw.text.trim(name or '')
	name = name:gsub('%s*%b()%s*$', '')
	return mw.ustring.lower(name)
end

local function categoriesFor(itemName)
	local n = normalise(itemName)
	local cats, viaTable = {}, false

	if n:find('drop table') then
		viaTable = true
		for _, st in ipairs(SUBTABLES) do
			if n:find(st[1], 1, true) then
				for _, c in ipairs(st[2]) do cats[c] = true end
			end
		end
	else
		for cat, fn in pairs(CATEGORIES) do
			if fn(n) then cats[cat] = true end
		end
	end
	return cats, viaTable
end

local function truthy(v)
	v = mw.text.trim(tostring(v or '')):lower()
	return v == 'true' or v == 'yes' or v == '1' or v == 'on'
end

-- Form value, or nil if blank or "None".
local function option(v)
	v = mw.text.trim(tostring(v or ''))
	if v == '' or v:lower() == 'none' then return nil end
	return v
end

-- Form value ("Tier N", "N" or a page name, singular or plural) -> tier index, or nil.
local function parseTier(value, pages)
	value = option(value)
	if not value then return nil end
	local n = tonumber(value:match('^[Tt]ier%s*(%d+)$') or value)
	if n and pages[n] then return n end
	local v = value:lower()
	for i, pg in ipairs(pages) do
		pg = pg:lower()
		if pg == v or pg .. 's' == v then return i end
	end
	return nil
end

-- Number of distinct item kinds; a sub-table line can roll several, so counts 2.
-- With splitNoted, the noted and un-noted forms of an item are separate kinds,
-- as they take separate backpack slots (d.mixed: the monster drops both).
local function countKinds(drops, splitNoted)
	local kinds, n = {}, 0
	local function add(k)
		if not kinds[k] then
			kinds[k] = true
			n = n + 1
		end
	end
	for _, d in ipairs(drops) do
		if d.e.viaTable then
			n = n + 2
		elseif splitNoted then
			if d.mixed or not d.e.noted then add(d.e.norm) end
			if d.mixed or d.e.noted then add(d.e.norm .. '|noted') end
		else
			add(d.e.norm)
		end
	end
	return n
end

-- Builds the context object handed to every cleaner function.
--   ctx.args               form arguments
--   ctx.toolbeltable(param) for "None/Backpack/Tool belt" dropdowns;
--                          returns slot, owned
--   ctx.option(param)      dropdown value, or nil for "None"
--   ctx.find(cats, filter) drops in any of `cats` (passing optional filter(entry));
--                          returns a fresh list of { e = entry } per call
--   ctx.result(r)          fills in r.effective / r.reason (see below) and returns r
--   ctx.tiered(r, pages, ownedTier)
--                          like ctx.result, for cleaners with tiers (each drop
--                          needs d.tier); picks/limits the tier shown
-- Reader-facing text conventions:
--   Effect (mode): sentence fragment, no closing period; extra detail in (...).
--   Remarks (reason): full sentence with a closing period.
--   Lists without an Oxford comma; skills linked; "experience" spelled out.
local SAVES_NO_SPACE = 'This monster drops only one item type it can hold, so it saves no backpack space.'

local function makeContext(args, byCat)
	local ctx = { args = args }

	local TOOLBELT_STATES = { ['Backpack'] = 'backpack', ['Tool belt'] = 'toolbelt' }
	function ctx.toolbeltable(param)
		local slot = TOOLBELT_STATES[option(args[param]) or '']
		-- Not owned: recommend it as a tool belt item
		return slot or 'toolbelt', slot ~= nil
	end
	function ctx.option(param) return option(args[param]) end

	function ctx.find(cats, filter)
		local drops, seen = {}, {}
		for _, cat in ipairs(cats) do
			for _, e in ipairs(byCat[cat] or {}) do
				local k = e.item .. '|' .. e.version
				if not filter or filter(e) then
					local d = seen[k]
					if not d then
						d = { e = e }
						seen[k] = d
						table.insert(drops, d)
					elseif d.e.noted ~= e.noted then
						d.mixed = true   -- dropped both noted and un-noted
					end
				end
			end
		end
		return drops
	end

	-- A cleaner result has:
	--   name      base name (used in the "Not effective" table)
	--   page      page/image shown in the table (defaults to name)
	--   mode      short description of what it does
	--   slot      'toolbelt', 'pocket' or 'backpack'
	--   owned     true if the user selected/ticked it in the form
	--   drops     list of { e = entry, note = optional string }
	--   minKinds  distinct items needed to be worth it; defaults to 2 for
	--             backpack items (must save a slot), otherwise 1
	--   splitNoted count noted and un-noted forms of an item as two kinds
	--   reason    set by the cleaner to force "not effective" with this reason
	--   hidden    set by the cleaner to leave it out of the output entirely
	--             (e.g. superseded by a better version the user owns)
	function ctx.result(r)
		r.page = r.page or r.name
		r.slot = r.slot or 'pocket'
		r.drops = r.drops or {}
		if r.reason or #r.drops == 0 then
			r.effective = false
			return r
		end
		local need = ctx.need(r)
		if countKinds(r.drops, r.splitNoted) >= need then
			r.effective = true
		else
			r.effective = false
			r.reason = SAVES_NO_SPACE
		end
		return r
	end

	function ctx.need(r)
		return r.minKinds or (r.slot == 'backpack' and 2 or 1)
	end

	function ctx.tiered(r, pages, ownedTier)
		r.slot = r.slot or 'pocket'
		local need = ctx.need(r)
		local function kindsUpTo(t)
			local c = {}
			for _, d in ipairs(r.drops) do
				if d.tier <= t then table.insert(c, d) end
			end
			return countKinds(c, r.splitNoted)
		end
		-- Lowest tier that is worth it on its own
		local rec
		for t = 1, #pages do
			if kindsUpTo(t) >= need then rec = t break end
		end

		if ownedTier then
			r.owned = true
			r.page = pages[ownedTier]
			for _, d in ipairs(r.drops) do
				if d.tier > ownedTier then d.note = 'needs [[' .. pages[d.tier] .. ']]' end
			end
			if #r.drops > 0 and kindsUpTo(ownedTier) < need then
				if rec then
					r.reason = 'You need the [[' .. pages[rec] .. ']] or better.'
				else
					r.reason = SAVES_NO_SPACE
				end
			end
		elseif rec then
			r.page = pages[rec]
			for _, d in ipairs(r.drops) do d.note = '[[' .. pages[d.tier] .. ']]' end
		end
		return ctx.result(r)
	end

	return ctx
end

---------------------------------------------------------------------------
-- 3. Drop cleaners: one function each, taking ctx and returning a result
--    via ctx.result{...} (or ctx.tiered(...) for cleaners with tiers).
---------------------------------------------------------------------------

-- Pocket item; must be worn. Tier decides which bones it can port; never noted bones.
local function underworldGrimoire(ctx)
	local drops = ctx.find({ 'bones' }, function(e)
		return not e.noted and GRIMOIRE_TIER[e.norm] ~= nil
	end)
	for _, d in ipairs(drops) do d.tier = GRIMOIRE_TIER[d.e.norm] end
	return ctx.tiered({
		name = 'Underworld Grimoire',
		mode = 'Sends un-noted bones to [[focus storage]] while worn',
		slot = 'pocket',
		drops = drops,
	}, GRIMOIRE_PAGES, parseTier(ctx.option('grimoire'), GRIMOIRE_PAGES))
end

-- Also stores noted herbs.
local function herbBag(ctx)
	return ctx.result{
		name = 'Herb bag', mode = 'Stores grimy herbs', slot = 'backpack',
		drops = ctx.find{ 'herb' },
	}
end

-- Tool belt-able cleaners. Those that give experience are worth a backpack slot even
-- for a single item type (minKinds = 1).
-- Never takes noted herbs, and only herbs the player has the level to clean.
local function herbicide(ctx)
	local slot, owned = ctx.toolbeltable('herbicide')
	local r = {
		name = 'Herbicide',
		mode = 'Destroys grimy herbs for [[Herblore]] experience (not noted herbs, and only herbs you have the level to clean)',
		slot = slot, owned = owned, minKinds = 1,
		drops = ctx.find({ 'herb' }, function(e) return not e.noted end),
	}
	if #r.drops == 0 and #ctx.find{ 'herb' } > 0 then
		r.reason = 'This monster drops only noted herbs, which it cannot destroy.'
	end
	return ctx.result(r)
end

-- Seeds are never noted (they stack instead). Every selected seed is destroyed,
-- but experience is only given for seeds the player has the level to farm.
local function seedicide(ctx)
	local slot, owned = ctx.toolbeltable('seedicide')
	return ctx.result{
		name = 'Seedicide', mode = 'Destroys seeds for [[Farming]] experience (experience only granted for seeds you have the level to plant)',
		slot = slot, owned = owned, minKinds = 1,
		drops = ctx.find{ 'seed' },
	}
end

-- Like the boxes, does not collect on pickup; seeds have to be stored manually.
local function seedBag(ctx)
	return ctx.result{
		name = 'Seed bag', mode = 'Stores seeds (must be manually filled)',
		slot = 'backpack',
		drops = ctx.find{ 'seed' },
	}
end

local function bonecrusher(ctx)
	local slot, owned = ctx.toolbeltable('bonecrusher')
	return ctx.result{
		name = 'Bonecrusher', mode = 'Crushes bones for [[Prayer]] experience',
		slot = slot, owned = owned, minKinds = 1,
		drops = ctx.find{ 'bones' },
	}
end

local function charmingImp(ctx)
	local slot, owned = ctx.toolbeltable('charming_imp')
	return ctx.result{
		name = 'Charming imp', mode = 'Picks up charms or destroys them for [[Summoning]] experience',
		slot = slot, owned = owned, minKinds = 1,
		drops = ctx.find{ 'charm' },
	}
end

-- Coins stack, so in the backpack this saves no slots on its own.
local function advancedGoldAccumulator(ctx)
	local slot, owned = ctx.toolbeltable('adv_gold_accumulator')
	local r = {
		name = 'Advanced gold accumulator', mode = 'Sends coins to the [[money pouch]] (10% fee)',
		slot = slot, owned = owned,
		drops = ctx.find{ 'coins' },
	}
	if slot == 'backpack' and #r.drops > 0 then
		r.reason = 'Coins already stack in one slot, so it saves no backpack space.'
	end
	return ctx.result(r)
end

-- Redundant if the advanced version is being used, so it is left out entirely.
local function goldAccumulator(ctx)
	local r = {
		name = 'Gold accumulator', mode = 'Sends coins to the [[money pouch]]',
		drops = ctx.find{ 'coins' },
	}
	local _, advOwned = ctx.toolbeltable('adv_gold_accumulator')
	if advOwned then
		r.hidden = true
	end
	return ctx.result(r)
end

-- Urns delete matching ash drops from demons and store the Prayer experience instead,
-- so they are worth a slot even for a single ash type.
local function ashUrn(ctx)
	local drops = ctx.find{ 'ashes' }
	for _, d in ipairs(drops) do d.tier = ASH_TIER[d.e.norm] end
	return ctx.tiered({
		name = 'Impious urn', mode = 'Automatically collects ashes dropped by demons',
		slot = 'backpack', minKinds = 1, drops = drops,
	}, URN_PAGES, parseTier(ctx.option('ash_urn'), URN_PAGES))
end

local function attunedEctoplasmator(ctx)
	return ctx.result{
		name = 'Attuned ectoplasmator', mode = 'Absorbs infernal ashes for [[Prayer]] experience',
		drops = ctx.find{ 'infernal' },
	}
end

-- One row for whichever gem storage item the user picked (or the cheapest one
-- that is worth it if none). Tier 1 = Gem bag; tier 2 = Upgraded gem bag, and
-- the Artificer's measure holds the same gems as the Upgraded gem bag.
local GEM_TIER = tierMap{
	{ 'uncut sapphire', 'uncut emerald', 'uncut ruby', 'uncut diamond' },
	{ 'uncut dragonstone', 'uncut opal', 'uncut jade', 'uncut red topaz' },
}
local GEM_STORAGE = {
	['Gem bag'] = 'Holds up to 100 uncut gems in total (sapphires, emeralds, rubies and diamonds)',
	['Upgraded gem bag'] = 'Holds up to 100 of each uncut gem (sapphires, emeralds, rubies, diamonds, '
		.. 'dragonstones, opals, jade and red topaz)',
	["Artificer's measure"] = 'Holds up to 100 of each uncut gem up to dragonstone, plus opals, jade and red topaz, '
		.. 'and stores them as you pick them up',
}
local function gemStorage(ctx)
	local choice = ctx.option('gem_storage')
	if choice and not GEM_STORAGE[choice] then choice = nil end
	local pages = { 'Gem bag', choice == "Artificer's measure" and choice or 'Upgraded gem bag' }
	local drops = ctx.find({ 'gem' }, function(e) return GEM_TIER[e.norm] ~= nil end)
	for _, d in ipairs(drops) do d.tier = GEM_TIER[d.e.norm] end
	local r = ctx.tiered({
		name = 'Gem bag',
		mode = choice and GEM_STORAGE[choice]
			or "Holds up to 100 uncut sapphires, emeralds, rubies and diamonds in total "
				.. "(the Upgraded gem bag and Artificer's measure hold 100 of each and also take dragonstones, opals, jade and red topaz)",
		-- Noted and un-noted uncut rubies take two slots, so storing both saves one
		slot = 'backpack', splitNoted = true, drops = drops,
	}, pages, parseTier(choice, pages))
	if choice then r.name = choice end
	return r
end

local function spiritGemBag(ctx)
	return ctx.result{
		name = 'Spirit gem bag', mode = 'Stores spirit gems', slot = 'backpack',
		drops = ctx.find{ 'spiritgem' },
	}
end

-- Boxes do not collect on pickup; logs/ores have to be stored manually.
local function woodBox(ctx)
	local drops = ctx.find({ 'logs' }, function(e) return WOOD_TIER[e.norm] ~= nil end)
	for _, d in ipairs(drops) do d.tier = WOOD_TIER[d.e.norm] end
	return ctx.tiered({
		name = 'Wood box', mode = 'Stores logs (must be manually filled)',
		slot = 'backpack', drops = drops,
	}, WOOD_PAGES, parseTier(ctx.option('wood_box'), WOOD_PAGES))
end

local function oreBox(ctx)
	local drops = ctx.find({ 'ore' }, function(e) return oreTier(e.norm) ~= nil end)
	for _, d in ipairs(drops) do d.tier = oreTier(d.e.norm) end
	return ctx.tiered({
		name = 'Ore box', mode = 'Stores [[ores]] and [[stone spirits]] (must be manually filled)',
		slot = 'backpack', drops = drops,
	}, ORE_PAGES, parseTier(ctx.option('ore_box'), ORE_PAGES))
end

-- Like the boxes, does not collect on pickup. Upgrades only raise capacity, so
-- there is no form option. Noted planks already stack, so they are not counted.
local function plankBox(ctx)
	return ctx.result{
		name = 'Plank box', mode = 'Stores planks (must be manually filled)',
		slot = 'backpack',
		drops = ctx.find({ 'plank' }, function(e) return not e.noted end),
	}
end

-- Can be carried or worn; the form says which.
local function charosClueCarrier(ctx)
	local slot = ({
		['Backpack'] = 'backpack',
		['Equipped'] = 'pocket',
	})[ctx.option('clue_carrier') or '']
	return ctx.result{
		name = "Charos' clue carrier", mode = 'Stores sealed clue scrolls',
		slot = slot or 'pocket', owned = slot ~= nil,
		drops = ctx.find{ 'clue' },
	}
end

-- Tier decides what it handles: dismantlable items from the start, salvage
-- from 2000, noted items from 9001. 2000+ can be worn in the pocket, but the
-- form assumes every tier is held in the backpack.
local function springCleaner(ctx)
	-- Unstrung bows/amulets are unfinished items, which it ignores
	local drops = ctx.find({ 'dismantle', 'salvage' }, function(e)
		return not e.item:find('%(u%)') and not e.item:find('%(unstrung%)')
	end)
	for _, d in ipairs(drops) do
		local e = d.e
		if e.noted then
			d.tier = SPRING_NOTED_TIER
		elseif e.norm:find('salvage') then
			d.tier = SPRING_SALVAGE_TIER
		else
			d.tier = 1
		end
	end
	return ctx.tiered({
		name = 'Spring cleaner', mode = '[[Spring cleaner#Dismantle mode|Dismantles]], [[Spring cleaner#Low alch mode|alchemises]] or [[Spring cleaner#Disassembly mode|disassembles]] drops',
		slot = 'backpack', minKinds = 1, drops = drops,
	}, SPRING_PAGES, parseTier(ctx.option('spring_cleaner'), SPRING_PAGES))
end

---------------------------------------------------------------------------
-- 4. Registered cleaners, in display order.
---------------------------------------------------------------------------
local CLEANERS = {
	underworldGrimoire,
	herbBag,
	herbicide,
	seedicide,
	seedBag,
	bonecrusher,
	ashUrn,
	attunedEctoplasmator,
	goldAccumulator,
	advancedGoldAccumulator,
	charmingImp,
	gemStorage,
	spiritGemBag,
	woodBox,
	oreBox,
	plankBox,
	charosClueCarrier,
	springCleaner,
}

---------------------------------------------------------------------------
-- 5. Main
---------------------------------------------------------------------------
local SLOT_LABEL = { toolbelt = 'Tool belt', pocket = 'Pocket', backpack = 'Backpack' }
local function resolveTitle(input)
	input = mw.text.trim(input or '')
	input = input:gsub('#.*$', '')
	if input == '' then return nil end
	local t = mw.title.new(input)
	if not t then return nil end
	if t.isRedirect and t.redirectTarget then
		t = t.redirectTarget
	end
	return t
end

local function fetchDrops(pageName)
	local ok, rows = pcall(function()
		return bucket('dropsline')
			.select('page_name', 'page_name_sub', 'item_name', 'drop_json')
			.where('page_name', pageName)
			.limit(5000)
			.run()
	end)
	if not ok then return nil, tostring(rows) end
	return rows or {}
end

local function decode(json)
	if not json or json == '' then return {} end
	local ok, data = pcall(mw.text.jsonDecode, json)
	return ok and type(data) == 'table' and data or {}
end

local function err(msg)
	return '<strong class="error">' .. msg .. '</strong>'
end

-- Monster version of a drop line, from the #anchor in page_name_sub ('' if none)
local function rowVersion(row)
	return (row.page_name_sub or ''):match('#(.+)$') or ''
end

-- Bucket rows -> category -> list of drop entries, plus drops matching nothing.
local function groupDrops(rows)
	local byCat, unmatched, seen = {}, {}, {}
	for _, row in ipairs(rows) do
		local data = decode(row.drop_json)
		-- Rare drop table lines store the name under 'Dropped item from RDT'
		local item = row.item_name or data['Dropped item'] or data['Dropped item from RDT']
		if item and item ~= '' then
			local version = rowVersion(row)
			local qty = tostring(data['Drop Quantity'] or '')
			local key = item .. '|' .. version .. '|' .. qty .. '|' .. tostring(data['Rarity'])
			if not seen[key] then
				seen[key] = true
				local entry = {
					item = item,
					norm = normalise(item),
					version = version,
					noted = (item .. ' ' .. qty):lower():find('noted', 1, true) ~= nil,
				}
				local cats, viaTable = categoriesFor(item)
				entry.viaTable = viaTable
				local hit = false
				for cat in pairs(cats) do
					byCat[cat] = byCat[cat] or {}
					table.insert(byCat[cat], entry)
					hit = true
				end
				if not hit then table.insert(unmatched, entry) end
			end
		end
	end
	return byCat, unmatched
end

-- Items cell: an unordered list. Lists this long or longer are collapsible and
-- start collapsed, so one long row does not stretch the table. Shorter lists
-- stay plain, as a toggle beside two or three items only adds clutter.
local ITEMS_COLLAPSE_AT = 6

local function renderItems(lines)
	if #lines == 0 then return '' end
	local ul = '<ul><li>' .. table.concat(lines, '</li><li>') .. '</li></ul>'
	if #lines < ITEMS_COLLAPSE_AT then return ul end
	return '<div class="mw-collapsible mw-collapsed" data-expandtext="Show '
		.. #lines .. ' items" data-collapsetext="Hide">'
		.. '<div class="mw-collapsible-content">' .. ul .. '</div></div>'
end

-- Wikitext table (not mw.html), because {{Pic link table}} emits two cells
-- (image || link) in table syntax. The caller preprocesses the output.
-- perVersion: the table sits in a version tab, so the version note is left out.
local function renderTable(list, perVersion)
	local w = {
		'{| class="wikitable sortable align-center-3"',
		'! colspan="2" | Cleaner !! Slot !! Effect !! class="unsortable" | Items',
	}
	for _, r in ipairs(list) do
		local lines = {}
		for _, d in ipairs(r.drops) do
			local e = d.e
			local s = '[[File:' .. e.item .. '.png|link=' .. e.item .. ']] [[' .. e.item .. ']]'
			if e.version ~= '' and not perVersion then s = s .. ' <small>[' .. e.version .. ']</small>' end
			if e.viaTable then s = s .. ' <small>(sub-table)</small>' end
			if d.note then s = s .. ' <small>(' .. d.note .. ')</small>' end
			table.insert(lines, s)
		end
		table.insert(w, '|-')
		table.insert(w, '|{{Pic link table|' .. r.page .. '|sort=' .. r.page .. '|border=no}}')
		table.insert(w, '| ' .. (SLOT_LABEL[r.slot] or r.slot))
		table.insert(w, '| ' .. r.mode)
		table.insert(w, '| style="text-align:left" | ' .. renderItems(lines))
	end
	table.insert(w, '|}')
	return '\n' .. table.concat(w, '\n') .. '\n'
end

local function pocketWarning(out, pocketUsers)
	if #pocketUsers > 1 then
		out:tag('p'):tag('strong'):addClass('error'):wikitext(
			'You can wear only one pocket item at a time, but these all need the pocket slot: '
			.. table.concat(pocketUsers, ', ') .. '.')
	end
end

-- Defined after p._main, which calls it
local analyse

function p.main(frame)
	local args = frame.args
	if not args.monster or args.monster == '' then
		args = frame:getParent().args
	end
	return p._main(args)
end

function p._main(args)
	if type(args) ~= 'table' then args = { monster = args } end
	local monster = args.monster

	local title = resolveTitle(monster)
	if not title then
		return err('Enter a monster name.')
	end
	if not title.exists then
		return err('No page named "' .. mw.text.nowiki(monster) .. '".')
	end
	local page = title.fullText

	local rows, qerr = fetchDrops(page)
	if not rows then
		return err('Bucket query failed: ' .. mw.text.nowiki(qerr))
	end
	if #rows == 0 then
		return err('No drops found in Bucket for [[' .. page .. ']].')
	end

	-- Monster versions (e.g. Normal mode, Hard mode), in the order Bucket gives them.
	-- A player fights one version at a time, so each gets its own results.
	-- Drop lines with no version are shared and count for every version.
	local versions, seenVersion = {}, {}
	for _, row in ipairs(rows) do
		local v = rowVersion(row)
		if v ~= '' and not seenVersion[v] then
			seenVersion[v] = true
			table.insert(versions, v)
		end
	end

	local out = mw.html.create('div')
	if #versions <= 1 then
		out:tag('p'):wikitext(string.format("'''[[%s]]''' has %d drop %s in Bucket.",
			page, #rows, #rows == 1 and 'line' or 'lines'))
		local body, pocketUsers = analyse(rows, args, false)
		pocketWarning(out, pocketUsers)
		out:wikitext(body)
	else
		out:tag('p'):wikitext(string.format(
			"'''[[%s]]''' has %d drop %s in Bucket across %d versions. Pick the version you are fighting.",
			page, #rows, #rows == 1 and 'line' or 'lines', #versions))
		local tabs, pocketUsers = {}, nil
		for _, v in ipairs(versions) do
			local sub = {}
			for _, row in ipairs(rows) do
				local rv = rowVersion(row)
				if rv == v or rv == '' then table.insert(sub, row) end
			end
			local body
			body, pocketUsers = analyse(sub, args, true)
			-- Tabber splits tabs on "|-|" and the tab name on the first "="
			table.insert(tabs, v:gsub('[=|]', ' ') .. '=\n' .. body)
		end
		-- Pocket items depend on the setup only, so warn once above the tabs
		pocketWarning(out, pocketUsers)
		out:wikitext('\n<tabber>\n' .. table.concat(tabs, '\n|-|\n') .. '\n</tabber>\n')
	end

	-- Expand {{Pic link table}} and <tabber>; #invoke output is not preprocessed otherwise
	return mw.getCurrentFrame():preprocess(tostring(out))
end

-- Results for one set of drop lines (one monster version, or the whole monster).
-- Returns the rendered wikitext and the owned cleaners that need the pocket slot.
analyse = function(rows, args, perVersion)
	local byCat, unmatched = groupDrops(rows)
	local ctx = makeContext(args, byCat)

	-- Run every cleaner and sort its result into a bucket
	local setup, other, useless, pocketUsers = {}, {}, {}, {}
	for _, cleaner in ipairs(CLEANERS) do
		local r = cleaner(ctx)
		if r.owned and r.slot == 'pocket' then table.insert(pocketUsers, r.page) end
		if r.hidden then
			-- Superseded by another cleaner the user owns: not listed anywhere
		elseif r.effective then
			table.insert(r.owned and setup or other, r)
		else
			table.insert(useless, r)
		end
	end
	local function byCount(a, b)
		if #a.drops ~= #b.drops then return #a.drops > #b.drops end
		return a.name < b.name
	end
	table.sort(setup, byCount)
	table.sort(other, byCount)
	-- Not effective: alphabetical by the name shown (owned tiered cleaners show their tier)
	for _, r in ipairs(useless) do r.shown = r.owned and r.page or r.name end
	table.sort(useless, function(a, b) return a.shown:lower() < b.shown:lower() end)

	-- Render
	local out = mw.html.create('div')
	local effective = #setup + #other
	out:tag('p'):wikitext(string.format("%d of %d cleaners %s effective.",
		effective, effective + #useless, effective == 1 and 'is' or 'are'))

	if #setup > 0 then
		out:tag('h3'):wikitext('Your setup')
		out:wikitext(renderTable(setup, perVersion))
	end
	if #other > 0 then
		out:tag('h3'):wikitext(#setup > 0 and 'Other effective cleaners' or 'Effective cleaners')
		out:wikitext(renderTable(other, perVersion))
	end

	if #useless > 0 then
		out:tag('h3'):wikitext('Not effective')
		local w = {
			'{| class="wikitable sortable"',
			'! colspan="2" | Cleaner !! class="unsortable" | Remarks',
		}
		for _, r in ipairs(useless) do
			local name = r.shown
			table.insert(w, '|-')
			table.insert(w, '|{{Pic link table|' .. name .. '|sort=' .. name .. '|border=no}}')
			table.insert(w, '| ' .. (r.reason or 'This monster drops nothing it can take.'))
		end
		table.insert(w, '|}')
		out:wikitext('\n' .. table.concat(w, '\n') .. '\n')
	end

	local footer = #unmatched == 0 and 'At least one cleaner handles every drop.'
		or #unmatched == 1 and '1 drop is not handled by any cleaner.'
		or string.format('%d drops are not handled by any cleaner.', #unmatched)
	out:tag('p'):tag('small'):wikitext(footer)

	return tostring(out), pocketUsers
end

return p