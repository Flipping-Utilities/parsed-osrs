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

local getArgs = require("Module:Arguments").getArgs

---------------------------------------------------------------------------
-- 1. Item data
-- Item names are compared lowercased, with any trailing "(...)" stripped,
-- e.g. "Bones (noted)" -> "bones", "Clue scroll (hard)" -> "clue scroll".
---------------------------------------------------------------------------
local function any(n, patterns)
	for _, pat in ipairs(patterns) do
		if n:find(pat) then
			return true
		end
	end
	return false
end

local function exact(set)
	local s = {}
	for _, v in ipairs(set) do
		s[v] = true
	end
	return function(n)
		return s[n] == true
	end
end

local function tierMap(groups)
	local m = {}
	for tier, names in ipairs(groups) do
		for _, n in ipairs(names) do
			m[n] = tier
		end
	end
	return m
end

-- Underworld Grimoire: lowest tier that can port each bone type.
local GRIMOIRE_PAGES =
	{ "Underworld Grimoire 1", "Underworld Grimoire 2", "Underworld Grimoire 3", "Underworld Grimoire 4" }
local GRIMOIRE_TIER = tierMap({
	{ "bones", "big bones" },
	{ "baby dragon bones", "wyvern bones" },
	{ "dragon bones", "dagannoth bones", "airut bones", "ourg bones", "hardened dragon bones", "dragonkin bones" },
	{ "dinosaur bones", "frost dragon bones", "reinforced dragon bones" },
})

-- Wood box: each tier also holds everything from lower tiers.
local WOOD_PAGES = {
	"Wood box",
	"Oak wood box",
	"Willow wood box",
	"Teak wood box",
	"Maple wood box",
	"Acadia wood box",
	"Mahogany wood box",
	"Yew wood box",
	"Magic wood box",
	"Elder wood box",
	"Eternal magic wood box",
}
local WOOD_TIER = tierMap({
	{ "logs", "achey tree logs" },
	{ "oak logs" },
	{ "willow logs" },
	{ "teak logs" },
	{ "maple logs" },
	{ "acadia logs", "arctic pine logs", "eucalyptus logs" },
	{ "mahogany logs" },
	{ "yew logs", "blisterwood logs" },
	{ "magic logs", "cursed magic logs" },
	{ "elder logs" },
	{ "eternal magic logs" },
})

-- Ore box: each tier also holds everything from lower tiers (and matching stone spirits).
local ORE_PAGES = {
	"Bronze ore box",
	"Iron ore box",
	"Steel ore box",
	"Mithril ore box",
	"Adamant ore box",
	"Rune ore box",
	"Orikalkum ore box",
	"Necronium ore box",
	"Bane ore box",
	"Elder rune ore box",
	"Primal ore box",
}
local ORE_TIER = tierMap({
	{ "copper ore", "tin ore" },
	{ "iron ore" },
	{ "coal", "silver ore" },
	{ "mithril ore" },
	{ "adamantite ore", "luminite", "gold ore" },
	{ "runite ore" },
	{ "orichalcite ore", "drakolith" },
	{ "necrite ore", "phasmatite" },
	{ "banite ore" },
	{ "light animica", "dark animica" },
	{
		"novite ore",
		"bathus ore",
		"marmaros ore",
		"kratonium ore",
		"fractite ore",
		"zephyrium ore",
		"argonite ore",
		"katagon ore",
		"gorgonite ore",
		"promethium ore",
		"platinum ore",
	},
})

-- Ash urns: each urn also accepts the ashes of lower urns.
local URN_PAGES = { "Impious urn", "Accursed urn", "Infernal urn" }
local ASH_TIER = tierMap({
	{ "impious ashes" },
	{ "accursed ashes" },
	{ "infernal ashes", "tortured ashes", "searing ashes" },
})

-- Spring cleaner upgrades, lowest first.
local SPRING_PAGES = {
	"Spring cleaner",
	"Spring cleaner 2000",
	"Spring cleaner 3000",
	"Spring cleaner 5000",
	"Spring cleaner 9000",
	"Spring cleaner 9001",
}
local SPRING_SALVAGE_TIER = 2 -- 2000: low alch salvage (3000 adds disassembly)
local SPRING_NOTED_TIER = 6 -- 9001: handles noted items

-- Items the spring cleaner dismantles (besides leather/d'hide armour, matched by prefix).
local DISMANTLE_ITEMS = {}
for _, n in ipairs({
	"air battlestaff",
	"earth battlestaff",
	"fire battlestaff",
	"water battlestaff",
	"shortbow",
	"longbow",
}) do
	DISMANTLE_ITEMS[n] = true
end
for _, wood in ipairs({ "oak", "willow", "maple", "yew", "magic" }) do
	DISMANTLE_ITEMS[wood .. " shortbow"] = true
	DISMANTLE_ITEMS[wood .. " longbow"] = true
end
for _, gem in ipairs({ "gold", "sapphire", "emerald", "ruby", "diamond", "dragonstone" }) do
	for _, kind in ipairs({ "ring", "necklace", "amulet", "bracelet" }) do
		DISMANTLE_ITEMS[gem .. " " .. kind] = true
	end
end

-- Wood spirits use the tier of their logs ("Maple wood spirit" -> maple logs).
local function woodTier(n)
	if WOOD_TIER[n] then
		return WOOD_TIER[n]
	end
	local base = n:match("^(.-) wood spirit$")
	if base then
		return WOOD_TIER[base .. " logs"]
	end
	return nil
end

-- Stone spirits use the tier of their ore.
local function oreTier(n)
	if ORE_TIER[n] then
		return ORE_TIER[n]
	end
	local base = n:match("^(.-) stone spirit$")
	if base then
		return ORE_TIER[base] or ORE_TIER[base .. " ore"]
	end
	return nil
end

-- Category name -> test on the normalised item name.
local CATEGORIES = {
	herb = function(n)
		return n:find("^grimy ") ~= nil
	end,
	seed = function(n)
		return any(n, { " seeds?$", "^seeds?$" })
	end,
	bones = function(n)
		return any(n, { "bones$" })
	end,
	ashes = function(n)
		return ASH_TIER[n] ~= nil
	end,
	coins = function(n)
		return n:find("^coins") ~= nil
	end,
	charm = function(n)
		return n:find(" charms?$") ~= nil
	end,
	gem = function(n)
		return n:find("^uncut ") ~= nil
	end,
	-- Spirit gems ("Spirit sapphire" to "Spirit onyx") are separate items from uncut gems
	spiritgem = exact({
		"spirit sapphire",
		"spirit emerald",
		"spirit ruby",
		"spirit diamond",
		"spirit dragonstone",
		"spirit onyx",
	}),
	salvage = function(n)
		return n:find("salvage") ~= nil
	end,
	-- Spring cleaner dismantle mode: plain battlestaves, leather armour, bows, jewellery
	dismantle = function(n)
		return DISMANTLE_ITEMS[n] == true
			or n:find("d'hide ", 1, true) ~= nil
			or any(n, { "^snakeskin ", "^leather ", "^hard leather " })
	end,
	clue = function(n)
		return n:find("clue scroll", 1, true) ~= nil
	end,
	logs = function(n)
		return woodTier(n) ~= nil or n:find(" logs$") ~= nil
	end,
	ore = function(n)
		return oreTier(n) ~= nil
	end,
	-- Plain planks only; refined planks are not stored
	plank = exact({
		"plank",
		"oak plank",
		"willow plank",
		"teak plank",
		"maple plank",
		"acadia plank",
		"mahogany plank",
		"yew plank",
		"magic plank",
		"elder plank",
		"eternal plank",
	}),
}

-- Drop sub-tables listed as a single DropsLine (e.g. "Herb drop table").
-- Keyword in the table name -> categories it can roll.
local SUBTABLES = {
	{ "herb", { "herb" } },
	{ "seed", { "seed" } },
	{ "gem", { "gem" } },
	{ "rare", { "gem", "coins" } },
	{ "charm", { "charm" } },
}

---------------------------------------------------------------------------
-- 2. Shared helpers
---------------------------------------------------------------------------
local function normalise(name)
	name = mw.text.trim(name or "")
	name = name:gsub("%s*%b()%s*$", "")
	return mw.ustring.lower(name)
end

local function categoriesFor(itemName)
	local n = normalise(itemName)
	local cats, viaTable = {}, false

	if n:find("drop table") then
		viaTable = true
		for _, st in ipairs(SUBTABLES) do
			if n:find(st[1], 1, true) then
				for _, c in ipairs(st[2]) do
					cats[c] = true
				end
			end
		end
	else
		for cat, fn in pairs(CATEGORIES) do
			if fn(n) then
				cats[cat] = true
			end
		end
	end
	return cats, viaTable
end

-- Number of distinct item kinds; a sub-table line can roll several, so counts 2.
-- With splitNoted, the noted and un-noted forms of an item are separate kinds,
-- as they take separate backpack slots (d.mixed: the monster drops both).
-- With fullName, items are told apart by their full name, so "Clue scroll (hard)"
-- and "Clue scroll (elite)" are separate kinds (normally the "(...)" is stripped).
local function countKinds(drops, splitNoted, fullName)
	local kinds, n = {}, 0
	local function add(k)
		if not kinds[k] then
			kinds[k] = true
			n = n + 1
		end
	end
	for _, d in ipairs(drops) do
		local key = fullName and mw.ustring.lower(d.e.item) or d.e.norm
		if d.e.viaTable then
			n = n + 2
		elseif splitNoted then
			if d.mixed or not d.e.noted then
				add(key)
			end
			if d.mixed or d.e.noted then
				add(key .. "|noted")
			end
		else
			add(key)
		end
	end
	return n
end

-- True if any drop comes un-noted. For items that do not stack (herbs, gems, logs,
-- ores, planks), every un-noted item picked up takes its own backpack slot, so a
-- cleaner for them saves space even when the monster drops only one kind.
local function anyLoose(drops)
	for _, d in ipairs(drops) do
		if d.mixed or not d.e.noted then
			return true
		end
	end
	return false
end

-- Reader-facing text conventions:
--   Effect (mode): sentence fragment, no closing period; extra detail in (...).
--   Remarks (reason): full sentence with a closing period.
--   Lists without an Oxford comma; skills linked; "experience" spelled out.
local SAVES_NO_SPACE = "The cleaner can hold only one item type this monster drops, so it saves no backpack space."

-- Builds the context object handed to every cleaner function.
--   ctx.find(cats, filter) drops in any of `cats` (passing optional filter(entry));
--                          returns a fresh list of { e = entry } per call, so a
--                          cleaner can set fields on its drops without affecting others
--   ctx.result(r)          fills in r.effective / r.reason (see below) and returns r
--   ctx.tiered(r, pages)   like ctx.result, for cleaners with tiers (each drop
--                          needs d.tier); shows the lowest tier that is worth it
local function makeContext(byCat)
	local ctx = {}

	function ctx.find(cats, filter)
		local drops, seen = {}, {}
		for _, cat in ipairs(cats) do
			for _, e in ipairs(byCat[cat] or {}) do
				local k = e.item .. "|" .. e.version
				if not filter or filter(e) then
					local d = seen[k]
					if not d then
						d = { e = e }
						seen[k] = d
						table.insert(drops, d)
					elseif d.e.noted ~= e.noted then
						d.mixed = true -- dropped both noted and un-noted
					end
				end
			end
		end
		return drops
	end

	-- A cleaner result has:
	--   name      base name (used in the "Not effective" table)
	--   page      page/image shown in the Effective table (defaults to name)
	--   topImage  tiered cleaners only: highest tier's image, used for the
	--             "Not effective" row (whose text and link stay the base name)
	--   mode      short description of what it does
	--   slot      'toolbelt', 'pocket' or 'backpack'
	--   drops     list of { e = entry }
	--   minKinds  distinct items needed to be worth it; defaults to 2 for
	--             backpack items (must save a slot), otherwise 1
	--   splitNoted count noted and un-noted forms of an item as two kinds
	--   fullName  tell items apart by full name, keeping any "(...)" (clue tiers)
	--   unstackable the items do not stack, so an un-noted drop fills a slot per
	--             item picked up: one kind is enough
	--   reason    set by the cleaner to force "not effective" with this reason
	function ctx.result(r)
		r.page = r.page or r.name
		r.slot = r.slot or "pocket"
		r.drops = r.drops or {}
		if r.reason or #r.drops == 0 then
			r.effective = false
			return r
		end
		if ctx.worthIt(r, r.drops) then
			r.effective = true
		else
			r.effective = false
			r.reason = SAVES_NO_SPACE
		end
		return r
	end

	function ctx.need(r)
		return r.minKinds or (r.slot == "backpack" and 2 or 1)
	end

	-- Whether `drops` make the cleaner worth carrying: enough kinds, or (for items
	-- that do not stack) at least one un-noted drop.
	function ctx.worthIt(r, drops)
		if #drops == 0 then
			return false
		end
		if r.unstackable and anyLoose(drops) then
			return true
		end
		return countKinds(drops, r.splitNoted, r.fullName) >= ctx.need(r)
	end

	function ctx.tiered(r, pages)
		r.slot = r.slot or "pocket"
		r.topImage = pages[#pages]
		local function dropsUpTo(t)
			local c = {}
			for _, d in ipairs(r.drops) do
				if d.tier <= t then
					table.insert(c, d)
				end
			end
			return c
		end
		-- Lowest tier that is worth it on its own; the table shows that item
		for t = 1, #pages do
			if ctx.worthIt(r, dropsUpTo(t)) then
				r.page = pages[t]
				r.tierNote = true -- footnote on every tiered row, top tier included
				break
			end
		end
		return ctx.result(r)
	end

	return ctx
end

---------------------------------------------------------------------------
-- 3. Drop cleaners: one function each, taking ctx and returning a result
--    via ctx.result{...} (or ctx.tiered(...) for cleaners with tiers).
---------------------------------------------------------------------------

-- Works only while worn, so it sits in the pocket slot. Never takes noted bones.
local function underworldGrimoire(ctx)
	local drops = ctx.find({ "bones" }, function(e)
		return not e.noted and GRIMOIRE_TIER[e.norm] ~= nil
	end)
	for _, d in ipairs(drops) do
		d.tier = GRIMOIRE_TIER[d.e.norm]
	end
	return ctx.tiered({
		name = "Underworld Grimoire",
		mode = "Sends un-noted bones to [[focus storage]] while worn",
		slot = "pocket",
		drops = drops,
	}, GRIMOIRE_PAGES)
end

-- Stores noted herbs too, so no noted filter.
local function herbBag(ctx)
	return ctx.result({
		name = "Herb bag",
		mode = "Stores grimy [[herbs]]",
		slot = "backpack",
		unstackable = true,
		drops = ctx.find({ "herb" }),
	})
end

-- The tool belt cleaners (Herbicide, Seedicide, Bonecrusher, Charming imp) give
-- experience, so they are worth having even for a single item type (minKinds = 1).
-- Herbicide never takes noted herbs. It also skips herbs above the player's
-- Herblore level; the form does not ask for levels, so the Effect text says this.
local function herbicide(ctx)
	local r = {
		name = "Herbicide",
		mode = "Destroys grimy [[herbs]] for [[Herblore]] experience (not noted herbs, and only herbs you have the level to clean)",
		slot = "toolbelt",
		minKinds = 1,
		drops = ctx.find({ "herb" }, function(e)
			return not e.noted
		end),
	}
	if #r.drops == 0 and #ctx.find({ "herb" }) > 0 then
		r.reason = "This monster drops only noted herbs, which Herbicide cannot destroy."
	end
	return ctx.result(r)
end

-- Seeds are never noted (they stack instead), so no noted filter. Seedicide
-- destroys every selected seed but gives experience only for seeds the player
-- has the level to farm. The Effect text carries a footnote saying so.
local function seedicide(ctx)
	return ctx.result({
		name = "Seedicide",
		mode = "Destroys [[seeds]] for [[Farming]] experience",
		modeNote = {
			name = "seed-level",
			text = "Gives experience only for seeds you have the level to plant.",
		},
		slot = "toolbelt",
		minKinds = 1,
		drops = ctx.find({ "seed" }),
	})
end

-- Does not collect on pickup (seeds are stored by hand), but still listed.
local function seedBag(ctx)
	return ctx.result({
		name = "Seed bag",
		mode = "Stores [[seeds]]",
		slot = "backpack",
		drops = ctx.find({ "seed" }),
	})
end

-- Never picks up noted bones.
local function bonecrusher(ctx)
	local r = {
		name = "Bonecrusher",
		mode = "Crushes un-noted bones for [[Prayer]] experience",
		slot = "toolbelt",
		minKinds = 1,
		drops = ctx.find({ "bones" }, function(e)
			return not e.noted
		end),
	}
	if #r.drops == 0 and #ctx.find({ "bones" }) > 0 then
		r.reason = "This monster drops only noted bones, which Bonecrusher cannot crush."
	end
	return ctx.result(r)
end

local function charmingImp(ctx)
	return ctx.result({
		name = "Charming imp",
		mode = "Picks up [[charms]] or destroys them for [[Summoning]] experience",
		slot = "toolbelt",
		minKinds = 1,
		drops = ctx.find({ "charm" }),
	})
end

-- Coins go to the money pouch and never take a backpack slot, so the
-- accumulator saves no space; its benefit is picking up coins automatically.
-- Assumed to sit in the backpack; minKinds = 1 keeps it effective anyway.
-- The Advanced gold accumulator only adds a tool belt slot, so it is not listed.
local function goldAccumulator(ctx)
	return ctx.result({
		name = "Gold accumulator",
		mode = "Sends coins to the [[money pouch]]",
		slot = "backpack",
		minKinds = 1,
		drops = ctx.find({ "coins" }),
	})
end

-- Urns delete matching ash drops from demons and store the Prayer experience instead,
-- so they are worth a slot even for a single ash type.
local function ashUrn(ctx)
	local drops = ctx.find({ "ashes" })
	for _, d in ipairs(drops) do
		d.tier = ASH_TIER[d.e.norm]
	end
	return ctx.tiered({
		name = "Prayer urn",
		mode = "Automatically collects [[demonic ashes]]",
		slot = "backpack",
		minKinds = 1,
		drops = drops,
	}, URN_PAGES)
end

local function attunedEctoplasmator(ctx)
	return ctx.result({
		name = "Attuned ectoplasmator",
		mode = "Absorbs [[demonic ashes]] for [[Prayer]] experience",
		drops = ctx.find({ "ashes" }),
	})
end

-- One row for all gem storage. The Artificer's measure holds the same gems as
-- the upgraded bag, so it is not a separate tier.
local GEM_PAGES = { "Gem bag", "Gem bag (upgraded)" }
local GEM_TIER = tierMap({
	{ "uncut sapphire", "uncut emerald", "uncut ruby", "uncut diamond" },
	{ "uncut dragonstone", "uncut opal", "uncut jade", "uncut red topaz" },
})
local function gemStorage(ctx)
	local drops = ctx.find({ "gem" }, function(e)
		return GEM_TIER[e.norm] ~= nil
	end)
	for _, d in ipairs(drops) do
		d.tier = GEM_TIER[d.e.norm]
	end
	return ctx.tiered({
		name = "Gem bag",
		mode = "Stores [[uncut gem]]s",
		slot = "backpack",
		-- A gem's noted and un-noted forms take a slot each, so they count as two kinds
		splitNoted = true,
		unstackable = true,
		drops = drops,
	}, GEM_PAGES)
end

local function spiritGemBag(ctx)
	return ctx.result({
		name = "Spirit gem bag",
		mode = "Stores [[spirit gems]]",
		slot = "backpack",
		unstackable = true,
		drops = ctx.find({ "spiritgem" }),
	})
end

-- Boxes do not collect on pickup; logs/ores have to be stored manually.
-- Wood spirits fit in any wood box only once the Grove in Fort Forinthry is built
-- (Grove tier 1). The calculator assumes it is built; the Effect text, which
-- ends with "wood spirits", carries a footnote saying so.
local function woodBox(ctx)
	local drops = ctx.find({ "logs" }, function(e)
		return woodTier(e.norm) ~= nil
	end)
	for _, d in ipairs(drops) do
		d.tier = woodTier(d.e.norm)
	end
	return ctx.tiered({
		name = "Wood boxes",
		mode = "Stores [[Logs (type)|logs]] and [[wood spirits]]",
		modeNote = {
			name = "grove",
			text = "Wood boxes can store wood spirits only once the [[Grove]] in [[Fort Forinthry]] is built.",
		},
		slot = "backpack",
		unstackable = true,
		drops = drops,
	}, WOOD_PAGES)
end

local function oreBox(ctx)
	local drops = ctx.find({ "ore" }, function(e)
		return oreTier(e.norm) ~= nil
	end)
	for _, d in ipairs(drops) do
		d.tier = oreTier(d.e.norm)
	end
	return ctx.tiered({
		name = "Ore boxes",
		mode = "Stores [[ores]] and [[stone spirits]]",
		slot = "backpack",
		unstackable = true,
		drops = drops,
	}, ORE_PAGES)
end

-- Like the boxes, does not collect on pickup. Upgrades only raise capacity, so
-- it is untiered. Noted planks already stack, so they are not counted.
local function plankBox(ctx)
	return ctx.result({
		name = "Plank box",
		mode = "Stores [[Plank (disambiguation)|planks]]",
		slot = "backpack",
		unstackable = true,
		drops = ctx.find({ "plank" }, function(e)
			return not e.noted
		end),
	})
end

-- Can be carried or worn; assumed carried in the backpack, so the slot rule applies.
-- Each clue tier is a separate item taking its own slot, so tiers count separately.
local function charosClueCarrier(ctx)
	return ctx.result({
		name = "Charos' clue carrier",
		mode = "Stores [[sealed clue scroll]]s",
		slot = "backpack",
		fullName = true,
		drops = ctx.find({ "clue" }),
	})
end

-- Tier decides what it handles: dismantlable items from the start, salvage
-- from 2000, noted items from 9001. 2000+ can be worn in the pocket, but the
-- calculator assumes every tier is held in the backpack.
local function springCleaner(ctx)
	-- Unstrung bows/amulets are unfinished items, which it ignores
	local drops = ctx.find({ "dismantle", "salvage" }, function(e)
		return not e.item:find("%(u%)") and not e.item:find("%(unstrung%)")
	end)
	for _, d in ipairs(drops) do
		local e = d.e
		if e.noted then
			d.tier = SPRING_NOTED_TIER
		elseif e.norm:find("salvage") then
			d.tier = SPRING_SALVAGE_TIER
		else
			d.tier = 1
		end
	end
	return ctx.tiered({
		name = "Spring cleaner",
		mode = "[[Spring cleaner#Dismantle mode|Dismantles]], [[Spring cleaner#Low alch mode|alchemises]] or [[Spring cleaner#Disassembly mode|disassembles]] drops",
		slot = "backpack",
		minKinds = 1,
		drops = drops,
	}, SPRING_PAGES)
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
local function resolveTitle(input)
	input = mw.text.trim(input or "")
	input = input:gsub("#.*$", "")
	if input == "" then
		return nil
	end
	local t = mw.title.new(input)
	if not t then
		return nil
	end
	if t.isRedirect and t.redirectTarget then
		t = t.redirectTarget
	end
	return t
end

local function fetchDrops(pageName)
	local ok, rows = pcall(function()
		return bucket("dropsline")
			.select("page_name", "page_name_sub", "item_name", "drop_json")
			.where("page_name", pageName)
			.limit(5000)
			.run()
	end)
	if not ok then
		return nil, tostring(rows)
	end
	return rows or {}
end

local function decode(json)
	if not json or json == "" then
		return {}
	end
	local ok, data = pcall(mw.text.jsonDecode, json)
	return ok and type(data) == "table" and data or {}
end

local function err(msg)
	return '<strong class="error">' .. msg .. "</strong>"
end

-- Monster version of a drop line, from the #anchor in page_name_sub ('' if none)
local function rowVersion(row)
	return (row.page_name_sub or ""):match("#(.+)$") or ""
end

-- Version name made safe as a <tabber> tab name. "=" and "|" would break the
-- tabber syntax. The wiki's Tabber script puts the tab name in the URL #hash and
-- reads it back with mw.Uri, which percent-decodes it and turns "+" into a space,
-- so a tab named "100%+ enrage" (Telos) could never be selected. "%" is dropped
-- ("100+ enrage"); "+" becomes its full-width lookalike (U+FF0B), which survives
-- that round trip.
local function tabName(v)
	return (v:gsub("[=|]", " "):gsub("%%", ""):gsub("%+", "＋"))
end

-- Bucket rows -> list of drop entries, each with its categories. Done once for
-- the whole monster, so the JSON is decoded only once even with several versions.
-- The duplicate key includes the version, so each version keeps its own lines.
local function buildEntries(rows)
	local entries, seen = {}, {}
	for _, row in ipairs(rows) do
		local data = decode(row.drop_json)
		-- Rare drop table lines store the name under 'Dropped item from RDT'
		local item = row.item_name or data["Dropped item"] or data["Dropped item from RDT"]
		if item and item ~= "" then
			local version = rowVersion(row)
			local qty = tostring(data["Drop Quantity"] or "")
			local key = item .. "|" .. version .. "|" .. qty .. "|" .. tostring(data["Rarity"])
			if not seen[key] then
				seen[key] = true
				local entry = {
					item = item,
					norm = normalise(item),
					version = version,
					noted = (item .. " " .. qty):lower():find("noted", 1, true) ~= nil,
				}
				entry.cats, entry.viaTable = categoriesFor(item)
				table.insert(entries, entry)
			end
		end
	end
	return entries
end

-- Drop entries -> category -> list of entries, plus entries matching nothing.
local function groupDrops(entries)
	local byCat, unmatched = {}, {}
	for _, entry in ipairs(entries) do
		local hit = false
		for cat in pairs(entry.cats) do
			byCat[cat] = byCat[cat] or {}
			table.insert(byCat[cat], entry)
			hit = true
		end
		if not hit then
			table.insert(unmatched, entry)
		end
	end
	return byCat, unmatched
end

-- Items cell: an unordered list. Lists this long or longer are collapsible and
-- start collapsed, so one long row does not stretch the table. Shorter lists
-- stay plain, as a toggle beside two or three items only adds clutter.
local ITEMS_COLLAPSE_AT = 6

local function renderItems(lines)
	if #lines == 0 then
		return ""
	end
	local ul = "<ul><li>" .. table.concat(lines, "</li><li>") .. "</li></ul>"
	if #lines < ITEMS_COLLAPSE_AT then
		return ul
	end
	return '<div class="mw-collapsible mw-collapsed" data-expandtext="Show '
		.. #lines
		.. ' items" data-collapsetext="Hide">'
		.. '<div class="mw-collapsible-content">'
		.. ul
		.. "</div></div>"
end

-- The two cells (image || link) that {{Pic link table|page|sort=page|border=no}}
-- gives, built here so the output needs no template expansion. Keep this in
-- step with [[Template:Pic link table]] if its markup or classes change.
-- image: optional file name (without .png) when the picture differs from the page.
local function picLinkCells(page, image)
	image = image or page
	return 'class="plinkt-image no-border" data-sort-value="'
		.. page
		.. '" |'
		.. '<span class="inventory-image">[[File:'
		.. image
		.. ".png|link="
		.. page
		.. "|alt="
		.. image
		.. ".png: RS3 Inventory image of "
		.. image
		.. "]]</span>"
		.. ' || class="plinkt-link no-border" data-sort-value="'
		.. page
		.. '" | [['
		.. page
		.. "]]"
end

local function expandTemplate(title, args)
	return mw.getCurrentFrame():expandTemplate({ title = title, args = args })
end

local function higherTiersRef()
	return expandTemplate(
		"Efn",
		{ [1] = "Minimum effective tier. Higher tiers, if any, also work.", name = "higher-tiers" }
	)
end

-- A cleaner's r.modeNote ({ name, text }) becomes a named {{Efn}} after its
-- Effect text (e.g. the Grove note on Wood boxes, the level note on Seedicide).
local function modeRef(note)
	return expandTemplate("Efn", { [1] = note.text, name = note.name })
end

-- The Effective table, sorted by Cleaner.
local function renderTable(list, perVersion)
	local w = {
		-- autosort=1,a: the autosort gadget counts header cells, not columns
		-- (Cleaner spans two columns but is one cell)
		'{| class="wikitable sticky-header alternating-rows smalllistmargin sortable autosort=1,a"',
		'! colspan="2" | Cleaner !! Effect !! class="unsortable" | Items',
	}
	local anyNote = false
	for _, r in ipairs(list) do
		local lines = {}
		for _, d in ipairs(r.drops) do
			local e = d.e
			local s = "[[File:" .. e.item .. ".png|link=" .. e.item .. "]] [[" .. e.item .. "]]"
			if e.version ~= "" and not perVersion then
				s = s .. " <small>[" .. e.version .. "]</small>"
			end
			-- Tag drops that only ever come noted (not when the name already says so)
			if e.noted and not d.mixed and not e.item:lower():find("noted", 1, true) then
				s = s .. " <small>(noted)</small>"
			end
			if e.viaTable then
				s = s .. " <small>(sub-table)</small>"
			end
			table.insert(lines, s)
		end
		table.insert(w, "|-")
		table.insert(w, "|" .. picLinkCells(r.page) .. (r.tierNote and higherTiersRef() or ""))
		table.insert(w, "|" .. r.mode .. (r.modeNote and modeRef(r.modeNote) or ""))
		table.insert(w, '| style="text-align:left" | ' .. renderItems(lines))
		anyNote = anyNote or r.tierNote or r.modeNote
	end
	table.insert(w, "|}")
	if anyNote then
		table.insert(w, expandTemplate("Notelist"))
	end
	return "\n" .. table.concat(w, "\n") .. "\n"
end

-- Defined after p._main, which calls it
local analyse

-- getArgs reads the #invoke arguments, then the parent frame's; it trims values
-- and drops blank ones. Only "monster" is used.
function p.main(frame)
	return p._main(getArgs(frame))
end

function p._main(args)
	if type(args) ~= "table" then
		args = { monster = args }
	end
	local monster = args.monster

	local title = resolveTitle(monster)
	if not title then
		return err("Enter a monster name.")
	end
	if not title.exists then
		return err('No page named "' .. mw.text.nowiki(monster) .. '".')
	end
	local page = title.fullText

	local rows, qerr = fetchDrops(page)
	if not rows then
		return err("Bucket query failed: " .. mw.text.nowiki(qerr))
	end
	if #rows == 0 then
		return err("No drops are listed for [[" .. page .. "]].")
	end

	-- Monster versions (e.g. Normal mode, Hard mode), in the order Bucket gives them.
	-- A player fights one version at a time, so each gets its own results.
	-- Drop lines with no version are shared and count for every version.
	local versions, seenVersion = {}, {}
	for _, row in ipairs(rows) do
		local v = rowVersion(row)
		if v ~= "" and not seenVersion[v] then
			seenVersion[v] = true
			table.insert(versions, v)
		end
	end

	local entries = buildEntries(rows)
	local dropWord = #rows == 1 and "drop" or "drops"
	local out = mw.html.create("div")
	if #versions <= 1 then
		out:tag("p"):wikitext(string.format("'''[[%s]]''' has %d [[%s#Drops|%s]] listed.", page, #rows, page, dropWord))
		out:wikitext(analyse(entries, false))
	else
		out:tag("p"):wikitext(
			string.format(
				"'''[[%s]]''' has %d [[%s#Drops|%s]] listed across %d versions. Pick the version you are fighting.",
				page,
				#rows,
				page,
				dropWord,
				#versions
			)
		)
		local tabs = {}
		for _, v in ipairs(versions) do
			local sub = {}
			for _, e in ipairs(entries) do
				if e.version == v or e.version == "" then
					table.insert(sub, e)
				end
			end
			-- Tabber splits tabs on "|-|" and the tab name on the first "="
			table.insert(tabs, tabName(v) .. "=\n" .. analyse(sub, true))
		end
		-- #invoke output does not run tags such as <tabber>, so build it as an extension tag
		out:wikitext(
			"\n" .. mw.getCurrentFrame():extensionTag("tabber", "\n" .. table.concat(tabs, "\n|-|\n") .. "\n") .. "\n"
		)
	end

	return tostring(out)
end

-- Results for one set of drop entries (one monster version, or the whole monster).
-- Returns the rendered wikitext.
analyse = function(entries, perVersion)
	local byCat, unmatched = groupDrops(entries)
	local ctx = makeContext(byCat)

	local effective, useless = {}, {}
	for _, cleaner in ipairs(CLEANERS) do
		local r = cleaner(ctx)
		table.insert(r.effective and effective or useless, r)
	end
	-- Every table is alphabetical by its Cleaner cell's sort value: the page
	-- shown for Effective rows (e.g. "Accursed urn", not "Prayer urn"), the base
	-- name for Not effective. The tables also carry autosort classes for the
	-- same column; this server-side order matches them, so nothing jumps on
	-- load and the order holds without JavaScript.
	local function byPage(a, b)
		return a.page:lower() < b.page:lower()
	end
	table.sort(effective, byPage)
	table.sort(useless, function(a, b)
		return a.name:lower() < b.name:lower()
	end)
	local nEffective = #effective

	local out = mw.html.create("div")
	out:tag("p"):wikitext(
		string.format(
			"%d of %d cleaners %s effective.",
			nEffective,
			nEffective + #useless,
			nEffective == 1 and "is" or "are"
		)
	)

	if nEffective > 0 then
		out:tag("h3"):wikitext("Effective")
		out:wikitext(renderTable(effective, perVersion))
	end

	if #useless > 0 then
		out:tag("h3"):wikitext("Not effective")
		local w = {
			'{| class="wikitable sortable autosort=1,a"',
			'! colspan="2" | Cleaner !! class="unsortable" | Remarks',
		}
		for _, r in ipairs(useless) do
			table.insert(w, "|-")
			table.insert(w, "|" .. picLinkCells(r.name, r.topImage))
			-- No specific reason: short note in N/A styling (table-na is the wiki's {{NA}} class).
			table.insert(w, r.reason and ("|" .. r.reason) or '| class="table-na" | No matching drops.')
		end
		table.insert(w, "|}")
		out:wikitext("\n" .. table.concat(w, "\n") .. "\n")
	end

	local footer = #unmatched == 0 and "At least one cleaner handles every drop."
		or #unmatched == 1 and "1 drop is not handled by any cleaner."
		or string.format("%d drops are not handled by any cleaner.", #unmatched)
	out:tag("p"):tag("small"):wikitext(footer)

	return tostring(out)
end

return p