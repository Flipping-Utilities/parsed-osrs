--[=[
-- Implements [[Template:Infobox Bonuses]]
--]=]

local p = {}

local c = {}
local h = {}

local infobox = require('Module:Infobox')
local onmain = require('Module:Mainonly').on_main
local paramtest = require('Module:Paramtest')
local yesno = require('Module:Yesno')
local commas = require('Module:Addcommas')._add
local attack_speed_bar = require('Module:Attack speed bar').weapon

local chargedrain = nil

local function getChargeDrainModule()
	if chargedrain == nil then
		chargedrain = require('Module:Augmented degrade')
	end
	return chargedrain
end

c.slot_cats = {
	['head'] = { name = 'head', cat = 'Head slot items', image = '[[File:Head slot.png|link=Head slot|Head slot]]' },
	['neck'] = { name = 'neck', cat = 'Neck slot items', image = '[[File:Neck slot.png|link=Neck slot|Neck slot]]' },
	['back'] = { name = 'back', cat = 'Back slot items', image = '[[File:Back slot.png|link=Back slot|Back slot]]' },
	['torso'] = { name = 'torso', cat = 'Torso slot items', image = '[[File:Torso slot.png|link=Torso slot|Torso slot]]' },
	['legs'] = { name = 'legs', cat = 'Legs slot items', image = '[[File:Legs slot.png|link=Legs slot|Legs slot]]' },
	['hands'] = { name = 'hands', cat = 'Hand slot items', image = '[[File:Gloves slot.png|link=Hands slot|Hands slot]]' },
	['feet'] = { name = 'feet', cat = 'Feet slot items', image = '[[File:Feet slot.png|link=Feet slot|Feet slot]]' },
	['ammo'] = { name = 'ammo', cat = 'Ammunition slot items', image = '[[File:Ammo slot.png|link=Ammunition slot|Ammunition slot]]' },
	['ring'] = { name = 'ring', cat = 'Rings', image = '[[File:Ring slot.png|link=Ring slot|Ring slot]]' },
	['pocket'] = { name = 'pocket', cat = 'Pocket slot items', image = '[[File:Pocket slot.png|link=Pocket slot|Pocket slot]]' },
	['main-hand'] = { name = 'main-hand', cat = 'Main hand slot items', image = '[[File:Main hand slot.png|link=Main hand slot|Main hand slot]]' },
	['off-hand'] = { name = 'off-hand', cat = 'Off-hand slot items', image = '[[File:Off-hand slot.png|link=Off-hand slot|Off-hand slot]]' },
	['two-handed'] = { name = 'two-handed', cat = 'Two-handed slot items', image = '[[File:2h slot.png|link=Two-handed|Two-handed]]' },
}

c.inv_slots = {
	['main-hand'] = 'mh',
	['main hand weapon'] = 'mh',
	['two-handed'] = '2h',
	['2h weapon'] = '2h',
	['off-hand'] = 'oh',
	['off-hand weapon'] = 'oh',
	['shield'] = 'shield',
	['torso'] = 'body',
	['legs'] = 'legs',
	['tool'] = 'tool',
	['t'] = 'tool',
}

c.class_cats = {
	none = {
		name = 'none',
		link = 'None',
		image = '',
		armour_cat = 'Typeless armour',
	},
	melee = {
		name = 'melee',
		link = 'Melee',
		image = '[[File:Melee style bonus.png|x24px|link=Melee]]',
		weapon_cat = 'Melee weapons',
		armour_cat = 'Melee armour',
	},
	ranged = {
		name = 'ranged',
		link = 'Ranged',
		image = '[[File:Ranged style bonus.png|x24px|link=Ranged]]',
		weapon_cat = 'Ranged weapons',
		armour_cat = 'Ranged armour',
	},
	magic = {
		name = 'magic',
		link = 'Magic',
		image = '[[File:Magic style bonus.png|x24px|link=Magic]]',
		weapon_cat = 'Magic weapons',
		armour_cat = 'Magic armour',
	},
	necromancy = {
		name = 'necromancy',
		link = 'Necromancy',
		image = '[[File:Necromancy style bonus.png|x24px|link=Necromancy]]',
		weapon_cat = 'Necromancy weapons',
		armour_cat = 'Necromancy armour',
	},
	hybrid = {
		name = 'hybrid',
		link = 'Hybrid',
		image = '[[File:CombatSwords.png|x24px|link=Armour#Hybrid]]',
		cat = { 'Hybrid armour' },
		weapon_cat = 'Typeless weapons',
		armour_cat = 'Hybrid armour',
	},
	all = {
		name = 'all',
		link = 'All',
		image = '[[File:CombatSwords.png|x24px|link=Armour#All]]',
		cat = { 'Hybrid armour' },
		weapon_cat = 'Typeless weapons',
		armour_cat = 'Hybrid armour',
	},
}

c.attack_types = {
	['stabbing'] = { name = 'stabbing', melee_item = true, link = 'Stabbing', cat = 'Stab weapons' },
	['slashing'] = { name = 'slashing', melee_item = true, link = 'Slashing', cat = 'Slash weapons' },
	['crushing'] = { name = 'crushing', melee_item = true, link = 'Crushing', cat = 'Crush weapons' },
	['magic'] = { name = 'magic', magic_item = true, link = 'Magic', cat = 'Magic weapons' },
	['arrow'] = { name = 'arrow', ranged_item = true, link = 'Arrow', cat = 'Bows' },
	['bolt'] = { name = 'bolt', ranged_item = true, link = 'Bolt', cat = 'Crossbows' },
	['thrown'] = { name = 'thrown', ranged_item = true, link = 'Thrown', cat = 'Thrown weapons' },
	['necromancy'] = { name = 'necromancy', necromancy_item = true, link = 'Necromancy', cat = 'Necromancy weapons' },
	['prevents attack'] = { name = 'prevents attack', link = 'Prevents attack', cat = 'Items which prevent attack' },
}

c.weapon_types = {
	['dagger'] = { name = 'dagger', melee_item = true, weapon = true, link = '[[Daggers|Dagger]]', attack_type = c.attack_types['stabbing'], cat = { 'Daggers', 'Stab weapons' } },
	['shortsword'] = { name = 'shortsword', melee_item = true, weapon = true, link = '[[Shortswords|Shortsword]]', attack_type = c.attack_types['stabbing'], cat = { 'Shortswords', 'Stab weapons' } },
	['longsword'] = { name = 'longsword', melee_item = true, weapon = true, link = '[[Longswords|Longsword]]', attack_type = c.attack_types['slashing'], cat = { 'Longswords', 'Slash weapons' } },
	['scimitar'] = { name = 'scimitar', melee_item = true, weapon = true, link = '[[Scimitars|Scimitar]]', attack_type = c.attack_types['slashing'], cat = { 'Scimitars', 'Slash weapons' } },
	['mace'] = { name = 'mace', melee_item = true, weapon = true, link = '[[Maces|Mace]]', attack_type = c.attack_types['crushing'], cat = { 'Maces', 'Crush weapons' } },
	['warhammer'] = { name = 'warhammer', melee_item = true, weapon = true, link = '[[Warhammers|Warhammer]]', attack_type = c.attack_types['crushing'], cat = { 'Warhammers', 'Crush weapons' } },
	['hatchet'] = { name = 'hatchet', melee_item = true, weapon = true, link = '[[Hatchets|Hatchet]]', attack_type = c.attack_types['slashing'], cat = { 'Hatchets', 'Slash weapons' } },
	['pickaxe'] = { name = 'pickaxe', melee_item = true, weapon = true, link = '', attack_type = c.attack_types['crushing'], cat = { 'Pickaxes', 'Crush weapons' } },
	['battleaxe'] = { name = 'battleaxe', melee_item = true, weapon = true, link = '[[Battleaxes|Battleaxe]]', attack_type = c.attack_types['slashing'], cat = { 'Battleaxes', 'Slash weapons' } },
	['2hsword'] = { name = '2hsword', melee_item = true, weapon = true, link = '[[Two-handed swords|2h sword]]', attack_type = c.attack_types['slashing'], cat = { 'Two-handed swords', 'Slash weapons' } },
	['spear'] = { name = 'spear', melee_item = true, weapon = true, link = '[[Spears|Spear]]', attack_type = c.attack_types['stabbing'], cat = { 'Spears', 'Stab weapons' } },
	['halberd'] = { name = 'halberd', melee_item = true, weapon = true, link = '[[Halberds|Halberd]]', attack_type = c.attack_types['slashing'], cat = { 'Halberds', 'Slash weapons' } },
	['maul'] = { name = 'maul', melee_item = true, weapon = true, link = '[[Mauls|Maul]]', attack_type = c.attack_types['crushing'], cat = { 'Crush weapons', 'Mauls' } },
	['claw'] = { name = 'claw', melee_item = true, weapon = true, link = '[[Claws|Claw]]', attack_type = c.attack_types['slashing'], cat = { 'Claw weapons', 'Slash weapons' } },
	['whip'] = { name = 'whip', melee_item = true, weapon = true, link = '[[Whips|Whip]]', attack_type = c.attack_types['slashing'], cat = { 'Slash weapons' } },
	['staff'] = { name = 'staff', magic_item = true, weapon = true, link = '[[Staff (weapon type)|Staff]]', attack_type = c.attack_types['magic'], cat = { 'Staves' } },
	['wand'] = { name = 'wand', magic_item = true, weapon = true, link = '[[Wand|Wand]]', attack_type = c.attack_types['magic'], cat = { 'Wands' } },
	['bow'] = { name = 'bow', ranged_item = true, weapon = true, link = '[[Bows|Bow]]', attack_type = c.attack_types['arrow'], cat = { 'Bows' } },
	['chargebow'] = { name = 'chargebow', ranged_item = true, weapon = true, link = '[[Chargebow (bow type)|Chargebow]]', attack_type = c.attack_types['arrow'], cat = { 'Chargebows' } },
	['xbow'] = { name = 'xbow', ranged_item = true, weapon = true, link = '[[Crossbows|Crossbow]]', attack_type = c.attack_types['bolt'], cat = { 'One-handed crossbows' } },
	['2hxbow'] = { name = '2hxbow', ranged_item = true, weapon = true, link = '[[Two-handed crossbows|2h crossbow]]', attack_type = c.attack_types['bolt'], cat = { 'Two-handed crossbows' } },
	['throwndart'] = { name = 'throwndart', ranged_item = true, weapon = true, link = '[[Darts|Dart]]', attack_type = c.attack_types['thrown'], cat = { 'Darts', 'Thrown weapons' } },
	['thrownknife'] = { name = 'thrownknife', ranged_item = true, weapon = true, link = '[[Throwing knives|Throwing knife]]', attack_type = c.attack_types['thrown'], cat = { 'Throwing knives', 'Thrown weapons' } },
	['thrownaxe'] = { name = 'thrownaxe', ranged_item = true, weapon = true, link = '[[Throwing axes|Throwing axe]]', attack_type = c.attack_types['thrown'], cat = { 'Throwing axes', 'Thrown weapons' } },
	['javelin'] = { name = 'javelin', ranged_item = true, weapon = true, link = '[[Javelins|Javelin]]', attack_type = c.attack_types['thrown'], cat = { 'Javelins', 'Thrown weapons' } },
	['grenade'] = { name = 'grenade', ranged_item = true, weapon = true, link = nil, attack_type = c.attack_types['thrown'], cat = { 'Thrown weapons' } },
	['magic offhand'] = { name = 'magic offhand', magic_item = true, weapon = true, link = '', attack_type = c.attack_types['magic'], cat = { 'Magic off-hand weapons' } },
	['blowpipe'] = { name = 'blowpipe', ranged_item = true, weapon = true, link = nil, attack_type = c.attack_types['thrown'], cat = { 'Thrown weapons' } },
	['siphon'] = { name = 'siphon', necromancy_item = true, weapon = true, link = '[[Siphon|Siphon]]', attack_type = c.attack_types['necromancy'], cat = { 'Siphons' } },
	['conduit'] = { name = 'conduit', necromancy_item = true, weapon = true, link = '[[Conduit|Conduit]]', attack_type = c.attack_types['necromancy'], cat = { 'Conduits' } },
}

c.weapon_prevents_attack = {
	link = 'Prevents attack',
	weapon = true,
	attack_type = c.attack_types['prevents attack'],
	cat = { 'Items which prevent attack' },
}

c.defender_subtypes = {
	['defender'] = { name = 'defender', melee_item = true, weapon = true, defender = true, link = '[[Defenders|Defender]]', attack_type = c.attack_types['stabbing'], cat = { 'Defenders' } },
	['repriser'] = { name = 'repriser', ranged_item = true, weapon = true, defender = true, link = '[[Reprisers|Repriser]]', attack_type = c.attack_types['bolt'], cat = { 'Defenders' } },
	['rebounder'] = { name = 'rebounder', magic_item = true, weapon = true, defender = true, link = '[[Rebounders|Rebounder]]', attack_type = c.attack_types['magic'], cat = { 'Defenders' } },
}

c.bow_subtypes = {
	['shieldbow'] = { name = 'shieldbow', ranged_item = true, weapon = true, shield = true, link = '[[Shieldbow (bow type)|Shieldbow]]', attack_type = c.attack_types['arrow'], cat = { 'Shieldbows' } },
	['shortbow'] = { name = 'shortbow', ranged_item = true, weapon = true, link = '[[Shortbow (bow type)|Shortbow]]', attack_type = c.attack_types['arrow'], cat = { 'Shortbows' } },
	['longbow'] = { name = 'longbow', ranged_item = true, weapon = true, link = '[[Longbow (bow type)|Longbow]]', attack_type = c.attack_types['arrow'], cat = { 'Longbows' } },
}

c.armour_subtypes = {
	['power armour'] = { name = 'power armour', armour = true, link = '[[Armour#Power|Power armour]]', cat = { 'Power armour' } },
	['tank armour'] = { name = 'tank armour', armour = true, link = '[[Armour#Tank|Tank armour]]', cat = { 'Tank armour' } },
	['pvp armour'] = { name = 'pvp armour', armour = true, link = '[[Armour#PvP|PvP armour]]', cat = { 'PvP armour' } },
	['shield'] = { name = 'shield', shield = true, link = '[[Shield|Shield]]', cat = { 'Shields' } },
	['hybrid armour'] = { name = 'hybrid armour', armour = true, link = '[[Armour#Hybrid|Hybrid armour]]', cat = { 'Hybrid armour' } },
}

c.ammo_item_types = {
	['arrow'] = { name = 'arrow', ranged_item = true, arrow = true, ammo = true, link = '[[Arrows|Arrow]]', cat = { 'Arrows' } },
	['bolt'] = { name = 'bolt', ranged_item = true, bolt = true, ammo = true, link = '[[Bolts|Bolt]]', cat = { 'Bolts' } },
	['ogre arrow'] = { name = 'ogre arrow', ranged_item = true, arrow = true, ammo = true, link = 'Ogre arrow', cat = { 'Arrows' } },
	['bolt rack'] = { name = 'bolt rack', ranged_item = true, bolt = true, ammo = true, link = 'Bolt rack', cat = { 'Bolts' } },
	['kebbit bolt'] = { name = 'kebbit bolt', ranged_item = true, bolt = true, ammo = true, link = 'Kebbit bolt', cat = { 'Bolts' } },
	['dragon arrow'] = { name = 'dragon arrow', ranged_item = true, arrow = true, ammo = true, link = 'Dragon arrow', cat = { 'Arrows' } },
	['hand cannon shot'] = { name = 'hand cannon shot', ranged_item = true, bolt = true, ammo = true, link = 'Hand cannon shot', cat = { 'Bolts' } },
	['coral bolt'] = { name = 'coral bolt', ranged_item = true, bolt = true, ammo = true, link = 'Coral bolt', cat = { 'Bolts' } },
	['stake'] = { name = 'stake', ranged_item = true, bolt = true, ammo = true, link = 'Stake', cat = { 'Bolts' } },
	['pouch'] = { name = 'pouch', magic_item = true, pouch = true, ammo = true, link = '[[Rune pouches|Pouch]]', cat = { 'Rune pouches' } },
	['blastbox'] = { name = 'blastbox', magic_item = true, blastbox = true, ammo = true, link = 'Blastbox', cat = {} },
	['nexus'] = { name = 'nexus', necromancy_item = true, nexus = true, ammo = true, link = 'Nexus', cat = {} },
}

c.armour_ratios = {
	head = { armour = 0.2, lifepoints = 10, damagebonus = 0.25 },
	torso = { armour = 0.23, lifepoints = 15, damagebonus = 0.375 },
	legs = { armour = 0.22, lifepoints = 15, damagebonus = 0.3125 },
	hands = { armour = 0.05, lifepoints = 5, damagebonus = 0.15625 },
	feet = { armour = 0.05, lifepoints = 5, damagebonus = 0.15625 },
	shield = { armour = 0.2, lifepoints = 35, damagebonus = 0 },
	back = { armour = 0.03, damagebonus = 0.375 },
	neck = { damagebonus = 0.575 },
	pocket = { damagebonus = 0.15625 },
	ring = { armour = 0.02, damagebonus = 0.375 },
	ammo = { damagebonus = 0.26875 },
}

c.type_aliases = {
	['2h sword'] = '2hsword',
	['two handed sword'] = '2hsword',
	['1h crossbow'] = 'xbow',
	['one handed crossbow'] = 'xbow',
	['crossbow'] = 'xbow',
	['2h crossbow'] = '2hxbow',
	['two handed crossbow'] = '2hxbow',
	['dart'] = 'throwndart',
	['throwing knife'] = 'thrownknife',
	['throwing axe'] = 'thrownaxe',
	['chinchompa'] = 'grenade',
	['armguard'] = 'siphon',
	['death guard'] = 'siphon',
	['lantern'] = 'conduit',
	['power'] = 'power armour',
	['tank'] = 'tank armour',
	['pvp'] = 'pvp armour',
	['hybrid'] = 'hybrid armour',
	['power hybrid'] = 'hybrid armour',
	['power hybrid armour'] = 'hybrid armour',
}

c.slot_aliases = {
	['main'] = 'main-hand',
	['main hand'] = 'main-hand',
	['main hand weapon'] = 'main-hand',
	['main-hand weapon'] = 'main-hand',
	['mainhand'] = 'main-hand',
	['mainhand weapon'] = 'main-hand',
	['weapon'] = 'main-hand',
	['mh'] = 'main-hand',
	['offhand'] = 'off-hand',
	['off hand'] = 'off-hand',
	['off-hand weapon'] = 'off-hand',
	['offhand weapon'] = 'off-hand',
	['shield'] = 'off-hand',
	['oh'] = 'off-hand',
	['ohw'] = 'off-hand',
	['2h'] = 'two-handed',
	['two-hand'] = 'two-handed',
	['two handed'] = 'two-handed',
	['2h weapon'] = 'two-handed',
	['cape'] = 'back',
	['body'] = 'torso',
	['chest'] = 'torso',
}

c.style_aliases = {
	['stab'] = 'stabbing',
	['slash'] = 'slashing',
	['crush'] = 'crushing',
	['arrows'] = 'arrow',
	['bolts'] = 'bolt',
	['throwing'] = 'thrown',
	['spell'] = 'magic',
	['spells'] = 'magic',
	['necro'] = 'necromancy',
}

function h.normText(val)
	if not infobox.isDefined(val) or (type(val) ~= 'string' and type(val) ~= 'number') then
		return nil
	end
	local s = mw.text.trim(tostring(val)):lower()
	return s ~= '' and s or nil
end

function h.isNoneWord(s)
	return s == 'n/a' or s == 'no' or s == 'none'
end

function h.hasNonBlankValue(val)
	if not infobox.isDefined(val) then
		return false
	end
	if type(val) == 'string' then
		local s = h.normText(val)
		return s ~= nil and not h.isNoneWord(s)
	end
	return true
end

function h.isPositiveNum(val)
	local num = tonumber(val)
	return infobox.isDefined(num) and num > 0
end

function h.parseTierInput(val)
	if not infobox.isDefined(val) then
		return nil
	end
	local lower = string.lower(mw.text.trim(tostring(val)))
	if h.isNoneWord(lower) then
		return 0
	end
	return tonumber(lower:gsub('[+,%%,]', ''), 10)
end

function h.entryName(obj)
	return (infobox.isDefined(obj) and type(obj) == 'table') and obj.name or nil
end

function h.pickIdx(pair, idx)
	return infobox.isDefined(pair) and pair[idx] or nil
end

function h.lowerName(val)
	if not infobox.isDefined(val) then
		return nil
	end
	if type(val) == 'table' then
		local lower = h.normText(val.name)
		if not lower or lower == 'table' or h.isNoneWord(lower) or lower == '-' or lower == 'prevents attack' then
			return nil
		end
		return lower
	end
	if type(val) == 'function' or type(val) == 'thread' then
		return nil
	end
	local lower = h.normText(val)
	if not lower or lower == 'table' or h.isNoneWord(lower) or lower == '-' then
		return nil
	end
	return lower
end

function h.fmt1(val)
	if not infobox.isDefined(val) then
		return nil
	end
	local num = tonumber(val)
	if num ~= nil then
		return string.format('%.1f', num)
	end
	return tostring(val)
end

function h.ratingByTier(tier, ratio)
	local mult = ratio or 1
	local base = math.floor((tier ^ 3 + 5000 * tier + 50000) / 500 + 1e-9)
	return math.floor(mult * base + 1e-9)
end

function h.findClosestCubicTier(targetRating, ratio, maxTol)
	if type(targetRating) ~= 'number' or targetRating <= 0 then
		return nil
	end
	local mult = (type(ratio) == 'number' and ratio > 0) and ratio or 1
	local tol = type(maxTol) == 'number' and maxTol or 0.9
	local bestTier, bestDiff = nil, math.huge

	for tier = 1, 255 do
		local diff = math.abs(h.ratingByTier(tier, mult) - targetRating)
		if diff < bestDiff then
			bestDiff = diff
			bestTier = tier
		end
	end

	return (bestTier ~= nil and bestDiff <= tol) and bestTier or nil
end

function h.scaledFlooredDamaged(tier, ratio)
	return math.floor(ratio * tier * 10) / 10
end

function h.findNearestArmourDamageTier(rating, ratio)
	if not infobox.isDefined(rating) or not infobox.isDefined(ratio) or ratio <= 0 then
		return nil
	end
	if rating < h.scaledFlooredDamaged(1, ratio) then
		return nil
	end
	return math.floor((rating + 0.05) / ratio + 0.5)
end

-- Normalises raw slot input into a slot_cats entry using British spelling.
function h.normaliseSlot(rawSlot)
	local s = h.normText(rawSlot)
	if not s then
		return nil
	end
	return c.slot_cats[c.slot_aliases[s] or s]
end

-- Normalises raw combat class input into a recognised class_cats entry.
function h.normaliseClass(rawClass)
	local s = h.normText(rawClass)
	if not s then
		return nil
	end
	if c.class_cats[s] then
		return c.class_cats[s]
	elseif s == 'power hybrid' or s == 'power hybrid armour' then
		return c.class_cats.hybrid
	elseif s == 'ranging' or s == 'range' then
		return c.class_cats.ranged
	elseif s == 'mage' then
		return c.class_cats.magic
	elseif s == 'necro' then
		return c.class_cats.necromancy
	elseif s == 'n/a' then
		return c.class_cats.none
	end
	return nil
end

-- Normalises raw equipment type input across weapon, shield/armour, and ammo tables.
function h.normaliseType(rawType)
	local s = h.normText(rawType)
	if not s then
		return nil
	end
	if s == 'prevents attack' then
		return c.weapon_prevents_attack
	end
	local key = c.type_aliases[s] or s
	return c.weapon_types[key]
		or c.defender_subtypes[key]
		or c.bow_subtypes[key]
		or c.armour_subtypes[key]
		or c.ammo_item_types[key]
end

-- Normalises raw attack style input into an attack_types entry.
function h.normaliseStyle(rawStyle)
	local s = h.normText(rawStyle)
	if not s then
		return nil
	end
	return c.attack_types[c.style_aliases[s] or s]
end

function h.resolveInvSlot(invSlot, slot)
	local mapped = infobox.isDefined(invSlot) and (h.normaliseSlot(invSlot) or invSlot) or nil
	local key = h.entryName(mapped) or mapped
	local drainSlot = key and c.inv_slots[key] or nil
	if infobox.isDefined(drainSlot) then
		return drainSlot
	end
	local fallbackKey = h.entryName(slot)
	return fallbackKey and c.inv_slots[fallbackKey] or nil
end

function h.getVersionArg(args, name, idx, hasSwitch)
	if type(args) ~= 'table' then
		return nil
	end
	local param = args[name]
	if not infobox.isDefined(param) then
		return nil
	end
	if type(param) == 'table' then
		if hasSwitch and type(param.switches) == 'table' and infobox.isDefined(param.switches[idx]) then
			return param.switches[idx]
		end
		return param.d
	end
	return param
end

function h.addCleanRow(ret, labelText, argdName, addClass)
	local row = {
		{ tag = 'th', content = labelText },
		{ tag = 'argd', content = argdName },
	}
	if addClass then
		row.meta = { addClass = addClass }
	end
	ret:addRow(row)
end

function h.appendAdvancedDataRows(ret, rawArgs)
	local src = type(rawArgs) == 'table' and rawArgs or {}
	if h.hasNonBlankValue(src.raw_config) then
		h.addCleanRow(ret, 'Config raw data', 'raw_config', 'advanced-data')
	end
	for _, key in ipairs { 'melee_strength', 'ranged_strength', 'magic_strength', 'necromancy_strength' } do
		if h.hasNonBlankValue(src[key]) then
			h.addCleanRow(ret, key, key, 'advanced-data')
		end
	end
end

function h.appendItemChargeRows(ret, chargesVal, chargeCostVal)
	if h.hasNonBlankValue(chargesVal) then
		h.addCleanRow(ret, 'Charges', 'charges', 'item-charge')
	end
	if h.hasNonBlankValue(chargeCostVal) then
		h.addCleanRow(ret, 'Charge cost', 'charge_cost', 'item-charge')
	end
end

function h.naClass(ret, paramName, zeroVal, greyZero)
	local val = ret:param(paramName, 'r')
	if not infobox.isDefined(val) or val == 'N/A' or (type(val) == 'string' and mw.text.trim(val) == '') then
		return 'table-na'
	end
	if greyZero and infobox.isDefined(zeroVal) then
		local numVal, numZero = tonumber(val), tonumber(zeroVal)
		if val == zeroVal or tostring(val) == tostring(zeroVal) or (numVal ~= nil and numZero ~= nil and numVal == numZero) then
			return 'table-na'
		end
	end
	return ''
end

function h.statCells(ret, pairsList, zeroVal, greyZero)
	local cells = {}
	for _, pair in ipairs(pairsList) do
		table.insert(cells, { tag = 'argd', content = pair[1], class = h.naClass(ret, pair[2], zeroVal, greyZero) })
	end
	return cells
end

function h.imagearg(rawFile)
	if paramtest.is_empty(rawFile) then
		return nil
	end
	local text = tostring(rawFile)
	if string.lower(text) == 'no' then
		return 'no'
	end
	local cleaned = text:gsub('[Ff]ile:', ''):gsub('{{!}}', '|')
	local fileName = mw.text.split(cleaned, '|')[1]
	local pageTitle = mw.title.getCurrentTitle().text
	if mw.title.new(fileName, 'File').exists == true then
		return string.format('[[File:%s|220x280px|frameless|alt=%s: %s equipped by a player]]', fileName, fileName, pageTitle)
	end
	local itemName = fileName:gsub('%.png', ''):gsub(' equipped', '')
	return string.format('[[File:%s|220x280px|frameless|alt=Missing image for %s – help by uploading one!]][[Category:Needs equipped image]]', fileName, itemName)
end

function h.noimgcatarg(noImgCat, img)
	if infobox.isDefined(noImgCat) or (infobox.isDefined(img) and string.lower(tostring(img)) == 'no') then
		return 'true'
	end
	return nil
end

function h.requirementsarg(reqs)
	if not infobox.isDefined(reqs) then
		return nil
	end
	return mw.getCurrentFrame():preprocess(reqs)
end

function h.slotarg(slot)
	return h.normaliseSlot(slot)
end

function h.fieldOf(obj, key)
	return (infobox.isDefined(obj) and infobox.isDefined(key)) and obj[key] or nil
end

function h.classarg(cls)
	return h.normaliseClass(cls)
end

function h.classbucketarg(cls)
	local name = h.lowerName(cls)
	if not name then
		return nil
	end
	return name == 'all' and 'hybrid' or name
end

function h.typearg(kind)
	return h.normaliseType(kind)
end

function h.chargedthrownarg(chargedThrown)
	return infobox.isDefined(chargedThrown) and yesno(chargedThrown, false) or false
end

function h.stylearg(style, kind)
	local mapped = h.normaliseStyle(style)
	if infobox.isDefined(mapped) then
		return mapped
	end
	return infobox.isDefined(kind) and kind.attack_type or nil
end

function h.hasstylearg(style, slot, kind)
	if infobox.isDefined(style) then
		return true
	end
	local slotName = h.entryName(slot)
	if not slotName then
		return false
	end
	if slotName == 'main-hand' or slotName == 'two-handed' then
		return true
	end
	return slotName == 'off-hand' and h.entryName(kind) ~= 'shield'
end

function h.bucketstylearg(style)
	if not infobox.isDefined(style) then
		return nil
	end
	if type(style) == 'string' then
		local out = {}
		for part in mw.text.gsplit(style, infobox.splitpoint) do
			local cleaned = h.lowerName(part)
			if cleaned then
				table.insert(out, cleaned)
			end
		end
		return #out > 0 and table.concat(out, infobox.splitpoint) or nil
	end
	return h.lowerName(style)
end

function h.isweaponarg(kind, style, slot)
	if h.entryName(slot) == 'ammo' then
		return false
	end
	if infobox.isDefined(kind) then
		return not kind.ammo and kind.weapon == true
	end
	return infobox.isDefined(style)
end

function h.tierarg(tier)
	return h.parseTierInput(tier)
end

function h.fnumbers2(val)
	local cleaned = h.parseTierInput(val)
	return cleaned ~= nil and cleaned or 0
end

function h.speedrawarg(isWeapon, speed, aspeed)
	if isWeapon == true then
		if infobox.isDefined(speed) then
			return h.normText(speed) or ''
		elseif infobox.isDefined(aspeed) then
			return h.normText(aspeed) or ''
		end
		return ''
	end
	return 'no'
end

function h.speedarg(speedTicks)
	if not infobox.isDefined(speedTicks) or speedTicks == '' then
		return nil
	end
	if speedTicks == 'no' then
		return 'N/A'
	end
	local numeric = tonumber(speedTicks)
	if numeric ~= nil then
		return tostring(attack_speed_bar(numeric):css('margin', '0 auto'))
	end
	local lower = h.normText(speedTicks)
	if lower == 'average' then
		return tostring(attack_speed_bar(6):css('margin', '0 auto'))
	elseif lower == 'fast' then
		return tostring(attack_speed_bar(5):css('margin', '0 auto'))
	elseif lower == 'fastest' then
		return tostring(attack_speed_bar(4):css('margin', '0 auto'))
	end
	return tostring(attack_speed_bar(speedTicks):css('margin', '0 auto'))
end

function h.abilitydamagearg(damageTierOverride, tier, damage, speed, slot, kind, style, chargedThrown)
	local hasKind = infobox.isDefined(kind)
	local hasStyle = infobox.isDefined(style)
	local slotName = h.entryName(slot)
	local isAmmo = (hasKind and kind.ammo) or (not hasKind and slotName == 'ammo')
	local isWeapon = (hasKind and kind.weapon) or (hasStyle and not isAmmo)

	if (not isWeapon and not isAmmo) or (not infobox.isDefined(damageTierOverride) and not infobox.isDefined(tier) and not infobox.isDefined(damage)) then
		return nil
	end

	local rawDmg = h.parseTierInput(damage) or 0
	local explicitOverride = h.parseTierInput(damageTierOverride)
	local inputTier = h.parseTierInput(tier)

	if not isWeapon then
		if rawDmg <= 0 and not h.isPositiveNum(explicitOverride) and not h.isPositiveNum(inputTier) then
			return { 0, nil, true }
		end
		local isArrowOrBolt = (hasKind and (kind.arrow or kind.bolt)) or (hasStyle and (style.name == 'arrow' or style.name == 'bolt'))
		local ammoTier = explicitOverride
		local usedFallback = false
		if not h.isPositiveNum(ammoTier) and rawDmg > 0 then
			local exactTier = rawDmg / 9.6
			local roundedTier = math.floor(exactTier + 0.5)
			if math.abs(exactTier - roundedTier) <= 0.05 and roundedTier >= 1 then
				ammoTier = roundedTier
			elseif h.isPositiveNum(inputTier) then
				ammoTier = inputTier
				usedFallback = true
			else
				ammoTier = math.max(5, roundedTier)
			end
		elseif not h.isPositiveNum(ammoTier) and h.isPositiveNum(inputTier) then
			ammoTier = inputTier
			usedFallback = true
		end
		return { isArrowOrBolt and (rawDmg * 1.5) or rawDmg, ammoTier, usedFallback }
	end

	local isMagic = (hasKind and kind.magic_item) or (hasStyle and style.magic_item)
	local isRanged = (hasKind and kind.ranged_item) or (hasStyle and style.ranged_item)
	if rawDmg <= 0 and not (isMagic or isRanged) then
		return nil
	end

	local isTwoHanded = slotName == 'two-handed' and not (hasKind and kind.shield)
	local isOffhand = slotName == 'off-hand'
	local isDefender = hasKind and kind.defender == true
	local rateMult = isTwoHanded and 1.5 or 1
	local speedDiff = math.max(4, (infobox.isDefined(speed) and tonumber(speed)) or 4) - 4

	local requiresAmmo2h = isTwoHanded and isRanged and not chargedThrown and h.entryName(kind) ~= 'chargebow'
	local inferredTier = nil
	if not isMagic and not requiresAmmo2h and rawDmg > 0 then
		local damagePerTier = rateMult * (9.6 + 2.65 * speedDiff)
		local calcTier = damagePerTier > 0 and math.floor(rawDmg / damagePerTier + 0.5) or 0
		if calcTier > 0 and math.abs(rawDmg - calcTier * damagePerTier) <= 1.0 then
			inferredTier = calcTier
		end
	end

	local usedFallback = not h.isPositiveNum(explicitOverride) and not h.isPositiveNum(inferredTier)
	local sourceTier = h.isPositiveNum(explicitOverride) and explicitOverride
		or (h.isPositiveNum(inferredTier) and inferredTier)
		or (h.isPositiveNum(inputTier) and inputTier)
		or nil
	if not h.isPositiveNum(sourceTier) then
		return nil
	end

	local resolvedTier = sourceTier
	if isOffhand and isDefender and (isMagic or isRanged) then
		resolvedTier = math.max(1, math.floor(sourceTier / 2))
	end

	local abilityDamage = 0
	if isMagic then
		abilityDamage = (rawDmg + 9.6 * resolvedTier) * (isOffhand and 0.5 or rateMult)
	elseif isRanged then
		abilityDamage = (9.6 * resolvedTier) * (isOffhand and 0.5 or rateMult)
	else
		local penalty = 2.65 * speedDiff * resolvedTier * rateMult
		abilityDamage = math.max(0, rawDmg - penalty)
		if isTwoHanded then
			abilityDamage = math.floor(abilityDamage / 1.5) * 1.5
		elseif isOffhand then
			abilityDamage = abilityDamage * 0.5
		end
	end

	return { abilityDamage, resolvedTier, usedFallback }
end

function h.abilitydamagedisp(calc)
	return (infobox.isDefined(calc) and calc[1] ~= nil) and h.fmt1(calc[1]) or nil
end

function h.weaponaccuracyarg(overrideTier, damageTier, tier, accuracy, slot, kind, style)
	local hasKind = infobox.isDefined(kind)
	if (not hasKind or (not kind.weapon and not kind.ammo)) and not infobox.isDefined(style) then
		return nil
	end
	local slotName = h.entryName(slot)
	if slotName == 'off-hand' or slotName == 'ammo' then
		return { 0, nil, true }
	end

	local explicitAccTier = h.parseTierInput(overrideTier)
	local rawAcc = h.parseTierInput(accuracy)
	local inferredAccTier = h.isPositiveNum(rawAcc) and h.findClosestCubicTier(rawAcc, 1, 0.9) or nil
	local usedFallback = not h.isPositiveNum(explicitAccTier) and not h.isPositiveNum(inferredAccTier)

	local accTier = h.isPositiveNum(explicitAccTier) and explicitAccTier
		or (h.isPositiveNum(inferredAccTier) and inferredAccTier)
		or (h.isPositiveNum(h.parseTierInput(tier)) and h.parseTierInput(tier))
		or (h.isPositiveNum(tonumber(damageTier)) and tonumber(damageTier))
		or nil

	if not h.isPositiveNum(accTier) then
		return nil
	end
	return { h.ratingByTier(accTier, 1), accTier, usedFallback }
end

function h.attackrangearg(isWeapon, r1, r2, r3)
	if isWeapon ~= true then
		return nil
	end
	for _, candidate in ipairs { r1, r2, r3 } do
		if infobox.isDefined(candidate) then
			return h.parseTierInput(candidate)
		end
	end
	return nil
end

function h.armourarg(overrideTier, tier, armour, slot, kind)
	if infobox.isDefined(kind) and kind.weapon and not kind.shield and not kind.defender then
		return nil
	end
	if not infobox.isDefined(overrideTier) and not infobox.isDefined(tier) and not infobox.isDefined(armour) then
		return nil
	end

	local slotName = h.entryName(slot)
	local ratioSlot = (infobox.isDefined(kind) and (kind.shield or kind.defender)) and 'shield' or slotName
	local ratio = ratioSlot and c.armour_ratios[ratioSlot] or nil
	local cleanArm = h.parseTierInput(armour)

	if not infobox.isDefined(ratio) or not infobox.isDefined(ratio.armour) then
		return { cleanArm, nil, true }
	end

	local explicitArmTier = h.parseTierInput(overrideTier)
	local inferredArmTier = h.isPositiveNum(cleanArm) and h.findClosestCubicTier(cleanArm * 10, ratio.armour * 10, 9) or nil
	local usedFallback = not h.isPositiveNum(explicitArmTier) and not h.isPositiveNum(inferredArmTier)

	local fallbackArmTier = nil
	if usedFallback then
		local baseTier = h.parseTierInput(tier)
		if h.isPositiveNum(baseTier) and infobox.isDefined(kind) then
			if kind.shield or kind.defender or kind.name == 'tank armour' then
				fallbackArmTier = baseTier
			elseif kind.name == 'power armour' then
				fallbackArmTier = baseTier - 5
			elseif kind.name == 'hybrid armour' then
				fallbackArmTier = baseTier - 15
			end
		end
	end

	local armTier = h.isPositiveNum(explicitArmTier) and explicitArmTier
		or (h.isPositiveNum(inferredArmTier) and inferredArmTier)
		or (h.isPositiveNum(fallbackArmTier) and fallbackArmTier)
		or nil

	local armVal = h.isPositiveNum(armTier) and (h.ratingByTier(armTier, ratio.armour * 10) / 10) or cleanArm
	return { armVal, armTier, usedFallback }
end

function h.armourdisp(arm)
	if not infobox.isDefined(arm) or arm[1] == nil then
		return '0.0'
	end
	return h.fmt1(arm[1]) or '0.0'
end

function h.armourdamagetieractual(a1, a2, a3, a4)
	local maxTier = nil
	for _, entry in ipairs { a1, a2, a3, a4 } do
		if type(entry) == 'table' and h.isPositiveNum(entry[2]) then
			if maxTier == nil or entry[2] > maxTier then
				maxTier = entry[2]
			end
		end
	end
	return maxTier
end

function h.reductionlevelarg(overrideLevel, tier, reqs)
	local explicit = h.parseTierInput(overrideLevel)
	if explicit ~= nil then
		return explicit
	end
	local level = tonumber(tier) or 0
	if not infobox.isDefined(reqs) then
		return level
	end
	local maxReq = 0
	for numStr in string.gmatch(tostring(reqs), '(%d+) %[%[') do
		local reqNum = tonumber(numStr)
		if reqNum ~= nil and reqNum > maxReq then
			maxReq = reqNum
		end
	end
	return maxReq > 0 and maxReq or level
end

function h.resolveChargeDrainCtx(invTier, invSlot, slot)
	local tierNum = tonumber(invTier)
	if not infobox.isDefined(tierNum) then
		return nil
	end
	return tierNum, h.resolveInvSlot(invSlot, slot)
end

function h.invdegradearg(invTier, invSlot, slot)
	local tierNum, drainSlot = h.resolveChargeDrainCtx(invTier, invSlot, slot)
	if not tierNum then
		return nil
	end
	return getChargeDrainModule().get_base(tierNum, drainSlot)
end

function h.invdegradetooltiparg(invTier, invSlot, slot, partIdx)
	local tierNum, drainSlot = h.resolveChargeDrainCtx(invTier, invSlot, slot)
	if not tierNum then
		return nil
	end
	local text = select(partIdx or 1, getChargeDrainModule().get_tooltip(tierNum, drainSlot))
	return infobox.isDefined(text) and tostring(text) or nil
end

function h.normdegradearg(deg)
	local charges = h.parseTierInput(deg)
	if charges ~= nil then
		return charges
	end
	return yesno(deg, false) and 'Yes' or nil
end

function h.degrademodearg(deg, inv)
	local hasDeg, hasInv = infobox.isDefined(deg), infobox.isDefined(inv)
	if hasDeg and hasInv then
		return 'both'
	elseif hasInv then
		return 'invention'
	elseif hasDeg then
		return 'normal'
	end
	return nil
end

function h.degradedisp(mode, deg, inv, invSpan)
	if mode == 'invention' then
		return mw.ustring.format('%s/s %s', tostring(inv), tostring(invSpan))
	elseif mode == 'normal' or mode == 'both' then
		if type(deg) == 'number' then
			return commas(deg) .. ' charges'
		end
		return deg == true and 'Yes' or deg
	end
	return ''
end

function h.degradeheader(mode)
	if mode == 'invention' then
		return '[[Charge pack|Charge drain]]'
	elseif mode == 'normal' or mode == 'both' then
		return '[[Equipment degradation|Degrades]]'
	end
	return ''
end

function h.chargesarg(mode, charges)
	return (mode == 'normal' and type(charges) == 'number') and charges or nil
end

function h.invtierarg(mode, invTier, baseTier)
	if mode ~= 'invention' then
		return nil
	end
	local explicit = h.parseTierInput(invTier)
	if explicit ~= nil then
		return explicit
	end
	local fallbackTier = h.parseTierInput(baseTier)
	return h.isPositiveNum(fallbackTier) and fallbackTier or nil
end

function h.recolourarg(flag)
	return tostring(infobox.isDefined(flag) and yesno(flag, false))
end

function h.intbonusarg(...)
	for _, val in ipairs { ... } do
		if paramtest.has_content(val) and not tostring(val):match('%d%.%d') then
			return 'true'
		end
	end
	return nil
end

function h.armourdamagearg(overrideTier, tier, bonusVal, slot, kind)
	local hasKind = infobox.isDefined(kind)
	if hasKind and (kind.name == 'tank armour' or kind.weapon or kind.shield or kind.defender) then
		return nil
	end
	if not infobox.isDefined(bonusVal) then
		return nil
	end

	local cleanBonus = h.parseTierInput(bonusVal)
	local slotName = h.entryName(slot)
	local ratio = slotName and c.armour_ratios[slotName] or nil
	local hasRatio = infobox.isDefined(ratio) and h.isPositiveNum(ratio.damagebonus)

	local explicitBonusTier = h.parseTierInput(overrideTier)
	local inferredBonusTier = (hasRatio and h.isPositiveNum(cleanBonus)) and h.findNearestArmourDamageTier(cleanBonus, ratio.damagebonus) or nil
	local usedFallback = not h.isPositiveNum(explicitBonusTier) and not h.isPositiveNum(inferredBonusTier)

	local fallbackBonusTier = nil
	if usedFallback then
		local baseTier = h.parseTierInput(tier)
		if h.isPositiveNum(baseTier) and hasKind and (kind.name == 'power armour' or kind.name == 'hybrid armour') then
			fallbackBonusTier = baseTier
		end
	end

	local bonusTier = h.isPositiveNum(explicitBonusTier) and explicitBonusTier
		or (h.isPositiveNum(inferredBonusTier) and inferredBonusTier)
		or (h.isPositiveNum(fallbackBonusTier) and fallbackBonusTier)
		or nil

	local bonusRating = (h.isPositiveNum(bonusTier) and hasRatio) and h.scaledFlooredDamaged(bonusTier, ratio.damagebonus) or cleanBonus
	return { bonusRating, bonusTier, usedFallback }
end

function h.stylebonusesarg(bonusEntry)
	if not infobox.isDefined(bonusEntry) or bonusEntry[1] == nil then
		return '0.0'
	end
	return h.fmt1(bonusEntry[1]) or '0.0'
end

function h.bucketNum(val)
	if not infobox.isDefined(val) then
		return nil
	end
	local target = type(val) == 'table' and val[1] or val
	if not infobox.isDefined(target) or type(target) == 'table' then
		return nil
	end
	local s = mw.text.trim(tostring(target)):lower()
	if s == '' or s == 'no' or s == 'n/a' or s == 'none' or s == '-' or s == 'table' then
		return nil
	end
	local num = h.parseTierInput(target)
	if num == nil or num == 0 then
		return nil
	end
	return num
end

function h.accuracybonusarg(overrideVal, accStyle, slot, isWeapon, armourClass, armour)
	if infobox.isDefined(overrideVal) then
		return tonumber(overrideVal) or 0
	end
	if isWeapon == true or not infobox.isDefined(armourClass) or not infobox.isDefined(armour) then
		return 0
	end
	local className = armourClass.name
	local armNum = type(armour) == 'table' and tonumber(armour[1]) or nil
	if className == 'hybrid' or className == 'all' or className == accStyle or armNum == nil then
		return 0
	end
	local slotName = h.entryName(slot)
	local penalisedSlot = slotName == 'off-hand' or slotName == 'head' or slotName == 'torso'
		or slotName == 'legs' or slotName == 'hands' or slotName == 'feet'
	if not penalisedSlot then
		return 0
	end

	local highPenalty = accStyle == 'necromancy'
		or (accStyle == 'melee' and className == 'ranged')
		or (accStyle == 'ranged' and className == 'magic')
		or (accStyle == 'magic' and className == 'melee')
	local penalty = math.floor(armNum * (highPenalty and 1.5 or 0.8))
	return penalty > 0 and (-1 * penalty) or 0
end

function h.accuracybonusstrarg(val)
	local cls = 'acc-unk'
	local num = tonumber(val)
	if num ~= nil then
		cls = num > 0 and 'acc-pos' or (num < 0 and 'acc-neg' or 'acc-zero')
	end
	return '<span class="' .. cls .. '">' .. tostring(val) .. '</span>'
end

function h.reductionarg(level, overrideReduction, kind, slot, mode)
	local explicit = h.parseTierInput(overrideReduction)
	if explicit ~= nil then
		return explicit
	end
	local slotName, kindName = h.entryName(slot), h.entryName(kind)
	if not infobox.isDefined(level) or not kindName or not slotName then
		return 0
	end

	local rate = 0
	if mode == 'pvp' then
		if kindName == 'pvp armour' or kindName == 'tank armour' then
			rate = ({ head = 0.0375, torso = 0.06, legs = 0.0525 })[slotName] or 0
		elseif kindName == 'power armour' or kindName == 'hybrid armour' then
			rate = ({ head = 0.01875, torso = 0.03, legs = 0.02625 })[slotName] or 0
		end
	elseif mode == 'pvm' then
		if kind.shield then
			rate = (slotName == 'off-hand' or slotName == 'two-handed') and 0.1 or 0
		elseif kindName ~= 'pvp armour' and kindName ~= 'power armour' and kindName ~= 'hybrid armour' then
			rate = ({ head = 0.02, torso = 0.02, legs = 0.02, hands = 0.02, feet = 0.02 })[slotName] or 0
		end
	end
	return rate * level
end

function h.reductionstrarg(pct)
	local num = tonumber(pct)
	return (num ~= nil and num == 0) and '0%' or (tostring(pct) .. '%')
end

function h.bucketTier(tier)
	local num = tonumber(tier)
	if num == nil or num <= 0 then
		return nil
	end
	return num
end

function h.cleanJsonScalar(val, allowZero)
	if not infobox.isDefined(val) then
		return nil
	end
	if type(val) == 'table' then
		return h.lowerName(val)
	end
	if type(val) == 'number' then
		if val == 0 and not allowZero then
			return nil
		end
		return val
	end
	local s = mw.text.trim(tostring(val))
	local low = s:lower()
	if s == '' or low == 'no' or low == 'n/a' or low == 'none' or s == '-' or low == 'table' then
		return nil
	end
	if not allowZero and (s == '0' or s == '0.0' or s == '0%') then
		return nil
	end
	return s:gsub(infobox.splitpoint, ', ')
end

function h.bucketjsonarg(class, slot, style, kind, damage, accuracy, attackRange,
						 armour, life, speed, prayer, strength, ranged, magic, necromancy,
						 tier, tierDamage, tierAccuracy, tierArmour, tierArmourDamage,
						 charges, invTier, abilDmg, abilDmgNote, requirements,
						 meleeAcc, rangedAcc, magicAcc, necroAcc)
	local payload = {
		class = h.lowerName(class),
		slot = h.lowerName(slot),
		type = h.lowerName(kind),
		damage = h.bucketNum(damage),
		accuracy = h.bucketNum(accuracy),
		style = h.cleanJsonScalar(style, false),
		attack_range = h.bucketNum(attackRange),
		armour = h.bucketNum(armour),
		lp = h.bucketNum(life),
		speed = h.cleanJsonScalar(speed, false),
		prayer = h.bucketNum(prayer),
		strength = h.bucketNum(strength),
		ranged = h.bucketNum(ranged),
		magic = h.bucketNum(magic),
		necromancy = h.bucketNum(necromancy),
		meleeaccuracy = h.bucketNum(meleeAcc),
		rangedaccuracy = h.bucketNum(rangedAcc),
		magicaccuracy = h.bucketNum(magicAcc),
		necromancyaccuracy = h.bucketNum(necroAcc),
		tier = h.bucketTier(tier),
		tier_damage = h.bucketTier(tierDamage),
		tier_accuracy = h.bucketTier(tierAccuracy),
		tier_armour = h.bucketTier(tierArmour),
		tier_armour_damage = h.bucketTier(tierArmourDamage),
		charges = h.bucketNum(charges),
		invention = h.bucketTier(invTier),
		ability_damage = h.cleanJsonScalar(abilDmg, false),
		ability_damage_note = h.cleanJsonScalar(abilDmgNote, false),
		requirements = h.cleanJsonScalar(requirements, false),
	}

	for key, val in pairs(payload) do
		if not infobox.isDefined(val) or tostring(val):lower() == 'table' then
			payload[key] = nil
		end
	end

	local ok, encoded = pcall(mw.text.jsonEncode, payload)
	return ok and encoded or nil
end

function h.getVerifiedTier(entry)
	if type(entry) == 'table' and not entry[3] and h.isPositiveNum(entry[2]) then
		return entry[2]
	end
	return nil
end

function h.toTierNum(val)
	if not infobox.isDefined(val) or val == infobox.nilParam() then
		return nil
	end
	if type(val) == 'table' then
		if not val[3] and h.isPositiveNum(val[2]) then
			return val[2]
		end
		return nil
	end
	local num = tonumber(val)
	return h.isPositiveNum(num) and num or nil
end

function h.verifyStatTiers(args, verCtx)
	local cats = {}
	if type(args) ~= 'table' or type(verCtx) ~= 'table' then
		return cats
	end
	if h.entryName(verCtx.kind) == 'prevents attack' then
		return cats
	end

	local idx, hasSwitch = verCtx.idx or 1, verCtx.hasSwitch == true

	local baseTier = h.parseTierInput(h.getVersionArg(args, 'tier', idx, hasSwitch))
	local dmgTier = h.toTierNum(h.getVersionArg(args, 'damage_tier', idx, hasSwitch))
	local accTier = h.toTierNum(h.getVersionArg(args, 'accuracy_tier', idx, hasSwitch))
	local armTier = h.toTierNum(h.getVersionArg(args, 'armour_tier', idx, hasSwitch))
	local armBonusTier = h.toTierNum(h.getVersionArg(args, 'armour_bonus_tier', idx, hasSwitch))

	local refTier = (h.isPositiveNum(baseTier) and baseTier)
		or dmgTier
		or accTier
		or armTier
		or armBonusTier

	if not h.isPositiveNum(refTier) then
		return cats
	end

	local candidates = {
		dmgTier,
		accTier,
		armTier,
		armBonusTier,
		h.getVerifiedTier(h.getVersionArg(args, 'ability_damage_data', idx, hasSwitch)),
		h.getVerifiedTier(h.getVersionArg(args, 'accuracy', idx, hasSwitch)),
		h.getVerifiedTier(h.getVersionArg(args, 'armour', idx, hasSwitch)),
		h.getVerifiedTier(h.getVersionArg(args, 'strength', idx, hasSwitch)),
		h.getVerifiedTier(h.getVersionArg(args, 'ranged', idx, hasSwitch)),
		h.getVerifiedTier(h.getVersionArg(args, 'magic', idx, hasSwitch)),
		h.getVerifiedTier(h.getVersionArg(args, 'necromancy', idx, hasSwitch)),
	}

	for _, t in ipairs(candidates) do
		if h.isPositiveNum(t) and t ~= refTier then
			table.insert(cats, 'Equipment tier mismatch')
			break
		end
	end

	return cats
end

function h.addcategories(ibox, args, catargs)
	local cats = { 'Equipment' }
	local box = type(ibox) == 'table' and ibox or nil
	local rawBoxArgs = (box and type(box.args) == 'table') and box.args or {}
	local cleanArgs = type(args) == 'table' and args or {}
	local cargs = type(catargs) == 'table' and catargs or {}

	local rawVer = box and tonumber(box.versions) or 0
	local versions = math.max(1, rawVer or 0)
	local hasSwitch = (rawVer or 0) > 0

	local function pushCat(entry)
		if not infobox.isDefined(entry) then
			return
		end
		if type(entry) ~= 'table' then
			if paramtest.has_content(entry) then
				table.insert(cats, entry)
			end
			return
		end
		for _, item in ipairs(entry) do
			if infobox.isDefined(item) and paramtest.has_content(item) then
				table.insert(cats, item)
			end
		end
	end

	if type(cargs.slot) == 'table' and not cargs.slot.all_defined then
		pushCat('Missing slot information')
	end
	if type(cargs.norm_degrade) == 'table' and cargs.norm_degrade.one_defined then
		pushCat('Degrading equipment')
	end
	if type(cargs.weapon_range) == 'table' and not cargs.weapon_range.all_defined then
		pushCat('Missing attack range')
	end
	if type(cargs.has_integer_bonus) == 'table' and cargs.has_integer_bonus.one_defined then
		pushCat('Integer equipment bonus')
	end

	local invalidAttrCats = {}
	local function recordInvalidAttr(rawVal, parsedVal, catName)
		if h.hasNonBlankValue(rawVal) and not infobox.isDefined(parsedVal) then
			table.insert(invalidAttrCats, catName)
		end
	end

	for i = 1, versions do
		local suffix = hasSwitch and tostring(i) or ''
		local rawSlotInput = rawBoxArgs['slot' .. suffix] or rawBoxArgs.slot
		local rawClassInput = rawBoxArgs['class' .. suffix] or rawBoxArgs.class
		local rawTypeInput = rawBoxArgs['type' .. suffix] or rawBoxArgs.type
		local rawStyleInput = rawBoxArgs['style' .. suffix] or rawBoxArgs.style

		local slot = h.getVersionArg(cleanArgs, 'slot', i, hasSwitch)
		local slotObj = type(slot) == 'table' and slot or nil
		local slotName = h.entryName(slotObj)

		local class = h.getVersionArg(cleanArgs, 'class', i, hasSwitch)
		local classObj = type(class) == 'table' and class or nil

		local kind = h.getVersionArg(cleanArgs, 'type', i, hasSwitch)
		local kindObj = type(kind) == 'table' and kind or nil

		local style = h.getVersionArg(cleanArgs, 'style', i, hasSwitch)
		local styleObj = type(style) == 'table' and style or nil

		recordInvalidAttr(rawSlotInput, slotObj, 'Unknown equipment slot')
		recordInvalidAttr(rawClassInput, classObj, 'Unknown equipment class')
		recordInvalidAttr(rawTypeInput, kindObj, 'Unknown equipment type')
		recordInvalidAttr(rawStyleInput, styleObj, 'Unknown attack style')

		local tier = h.getVersionArg(cleanArgs, 'tier_bucket', i, hasSwitch)
		if type(tier) == 'number' then
			pushCat(tier == 0 and 'Tierless equipment' or ('Tier ' .. tier .. ' equipment'))
		else
			pushCat('Missing equipment tier')
		end

		if type(kind) == 'string' then
			for part in mw.text.gsplit(kind, infobox.splitpoint) do
				local info = h.normaliseType(part)
				if type(info) == 'table' and infobox.isDefined(info.cat) then
					pushCat(info.cat)
				end
			end
		elseif kindObj and infobox.isDefined(kindObj.cat) then
			pushCat(kindObj.cat)
		end

		local weapon = h.getVersionArg(cleanArgs, 'is_weapon', i, hasSwitch) == true
		local isShield = (kindObj and kindObj.shield == true) or false

		if not slotName then
			pushCat('Missing slot information')
		elseif slotName == 'off-hand' then
			local rawSlotStr = tostring(rawSlotInput or ''):lower()
			local hasOhwToken = rawSlotStr:find('weapon', 1, true) ~= nil or rawSlotStr == 'ohw'
			if (weapon and not isShield) or hasOhwToken then
				pushCat('Off-hand slot weapons')
			else
				pushCat(slotObj and slotObj.cat or c.slot_cats['off-hand'].cat)
			end
		else
			pushCat(slotObj and slotObj.cat or (c.slot_cats[slotName] and c.slot_cats[slotName].cat))
		end

		if weapon then
			local hasValidStyle = styleObj ~= nil and h.entryName(styleObj) ~= nil
			local hasValidClass = classObj ~= nil and classObj.name ~= nil and classObj.name ~= 'none'
			if not hasValidStyle then
				pushCat('Missing weapon style')
			end
			if not hasValidClass then
				pushCat('Missing weapon class')
			end
			if styleObj and infobox.isDefined(styleObj.cat) then
				pushCat(styleObj.cat)
			end
			if classObj and infobox.isDefined(classObj.weapon_cat) then
				pushCat(classObj.weapon_cat)
			end
		elseif slotName ~= 'ammo' and classObj then
			if classObj.name == 'none' then
				pushCat(classObj.armour_cat or c.class_cats.none.armour_cat)
			elseif infobox.isDefined(classObj.armour_cat) then
				pushCat(classObj.armour_cat)
			end
		end

		local pvmRed = tonumber(h.getVersionArg(cleanArgs, 'pvm_reduction_val', i, hasSwitch)) or 0
		local pvpRed = tonumber(h.getVersionArg(cleanArgs, 'pvp_reduction_val', i, hasSwitch)) or 0
		if pvmRed > 0 or pvpRed > 0 then
			pushCat('Damage reduction equipment')
		end

		if h.isPositiveNum(tonumber(h.getVersionArg(cleanArgs, 'prayer_bucket', i, hasSwitch))) then
			pushCat('Items with a prayer bonus')
		end

		if weapon and not infobox.isDefined(h.getVersionArg(cleanArgs, 'weapon_speed_ticks', i, hasSwitch)) then
			pushCat('Missing attack rate')
		end

		local image = h.getVersionArg(cleanArgs, 'image', i, hasSwitch)
		local noImgCat = h.getVersionArg(cleanArgs, 'noimgcat', i, hasSwitch)
		local skipImg = slotName == 'ammo' or slotName == 'pocket' or slotName == 'ring'
		if not infobox.isDefined(noImgCat) and not skipImg and not infobox.isDefined(image) then
			pushCat('Needs equipped image')
		end

		pushCat(h.verifyStatTiers(cleanArgs, { idx = i, hasSwitch = hasSwitch, kind = kindObj }))
	end

	pushCat(invalidAttrCats)

	local rendered, seen = {}, {}
	for _, catName in ipairs(cats) do
		if infobox.isDefined(catName) and paramtest.has_content(catName) and not seen[catName] then
			seen[catName] = true
			table.insert(rendered, string.format('[[Category:%s]]', catName))
		end
	end
	return table.concat(rendered, '')
end

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams {
		{ name = 'image', func = { name = h.imagearg, params = { 'image' }, flag = 'p' } },
		{ name = 'altimage', func = { name = h.imagearg, params = { 'altimage' }, flag = 'p' } },
		{ name = 'noimgcat', func = { name = h.noimgcatarg, params = { 'noimgcat', 'image' }, flag = { 'p', 'p' } } },
		{ name = 'requirements', func = h.requirementsarg },
		{ name = 'slot', func = { name = h.slotarg, params = { 'slot' }, flag = 'd' } },
		{ name = 'slot_bucket', func = { name = h.lowerName, params = { 'slot' }, flag = 'd' } },
		{ name = 'slotimg', func = { name = h.fieldOf, params = { 'slot', 'image' }, flag = { 'd', 'r' } } },
		{ name = 'class', func = { name = h.classarg, params = { 'class' }, flag = 'd' } },
		{ name = 'classimg', func = { name = h.fieldOf, params = { 'class', 'image' }, flag = { 'd', 'r' } } },
		{ name = 'class_link', func = { name = h.fieldOf, params = { 'class', 'link' }, flag = { 'd', 'r' } } },
		{ name = 'class_bucket', func = { name = h.classbucketarg, params = { 'class' }, flag = 'd' } },
		{ name = 'type', func = { name = h.typearg, params = { 'type' }, flag = 'd' } },
		{ name = 'type_bucket', func = { name = h.lowerName, params = { 'type' }, flag = 'd' } },
		{ name = 'type_link', func = { name = h.fieldOf, params = { 'type', 'link' }, flag = { 'd', 'r' } } },
		{ name = 'charged_thrown', func = { name = h.chargedthrownarg, params = { 'chargedThrown' }, flag = 'p' } },
		{ name = 'style', func = { name = h.stylearg, params = { 'style', 'type' }, flag = { 'd', 'd' } } },
		{ name = 'has_offensive_panel', func = { name = h.hasstylearg, params = { 'style', 'slot', 'type' }, flag = { 'd', 'd', 'd' } } },
		{ name = 'style_link', func = { name = h.fieldOf, params = { 'style', 'link' }, flag = { 'd', 'r' } } },
		{ name = 'style_bucket', func = { name = h.bucketstylearg, params = { 'style' }, flag = 'd' } },
		{ name = 'is_weapon', func = { name = h.isweaponarg, params = { 'type', 'style', 'slot' }, flag = { 'd', 'd', 'd' } } },
		{ name = 'tier', func = h.tierarg },
		{ name = 'damage', func = { name = h.fnumbers2, params = { 'damage' }, flag = 'p' } },
		{ name = 'weapon_speed_ticks', func = { name = h.speedrawarg, params = { 'is_weapon', 'speed', 'aspeed' }, flag = { 'd', 'p', 'p' } } },
		{ name = 'ability_damage_data', func = { name = h.abilitydamagearg, params = { 'damageTier', 'tier', 'damage', 'weapon_speed_ticks', 'slot', 'type', 'style', 'charged_thrown' }, flag = 'd' } },
		{ name = 'ability_damage_disp', func = { name = h.abilitydamagedisp, params = { 'ability_damage_data' }, flag = 'd' } },
		{ name = 'damage_tier', func = { name = h.pickIdx, params = { 'ability_damage_data', 2 }, flag = { 'd', 'r' } } },
		{ name = 'accuracy', func = { name = h.weaponaccuracyarg, params = { 'accuracyTier', 'damage_tier', 'tier', 'accuracy', 'slot', 'type', 'style' }, flag = 'd' } },
		{ name = 'accuracy_disp', func = { name = h.pickIdx, params = { 'accuracy', 1 }, flag = { 'd', 'r' } } },
		{ name = 'accuracy_tier', func = { name = h.pickIdx, params = { 'accuracy', 2 }, flag = { 'd', 'r' } } },
		{ name = 'weapon_range', func = { name = h.attackrangearg, params = { 'is_weapon', 'attack_range', 'attack range', 'attackrange' }, flag = { 'd', 'p', 'p', 'p' } } },
		{ name = 'armour', func = { name = h.armourarg, params = { 'armourTier', 'tier', 'armour', 'slot', 'type' }, flag = { 'd', 'd', 'p', 'd', 'd' } } },
		{ name = 'armour_disp', func = { name = h.armourdisp, params = { 'armour' }, flag = 'd' } },
		{ name = 'armour_tier', func = { name = h.pickIdx, params = { 'armour', 2 }, flag = { 'd', 'r' } } },
		{ name = 'life', func = { name = h.fnumbers2, params = { 'life' }, flag = 'p' } },
		{ name = 'prayer', func = { name = h.fnumbers2, params = { 'prayer' }, flag = 'p' } },
		{ name = 'reductionlevel', func = { name = h.reductionlevelarg, params = { 'reductionlevel', 'tier', 'requirements' }, flag = { 'p', 'd', 'd' } } },
		{ name = 'inv_drain', func = { name = h.invdegradearg, params = { 'invtier', 'invslot', 'slot' }, flag = { 'd', 'd', 'd' } } },
		{ name = 'inv_tooltip_inline', func = { name = h.invdegradetooltiparg, params = { 'invtier', 'invslot', 'slot', 1 }, flag = { 'd', 'd', 'd', 'r' } } },
		{ name = 'inv_tooltip_detail', func = { name = h.invdegradetooltiparg, params = { 'invtier', 'invslot', 'slot', 2 }, flag = { 'd', 'd', 'd', 'r' } } },
		{ name = 'norm_degrade', func = { name = h.normdegradearg, params = { 'degrades' }, flag = 'p' } },
		{ name = 'degrade_mode', func = { name = h.degrademodearg, params = { 'norm_degrade', 'inv_drain' }, flag = { 'd', 'd' } } },
		{ name = 'degrade_disp', func = { name = h.degradedisp, params = { 'degrade_mode', 'norm_degrade', 'inv_drain', 'inv_tooltip_inline' }, flag = 'd' } },
		{ name = 'degrade_header', func = { name = h.degradeheader, params = { 'degrade_mode' }, flag = 'd' } },
		{ name = 'charges', func = { name = h.chargesarg, params = { 'degrade_mode', 'norm_degrade' }, flag = { 'd', 'd' } } },
		{ name = 'invtier', func = { name = h.invtierarg, params = { 'degrade_mode', 'invtier', 'tier' }, flag = { 'd', 'p', 'd' } } },
		{ name = 'is_recolour', func = { name = h.recolourarg, params = { 'isrecolour' }, flag = 'p' } },
		{ name = 'has_integer_bonus', func = { name = h.intbonusarg, params = { 'armour', 'damage', 'strength', 'ranged', 'magic' }, flag = 'p' } },
	}

	for _, style in ipairs { 'strength', 'ranged', 'magic', 'necromancy' } do
		local classStyle = style == 'strength' and 'melee' or style
		ret:defineParams {
			{ name = style, func = { name = h.armourdamagearg, params = { 'armourDamageTier', 'tier', style, 'slot', 'type' }, flag = { 'd', 'd', 'p', 'd', 'd' } } },
			{ name = style .. '_bonus_disp', func = { name = h.stylebonusesarg, params = { style }, flag = 'd' } },
			{ name = style .. '_bucket', func = { name = h.bucketNum, params = { style }, flag = 'd' } },
			{ name = classStyle .. 'accuracy', func = { name = h.accuracybonusarg, params = { classStyle .. 'accuracy', classStyle, 'slot', 'is_weapon', 'class', 'armour' }, flag = { 'd', 'r', 'd', 'd', 'd', 'd' } } },
			{ name = classStyle .. '_accuracy_disp', func = { name = h.accuracybonusstrarg, params = { classStyle .. 'accuracy' } }, flag = 'd' },
		}
	end

	ret:defineParams {
		{
			name = 'armour_bonus_tier',
			func = { name = h.armourdamagetieractual, params = { 'strength', 'ranged', 'magic', 'necromancy' }, flag = 'd' },
		},
	}

	for _, mode in ipairs { 'pvm', 'pvp' } do
		ret:defineParams {
			{ name = mode .. '_reduction_val', func = { name = h.reductionarg, params = { 'reductionlevel', mode .. 'Reduction', 'type', 'slot', mode }, flag = { 'd', 'p', 'd', 'd', 'r' } } },
			{ name = mode .. '_reduction_disp', func = { name = h.reductionstrarg, params = { mode .. '_reduction_val' }, flag = 'd' } },
		}
	end

	for _, entry in ipairs {
		{ 'tier_bucket', h.bucketTier, 'tier' },
		{ 'tier_bucket_damage', h.bucketTier, 'damage_tier' },
		{ 'tier_bucket_accuracy', h.bucketTier, 'accuracy_tier' },
		{ 'tier_bucket_armour', h.bucketTier, 'armour_tier' },
		{ 'tier_bucket_armour_damage', h.bucketTier, 'armour_bonus_tier' },
		{ 'armour_bucket', h.bucketNum, 'armour' },
		{ 'life_bucket', h.bucketNum, 'life' },
		{ 'prayer_bucket', h.bucketNum, 'prayer' },
		{ 'accuracy_bucket', h.bucketNum, 'accuracy' },
		{ 'damage_bucket', h.bucketNum, 'damage' },
	} do
		ret:defineParams {
			{ name = entry[1], func = { name = entry[2], params = { entry[3] }, flag = 'd' } },
		}
	end

	ret:defineParams {
		{
			name = 'bucket_json',
			func = {
				name = h.bucketjsonarg,
				params = {
					'class', 'slot', 'style_bucket', 'type_bucket', 'damage_bucket', 'accuracy_bucket', 'weapon_range',
					'armour_bucket', 'life_bucket', 'weapon_speed_ticks', 'prayer_bucket',
					'strength_bucket', 'ranged_bucket', 'magic_bucket', 'necromancy_bucket',
					'tier_bucket', 'tier_bucket_damage', 'tier_bucket_accuracy', 'tier_bucket_armour', 'tier_bucket_armour_damage',
					'charges', 'invtier', 'ability_damage_data', 'ability_damage_disp', 'requirements',
					'meleeaccuracy', 'rangedaccuracy', 'magicaccuracy', 'necromancyaccuracy',
				},
				flag = 'd',
			},
		},
	}

	ret:setMaxButtons(7)
	ret:setAddRSWInfoboxClass(false)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	ret:defineLinks { hide = true }
	ret:useBucket('infobox_bonuses', {
		bucket_json = 'json',
		class_bucket = 'combat_class',
		slot_bucket = 'equipment_slot',
		type_bucket = 'equipment_type',
		damage_bucket = 'weapon_damage',
		accuracy_bucket = 'weapon_accuracy',
		style_bucket = 'attack_style',
		weapon_range = 'attack_range',
		armour_bucket = 'equipment_armour',
		life_bucket = 'equipment_life_points',
		weapon_speed_ticks = 'weapon_attack_speed',
		prayer_bucket = 'prayer_bonus',
		strength_bucket = 'strength_bonus',
		ranged_bucket = 'ranged_bonus',
		magic_bucket = 'magic_bonus',
		necromancy_bucket = 'necromancy_bonus',
		tier_bucket = 'equipment_tier',
		charges = 'degradation_charges',
		invtier = 'invention_tier',
		is_recolour = 'is_cosmetic_recolour',
		has_integer_bonus = 'has_integer_bonuses',
		pvm_reduction_val = 'pvm_damage_reduction',
		pvp_reduction_val = 'pvp_damage_reduction',
	})
	ret:addButtonsCaption()
	ret:defineName('Infobox Bonuses')
	ret:addClass('infobox-bonuses wikitable infobox-outer')

	local originalTable = ret.rtable
	local mainCell = ret.rtable:tag('tr'):tag('td'):addClass('infobox-grid-container')

	local function addPanel(cls)
		ret.rtable = mainCell:tag('table'):addClass('wikitable infobox-panel ' .. cls)
		return ret
	end

	addPanel('infobox-bonuses-panel-general')
	local hasDegrade = infobox.isDefined(ret:param('degrade_mode', 'r'))
	local reqHeaderRow = { { tag = 'th', content = 'Wearing requirements', colspan = hasDegrade and 2 or 3 } }
	local reqValueRow = { { tag = 'argd', content = 'requirements', colspan = hasDegrade and 2 or 3 } }
	if hasDegrade then
		reqHeaderRow[2] = { tag = 'argh', content = 'degrade_header' }
		reqValueRow[2] = { tag = 'argd', content = 'degrade_disp' }
		if ret:param('degrade_mode', 'r') == 'invention' then
			local detail = ret:param('inv_tooltip_detail', 'r')
			if infobox.isDefined(detail) then
				ret:append(tostring(detail))
			end
		end
	end

	ret:addRow(reqHeaderRow):addRow(reqValueRow)
		:addRow { { tag = 'th', content = 'Type', colspan = 3 } }
		:addRow(infobox.isDefined(ret:param('type', 'r'))
			and { { tag = 'argd', content = 'class_link', colspan = 2 }, { tag = 'argd', content = 'type_link' } }
			or { { tag = 'argd', content = 'class_link', colspan = 3 } })
		:addRow { { tag = 'th', content = 'Slot', colspan = 3 } }
		:addRow { { tag = 'argd', content = 'slotimg', colspan = 3 } }

	local activeTiers = {}
	for _, entry in ipairs {
		{ 'damage_tier', '[[Ability damage|Damage]]' },
		{ 'accuracy_tier', '[[Hit chance|Accuracy]]' },
		{ 'armour_tier', '[[Armour#Attributes|Armour]]' },
		{ 'armour_bonus_tier', '[[Armour#Damage bonus|Damage]]' },
	} do
		if h.isPositiveNum(ret:param(entry[1], 'r')) then
			table.insert(activeTiers, entry)
		end
	end
	if #activeTiers > 0 then
		ret:addRow { { tag = 'th', content = '[[Equipment tier|Tier]]', colspan = 3 } }
		for _, entry in ipairs(activeTiers) do
			ret:addRow { { tag = 'th', content = entry[2] }, { tag = 'argd', content = entry[1], colspan = 2 } }
		end
	end

	local imageVal = ret:param('image', 'r')
	if infobox.isDefined(imageVal) and imageVal ~= 'no' then
		addPanel('infobox-bonuses-panel-image')
		local imgRow = { { tag = 'argd', content = 'image' } }
		if infobox.isDefined(ret:param('altimage', 'r')) then
			imgRow[2] = { tag = 'argd', content = 'altimage', css = { width = '50%' } }
		end
		ret:addRow(imgRow)
	end

	if ret:param('has_offensive_panel', 'r') == true then
		addPanel('infobox-bonuses-panel-offensive')
			:addRow { { tag = 'th', content = 'Offensive attributes', colspan = 3, class = 'offensive-header' } }
			:addRow { { tag = 'th', content = 'Damage' }, { tag = 'argd', content = 'ability_damage_disp', colspan = 2, class = h.naClass(ret, 'ability_damage_disp') } }
			:addRow { { tag = 'th', content = '[[Hit chance#Accuracy|Accuracy]]' }, { tag = 'argd', content = 'accuracy_disp', colspan = 2, class = h.naClass(ret, 'accuracy_disp', 0, true) } }
			:addRow { { tag = 'th', content = '[[Attack types|Style]]' }, { tag = 'argd', content = 'style_link', colspan = 2, class = h.naClass(ret, 'style_link') } }

		local isAmmoSlot = h.entryName(ret:param('slot', 'r')) == 'ammo'
		if not isAmmoSlot and (ret:param('is_weapon', 'r') == true or infobox.isDefined(ret:param('weapon_range', 'r'))) then
			ret:addRow { { tag = 'th', content = '[[Attack range|Range]]' }, { tag = 'argd', content = 'weapon_range', colspan = 2, class = h.naClass(ret, 'weapon_range') } }
		end
	end

	local kindVal = ret:param('type', 'r')
	local isDefender = infobox.isDefined(kindVal) and type(kindVal) == 'table' and kindVal.defender == true
	local isShieldOrArmour = infobox.isDefined(kindVal) and type(kindVal) == 'table' and (kindVal.shield or kindVal.armour)
	local isPureWeaponOnly = ret:param('is_weapon', 'r') == true and not isDefender and not isShieldOrArmour

	if not (isPureWeaponOnly or isDefender) then
		local dmgRow = { { tag = 'th', content = '[[Damage bonus|Damage]]' } }
		local accRow = { { tag = 'th', content = '[[Hit chance#Accuracy|Accuracy]]' } }
		for _, cell in ipairs(h.statCells(ret, {
			{ 'strength_bonus_disp', 'strength_bonus_disp' },
			{ 'ranged_bonus_disp', 'ranged_bonus_disp' },
			{ 'magic_bonus_disp', 'magic_bonus_disp' },
			{ 'necromancy_bonus_disp', 'necromancy_bonus_disp' },
		}, '0.0', true)) do
			table.insert(dmgRow, cell)
		end
		for _, cell in ipairs(h.statCells(ret, {
			{ 'melee_accuracy_disp', 'meleeaccuracy' },
			{ 'ranged_accuracy_disp', 'rangedaccuracy' },
			{ 'magic_accuracy_disp', 'magicaccuracy' },
			{ 'necromancy_accuracy_disp', 'necromancyaccuracy' },
		}, 0, true)) do
			table.insert(accRow, cell)
		end

		addPanel('infobox-panel-small infobox-bonuses-panel-style')
			:addRow { { tag = 'th', content = 'Style attributes', colspan = 5, class = 'style-header' } }
			:addRow { { tag = 'th', content = '&nbsp;' }, { tag = 'th', content = '[[File:Melee style bonus.png|link=Melee|21x21px]]' }, { tag = 'th', content = '[[File:Ranged style bonus.png|link=Ranged|21x21px]]' }, { tag = 'th', content = '[[File:Magic style bonus.png|link=Magic|21x21px]]' }, { tag = 'th', content = '[[File:Necromancy style bonus.png|link=Necromancy|21x21px]]' } }
			:addRow(dmgRow)
			:addRow(accRow)
	end

	if isPureWeaponOnly and h.isPositiveNum(ret:param('prayer', 'r')) then
		addPanel('infobox-panel-small infobox-bonuses-panel-prayer')
			:addRow { { tag = 'th', content = '[[File:Prayer points.png|21x21px|link=Prayer#Prayer bonus]]&nbsp;[[Prayer#Prayer bonus|Prayer]]' }, { tag = 'argd', content = 'prayer', class = h.naClass(ret, 'prayer', 0, true) } }
	end

	if not isPureWeaponOnly then
		addPanel('infobox-panel-small infobox-bonuses-panel-defensive')
			:addRow { { tag = 'th', content = 'Defensive attributes', class = 'defensive-header', colspan = 4 } }
			:addRow {
				{ tag = 'th', content = '[[File:Shield icon.png|21x21px|link=Armour#Attributes]]&nbsp;[[Armour#Attributes|Armour]]' },
				{ tag = 'argd', content = 'armour_disp', class = h.naClass(ret, 'armour_disp', '0.0', true) },
				{ tag = 'th', content = '[[Armour#Damage_reduction|Reduction]]', colspan = 2 },
			}
			:addRow {
				{ tag = 'th', content = '[[File:Tooltip Life Points.png|21x21px|link=Life points]]&nbsp;[[Life points|LP]]' },
				{ tag = 'argd', content = 'life', class = h.naClass(ret, 'life', 0, true) },
				{ tag = 'th', content = 'PvM' },
				{ tag = 'argd', content = 'pvm_reduction_disp', class = h.naClass(ret, 'pvm_reduction_disp', '0%', true) },
			}
			:addRow {
				{ tag = 'th', content = '[[File:Prayer points.png|21x21px|link=Prayer#Prayer bonus]]&nbsp;[[Prayer#Prayer bonus|Prayer]]' },
				{ tag = 'argd', content = 'prayer', class = h.naClass(ret, 'prayer', 0, true) },
				{ tag = 'th', content = 'PvP' },
				{ tag = 'argd', content = 'pvp_reduction_disp', class = h.naClass(ret, 'pvp_reduction_disp', '0%', true) },
			}
	end

	h.appendAdvancedDataRows(ret, args)
	h.appendItemChargeRows(ret, args.charges, args.charge_cost)

	ret.rtable = originalTable
	ret.rtable:tag('tr'):tag('td'):addClass('cioCompareLinkCell cioCompareLinkCellEmpty')

	ret:finish()
	if onmain() then
		local cats = h.addcategories(ret, ret:param('all'), ret:categoryData())
		ret:wikitext(cats)
	end

	return ret:tostring()
end

return p