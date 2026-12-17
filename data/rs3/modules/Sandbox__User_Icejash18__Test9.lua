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

c.class_aliases = {
	['power hybrid'] = 'hybrid',
	['power hybrid armour'] = 'hybrid',
	['ranging'] = 'ranged',
	['range'] = 'ranged',
	['mage'] = 'magic',
	['necro'] = 'necromancy',
	['n/a'] = 'none',
}

function h.normText(val)
	if not infobox.isDefined(val) then
		return nil
	end
	local t = type(val)
	if t ~= 'string' and t ~= 'number' then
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
	return num ~= nil and num > 0
end

function h.parseTierInput(val)
	if not infobox.isDefined(val) then
		return nil
	end
	local t = type(val)
	if t ~= 'string' and t ~= 'number' then
		return nil
	end
	local lower = mw.text.trim(tostring(val)):lower()
	if h.isNoneWord(lower) then
		return 0
	end
	return tonumber(lower:gsub('[+,%%,]', ''), 10)
end

function h.entryName(obj)
	return type(obj) == 'table' and obj.name or nil
end

function h.pickIdx(pair, idx)
	return type(pair) == 'table' and pair[idx] or nil
end

function h.lowerName(val)
	if not infobox.isDefined(val) then
		return nil
	end
	local t = type(val)
	local raw = t == 'table' and val.name or ((t == 'string' or t == 'number') and val or nil)
	local lower = h.normText(raw)
	if not lower or lower == 'table' or h.isNoneWord(lower) or lower == '-' or (t == 'table' and lower == 'prevents attack') then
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

function h.normaliseSlot(rawSlot)
	local s = h.normText(rawSlot)
	if not s then
		return nil
	end
	return c.slot_cats[c.slot_aliases[s] or s]
end

function h.normaliseClass(rawClass)
	local s = h.normText(rawClass)
	if not s then
		return nil
	end
	return c.class_cats[c.class_aliases[s] or s]
end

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
	if drainSlot ~= nil then
		return drainSlot
	end
	local fallbackKey = h.entryName(slot)
	return fallbackKey and c.inv_slots[fallbackKey] or nil
end

function h.getVersionArg(args, name, idx, hasSwitch)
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

function h.naClass(ret, paramName, zeroVal, greyZero)
	local val = ret:param(paramName, 'r')
	if not infobox.isDefined(val) or val == 'N/A' then
		return 'table-na'
	end
	if greyZero and infobox.isDefined(zeroVal) then
		local numVal, numZero = tonumber(val), tonumber(zeroVal)
		if tostring(val) == tostring(zeroVal) or (numVal ~= nil and numZero ~= nil and numVal == numZero) then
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
	return (type(obj) == 'table' and infobox.isDefined(key)) and obj[key] or nil
end

function h.inferClassFromKind(kind)
	if type(kind) ~= 'table' then
		return nil
	end
	if kind.melee_item then
		return c.class_cats.melee
	elseif kind.ranged_item then
		return c.class_cats.ranged
	elseif kind.magic_item then
		return c.class_cats.magic
	elseif kind.necromancy_item then
		return c.class_cats.necromancy
	end
	return nil
end

function h.classarg(cls, kind)
	return h.normaliseClass(cls) or h.inferClassFromKind(kind)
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
	return h.normaliseStyle(style) or (type(kind) == 'table' and kind.attack_type or nil)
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
	if type(kind) == 'table' then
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
	if isWeapon ~= true then
		return nil
	end
	local raw = infobox.isDefined(speed) and speed or (infobox.isDefined(aspeed) and aspeed or nil)
	local s = h.normText(raw)
	if not s or s == 'no' then
		return nil
	end
	if s == 'fastest' then
		return 4
	elseif s == 'fast' then
		return 5
	elseif s == 'average' then
		return 6
	end
	local ticks = tonumber(s)
	return (ticks and ticks > 0) and ticks or nil
end

function h.abilitydamagearg(damageTierOverride, tier, damage, speed, slot, kind, style, chargedThrown)
	local kindObj = type(kind) == 'table' and kind or nil
	local styleObj = type(style) == 'table' and style or nil
	local slotName = h.entryName(slot)
	local isAmmo = (kindObj and kindObj.ammo == true) or (not kindObj and slotName == 'ammo')
	local isWeapon = (kindObj and kindObj.weapon == true) or (styleObj and not isAmmo)

	if (not isWeapon and not isAmmo)
		or (not infobox.isDefined(damageTierOverride) and not infobox.isDefined(tier) and not infobox.isDefined(damage)) then
		return nil
	end

	local rawDmg = h.parseTierInput(damage) or 0
	local explicitOverride = h.parseTierInput(damageTierOverride)
	local inputTier = tonumber(tier)

	if not isWeapon then
		if rawDmg <= 0 and not h.isPositiveNum(explicitOverride) and not h.isPositiveNum(inputTier) then
			return { 0, nil, true }
		end
		local isArrowOrBolt = (kindObj and (kindObj.arrow or kindObj.bolt))
			or (styleObj and (styleObj.name == 'arrow' or styleObj.name == 'bolt'))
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

	local isMagic = (kindObj and kindObj.magic_item) or (styleObj and styleObj.magic_item)
	local isRanged = (kindObj and kindObj.ranged_item) or (styleObj and styleObj.ranged_item)
	if rawDmg <= 0 and not (isMagic or isRanged) then
		return nil
	end

	local isTwoHanded = slotName == 'two-handed' and not (kindObj and kindObj.shield)
	local isOffhand = slotName == 'off-hand'
	local isDefender = kindObj and kindObj.defender == true
	local rateMult = isTwoHanded and 1.5 or 1
	local speedDiff = math.max(4, (infobox.isDefined(speed) and tonumber(speed)) or 4) - 4

	local requiresAmmo2h = isTwoHanded and isRanged and not chargedThrown and h.entryName(kindObj) ~= 'chargebow'
	local inferredTier = nil
	if not isMagic and not requiresAmmo2h and rawDmg > 0 then
		local damagePerTier = rateMult * (9.6 + 2.65 * speedDiff)
		local calcTier = damagePerTier > 0 and math.floor(rawDmg / damagePerTier + 0.5) or 0
		if calcTier > 0 and math.abs(rawDmg - calcTier * damagePerTier) <= 1.0 then
			inferredTier = calcTier
		end
	end

	local usedFallback = not h.isPositiveNum(explicitOverride) and not h.isPositiveNum(inferredTier)
	local sourceTier = (h.isPositiveNum(explicitOverride) and explicitOverride)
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
	return (type(calc) == 'table' and calc[1] ~= nil) and h.fmt1(calc[1]) or nil
end

function h.weaponaccuracyarg(overrideTier, damageTier, tier, accuracy, slot, kind, style)
	local kindObj = type(kind) == 'table' and kind or nil
	if (not kindObj or (not kindObj.weapon and not kindObj.ammo)) and not infobox.isDefined(style) then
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

	local parsedTier = tonumber(tier)
	local accTier = (h.isPositiveNum(explicitAccTier) and explicitAccTier)
		or (h.isPositiveNum(inferredAccTier) and inferredAccTier)
		or (h.isPositiveNum(parsedTier) and parsedTier)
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
	local kindObj = type(kind) == 'table' and kind or nil
	if kindObj and kindObj.weapon and not kindObj.shield and not kindObj.defender then
		return nil
	end
	if not infobox.isDefined(overrideTier) and not infobox.isDefined(tier) and not infobox.isDefined(armour) then
		return nil
	end

	local slotName = h.entryName(slot)
	local ratioSlot = (kindObj and (kindObj.shield or kindObj.defender)) and 'shield' or slotName
	local ratio = ratioSlot and c.armour_ratios[ratioSlot] or nil
	local cleanArm = h.parseTierInput(armour)

	if not ratio or not infobox.isDefined(ratio.armour) then
		return { cleanArm, nil, true }
	end

	local explicitTier = h.parseTierInput(overrideTier)
	local inferredTier = h.isPositiveNum(cleanArm)
		and h.findClosestCubicTier(cleanArm * 10, ratio.armour * 10, 9)
		or nil

	local fallbackTier = nil
	if not h.isPositiveNum(explicitTier) and not h.isPositiveNum(inferredTier) then
		local baseTier = tonumber(tier)
		if h.isPositiveNum(baseTier) and kindObj then
			if kindObj.defender then
				fallbackTier = math.max(1, math.floor(baseTier / 2))
			elseif kindObj.shield or kindObj.name == 'tank armour' then
				fallbackTier = baseTier
			elseif kindObj.name == 'power armour' then
				fallbackTier = baseTier - 5
			elseif kindObj.name == 'hybrid armour' then
				fallbackTier = baseTier - 15
			end
		end
	end

	local armTier = (h.isPositiveNum(explicitTier) and explicitTier)
		or (h.isPositiveNum(inferredTier) and inferredTier)
		or (h.isPositiveNum(fallbackTier) and fallbackTier)
		or nil
	local usedFallback = not h.isPositiveNum(explicitTier) and not h.isPositiveNum(inferredTier)
	local armVal = h.isPositiveNum(armTier) and (h.ratingByTier(armTier, ratio.armour * 10) / 10) or cleanArm

	return { armVal, armTier, usedFallback }
end

function h.armourdisp(arm)
	if type(arm) ~= 'table' or arm[1] == nil then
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

function h.invdraindataarg(invTier, invSlot, slot)
	local tierNum = tonumber(invTier)
	if not h.isPositiveNum(tierNum) then
		return nil
	end
	local drainSlot = h.resolveInvSlot(invSlot, slot)
	local mod = getChargeDrainModule()
	local base = mod.get_base(tierNum, drainSlot)
	local inlineText, detailText = mod.get_tooltip(tierNum, drainSlot)
	return {
		base = base,
		inline = infobox.isDefined(inlineText) and tostring(inlineText) or nil,
		detail = infobox.isDefined(detailText) and tostring(detailText) or nil,
	}
end

function h.normdegradearg(deg)
	local charges = h.parseTierInput(deg)
	if charges ~= nil then
		return charges
	end
	return yesno(deg, false) and 'Yes' or nil
end

function h.degrademodearg(deg, invData)
	local hasDeg = infobox.isDefined(deg)
	local hasInv = type(invData) == 'table' and infobox.isDefined(invData.base)
	if hasDeg and hasInv then
		return 'both'
	elseif hasInv then
		return 'invention'
	elseif hasDeg then
		return 'normal'
	end
	return nil
end

function h.degradedisp(mode, deg, invData)
	if mode == 'invention' and type(invData) == 'table' then
		return mw.ustring.format('%s/s %s', tostring(invData.base), tostring(invData.inline or ''))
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

function h.invtierarg(mode, invTier, baseTier)
	if mode ~= 'invention' then
		return nil
	end
	local explicit = h.parseTierInput(invTier)
	if explicit ~= nil then
		return explicit
	end
	local fallbackTier = tonumber(baseTier)
	return h.isPositiveNum(fallbackTier) and fallbackTier or nil
end

function h.recolourarg(flag)
	return tostring(infobox.isDefined(flag) and yesno(flag, false))
end

function h.intbonusarg(...)
	for _, val in ipairs { ... } do
		if infobox.isDefined(val) and paramtest.has_content(val) then
			local s = mw.text.trim(tostring(val))
			if not s:match('%d%.%d') and not s:match('%.0$') then
				return 'true'
			end
		end
	end
	return nil
end

function h.armourdamagearg(overrideTier, tier, bonusVal, slot, kind)
	local kindObj = type(kind) == 'table' and kind or nil
	if kindObj and (kindObj.name == 'tank armour' or kindObj.weapon or kindObj.shield or kindObj.defender) then
		return nil
	end
	if not infobox.isDefined(bonusVal) then
		return nil
	end

	local cleanBonus = h.parseTierInput(bonusVal)
	local slotName = h.entryName(slot)
	local ratio = slotName and c.armour_ratios[slotName] or nil
	local hasRatio = ratio and h.isPositiveNum(ratio.damagebonus)

	local explicitBonusTier = h.parseTierInput(overrideTier)
	local inferredBonusTier = (hasRatio and h.isPositiveNum(cleanBonus)) and h.findNearestArmourDamageTier(cleanBonus, ratio.damagebonus) or nil
	local usedFallback = not h.isPositiveNum(explicitBonusTier) and not h.isPositiveNum(inferredBonusTier)

	local fallbackBonusTier = nil
	if usedFallback then
		local baseTier = tonumber(tier)
		if h.isPositiveNum(baseTier) and kindObj and (kindObj.name == 'power armour' or kindObj.name == 'hybrid armour') then
			fallbackBonusTier = baseTier
		end
	end

	local bonusTier = (h.isPositiveNum(explicitBonusTier) and explicitBonusTier)
		or (h.isPositiveNum(inferredBonusTier) and inferredBonusTier)
		or (h.isPositiveNum(fallbackBonusTier) and fallbackBonusTier)
		or nil

	local bonusRating = (h.isPositiveNum(bonusTier) and hasRatio) and h.scaledFlooredDamaged(bonusTier, ratio.damagebonus) or cleanBonus
	return { bonusRating, bonusTier, usedFallback }
end

function h.stylebonusesarg(bonusEntry)
	if type(bonusEntry) ~= 'table' or bonusEntry[1] == nil then
		return '0.0'
	end
	return h.fmt1(bonusEntry[1]) or '0.0'
end

function h.bucketNum(val, allowZero)
	if not infobox.isDefined(val) then
		return nil
	end
	local target = type(val) == 'table' and val[1] or val
	if not infobox.isDefined(target) then
		return nil
	end
	if type(target) == 'number' then
		return (target == 0 and not allowZero) and nil or target
	end
	if type(target) ~= 'string' then
		return nil
	end
	local s = mw.text.trim(target)
	if s == '' or s == '-' or s:lower() == 'table' then
		return nil
	end
	local num = tonumber((s:gsub(',', '')))
	if not num or (num == 0 and not allowZero) then
		return nil
	end
	return num
end

local function parseOptionalNum(val)
	if not h.hasNonBlankValue(val) then
		return nil
	end
	if type(val) == 'number' then
		return val
	end
	if type(val) ~= 'string' and type(val) ~= 'boolean' then
		return nil
	end
	local cleaned = mw.text.trim(tostring(val)):gsub(',', '')
	if cleaned == '' then
		return nil
	end
	return tonumber(cleaned)
end

function h.accuracybonusarg(overrideVal, accStyle, slot, isWeapon, armourClass, armour)
	local explicitOverride = parseOptionalNum(overrideVal)
	if explicitOverride ~= nil then
		return explicitOverride
	end
	if isWeapon == true or type(armourClass) ~= 'table' or type(armour) ~= 'table' then
		return 0
	end
	local className = armourClass.name
	local armNum = tonumber(armour[1])
	if className == 'hybrid' or className == accStyle or armNum == nil then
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
	return -penalty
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
	local kindObj = type(kind) == 'table' and kind or nil
	local slotName, kindName = h.entryName(slot), h.entryName(kindObj)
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
		if kindObj and kindObj.shield then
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
	return (num ~= nil and num > 0) and num or nil
end

function h.cleanJsonScalar(val, allowZero)
	if not infobox.isDefined(val) then
		return nil
	end
	local t = type(val)
	if t == 'table' then
		return h.lowerName(val)
	end
	if t == 'number' then
		return (val == 0 and not allowZero) and nil or val
	end
	if t ~= 'string' then
		return nil
	end
	local s = mw.text.trim(val)
	local low = s:lower()
	if s == '' or h.isNoneWord(low) or s == '-' or low == 'table' then
		return nil
	end
	if not allowZero and (s == '0' or s == '0.0' or s == '0%') then
		return nil
	end
	s = s:gsub('%[%[[^|%]]+%|([^%]]+)%]%]', '%1')
		:gsub('%[%[([^%]]+)%]%]', '%1')
		:gsub(infobox.splitpoint, ', ')
		:gsub('%s+', ' ')
	s = mw.text.trim(s)
	return s ~= '' and s or nil
end

function h.bucketjsonarg(class, slot, style, kind, damage, accuracy, attackRange,
						 armour, life, speed, prayer, strength, ranged, magic, necromancy,
						 tier, tierDamage, tierAccuracy, tierArmour, tierArmourDamage,
						 charges, invTier, abilDmg, requirements,
						 meleeAcc, rangedAcc, magicAcc, necroAcc)
	local payload = {
		class = class,
		slot = slot,
		type = kind,
		damage = damage,
		accuracy = accuracy,
		style = style,
		attack_range = attackRange,
		armour = armour,
		lp = life,
		speed = speed,
		prayer = prayer,
		strength = strength,
		ranged = ranged,
		magic = magic,
		necromancy = necromancy,
		meleeaccuracy = meleeAcc,
		rangedaccuracy = rangedAcc,
		magicaccuracy = magicAcc,
		necromancyaccuracy = necroAcc,
		tier = tier,
		tier_damage = tierDamage,
		tier_accuracy = tierAccuracy,
		tier_armour = tierArmour,
		tier_armour_damage = tierArmourDamage,
		charges = charges,
		invention = invTier,
		ability_damage = abilDmg,
		requirements = h.cleanJsonScalar(requirements, false),
	}

	for key, val in pairs(payload) do
		if not infobox.isDefined(val) then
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
	if not infobox.isDefined(val) then
		return nil
	end
	if type(val) == 'table' then
		return h.getVerifiedTier(val)
	end
	local num = tonumber(val)
	return h.isPositiveNum(num) and num or nil
end

function h.verifyStatTiers(args, verCtx)
	local cats = {}
	if h.entryName(verCtx.kind) == 'prevents attack' then
		return cats
	end

	local idx, hasSwitch = verCtx.idx or 1, verCtx.hasSwitch == true

	local baseTier = tonumber(h.getVersionArg(args, 'tier', idx, hasSwitch))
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
	}
	for _, style in ipairs { 'strength', 'ranged', 'magic', 'necromancy' } do
		table.insert(candidates, h.getVerifiedTier(h.getVersionArg(args, style, idx, hasSwitch)))
	end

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
	local rawBoxArgs = ibox.args or {}
	local cleanArgs = args or {}
	local cargs = catargs or {}

	local rawVer = tonumber(ibox.versions) or 0
	local versions = math.max(1, rawVer)
	local hasSwitch = rawVer > 0

	local function pushCat(entry)
		if not infobox.isDefined(entry) then
			return
		end
		if type(entry) ~= 'table' then
			table.insert(cats, entry)
			return
		end
		for _, item in ipairs(entry) do
			if infobox.isDefined(item) then
				table.insert(cats, item)
			end
		end
	end

	if cargs.slot and not cargs.slot.all_defined then
		pushCat('Missing slot information')
	end
	if cargs.norm_degrade and cargs.norm_degrade.one_defined then
		pushCat('Degrading equipment')
	end
	if cargs.weapon_range and not cargs.weapon_range.all_defined then
		pushCat('Missing attack range')
	end
	if cargs.has_integer_bonus and cargs.has_integer_bonus.one_defined then
		pushCat('Integer equipment bonus')
	end

	local invalidAttrCats = {}
	local function recordInvalidAttr(rawVal, parsedVal, catName)
		if h.hasNonBlankValue(rawVal) and parsedVal == nil then
			table.insert(invalidAttrCats, catName)
		end
	end

	for i = 1, versions do
		local suffix = hasSwitch and tostring(i) or ''
		local rawSlotInput = rawBoxArgs['slot' .. suffix] or rawBoxArgs.slot
		local rawClassInput = rawBoxArgs['class' .. suffix] or rawBoxArgs.class
		local rawTypeInput = rawBoxArgs['type' .. suffix] or rawBoxArgs.type
		local rawStyleInput = rawBoxArgs['style' .. suffix] or rawBoxArgs.style

		local slotVal = h.getVersionArg(cleanArgs, 'slot', i, hasSwitch)
		local slotObj = type(slotVal) == 'table' and slotVal or nil
		local slotName = h.entryName(slotObj)

		local classVal = h.getVersionArg(cleanArgs, 'class', i, hasSwitch)
		local classObj = type(classVal) == 'table' and classVal or nil

		local kind = h.getVersionArg(cleanArgs, 'type', i, hasSwitch)
		local kindObj = type(kind) == 'table' and kind or nil

		local styleVal = h.getVersionArg(cleanArgs, 'style', i, hasSwitch)
		local styleObj = type(styleVal) == 'table' and styleVal or nil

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
				pushCat(slotObj.cat)
			end
		else
			pushCat(slotObj.cat)
		end

		if weapon then
			if not (styleObj and h.entryName(styleObj)) then
				pushCat('Missing weapon style')
			end
			if not (classObj and classObj.name and classObj.name ~= 'none') then
				pushCat('Missing weapon class')
			end
			if not kindObj then
				pushCat('Missing weapon type')
				if styleObj and infobox.isDefined(styleObj.cat) then
					pushCat(styleObj.cat)
				end
			end
			if classObj and infobox.isDefined(classObj.weapon_cat) then
				pushCat(classObj.weapon_cat)
			end
		elseif slotName ~= 'ammo' and classObj and infobox.isDefined(classObj.armour_cat) then
			pushCat(classObj.armour_cat)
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
		if infobox.isDefined(catName) and not seen[catName] then
			seen[catName] = true
			table.insert(rendered, string.format('[[Category:%s]]', catName))
		end
	end
	return table.concat(rendered, '')
end

local function renderGeneralPanel(ret, addPanel, ctx)
	local degradeMode = ret:param('degrade_mode', 'r')
	local hasDegrade = infobox.isDefined(degradeMode)
	local cols = hasDegrade and 2 or 3
	local reqHeaderRow = { { tag = 'th', content = 'Wearing requirements', colspan = cols } }
	local reqValueRow = { { tag = 'argd', content = 'requirements', colspan = cols } }

	addPanel('infobox-bonuses-panel-general')
	if hasDegrade then
		reqHeaderRow[2] = { tag = 'argh', content = 'degrade_header' }
		reqValueRow[2] = { tag = 'argd', content = 'degrade_disp' }
		if degradeMode == 'invention' then
			local invData = ret:param('inv_drain_data', 'r')
			if type(invData) == 'table' and infobox.isDefined(invData.detail) then
				ret:append(invData.detail)
			end
		end
	end

	ret:addRow(reqHeaderRow):addRow(reqValueRow)
		:addRow { { tag = 'th', content = 'Type', colspan = 3 } }
		:addRow(ctx.kindObj ~= nil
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
end

local function renderImagePanel(ret, addPanel)
	local imageVal = ret:param('image', 'r')
	if not infobox.isDefined(imageVal) or imageVal == 'no' then
		return
	end
	addPanel('infobox-bonuses-panel-image')
	local imgRow = { { tag = 'argd', content = 'image' } }
	if infobox.isDefined(ret:param('altimage', 'r')) then
		imgRow[2] = { tag = 'argd', content = 'altimage', css = { width = '50%' } }
	end
	ret:addRow(imgRow)
end

local function renderOffensivePanel(ret, addPanel, ctx)
	local showOffensive = ctx.styleObj ~= nil
		or ctx.slotName == 'main-hand'
		or ctx.slotName == 'two-handed'
		or (ctx.slotName == 'off-hand' and h.entryName(ctx.kindObj) ~= 'shield')
		or ctx.isAmmoRanged

	if not showOffensive then
		return
	end

	addPanel('infobox-bonuses-panel-offensive')
		:addRow { { tag = 'th', content = 'Offensive attributes', colspan = 3, class = 'offensive-header' } }
		:addRow { { tag = 'th', content = 'Damage' }, { tag = 'argd', content = 'ability_damage_disp', colspan = 2, class = h.naClass(ret, 'ability_damage_disp') } }
		:addRow { { tag = 'th', content = '[[Hit chance#Accuracy|Accuracy]]' }, { tag = 'argd', content = 'accuracy_disp', colspan = 2, class = h.naClass(ret, 'accuracy_disp', 0, true) } }
		:addRow { { tag = 'th', content = '[[Attack types|Style]]' }, { tag = 'argd', content = 'style_link', colspan = 2, class = h.naClass(ret, 'style_link') } }

	if ctx.slotName ~= 'ammo' and (ctx.isWeaponFlag or infobox.isDefined(ret:param('weapon_range', 'r'))) then
		ret:addRow { { tag = 'th', content = '[[Attack range|Range]]' }, { tag = 'argd', content = 'weapon_range', colspan = 2, class = h.naClass(ret, 'weapon_range') } }
	end
end

local function renderStylePanel(ret, addPanel, hideStylePanel)
	if hideStylePanel then
		return
	end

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
		:addRow {
			{ tag = 'th', content = '&nbsp;' },
			{ tag = 'th', content = '[[File:Melee style bonus.png|link=Melee|21x21px]]' },
			{ tag = 'th', content = '[[File:Ranged style bonus.png|link=Ranged|21x21px]]' },
			{ tag = 'th', content = '[[File:Magic style bonus.png|link=Magic|21x21px]]' },
			{ tag = 'th', content = '[[File:Necromancy style bonus.png|link=Necromancy|21x21px]]' },
		}
		:addRow(dmgRow)
		:addRow(accRow)
end

local function renderPrayerAndDefensivePanels(ret, addPanel, isPureWeaponOnly)
	if isPureWeaponOnly and h.isPositiveNum(ret:param('prayer', 'r')) then
		addPanel('infobox-panel-small infobox-bonuses-panel-prayer')
			:addRow {
				{ tag = 'th', content = '[[File:Prayer points.png|21x21px|link=Prayer#Prayer bonus]]&nbsp;[[Prayer#Prayer bonus|Prayer]]' },
				{ tag = 'argd', content = 'prayer', class = h.naClass(ret, 'prayer', 0, true) },
			}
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
		{ name = 'class', func = { name = h.classarg, params = { 'class', 'type' }, flag = { 'd', 'd' } } },
		{ name = 'classimg', func = { name = h.fieldOf, params = { 'class', 'image' }, flag = { 'd', 'r' } } },
		{ name = 'class_link', func = { name = h.fieldOf, params = { 'class', 'link' }, flag = { 'd', 'r' } } },
		{ name = 'class_bucket', func = { name = h.classbucketarg, params = { 'class' }, flag = 'd' } },
		{ name = 'type', func = { name = h.typearg, params = { 'type' }, flag = 'd' } },
		{ name = 'type_bucket', func = { name = h.lowerName, params = { 'type' }, flag = 'd' } },
		{ name = 'type_link', func = { name = h.fieldOf, params = { 'type', 'link' }, flag = { 'd', 'r' } } },
		{ name = 'charged_thrown', func = { name = h.chargedthrownarg, params = { 'chargedThrown' }, flag = 'p' } },
		{ name = 'style', func = { name = h.stylearg, params = { 'style', 'type' }, flag = { 'd', 'd' } } },
		{ name = 'style_link', func = { name = h.fieldOf, params = { 'style', 'link' }, flag = { 'd', 'r' } } },
		{ name = 'style_bucket', func = { name = h.bucketstylearg, params = { 'style' }, flag = 'd' } },
		{ name = 'is_weapon', func = { name = h.isweaponarg, params = { 'type', 'style', 'slot' }, flag = { 'd', 'd', 'd' } } },
		{ name = 'tier', func = h.tierarg },
		{ name = 'damage', func = { name = h.fnumbers2, params = { 'damage' }, flag = 'p' } },
		{ name = 'weapon_speed_ticks', func = { name = h.speedrawarg, params = { 'is_weapon', 'speed', 'aspeed' }, flag = { 'd', 'p', 'p' } } },
		{ name = 'ability_damage_data', func = { name = h.abilitydamagearg, params = { 'damageTier', 'tier', 'damage', 'weapon_speed_ticks', 'slot', 'type', 'style', 'charged_thrown' }, flag = 'd' } },
		{ name = 'ability_damage_disp', func = { name = h.abilitydamagedisp, params = { 'ability_damage_data' }, flag = 'd' } },
		{ name = 'ability_damage_bucket', func = { name = h.bucketNum, params = { 'ability_damage_data' }, flag = 'd' } },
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
		{ name = 'inv_drain_data', func = { name = h.invdraindataarg, params = { 'invtier', 'invslot', 'slot' }, flag = 'd' } },
		{ name = 'norm_degrade', func = { name = h.normdegradearg, params = { 'degrades' }, flag = 'p' } },
		{ name = 'degrade_mode', func = { name = h.degrademodearg, params = { 'norm_degrade', 'inv_drain_data' }, flag = 'd' } },
		{ name = 'degrade_disp', func = { name = h.degradedisp, params = { 'degrade_mode', 'norm_degrade', 'inv_drain_data' }, flag = 'd' } },
		{ name = 'degrade_header', func = { name = h.degradeheader, params = { 'degrade_mode' }, flag = 'd' } },
		{ name = 'invtier', func = { name = h.invtierarg, params = { 'degrade_mode', 'invtier', 'tier' }, flag = 'd', 'p', 'd' } },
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
		{ name = 'armour_bonus_tier', func = { name = h.armourdamagetieractual, params = { 'strength', 'ranged', 'magic', 'necromancy' }, flag = 'd' } },
	}

	for _, mode in ipairs { 'pvm', 'pvp' } do
		ret:defineParams {
			{ name = mode .. '_reduction_val', func = { name = h.reductionarg, params = { 'reductionlevel', mode .. 'Reduction', 'type', 'slot', mode }, flag = { 'd', 'p', 'd', 'd', 'r' } } },
			{ name = mode .. '_reduction_disp', func = { name = h.reductionstrarg, params = { mode .. '_reduction_val' }, flag = 'd' } },
		}
	end

	for _, entry in ipairs {
		{ 'tier_bucket', h.bucketTier, 'tier' },
		{ 'damage_tier_bucket', h.bucketTier, 'damage_tier' },
		{ 'accuracy_tier_bucket', h.bucketTier, 'accuracy_tier' },
		{ 'armour_tier_bucket', h.bucketTier, 'armour_tier' },
		{ 'armour_bonus_tier_bucket', h.bucketTier, 'armour_bonus_tier' },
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
					'class_bucket', 'slot_bucket', 'style_bucket', 'type_bucket', 'damage_bucket', 'accuracy_bucket', 'weapon_range',
					'armour_bucket', 'life_bucket', 'weapon_speed_ticks', 'prayer_bucket',
					'strength_bucket', 'ranged_bucket', 'magic_bucket', 'necromancy_bucket',
					'tier_bucket', 'damage_tier_bucket', 'accuracy_tier_bucket', 'armour_tier_bucket', 'armour_bonus_tier_bucket',
					'charges', 'invtier', 'ability_damage_bucket', 'requirements',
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
		damage_tier_bucket = 'damage_tier',
		accuracy_tier_bucket = 'accuracy_tier',
		armour_tier_bucket = 'armour_tier',
		armour_bonus_tier_bucket = 'armour_bonus_tier',
		charges = 'degradation_charges',
		invtier = 'invention_tier',
		ability_damage_bucket = 'ability_damage',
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

	local kindVal = ret:param('type', 'r')
	local kindObj = type(kindVal) == 'table' and kindVal or nil
	local styleVal = ret:param('style', 'r')
	local styleObj = type(styleVal) == 'table' and styleVal or nil
	local slotName = h.entryName(ret:param('slot', 'r'))
	local isWeaponFlag = ret:param('is_weapon', 'r') == true
	local isAmmoRanged = slotName == 'ammo'
		and ((kindObj and kindObj.ranged_item == true) or (styleObj and styleObj.ranged_item == true))
	local isDefender = kindObj ~= nil and kindObj.defender == true
	local isShieldOrArmour = kindObj ~= nil and (kindObj.shield or kindObj.armour)
	local isPureWeaponOnly = (isWeaponFlag or isAmmoRanged) and not isDefender and not isShieldOrArmour

	local ctx = {
		kindObj = kindObj,
		styleObj = styleObj,
		slotName = slotName,
		isWeaponFlag = isWeaponFlag,
		isAmmoRanged = isAmmoRanged,
		isPureWeaponOnly = isPureWeaponOnly,
		hideStylePanel = isPureWeaponOnly or isDefender,
	}

	renderGeneralPanel(ret, addPanel, ctx)
	renderImagePanel(ret, addPanel)
	renderOffensivePanel(ret, addPanel, ctx)
	renderStylePanel(ret, addPanel, ctx.hideStylePanel)
	renderPrayerAndDefensivePanels(ret, addPanel, ctx.isPureWeaponOnly)

	ret.rtable = originalTable
	ret.rtable:tag('tr'):tag('td'):addClass('cioCompareLinkCell cioCompareLinkCellEmpty')

	ret:finish()
	if onmain() then
		ret:wikitext(h.addcategories(ret, ret:param('all'), ret:categoryData()))
	end

	return ret:tostring()
end

return p