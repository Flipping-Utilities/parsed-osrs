--[=[
-- Implements [[Template:Infobox Bonuses]]
--]=]

local p = {}

-- avoid more than 60 upvalues
local func = {}

local infobox = require('Module:Infobox')
local onmain = require('Module:Mainonly').on_main
local paramtest = require('Module:Paramtest')
local yesno = require('Module:Yesno')
local skillpic = require('Module:Skill clickpic')._main
local commas = require('Module:Addcommas')._add
local chargedrain = nil
local function getChargeDrainModule()
	if chargedrain == nil then
		chargedrain = require('Module:Augmented degrade')
	end
	return chargedrain
end
local attack_speed_bar = require('Module:Attack speed bar').weapon

-- Categories for slots
-- Images used for slot display
local slot_cats = {
	['head'] = { name = 'head', cat = 'Head slot items', image = '[[File:Head slot.png|link=Head slot|Head slot]]' },
	['neck'] = { name = 'neck', cat = 'Neck slot items', image = '[[File:Neck slot.png|link=Neck slot|Neck slot]]' },
	['back'] = { name = 'back', cat = 'Back slot items', image = '[[File:Back slot.png|link=Back slot|Back slot]]' },
	['torso'] = { name = 'torso', cat = 'Torso slot items', image = '[[File:Torso slot.png|link=Torso slot|Torso slot]]' },
	['legs'] = { name = 'legs', cat = 'Legs slot items', image = '[[File:Legs slot.png|link=Legs slot|Legs slot]]' },
	['hands'] = { name = 'hands', cat = 'Hand slot items', image = '[[File:Gloves slot.png|link=Hands slot|Hands slot]]' },
	['feet'] = { name = 'feet', cat = 'Feet slot items', image = '[[File:Feet slot.png|link=Feet slot|Feet slot]]' },
	['ammo'] = { name = 'ammo', cat = 'Ammunition slot items', image = '[[File:Ammo slot.png|link=Ammunition slot|Ammunition slot]]' },
	['ring'] = { name = 'ring', cat = 'Rings', image = '[[File:Ring slot.png|link=Ring slot|Ring slot]]' },
	['aura'] = { name = 'aura', cat = 'Auras', image = '[[File:Aura slot (historical).png|link=Aura slot|Aura slot]]' },
	['pocket'] = { name = 'pocket', cat = 'Pocket slot items', image = '[[File:Pocket slot.png|link=Pocket slot|Pocket slot]]' },
	['sigil'] = { name = 'sigil', cat = 'Sigil slot items', image = '[[File:Sigil slot.png|link=Sigil slot|Sigil slot]]' },
	['main-hand'] = { name = 'main-hand', cat = 'Main hand slot items', image = '[[File:Main hand slot.png|link=Main hand slot|Main hand slot]]' },
	['off-hand'] = { name = 'off-hand', cat = 'Off-hand slot items', image = '[[File:Off-hand slot.png|link=Off-hand slot|Off-hand slot]]' },
	['two-handed'] = { name = 'two-handed', cat = 'Two-handed slot items', image = '[[File:2h slot.png|link=Two-handed|Two-handed]]' },
}

-- Accepted slot names
local accepted_slot_args = {
	['head'] = slot_cats['head'],
	['neck'] = slot_cats['neck'],
	['back'] = slot_cats['back'],
	['cape'] = slot_cats['back'],
	['torso'] = slot_cats['torso'],
	['body'] = slot_cats['torso'],
	['legs'] = slot_cats['legs'],
	['hands'] = slot_cats['hands'],
	['feet'] = slot_cats['feet'],
	['ammo'] = slot_cats['ammo'],
	['ring'] = slot_cats['ring'],
	['aura'] = slot_cats['aura'],
	['pocket'] = slot_cats['pocket'],
	['sigil'] = slot_cats['sigil'],
	['main'] = slot_cats['main-hand'],
	['main hand'] = slot_cats['main-hand'],
	['main-hand'] = slot_cats['main-hand'],
	['mainhand'] = slot_cats['main-hand'],
	['weapon'] = slot_cats['main-hand'],
	['2h'] = slot_cats['two-handed'],
	['two-hand'] = slot_cats['two-handed'],
	['two-handed'] = slot_cats['two-handed'],
	['off-hand'] = slot_cats['off-hand'],
	['offhand'] = slot_cats['off-hand'],
	['shield'] = slot_cats['off-hand'],
	['off-hand weapon'] = slot_cats['off-hand'],
	['offhand weapon'] = slot_cats['off-hand'],
	['ohw'] = slot_cats['off-hand'],
}

-- 'invention slots'
local inv_slots = {
	['main hand weapon'] = 'mh',
	['2h weapon'] = '2h',
	['off-hand'] = 'oh',
	['off-hand weapon'] = 'oh',
	['shield'] = 'shield',
	['torso'] = 'body',
	['legs'] = 'legs',
	['tool'] = 'tool',
	['t'] = 'tool',
}

-- Classes with images
-- combatv2_equipment_types
local class_cats = {
	none = { name = 'none', link = 'None', image = '' },

	melee = { name = 'melee', link = 'Melee', image = '[[File:Melee style bonus.png|x24px|link=Melee]]' },
	ranged = { name = 'ranged', link = 'Ranged', image = '[[File:Ranged style bonus.png|x24px|link=Ranged]]' },
	magic = { name = 'magic', link = 'Magic', image = '[[File:Magic style bonus.png|x24px|link=Magic]]' },
	necromancy = { name = 'necromancy', link = 'Necromancy', image = '[[File:Necromancy style bonus.png|x24px|link=Necromancy]]' },

	-- hybrid/all must be armour
	-- combatv2_generic_item ~= 0
	hybrid = { name = 'hybrid', link = 'Hybrid', image = '[[File:CombatSwords.png|x24px|link=Armour#Hybrid]]', cat = { 'Hybrid armour' } },
	-- combatv2_generic_item ~= 0 and combatv2_genericdefence > 0
	all = { name = 'all', link = 'All', image = '[[File:CombatSwords.png|x24px|link=Armour#All]]', cat = { 'Hybrid armour' } },
}

-- Accepted class names
local accepted_class_args = {
	melee = class_cats.melee,
	ranged = class_cats.ranged,
	ranging = class_cats.ranged,
	range = class_cats.ranged,
	magic = class_cats.magic,
	mage = class_cats.magic,
	necro = class_cats.necromancy,
	necromancy = class_cats.necromancy,
	all = class_cats.all,
	hybrid = class_cats.hybrid,
	none = class_cats.none,
	['n/a'] = class_cats.none,
}

local attack_types = {
	['stabbing'] = { name = 'stabbing', melee_item = true, link = 'Stabbing' },
	['slashing'] = { name = 'slashing', melee_item = true, link = 'Slashing' },
	['crushing'] = { name = 'crushing', melee_item = true, link = 'Crushing' },
	['magic'] = { name = 'magic', magic_item = true, link = 'Magic' },
	['arrow'] = { name = 'arrow', ranged_item = true, link = 'Arrow' },
	['bolt'] = { name = 'bolt', ranged_item = true, link = 'Bolt' },
	['thrown'] = { name = 'stabbing', ranged_item = true, link = 'Thrown' },
	['necromancy'] = { name = 'stabbing', necromancy_item = true, link = 'Necromancy' },
	['prevents attack'] = { name = 'prevents attack', link = 'Prevents attack' },
}

-- Accepted style names
local accepted_style_args = {
	stab = attack_types['stabbing'],
	stabbing = attack_types['stabbing'],
	slash = attack_types['slashing'],
	slashing = attack_types['slashing'],
	crush = attack_types['crushing'],
	crushing = attack_types['crushing'],
	arrow = attack_types['arrow'],
	arrows = attack_types['arrow'],
	bolt = attack_types['bolt'],
	bolts = attack_types['bolt'],
	thrown = attack_types['thrown'],
	throwing = attack_types['thrown'],
	magic = attack_types['magic'],
	spell = attack_types['magic'],
	spells = attack_types['magic'],
	necromancy = attack_types['necromancy'],
	necro = attack_types['necromancy'],
	['prevents attack'] = attack_types['prevents attack'],
}

-- Categories for weapons
-- combatv2_weapon_* prefix
local weapon_types = {
	['dagger'] = { name = 'dagger', melee_item = true, weapon = true, link = '[[Daggers|Dagger]]', attack_type = attack_types['stabbing'], cat = { 'Daggers', 'Stab weapons' } },
	['shortsword'] = { name = 'shortsword', melee_item = true, weapon = true, link = '[[Shortswords|Shortsword]]', attack_type = attack_types['stabbing'], cat = { 'Shortswords', 'Stab weapons' } },
	['longsword'] = { name = 'longsword', melee_item = true, weapon = true, link = '[[Longswords|Longsword]]', attack_type = attack_types['slashing'], cat = { 'Longswords', 'Slash weapons' } },
	['scimitar'] = { name = 'scimitar', melee_item = true, weapon = true, link = '[[Scimitars|Scimitar]]', attack_type = attack_types['slashing'], cat = { 'Scimitars', 'Slash weapons' } },
	['mace'] = { name = 'mace', melee_item = true, weapon = true, link = '[[Maces|Mace]]', attack_type = attack_types['crushing'], cat = { 'Maces', 'Crush weapons' } },
	['warhammer'] = { name = 'warhammer', melee_item = true, weapon = true, link = '[[Warhammers|Warhammer]]', attack_type = attack_types['crushing'], cat = { 'Warhammers', 'Crush weapons' } },
	['hatchet'] = { name = 'hatchet', melee_item = true, weapon = true, link = '[[Hatchets|hatchet]]', attack_type = attack_types['slashing'], cat = { 'Hatchets', 'Slash weapons' } },
	['pickaxe'] = { name = 'pickaxe', melee_item = true, weapon = true, link = '', attack_type = attack_types['crushing'], cat = { 'Pickaxes', 'Crush weapons' } },
	['battleaxe'] = { name = 'battleaxe', melee_item = true, weapon = true, link = '[[Battleaxes|Battleaxe]]', attack_type = attack_types['slashing'], cat = { 'Battleaxes', 'Slash weapons' } },
	['2hsword'] = { name = '2hsword', melee_item = true, weapon = true, link = '[[Two-handed swords|2h sword]]', attack_type = attack_types['slashing'], cat = { 'Two-handed swords', 'Slash weapons' } },
	['spear'] = { name = 'spear', melee_item = true, weapon = true, link = '[[Spears|Spear]]', attack_type = attack_types['stabbing'], cat = { 'Spears', 'Stab weapons' } },
	['halberd'] = { name = 'halberd', melee_item = true, weapon = true, link = '[[Halberds|Halberd]]', attack_type = attack_types['slashing'], cat = { 'Halberds', 'Slash weapons' } },
	['maul'] = { name = 'maul', melee_item = true, weapon = true, link = '[[Mauls|Maul]]', attack_type = attack_types['crushing'], cat = { 'Crush weapons', 'Mauls' } },
	['claw'] = { name = 'claw', melee_item = true, weapon = true, link = '[[Claws|Claw]]', attack_type = attack_types['slashing'], cat = { 'Claw weapons', 'Slash weapons' } },
	['whip'] = { name = 'whip', melee_item = true, weapon = true, link = '[[Whips|Whip]]', attack_type = attack_types['slashing'], cat = { 'Slash weapons' } },
	['staff'] = { name = 'staff', magic_item = true, weapon = true, link = '[[Staff (weapon type)|Staff]]', attack_type = attack_types['magic'], cat = { 'Staves' } },
	['wand'] = { name = 'wand', magic_item = true, weapon = true, link = '[[Wand|Wand]]', attack_type = attack_types['magic'], cat = { 'Wands' } },
	['bow'] = { name = 'bow', ranged_item = true, weapon = true, link = '[[Bows|Bow]]', attack_type = attack_types['arrow'], cat = { 'Bows' } },
	['chargebow'] = { name = 'chargebow', ranged_item = true, weapon = true, link = '[[Chargebow (bow type)|Chargebow]]', attack_type = attack_types['arrow'], cat = { 'Chargebows' } },
	['xbow'] = { name = 'xbow', ranged_item = true, weapon = true, link = '[[Crossbows|Crossbow]]', attack_type = attack_types['bolt'], cat = { 'One-handed crossbows' } },
	['2hxbow'] = { name = '2hxbow', ranged_item = true, weapon = true, link = '[[Two-handed crossbows|2h crossbow]]', attack_type = attack_types['bolt'], cat = { 'Two-handed crossbows' } },
	['throwndart'] = { name = 'throwndart', ranged_item = true, weapon = true, link = '[[Darts|Dart]]', attack_type = attack_types['thrown'], cat = { 'Darts', 'Thrown weapons' } },
	['thrownknife'] = { name = 'thrownknife', ranged_item = true, weapon = true, link = '[[Throwing knives|Throwing knife]]', attack_type = attack_types['thrown'], cat = { 'Throwing knives', 'Thrown weapons' } },
	['thrownaxe'] = { name = 'thrownaxe', ranged_item = true, weapon = true, link = '[[Throwing axes|Throwing axe]]', attack_type = attack_types['thrown'], cat = { 'Throwing axes', 'Thrown weapons' } },
	['javelin'] = { name = 'javelin', ranged_item = true, weapon = true, link = '[[Javelins|Javelin]]', attack_type = attack_types['thrown'], cat = { 'Javelins', 'Thrown weapons' } },
	['grenade'] = { name = 'grenade', ranged_item = true, weapon = true, link = nil, attack_type = attack_types['thrown'], cat = { 'Thrown weapons' } },
	['magic offhand'] = { name = 'magic offhand', magic_item = true, weapon = true, link = '', attack_type = attack_types['magic'], cat = { 'Magic off-hand weapons' } },
	['blowpipe'] = { name = 'blowpipe', ranged_item = true, weapon = true, link = nil, attack_type = attack_types['thrown'], cat = { 'Thrown weapons' } },
	-- combatv2_weapon_armguard
	['siphon'] = { name = 'siphon', necromancy_item = true, weapon = true, link = '[[Siphon|Siphon]]', attack_type = attack_types['necromancy'], cat = { 'Siphons' } },
	-- combatv2_weapon_lantern
	['conduit'] = { name = 'conduit', necromancy_item = true, weapon = true, link = '[[Conduit|Conduit]]', attack_type = attack_types['necromancy'], cat = { 'Conduits' } },
}

-- combatv2_item_prevents_you_attacking = 1
local weapon_prevents_attack = { link = 'Prevents attack', weapon = true, attack_type = attack_types['prevents attack'], cat = { 'Items which prevent attack' } }

-- Defender, Repriser, Rebounder
local defender_subtypes = {
	-- config: combatv2_item_is_defender = 1, combatv2_melee_weapon = 1
	-- weapon_category = combatv2_weapon_shortsword
	['defender'] = { name = 'defender', melee_item = true, weapon = true, defender = true, link = '[[Defenders|Defender]]', attack_type = attack_types['stabbing'], cat = { 'Defenders' } },
	-- config: combatv2_item_is_defender = 1, combatv2_ranged_weapon = 1
	-- weapon_category = combatv2_weapon_xbow
	['repriser'] = { name = 'repriser', ranged_item = true, weapon = true, defender = true, link = '[[Reprisers|Reprisers]]', attack_type = attack_types['bolt'], cat = { 'Defenders' } },
	-- config: combatv2_item_is_defender = 1, combatv2_magic_weapon = 1
	-- weapon_category = combatv2_weapon_magic_offhand
	['rebounder'] = { name = 'rebounder', magic_item = true, weapon = true, defender = true, link = '[[Rebounders|Rebounder]]', attack_type = attack_types['magic'], cat = { 'Defenders' } },
}

local bow_subtypes = {
	-- weapon_category = combatv2_weapon_bow and combatv2_item_is_shield = 1
	['shieldbow'] = { name = 'shieldbow', ranged_item = true, weapon = true, shield = true, link = '[[Shieldbow (bow type)|Shieldbow]]', attack_type = attack_types['arrow'], cat = { 'Shieldbows' } },
	-- weapon_category = combatv2_weapon_bow and attackrange = 7
	['shortbow'] = { name = 'shortbow', ranged_item = true, weapon = true, link = '[[Longbow (bow type)|Longbow]]', attack_type = attack_types['arrow'], cat = { 'Longbows' } },
	-- weapon_category = combatv2_weapon_bow and attackrange = 9
	['longbow'] = { name = 'longbow', ranged_item = true, weapon = true, link = '[[Shortbow (bow type)|Shortbow]]', attack_type = attack_types['arrow'], cat = { 'Shortbows' } },
}

local damage_reductions = { -- type -> slot -> pvm, pvp multipliers
	tank = {
		head = { pvm = 0.02, pvp = 0.0375 },
		torso = { pvm = 0.02, pvp = 0.06 },
		legs = { pvm = 0.02, pvp = 0.0525 },
		hands = { pvm = 0.02, pvp = 0 },
		feet = { pvm = 0.02, pvp = 0 },
	},
	pvp = {
		head = { pvm = 0, pvp = 0.0375 },
		torso = { pvm = 0, pvp = 0.06 },
		legs = { pvm = 0, pvp = 0.0525 },
		hands = { pvm = 0, pvp = 0 },
		feet = { pvm = 0, pvp = 0 },
	},
	other = { --power, hybrid, all
		head = { pvm = 0, pvp = 0.01875 },
		torso = { pvm = 0, pvp = 0.03 },
		legs = { pvm = 0, pvp = 0.02625 },
		hands = { pvm = 0, pvp = 0 },
		feet = { pvm = 0, pvp = 0 },
	},
	shield = {
		--because hybrid shields are a thing
		-- for consistency to continue allowing reduction.type.slot.pvx
		['off-hand'] = { pvm = 0.1, pvp = 0 },
		['two-handed'] = { pvm = 0.1, pvp = 0 }, --shieldbows pls
	},
}

local armour_subtypes = {
	-- combatv2_equipment_subtypes
	-- only accepts head (0), torso (4), legs (7), hands (9), feet (10)
	['power armour'] = { name = 'power armour', armour = true, link = '[[Armour#Power|Power armour]]', cat = { 'Power armour' } },
	['tank armour'] = { name = 'tank armour', armour = true, link = '[[Armour#Tank|Tank armour]]', cat = { 'Tank armour' } },

	-- combatv2_pvp_tier > 0
	['pvp armour'] = { name = 'pvp armour', armour = true, link = '[[Armour#PvP|PvP armour]]', cat = { 'PvP armour' } },

	-- combatv2_item_is_shield = 1
	['shield'] = { name = 'shield', shield = true, link = '[[Shield|Shield]]', cat = { 'Shields' } },

	-- legacy, exclusively on wiki
	['hybrid armour'] = { name = 'hybrid armour', armour = true, link = '[[Armour#Hybrid|Hybrid armour]]', cat = { 'Hybrid armour' } },
}

-- wearpos = 13 (ammo)
local ammo_item_types = {
	-- ranged_strength > 0
	-- category = ammo_arrow
	['arrow'] = { name = 'arrow', ranged_item = true, arrow = true, ammo = true, link = '[[Arrows|Arrow]]', cat = { 'Arrows' } },
	-- category = ammo_bolt
	['bolt'] = { name = 'bolt', ranged_item = true, bolt = true, ammo = true, link = '[[Bolts|Bolt]]', cat = { 'Bolts' } },
	-- category = ammo_ogrearrow
	['ogre arrow'] = { name = 'ogre arrow', ranged_item = true, arrow = true, ammo = true, link = 'Ogre arrow', cat = { 'Arrows' } },
	-- category = ammo_repeatingbolt
	['bolt rack'] = { name = 'bolt rack', ranged_item = true, bolt = true, ammo = true, link = 'Bolt rack', cat = { 'Bolts' } },
	-- category = ammo_huntingbolt
	['kebbit bolt'] = { name = 'kebbit bolt', ranged_item = true, bolt = true, ammo = true, link = 'Kebbit bolt', cat = { 'Bolts' } },
	-- category = ammo_dragonarrow (deprecated), applied on dragon fire arrows exclusively
	['dragon arrow'] = { name = 'dragon arrow', ranged_item = true, arrow = true, ammo = true, link = 'Dragon arrow', cat = { 'Arrows' } },
	-- category = ammo_arquebus_shot
	['hand cannon shot'] = { name = 'hand cannon shot', ranged_item = true, bolt = true, ammo = true, link = 'Hand cannon shot', cat = { 'Bolts' } },
	-- category = ammo_coralbolt
	['coral bolt'] = { name = 'coral bolt', ranged_item = true, bolt = true, ammo = true, link = 'Coral bolt', cat = { 'Bolts' } },
	-- category = ammo_stake
	['stake'] = { name = 'stake', ranged_item = true, bolt = true, ammo = true, link = 'Stake', cat = { 'Bolts' } },

	-- pvpwild_runepouch_size > 0
	['pouch'] = { name = 'pouch', magic_item = true, pouch = true, ammo = true, link = '[[Rune pouches|Pouch]]', cat = { 'Rune pouches' } },

	-- magic_supplies_air_runes > 0
	['blastbox'] = { name = 'blastbox', magic_item = true, blastbox = true, ammo = true, link = 'Blastbox', cat = {} },

	-- category = necromancy_nexus
	['nexus'] = { name = 'nexus', necromancy_item = true, nexus = true, ammo = true, link = 'Nexus', cat = {} },
}

local accepted_type_args = {
	['dagger'] = weapon_types['dagger'],
	['shortsword'] = weapon_types['shortsword'],
	['longsword'] = weapon_types['longsword'],
	['scimitar'] = weapon_types['scimitar'],
	['mace'] = weapon_types['mace'],
	['warhammer'] = weapon_types['warhammer'],
	['hatchet'] = weapon_types['hatchet'],
	['pickaxe'] = weapon_types['pickaxe'],
	['battleaxe'] = weapon_types['battleaxe'],
	['2hsword'] = weapon_types['2hsword'],
	['2h sword'] = weapon_types['2hsword'],
	['two handed sword'] = weapon_types['2hsword'],
	['spear'] = weapon_types['spear'],
	['halberd'] = weapon_types['halberd'],
	['maul'] = weapon_types['maul'],
	['claw'] = weapon_types['claw'],
	['whip'] = weapon_types['whip'],
	['staff'] = weapon_types['staff'],
	['wand'] = weapon_types['wand'],
	['bow'] = weapon_types['bow'],
	['chargebow'] = weapon_types['chargebow'],
	['xbow'] = weapon_types['xbow'],
	['1h crossbow'] = weapon_types['xbow'],
	['one handed crossbow'] = weapon_types['xbow'],
	['crossbow'] = weapon_types['xbow'],
	['2hxbow'] = weapon_types['2hxbow'],
	['2h crossbow'] = weapon_types['2hxbow'],
	['two handed crossbow'] = weapon_types['2hxbow'],
	['throwndart'] = weapon_types['throwndart'],
	['dart'] = weapon_types['throwndart'],
	['thrownknife'] = weapon_types['thrownknife'],
	['throwing knife'] = weapon_types['thrownknife'],
	['thrownaxe'] = weapon_types['thrownaxe'],
	['throwing axe'] = weapon_types['thrownaxe'],
	['javelin'] = weapon_types['javelin'],
	['grenade'] = weapon_types['grenade'],
	['chinchompa'] = weapon_types['grenade'],
	['magic offhand'] = weapon_types['magic offhand'],
	['blowpipe'] = weapon_types['blowpipe'],
	['siphon'] = weapon_types['siphon'],
	['armguard'] = weapon_types['siphon'],
	['death guard'] = weapon_types['siphon'],
	['conduit'] = weapon_types['conduit'],
	['lantern'] = weapon_types['conduit'],

	['prevents attack'] = weapon_prevents_attack,

	['defender'] = defender_subtypes['defender'],
	['repriser'] = defender_subtypes['repriser'],
	['rebounder'] = defender_subtypes['rebounder'],

	['shieldbow'] = bow_subtypes['shieldbow'],
	['longbow'] = bow_subtypes['longbow'],
	['shortbow'] = bow_subtypes['shortbow'],

	['power'] = armour_subtypes['power armour'],
	['power armour'] = armour_subtypes['power armour'],
	['tank'] = armour_subtypes['tank armour'],
	['tank armour'] = armour_subtypes['tank armour'],
	['pvp'] = armour_subtypes['pvp armour'],
	['pvp armour'] = armour_subtypes['pvp armour'],
	['hybrid'] = armour_subtypes['hybrid armour'],
	['power hybrid'] = armour_subtypes['hybrid armour'],
	['hybrid armour'] = armour_subtypes['hybrid armour'],
	['shield'] = armour_subtypes['shield'],

	['arrow'] = ammo_item_types['arrow'],
	['bolt'] = ammo_item_types['bolt'],
	['ogre arrow'] = ammo_item_types['ogre arrow'],
	['bolt rack'] = ammo_item_types['bolt rack'],
	['kebbit bolt'] = ammo_item_types['kebbit bolt'],
	['dragon arrow'] = ammo_item_types['dragon arrow'],
	['hand cannon shot'] = ammo_item_types['hand cannon shot'],
	['coral bolt'] = ammo_item_types['coral bolt'],
	['stake'] = ammo_item_types['stake'],

	-- not likely to use
	['pouch'] = ammo_item_types['pouch'],
	['blastbox'] = ammo_item_types['blastbox'],
	['nexus'] = ammo_item_types['nexus'],
}

-- combatv2_head_armour_100
-- combatv2_body_armour_100
-- combatv2_legs_armour_100
-- combatv2_gloves_armour_100
-- combatv2_boots_armour_100
-- combatv2_shield_armour_100
-- combatv2_cape_armour_100
-- combatv2_ring_armour_100
local armour_ratios = {
	head = {
		armour = 0.2, --armour multiplier
		lifepoints = 10, --lifepoints multiplier
		damagebonus = 0.25, --damage bonus multiplier (not weapon damage)
	},
	torso = {
		armour = 0.23,
		lifepoints = 15,
		damagebonus = 0.375,
	},
	legs = {
		armour = 0.22,
		lifepoints = 15,
		damagebonus = 0.3125,
	},
	hands = {
		armour = 0.05,
		lifepoints = 5,
		damagebonus = 0.15625,
	},
	feet = {
		armour = 0.05,
		lifepoints = 5,
		damagebonus = 0.15625,
	},
	shield = {
		armour = 0.2,
		lifepoints = 35,
	},
	back = {
		armour = 0.03,
		damagebonus = 0.375,
	},
	neck = {
		damagebonus = 0.575,
	},
	pocket = {
		damagebonus = 0.15625,
	},
	ring = {
		armour = 0.02,
		damagebonus = 0.375,
	},
	ammo = {
		damagebonus = 0.26875,
	},
};

local function fnum(num)
	return string.format('%.1f', num):gsub('%.0', '')
end

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams {
		-- images
		{ name = 'image', func = { name = func.imagearg, params = { 'image' }, flag = 'p' } },
		{ name = 'altimage', func = { name = func.imagearg, params = { 'altimage' }, flag = 'p' } },
		{ name = 'noimgcat', func = { name = func.noimgcatarg, params = { 'noimgcat', 'image' }, flag = 'p' } },

		---
		--- Requirements
		---
		{ name = 'requirements', func = func.requirementsarg },

		---
		--- Slot
		---
		{ name = 'slot', func = { name = func.slotarg, params = { 'slot' }, flag = { 'd' } } },
		{ name = 'slotimg', func = { name = func.slotimgarg, params = { 'slot' }, flag = { 'd' } } },

		---
		--- Type
		---
		{ name = 'class', func = { name = func.classarg, params = { 'class' }, flag = { 'd' } } },
		{ name = 'classimg', func = { name = func.classimgarg, params = { 'class' }, flag = { 'd' } } },
		{ name = 'classstr', func = { name = func.classstrarg, params = { 'class' }, flag = 'd' } },
		{ name = 'class_bucket', func = { name = func.classbucketarg, params = { 'class' }, flag = { 'd' } } },

		{ name = 'type', func = { name = func.typearg, params = { 'type' }, flag = { 'd' } } },
		{ name = 'type_disp', func = { name = func.type_display, params = { 'type' }, flag = { 'd' } } },

		{ name = 'chargedThrown', func = { name = func.chargedthrownarg, params = { 'chargedThrown' }, flag = { 'd' } } },

		{ name = 'style', func = { name = func.stylearg, params = { 'style', 'type' }, flag = 'd' } },
		{ name = 'hasstyle', func = { name = func.hasstylearg, params = { 'style', 'slot', 'type' }, flag = 'd' } },
		{ name = 'style_disp', func = { name = func.styledisp, params = { 'style' }, flag = 'd' } },
		{ name = 'style_bucket', func = { name = func.bucketstylearg, params = { 'style' }, flag = 'd' } },

		{ name = 'isweapon', func = { name = func.isweaponarg, params = { 'type', 'style' }, flag = 'd' } },

		---
		--- Tier
		---
		{ name = 'tier', func = func.tierarg },
		{ name = 'tier_bucket', func = { name = func.buckettierarg, params = { 'tier' }, flag = 'd' } },

		---
		--- Weapon attributes
		--- params: damageTier, accuracyTier, attackrange
		---

		-- Damage
		-- 'Damage' and 'speed' are now hidden values
		-- derived from melee_strength, magic_strength, ranged_strength, necromancy_strength
		{ name = 'damage', func = { name = func.fnumbers2, params = { 'damage' }, flag = 'p' } },
		-- derived from attackrate
		-- current values: 3, 4, 5, 6, 12
		{ name = 'speed', func = { name = func.speedarg, params = { 'isweapon', 'speed' }, flag = { 'd', 'p' } } },
		{ name = 'speed_disp', func = { name = func.speeddisp, params = { 'speed' }, flag = 'd' } },

		{ name = 'damage_tier_arg', func = { name = func.damagetierarg, params = { 'damageTier', 'tier' }, flag = 'd' } },
		{ name = 'ability_damage', func = { name = func.abilitydamagearg, params = { 'damage_tier_arg', 'damage', 'speed', 'slot', 'type', 'style', 'chargedThrown' }, flag = 'd' } },
		{ name = 'ability_damage_disp', func = { name = func.abilitydamagedisp, params = { 'ability_damage' }, flag = 'd' } },
		{ name = 'damage_tier', func = { name = func.damagetieractual, params = { 'ability_damage' }, flag = 'd' } },

		{ name = 'tier_bucket_damage', func = { name = func.buckettierarg, params = { 'damageTier' }, flag = 'd' } },
		{ name = 'damage_bucket', func = { name = func.bucketnumbers, params = { 'damage' }, flag = 'd' } },

		-- Accuracy
		{ name = 'accuracy_tier_arg', func = { name = func.accuracytierarg, params = { 'damageTier', 'tier' }, flag = 'd' } },
		{ name = 'accuracy', func = { name = func.weaponaccuracyarg, params = { 'accuracy_tier_arg', 'accuracy', 'slot', 'type', 'style' }, flag = 'd' } },
		{ name = 'accuracy_disp', func = { name = func.weaponaccuracydisp, params = { 'accuracy' }, flag = 'd' } },
		{ name = 'accuracy_tier', func = { name = func.accuracytieractual, params = { 'accuracy' }, flag = 'd' } },

		{ name = 'tier_bucket_accuracy', func = { name = func.buckettierarg, params = { 'accuracyTier' }, flag = 'd' } },
		{ name = 'accuracy_bucket', func = { name = func.bucketnumbers, params = { 'accuracy' }, flag = 'd' } },

		-- Range
		{ name = 'attackrange', func = { name = func.attackrangearg, params = { 'isweapon', 'attack_range', 'attack range', 'attackrange' }, flag = { 'd', 'p', 'p', 'p' } } },
		{ name = 'attackrangebucket', func = { name = func.attackrangebucketarg, params = { 'attackrange' }, flag = 'd' } },

		---
		--- Armour attributes
		---
		-- Armour rating
		{ name = 'armour_tier_arg', func = { name = func.armourtierarg, params = { 'armourTier', 'tier', 'type' } } },
		{ name = 'armour', func = { name = func.armourarg, params = { 'armour_tier_arg', 'armour', 'slot', 'type' }, flag = p } },
		{ name = 'armour_disp', func = { name = func.armourdisp, params = { 'armour' }, flag = 'd' } },
		{ name = 'armour_tier', func = { name = func.armourtieractual, params = { 'armour' }, flag = 'd' } },

		{ name = 'armour_bucket', func = { name = func.bucketnumbers2, params = { 'armour' }, flag = 'd' } },
		{ name = 'tier_bucket_armour', func = { name = func.buckettierarg, params = { 'armourTier' }, flag = 'd' } },

		-- Damage bonus
		{ name = 'armour_damage_tier_arg', func = { name = func.armourdamagetierarg, params = { 'armourDamageTier', 'tier', 'type' } } },
		{ name = 'strength', func = { name = func.armourdamagearg, params = { 'armour_damage_tier_arg', 'strength', 'slot', 'type' }, flag = 'd' } },
		{ name = 'ranged', func = { name = func.armourdamagearg, params = { 'armour_damage_tier_arg', 'ranged', 'slot', 'type' }, flag = 'd' } },
		{ name = 'magic', func = { name = func.armourdamagearg, params = { 'armour_damage_tier_arg', 'magic', 'slot', 'type' }, flag = 'd' } },
		{ name = 'necromancy', func = { name = func.armourdamagearg, params = { 'armour_damage_tier_arg', 'necromancy', 'slot', 'type' }, flag = 'd' } },
		{ name = 'armour_damage_tier', func = { name = func.armourdamagetieractual, params = { 'strength', 'ranged', 'magic', 'necromancy' }, flag = 'd' } },

		{ name = 'magicstr', func = { name = func.stylebonusesarg, params = { 'magic' }, flag = 'd' } },
		{ name = 'necromancystr', func = { name = func.stylebonusesarg, params = { 'necromancy' }, flag = 'd' } },
		{ name = 'strengthstr', func = { name = func.stylebonusesarg, params = { 'strength' }, flag = 'd' } },
		{ name = 'rangedstr', func = { name = func.stylebonusesarg, params = { 'ranged' }, flag = 'd' } },

		{ name = 'tier_bucket_armour_damage', func = { name = func.buckettierarg, params = { 'armour_damage_tier' }, flag = 'd' } },
		{ name = 'magic_bucket', func = { name = func.bucketnumbers, params = { 'magic' }, flag = 'd' } },
		{ name = 'strength_bucket', func = { name = func.bucketnumbers, params = { 'strength' }, flag = 'd' } },
		{ name = 'ranged_bucket', func = { name = func.bucketnumbers, params = { 'ranged' }, flag = 'd' } },
		{ name = 'necromancy_bucket', func = { name = func.bucketnumbers, params = { 'necromancy' }, flag = 'd' } },

		-- Accuracy bonus/hybrid nerf
		{ name = 'rangedaccuracy', func = { name = func.accuracybonusarg, params = { 'rangedaccuracy', 'ranged', 'slot', 'isweapon', 'class', 'armour' }, flag = { 'd', 'r', 'd', 'd', 'd' } } },
		{ name = 'meleeaccuracy', func = { name = func.accuracybonusarg, params = { 'meleeaccuracy', 'melee', 'slot', 'isweapon', 'class', 'armour' }, flag = { 'd', 'r', 'd', 'd', 'd' } } },
		{ name = 'magicaccuracy', func = { name = func.accuracybonusarg, params = { 'magicaccuracy', 'magic', 'slot', 'isweapon', 'class', 'armour' }, flag = { 'd', 'r', 'd', 'd', 'd' } } },
		{ name = 'necromancyaccuracy', func = { name = func.accuracybonusarg, params = { 'necromancyaccuracy', 'necromancy', 'slot', 'isweapon', 'class', 'armour' }, flag = { 'd', 'r', 'd', 'd', 'd' } } },

		{ name = 'rangedaccuracystr', func = { name = func.accuracybonusstrarg, params = { 'rangedaccuracy' } } },
		{ name = 'meleeaccuracystr', func = { name = func.accuracybonusstrarg, params = { 'meleeaccuracy' } } },
		{ name = 'magicaccuracystr', func = { name = func.accuracybonusstrarg, params = { 'magicaccuracy' } } },
		{ name = 'necromancyaccuracystr', func = { name = func.accuracybonusstrarg, params = { 'necromancyaccuracy' } } },

		-- Life point bonus
		{ name = 'life', func = { name = func.fnumbers2, params = { 'life' }, flag = 'p' } },
		{ name = 'life_bucket', func = { name = func.bucketnumbers2, params = { 'life' }, flag = 'd' } },

		---
		--- Damage reduction
		---
		{ name = 'reductionlevel', func = { name = func.reductionlevelarg, params = { 'reductionlevel', 'tier', 'requirements' }, flag = { 'p', 'd', 'd' } } },
		{ name = 'pvmreduction', func = { name = func.reductionarg, params = { 'reductionlevel', 'pvmReduction', 'type', 'slot', 'pvm' }, flag = { 'd', 'p', 'd', 'd', 'r' } } },
		{ name = 'pvpreduction', func = { name = func.reductionarg, params = { 'reductionlevel', 'pvpReduction', 'type', 'slot', 'pvp' }, flag = { 'd', 'p', 'd', 'd', 'r' } } },
		{ name = 'pvmreductionstr', func = { name = func.reductionstrarg, params = { 'pvmreduction' }, flag = { 'd' } } },
		{ name = 'pvpreductionstr', func = { name = func.reductionstrarg, params = { 'pvpreduction' }, flag = { 'd' } } },

		---
		--- Degradation
		---
		{ name = 'invdegrade', func = { name = func.invdegradearg, params = { 'invtier', 'invslot', 'slot' }, flag = 'd' } },
		{ name = 'invdegrade_span', func = { name = func.invdegradetooltipspanarg, params = { 'invtier', 'invslot', 'slot' }, flag = 'd' } },
		{ name = 'invdegrade_div', func = { name = func.nvdegradetooltipdivarg, params = { 'invtier', 'invslot', 'slot' }, flag = 'd' } },
		{ name = 'normdegrades', func = { name = func.normdegradesarg, params = { 'degrades' }, flag = 'p' } },
		{ name = 'degradetype', func = { name = func.degradestypearg, params = { 'normdegrades', 'invdegrade' }, flag = 'd' } },
		{ name = 'degradestr', func = { name = func.degradesstrarg, params = { 'degradetype', 'normdegrades', 'invdegrade', 'invdegrade_span' }, flag = 'd' } },
		{ name = 'degradeheader', func = { name = func.degradeheaderarg, params = { 'degradetype' }, flag = 'd' } },

		{ name = 'charges', func = { name = func.chargesarg, params = { 'degradetype', 'normdegrades' }, flag = 'd' } },
		{ name = 'invtier', func = { name = func.invtierarg, params = { 'degradetype', 'invtier' }, flag = { 'd', 'p' } } },

		---
		--- Prayer bonus
		---
		{ name = 'prayer', func = { name = func.fnumbers2, params = { 'prayer' }, flag = 'p' } },
		{ name = 'prayer_bucket', func = { name = func.bucketnumbers2, params = { 'prayer' }, flag = 'd' } },

		---
		--- Cosmetic recolour
		---
		{ name = 'isrecolour', func = { name = func.recolourarg, params = { 'isrecolour' }, flag = 'd' } },

		---
		--- Bucket data
		---
		{ name = 'intbonus', func = { name = func.intbonusarg, params = { 'armour', 'damage', 'strength', 'ranged', 'magic' }, flag = 'p' } },

		{ name = 'bucketJSON', func = { name = func.bucketjsonarg, params = { 'class', 'slot', 'style_bucket', 'type', 'damage_bucket', 'accuracy_bucket', 'attackrangebucket',
			'armour_bucket', 'life_bucket', 'speedraw', 'prayer_bucket', 'strength_bucket', 'ranged_bucket', 'magic_bucket', 'necromancy_bucket', 'tier_bucket', 'tier_bucket_damage', 'tier_bucket_accuracy', 'tier_bucket_armour', 'tier_bucket_armour_damage', 'charges', 'invtier',
			'ability_damage_raw', 'ability_damage_disp', 'requirements', 'meleeaccuracy', 'rangedaccuracy', 'magicaccuracy', 'necromancyaccuracy' }, flag = 'd' } },
	}

	ret:setMaxButtons(7)
	ret:setAddRSWInfoboxClass(false)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)

	ret:defineLinks { hide = true }

	ret:useBucket('infobox_bonuses', {
		bucketJSON = 'json',
		class_bucket = 'combat_class',
		slot = 'equipment_slot',
		type = 'equipment_type',
		damage_bucket = 'weapon_damage',
		accuracy_bucket = 'weapon_accuracy',
		style_bucket = 'attack_style',
		attackrangebucket = 'attack_range',
		armour_bucket = 'equipment_armour',
		life_bucket = 'equipment_life_points',
		speedraw = 'weapon_attack_speed',
		prayer_bucket = 'prayer_bonus',
		strength_bucket = 'strength_bonus',
		ranged_bucket = 'ranged_bonus',
		magic_bucket = 'magic_bonus',
		necromancy_bucket = 'necromancy_bonus',
		tier_bucket = 'equipment_tier',
		charges = 'degradation_charges',
		invtier = 'invention_tier',
		isrecolour = 'is_cosmetic_recolour',
		intbonus = 'has_integer_bonuses',
		pvmreduction = 'pvm_damage_reduction',
		pvpreduction = 'pvp_damage_reduction',
	})

	ret:addButtonsCaption()

	ret:defineName('Infobox Bonuses')
	ret:addClass('infobox-bonuses wikitable')

	-- lets just really mess around with the infobox
	ret.rtable:addClass('infobox-outer')
	local original_rtable = ret.rtable
	local maincell = ret.rtable:tag('tr'):tag('td'):addClass('infobox-grid-container')

	-- panel 1 - info
	ret.rtable = maincell:tag('table'):addClass('wikitable infobox-panel infobox-bonuses-panel-general')
	local r1 = { { tag = 'th', content = 'Wearing requirements', colspan = 3 } }
	local r2 = { { tag = 'argd', content = 'requirements', colspan = 3 } }
	if infobox.isDefined(ret:param('degradetype', 'r')) then
		r1[1].colspan = 2
		r2[1].colspan = 2
		r1[2] = { tag = 'argh', content = 'degradeheader' }
		r2[2] = { tag = 'argd', content = 'degradestr' }
		if ret:param('degradetype', 'r') == 'invention' then
			ret:append(tostring(ret:param('invdegrade_div', 'r')))
		end
	end
	ret:addRow(r1):addRow(r2)

	if ret:paramDefined('type') then
		ret:addRow { { tag = 'th', content = 'Type', colspan = 3 } }
			:addRow { { tag = 'argd', content = 'classstr', colspan = 2 }, { tag = 'argd', content = 'type_disp' } }
	else
		ret:addRow { { tag = 'th', content = 'Type', colspan = 3 } }
			:addRow { { tag = 'argd', content = 'classstr', colspan = 3 } }
	end
	ret:addRow { { tag = 'th', content = 'Slot', colspan = 3 } }
		:addRow { { tag = 'argd', content = 'slotimg', colspan = 3 } }

	ret:addRow { { tag = 'th', content = '[[Equipment tier|Tier]]', colspan = 3 } }
	if infobox.isDefined(ret:param('damage_tier')) or infobox.isDefined(ret:param('accuracy_tier')) then
		-- ret:addRow { { tag = 'th', content = 'Level' }, { tag = 'argd', content = 'tier', colspan = 2 } }
		ret:addRow { { tag = 'th', content = '[[Ability damage|Damage]]' }, { tag = 'argd', content = 'damage_tier', colspan = 2 } }
			:addRow { { tag = 'th', content = '[[Hit chance|Accuracy]]' }, { tag = 'argd', content = 'accuracy_tier', colspan = 2 } }
	end
	if infobox.isDefined(ret:param('armour_tier')) or infobox.isDefined(ret:param('armour_damage_tier')) then
		-- ret:addRow { { tag = 'th', content = 'Level' }, { tag = 'argd', content = 'tier', colspan = 2 } }
		ret:addRow { { tag = 'th', content = '[[Armour#Attributes|Armour]]' }, { tag = 'argd', content = 'armour_tier', colspan = 2 } }
			:addRow { { tag = 'th', content = '[[Armour#Damage bonus|Damage]]' }, { tag = 'argd', content = 'armour_damage_tier', colspan = 2 } }
	end

	-- panel 2 - images
	if ret:paramDefined('image') and ret:param('image', 'r') ~= 'no' then
		ret.rtable = maincell:tag('table'):addClass('wikitable infobox-panel infobox-bonuses-panel-image')
		local rimg = { { tag = 'argd', content = 'image' } }
		if ret:paramDefined('altimage') then
			rimg[2] = { tag = 'argd', content = 'altimage', css = { width = '50%' } }
		end
		ret:addRow(rimg)
	end

	-- panel 3 - offensive stats
	if ret:param('hasstyle', 'r') then
		ret.rtable = maincell:tag('table'):addClass('wikitable infobox-panel infobox-bonuses-panel-offensive')
		ret:addRow { { tag = 'th', content = 'Offensive attributes', colspan = 3, class = 'offensive-header' } }
		-- :addRow { { tag = 'th', content = '&nbsp;' }, { tag = 'th', content = '<span style="display:block;" class="hover-text" title="This hidden base damage value is used to calculate ability damage. See link for more information."><span>[[Template:Infobox_Bonuses/FAQ#What_is_\'Tooltip\'_damage_and_\'Speed\'?|Base]]</span></span>' }, { tag = 'th', content = '[[Abilities|Ability]]' } }
			:addRow { { tag = 'th', content = 'Damage' }, { tag = 'argd', content = 'ability_damage_disp', colspan = 2 } }
			:addRow { { tag = 'th', content = '[[Hit chance#Accuracy|Accuracy]]' }, { tag = 'argd', content = 'accuracy_disp', colspan = 2 } }
			:addRow { { tag = 'th', content = '[[Attack types|Style]]' }, { tag = 'argd', content = 'style_disp', colspan = 2 } }
			:addRow { { tag = 'th', content = '[[Attack range|Range]]' }, { tag = 'argd', content = 'attackrange', colspan = 2 } }
		-- Hide speed param after 2026 Combat Style Modernisation
		-- As the patch notes says, it does not affect 'basic attack' speed but it still exists
		--	if ret:param('speed', 'r') ~= 'N/A' then
		--		ret:addRow{ {tag='th', content='<span style="display:block;" class="hover-text" title="The attack speed is only used to calculate ability damage and is not used by basic attacks, and is not visible in-game. See link for more information."><span>[[Template:Infobox_Bonuses/FAQ#What_is_\'Tooltip\'_damage_and_\'Speed\'?|Speed]]</span></span>' }, {tag='argd', content='speed', colspan=2, css = { padding = '0.2em' }} }
		--	end
	end

	-- panel 4 - style stats
	if true then
		ret.rtable = maincell:tag('table'):addClass('wikitable infobox-panel infobox-panel-small infobox-bonuses-panel-style')
		ret:addRow { { tag = 'th', content = 'Style attributes', colspan = 5, class = 'style-header' } }
			:addRow { { tag = 'th', content = '&nbsp;' }, { tag = 'th', content = '[[File:Melee style bonus.png|link=Melee|21x21px]]' }, { tag = 'th', content = '[[File:Ranged style bonus.png|link=Ranged|21x21px]]' }, { tag = 'th', content = '[[File:Magic style bonus.png|link=Magic|21x21px]]' }, { tag = 'th', content = '[[File:Necromancy style bonus.png|link=Necromancy|21x21px]]' } }
			:addRow { { tag = 'th', content = '[[Damage bonus|Damage]]' },
				{ tag = 'argd', content = 'strengthstr', class = ret:param('strengthstr', 'r') == '0.0' and 'table-na' or '' },
				{ tag = 'argd', content = 'rangedstr', class = ret:param('rangedstr', 'r') == '0.0' and 'table-na' or '' },
				{ tag = 'argd', content = 'magicstr', class = ret:param('magicstr', 'r') == '0.0' and 'table-na' or '' },
				{ tag = 'argd', content = 'necromancystr', class = ret:param('necromancystr', 'r') == '0.0' and 'table-na' or '' },
			}

		ret:addRow { { tag = 'th', content = '[[Hit chance#Accuracy|Accuracy]]' },
			{ tag = 'argd', content = 'meleeaccuracystr', class = ret:param('meleeaccuracystr', 'r') == '<span class="acc-zero">0</span>' and 'table-na' or '' },
			{ tag = 'argd', content = 'rangedaccuracystr', class = ret:param('rangedaccuracystr', 'r') == '<span class="acc-zero">0</span>' and 'table-na' or '' },
			{ tag = 'argd', content = 'magicaccuracystr', class = ret:param('magicaccuracystr', 'r') == '<span class="acc-zero">0</span>' and 'table-na' or '' },
			{ tag = 'argd', content = 'necromancyaccuracystr', class = ret:param('necromancyaccuracystr', 'r') == '<span class="acc-zero">0</span>' and 'table-na' or '' },
		}
	end

	-- panel 5 - defensive stats
	if true then
		ret.rtable = maincell:tag('table'):addClass('wikitable infobox-panel infobox-panel-small infobox-bonuses-panel-defensive')
		ret:addRow { { tag = 'th', content = 'Defensive attributes', class = 'defensive-header', colspan = 4 } }
			:addRow {
				{ tag = 'th', content = '[[File:Shield icon.png|21x21px|link=Armour#Attributes]]&nbsp;[[Armour#Attributes|Armour]]' },
				{ tag = 'argd', content = 'armour_disp', class = ret:param('armour_disp', 'r') == '0.0' and 'table-na' or '' },
				{ tag = 'th', content = '[[Armour#Damage_reduction|Reduction]]', colspan = 2 },
			}
			:addRow {
				{ tag = 'th', content = '[[File:Tooltip Life Points.png|21x21px|link=Life points]]&nbsp;[[Life points|LP]]' },
				{ tag = 'argd', content = 'life', class = ret:param('life', 'r') == 0 and 'table-na' or '' },
				{ tag = 'th', content = 'PvM' }, { tag = 'argd', content = 'pvmreductionstr', class = ret:param('pvmreductionstr', 'r') == '0%' and 'table-na' or '' } }
			:addRow {
				{ tag = 'th', content = '[[File:Prayer points.png|21x21px|link=Prayer#Prayer bonus]]&nbsp;[[Prayer#Prayer bonus|Prayer]]' },
				{ tag = 'argd', content = 'prayer', class = ret:param('prayer', 'r') == 0 and 'table-na' or '' },
				{ tag = 'th', content = 'PvP' }, { tag = 'argd', content = 'pvpreductionstr', class = ret:param('pvpreductionstr', 'r') == '0%' and 'table-na' or '' } }
	end

	ret.rtable = original_rtable
	ret.rtable:tag('tr'):tag('td'):addClass('cioCompareLinkCell cioCompareLinkCellEmpty') -- for compare
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		local cats = func.addcategories(ret, a1, a2)
		ret._categories_test = cats
		ret:wikitext(cats)
	end

	return ret:tostring()
end

-- images
function func.imagearg(f)
	local height, width = 280, 220
	if paramtest.is_empty(f) then
		return nil
	end
	f = tostring(f)
	if string.lower(f) == 'no' then
		return 'no'
	end
	f = f:gsub('[Ff]ile:', ''):gsub('{{!}}', '|')
	f = mw.text.split(f, '|')[1]
	if mw.title.new(f, 'File').exists == true then
		return string.format('[[File:%s|%sx%spx|frameless|alt=%s: %s equipped by a player]]', f, width, height, f, mw.title.getCurrentTitle().text)
	else
		local g = f:gsub('%.png', ''):gsub(' equipped', '')
		return string.format('[[File:%s|%sx%spx|frameless|alt=Missing image for %s – help by uploading one!]][[Category:Needs equipped image]]', f, width, height, g)
	end
end

function func.noimgcatarg(nocat, img)
	if infobox.isDefined(nocat) then
		return 'true'
	end
	if infobox.isDefined(img) then
		if string.lower(img) == 'no' then
			return 'true'
		end
	end
	return nil
end

--requirements
function func.requirementsarg(r)
	if infobox.isDefined(r) then
		return mw.getCurrentFrame():preprocess(r)
	end
	return nil
end

-- class
function func.classarg(c)
	if not infobox.isDefined(c) then
		return nil
	end

	c = string.lower(c)
	return accepted_class_args[c]
end

function func.classimgarg(c)
	if not infobox.isDefined(c) then
		return nil
	end

	return c.image
end

-- style type slot
function func.slotarg(c)
	if not infobox.isDefined(c) then
		return nil
	end

	c = string.lower(c)
	return accepted_slot_args[c]
end

function func.slotimgarg(s)
	if not infobox.isDefined(s) then
		return nil
	end

	return s.image
end

function func.typearg(t)
	if not infobox.isDefined(t) then
		return nil
	end

	t = string.lower(t)
	return accepted_type_args[t]
end

function func.type_display(t)
	if not infobox.isDefined(t) then
		return nil
	end

	return t.link
end

function func.chargedthrownarg(chargedThrown)
	if infobox.isDefined(chargedThrown) then
		return nil
	end

	return yesno(chargedThrown, false)
end

function func.stylearg(style, type)
	if infobox.isDefined(style) then
		style = string.lower(style)
		style = accepted_style_args[style]
		if style ~= nil then
			return style
		end
	end

	if infobox.isDefined(type) then
		return type.attack_type
	end

	return nil
end

function func.hasstylearg(style, slot, type)
	if infobox.isDefined(style) then
		return true
	end

	if not infobox.isDefined(slot) then
		return false
	end

	local slotname = slot.name
	if slotname == 'main-hand' or slotname == 'two-handed' then
		return true
	elseif slotname == 'off-hand' then
		if not infobox.isDefined(type) then
			return true
		end

		return type.name ~= 'shield'
	else
		return false
	end
end

function func.bucketstylearg(s)
	if s ~= nil and s ~= '-' then
		return string.lower(tostring(s))
	end
end

function func.styledisp(s)
	if not infobox.isDefined(s) then
		return nil
	end

	return s.link
end

function func.classstrarg(c)
	if not infobox.isDefined(c) then
		return nil
	end

	return c.link
end

function func.classbucketarg(c)
	if c == 'all' then
		return 'hybrid'
	end
	return c
end

-- tier
function func.tierarg(t)
	if not infobox.isDefined(t) then
		return nil
	end

	t = tostring(t):lower()

	if t == 'n/a' or t == 'no' or t == 'none' then
		t = 0
	end

	return func.clean(t)
end

function func.armourtierarg(t, basetier, typ)
	t = func.tierarg(t)
	if t ~= nil then
		return t
	end

	if not infobox.isDefined(typ) or not (typ.armour or typ.shield) then
		return nil
	end

	basetier = func.tierarg(basetier)
	if type(basetier) ~= 'number' then
		return nil
	end

	if typ.shield then
		return basetier
	end

	local typename = typ.name
	if typename == 'tank armour' then
		return basetier
	elseif typename == 'power armour' then
		return basetier - 5
	elseif typename == 'hybrid armour' then
		return basetier - 15
	end

	return nil
end

function func.accuracytierarg(accuracy_tier, tier)
	if infobox.isDefined(tier) then
		return tier
	end

	return func.tierarg(accuracy_tier)
end

function func.armourdamagetierarg(t, basetier, typ)
	t = func.tierarg(t)
	if t ~= nil then
		return t
	end

	if not infobox.isDefined(typ) or not typ.armour then
		return nil
	end

	local typename = typ.name
	if typename == 'tank armour' then
		return nil
	end

	basetier = func.tierarg(basetier)
	if type(basetier) ~= 'number' then
		return nil
	end

	if typename == 'power armour' or typename == 'hybrid armour' then
		return basetier
	end

	return nil
end

function func.scaledFlooredDamaged(tier, ratio)
	return math.floor(ratio * tier * 10) / 10
end

function func.findNearestArmourDamageTier(rating, ratio)
	if not rating or not ratio or ratio <= 0 or rating < func.scaledFlooredRating(1, ratio) then
		return nil
	end

	return math.floor((rating + 0.05) / ratio + 0.5)
end

function func.armourdamagearg(overrideTier, damage, slot, typ)
	if typ.weapon or typ.shield or typ.defender then
		return nil
	end

	if not infobox.isDefined(overrideTier) and not infobox.isDefined(damage) then
		return nil
	end

	local ratio = armour_ratios[slot.name]
	if ratio == nil or ratio.damagebonus == nil then
		return { damage, nil }
	end

	local armourTier
	if infobox.isDefined(overrideTier) then
		armourTier = overrideTier
	else
		armourTier = func.findNearestArmourDamageTier(damage, ratio)
	end

	local armourRating
	if armourTier ~= nil then
		armourRating = func.scaledFlooredDamaged(armourTier, ratio.damagebonus)
	end

	return { armourRating, armourTier }
end

function func.armourdamagetieractual(a1, a2, a3, a4)
	local a = {}
	if infobox.isDefined(a1) then
		table.insert(a, a1[2])
	elseif infobox.isDefined(a2) then
		table.insert(a, a2[2])
	elseif infobox.isDefined(a3) then
		table.insert(a, a3[2])
	elseif infobox.isDefined(a4) then
		table.insert(a, a4[2])
	end

	if #a == 0 then
		return nil
	elseif #a == 1 then
		return a[1]
	end

	local maxa = 0
	for _, v in ipairs(a) do
		maxa = math.max(maxa, v)
	end

	return maxa
end

function func.buckettierarg(t)
	if type(t) == 'number' then
		return t
	end
	return nil
end

function func.fnumbers2(x)
	x = func.clean(x)
	if x then
		return x
	end
	return 0
end

function func.bucketnumbers(x)
	if tonumber(x) then
		return x
	end

	return 0
end

function func.bucketnumbers2(x)
	if tonumber(x) then
		return x
	end
	return 0
end

function func.accuracyAndArmourRatingByTier(tier)
	return 2.5 * ((tier ^ 3) / 1250 + 4 * tier + 40)
end

function func.scaledFlooredRating(tier, ratio)
	return math.floor(func.accuracyAndArmourRatingByTier(tier) * ratio * 10) / 10
end

local function cbrt(n)
	if n < 0 then
		return -((-n) ^ (1 / 3))
	end
	return n ^ (1 / 3)
end

--- Finds the nearest positive integer tier (tier >= 1) for a scaled, 0.1-floored rating.
--- Returns nil if rating is below tier 1
function func.findNearestTier(rating, ratio)
	rating = tonumber(rating)
	ratio = tonumber(ratio)

	if not rating or not ratio or ratio <= 0 then
		return nil
	end

	if rating ~= rating or rating == math.huge or ratio == math.huge then
		return nil
	end

	-- Reject anything below tier 1
	if rating < func.scaledFlooredRating(1, ratio) then
		return nil
	end

	-- Invert at the upper tenthed bound using Cardano's formula for a depressed cubic:
	--   tier^3 + p * tier + q = 0
	--
	-- Derivation:
	--   2.5 * ((tier^3) / 1250 + 4 * tier + 40) = upperTarget
	--   (tier^3) / 500 + 10 * tier + 100         = upperTarget
	--   tier^3 + 5000 * tier - 500 * (upperTarget - 100) = 0
	--
	-- Coefficients & Cardano Constants:
	--   p         = 5000
	--   q         = -500 * (upperTarget - 100)
	--   100       = Base offset at tier 0 (2.5 * 40)
	--   250       = Half of the 500 scale factor: -q / 2 = 250 * (upperTarget - 100)
	--   125000000 = Numerator of (p / 3)^3 = (5000 / 3)^3, where 5000^3 = 125,000,000
	--   27        = Denominator of (p / 3)^3 = (5000 / 3)^3, where 3^3 = 27
	local ratingTenths = math.floor(rating * 10 + 0.5)
	local upperTarget = (ratingTenths + 1) / (10 * ratio)
	local halfQ = 250 * (upperTarget - 100)
	local discriminant = math.sqrt(halfQ * halfQ + 125000000 / 27)
	local tier = math.floor(cbrt(halfQ + discriminant) + cbrt(halfQ - discriminant))

	-- Adjust boundaries for floating-point drift
	while func.scaledFlooredRating(tier + 1, ratio) <= rating do
		tier = tier + 1
	end
	while tier > 1 and func.scaledFlooredRating(tier, ratio) > rating do
		tier = tier - 1
	end

	-- Pick whichever adjacent tier (tier or tier + 1) is closer to rating
	if math.abs(func.scaledFlooredRating(tier + 1, ratio) - rating) < math.abs(rating - func.scaledFlooredRating(tier, ratio)) then
		return tier + 1
	end

	return tier
end

--  combatv2_weapon_level (tier -> accuracy)
function func.weaponaccuracyarg(overrideTier, accuracy, slot, typ, style)
	if not typ.weapon and not typ.ammo and not infobox.isDefined(style) then
		return nil
	end

	if slot.name == 'off-hand' then
		return { '', '' }
	end

	if not infobox.isDefined(overrideTier) and not infobox.isDefined(accuracy) then
		return nil
	end

	local accuracyTier
	if infobox.isDefined(overrideTier) then
		accuracyTier = overrideTier
	else
		accuracyTier = func.findNearestTier(accuracy, 1)
	end

	local weaponAccuracy
	if accuracyTier ~= nil then
		weaponAccuracy = func.accuracyAndArmourRatingByTier(accuracyTier)
	end

	return { weaponAccuracy, accuracyTier }
end

function func.weaponaccuracydisp(accuracy)
	if infobox.isDefined(accuracy) then
		return accuracy[1]
	end

	return '-'
end

function func.accuracytieractual(a)
	if not infobox.isDefined(a) then
		return nil
	end

	return a[2]
end

function func.armourarg(overrideTier, armour, slot, typ)
	if typ.weapon and (not typ.shield and not typ.defender) then
		return nil
	end

	if not infobox.isDefined(overrideTier) and not infobox.isDefined(armour) then
		return nil
	end

	local slotname = (typ.shield or typ.defender) and 'shield' or slot.name
	local ratio = armour_ratios[slotname]
	if ratio == nil or ratio.armour == nil then
		return { armour, nil }
	end

	local armourTier
	if infobox.isDefined(overrideTier) then
		armourTier = overrideTier
	else
		armourTier = func.findNearestTier(armour, ratio.armour)
	end

	local armourRating
	if armourTier ~= nil then
		armourRating = func.scaledFlooredRating(armourTier, ratio.armour)
	end

	return { armourRating, armourTier }
end

function func.armourdisp(a)
	if infobox.isDefined(a) then
		if a[1] ~= nil then
			return fnum(a[1])
		else
			return nil
		end
	end

	return '0.0'
end

function func.armourtieractual(a)
	if not infobox.isDefined(a) then
		return nil
	end

	return a[2]
end

-- combatv2_1h_speed4_damagevalues (reversed, damage -> tier, minimum tier 5)
-- damage = tier x 9.6
-- ammo_arrow or ammo_bolt or 2h weapons => damage x 1.5
-- offhand => damage x 0.5
function func.abilitydamagearg(damageTier, damage, speed, slot, typ, style, chargedThrown)
	if not typ.weapon and not typ.ammo and not infobox.isDefined(style) then
		return nil
	end

	if not infobox.isDefined(damageTier) and not infobox.isDefined(damage) then
		return nil
	end

	local overrideTier
	if infobox.isDefined(damageTier) then
		overrideTier = damageTier
	end

	local is2h = slot.name == 'two-handed'

	local abilDamage, weaponTier
	if typ.magic_item or style.magic_item then
		abilDamage = damage + overrideTier * 9.6
		if is2h then
			abilDamage = abilDamage / 100 * 150
		end
	else
		-- minimum 4 when calculating ability damage
		speed = math.max(4, speed)

		local speedAdjustment = 2650
		local speedDamage = 96 * 100
		local speedDiff = speed - 4

		if is2h and not typ.shield then
			speedAdjustment = 3975
			speedDamage = 144 * 100
			if typ.ranged_item and not chargedThrown and typ.name ~= 'chargebow' then
				speedDamage = 48 * 100
			end
		end

		speedDamage = speedDamage + speedDiff * speedAdjustment
		local calculatedTier = (damage * 100 + speedDamage / 2) / speedDamage
		local scaledDamage = speedDamage / 100 * calculatedTier

		if overrideTier ~= nil then
			weaponTier = overrideTier
		elseif calculatedTier > 0 and damage >= scaledDamage and damage <= (scaledDamage + 1) then
			weaponTier = calculatedTier
		end

		if (typ.ranged_item and typ.weapon) or style.ranged_item then
			abilDamage = 9.6 * weaponTier
			if is2h then
				abilDamage = abilDamage * 1.5
			end
		else
			local d = (speedDiff * (speedAdjustment * weaponTier)) / 100
			abilDamage = math.max(0, damage - d)
			if is2h then
				abilDamage = abilDamage / 15 * 10
				abilDamage = abilDamage / 10
				abilDamage = abilDamage / 100 * 150 * 10
			end
		end
	end

	if slot.name == 'off-hand' and typ.defender and (typ.ranged_item or style.ranged_item or typ.magic_item or style.magic_item) then
		abilDamage = abilDamage - 9.6 * weaponTier
		local defenderTier = weaponTier / 2
		abilDamage = abilDamage + 9.6 * defenderTier
	end

	-- msg = string.format('<span class="hover-text" title="Assuming a tier %d or higher spell is used">%s</span>', overrideTier, fnum(abilDamage))
	-- msg = string.format('<span class="hover-text" title="Assuming tier %d or higher ammunition is used">%s</span>', weaponTier, abilDamage)
	-- msg = string.format('<span class="hover-text" title="Assuming tier %d or higher dual wield/2h crossbow is used">%s</span>', weaponTier, abilDamage)
	-- msg = string.format('<span class="hover-text" title="Assuming a tier %d or higher bow is used">%s</span>', weaponTier, abilDamage)

	return { abilDamage, weaponTier }
end

function func.abilitydamagedisp(t)
	if not infobox.isDefined(t) then
		return nil
	end

	return fnum(t[1])
end

function func.damagetieractual(t)
	if not infobox.isDefined(t) then
		return nil
	end

	return t[2]
end

function func.stylebonusesarg(x)
	if not infobox.isDefined(x) then
		return '0.0'
	end

	local s = tostring(x[1])

	if s:find('%d%.%d') then
		s = string.format('%.1f', x[1])
	end

	return s
end

-- accuracy bonus (non-weapons)
function func.accuracybonusarg(arg, accuracyclass, slot, weapon, armourclass, armour)
	if infobox.isDefined(arg) then
		-- if arg set, use that unquestioned
		return arg
	end

	if weapon then
		return 0
	end

	local armourclassname = armourclass.name
	-- hybrid/all/same class skips the penalty
	if armourclassname == 'hybrid' or armourclassname == 'all' or armourclassname == accuracyclass or not infobox.isDefined(armour) then
		return 0
	end

	-- otherwise calc the accuracy penalty for off-style armour
	-- this is 1.5x the armour value for armour of the style you are strong against (i.e., ranged armour when using melee), or non-necromancy armour when using necromancy
	--   and 0.8x for the other two styles (necromancy armour or magic armour when using melee)
	-- only applies to offhand + 5 main armour slots
	local slotname = slot.name
	if slotname == 'off-hand' or slotname == 'head' or slotname == 'torso' or slotname == 'legs' or slotname == 'hands' or slotname == 'feet' then
		local mult = 0.8
		if accuracyclass == 'necromancy' or
			(accuracyclass == 'melee' and armourclassname == 'ranged') or
			(accuracyclass == 'ranged' and armourclassname == 'magic') or
			(accuracyclass == 'magic' and armourclassname == 'melee')
		then
			mult = 1.5
		end

		local val = math.floor(armour[1] * mult)
		if val > 0 then
			return -1 * val
		end
	end

	return 0
end

function func.accuracybonusstrarg(arg)
	local cls = 'acc-unk'
	local a = tonumber(arg)
	if a then
		if a > 0 then
			cls = 'acc-pos'
		elseif a < 0 then
			cls = 'acc-neg'
		else
			cls = 'acc-zero'
		end
	end
	return '<span class="' .. cls .. '">' .. arg .. '</span>'
end

-- isWeapon boolean
function func.isweaponarg(t, style)
	if infobox.isDefined(t) then
		return t.weapon == true
	elseif infobox.isDefined(style) then
		return true
	end

	return false
end

-- degradation
-- invention charge drain
function func.invdegradearg(invtier, invslot, slot)
	invtier = tonumber(invtier)
	local ret = nil
	if invtier then
		invslot = accepted_slot_args[invslot] or invslot
		invslot = inv_slots[invslot]
		if not invslot then
			invslot = inv_slots[slot]
		end
		ret = getChargeDrainModule().get_base(invtier, invslot)
	end
	return ret
end

function func.invdegradetooltipspanarg(invtier, invslot, slot)
	invtier = tonumber(invtier)
	if invtier then
		invslot = accepted_slot_args[invslot] or invslot
		invslot = inv_slots[invslot]
		if not invslot then
			invslot = inv_slots[slot]
		end
		local ret, _ = getChargeDrainModule().get_tooltip(invtier, invslot)
		return tostring(ret)
	end
	return nil
end

function func.invdegradetooltipdivarg(invtier, invslot, slot)
	invtier = tonumber(invtier)
	if invtier then
		invslot = accepted_slot_args[invslot] or invslot
		invslot = inv_slots[invslot]
		if not invslot then
			invslot = inv_slots[slot]
		end
		local _, ret = getChargeDrainModule().get_tooltip(invtier, invslot)
		return tostring(ret)
	end
	return nil
end

-- normal degradation
function func.normdegradesarg(deg)
	local charges = func.clean(deg)
	if charges then
		return charges
	end
	if yesno(deg, false) then
		return 'Yes'
	end
	return nil
end

function func.degradestypearg(deg, inv)
	if infobox.isDefined(inv) and infobox.isDefined(deg) then
		return 'both'
	end
	if infobox.isDefined(inv) then
		return 'invention'
	end
	if infobox.isDefined(deg) then
		return 'normal'
	end
	return nil
end

-- string representation
function func.degradesstrarg(dtype, deg, inv, invspan)
	if dtype == 'invention' then
		return mw.ustring.format('%s/s %s', inv, invspan)
	end
	if dtype == 'normal' or dtype == 'both' then
		if type(deg) == 'number' then
			return commas(deg) .. ' charges'
		elseif deg == true then
			return 'Yes'
		else
			return deg
		end
	end
	return ''
end

-- header
function func.degradeheaderarg(dtype)
	if dtype == 'invention' then
		return '[[Charge pack|Charge drain]]'
	end
	if dtype == 'normal' or dtype == 'both' then
		return '[[Equipment degradation|Degrades]]'
	end
	return ''
end

--bucket
function func.chargesarg(dt, c)
	if dt == 'normal' then
		if type(c) == 'number' then
			return c
		end
	end
	return nil
end

function func.invtierarg(dt, t)
	if dt == 'invention' then
		t = func.clean(t)
		if t then
			return t
		end
	end
	return nil
end

-- attack range
function func.attackrangearg(w, r1, r2, r3)
	if not infobox.isDefined(w) then
		return nil
	end

	if not w then
		return nil
	end

	if infobox.isDefined(r1) then
		return func.clean(r1)
	elseif infobox.isDefined(r2) then
		return func.clean(r2)
	elseif infobox.isDefined(r3) then
		return func.clean(r3)
	end

	return nil
end

function func.attackrangebucketarg(a)
	if not infobox.isDefined(a) then
		return nil
	end

	return a
end

-- reductions
function func.reductionlevelarg(r, tier, reqs)
	if r then
		r = func.clean(r)
		if r then
			return r
		end
	end
	local ret = tonumber(tier) or 0
	if infobox.isDefined(reqs) then
		local maxR = 0
		for v in string.gmatch(reqs, '(%d+) %[%[') do
			local numV = tonumber(v)
			if numV and numV > maxR then
				maxR = numV
			end
		end
		if maxR > 0 then
			ret = maxR
		end
	end
	return ret
end

function func.reductionarg(reductionlevel, reduction, typ, slot, pvx)
	reduction = func.clean(reduction)
	if reduction then
		--overridden
		return reduction
	end

	if not infobox.isDefined(reductionlevel) then
		--tier/reductionlevel not defined
		return 0
	end

	local reduction_table
	if infobox.isDefined(typ) then
		-- check if we have a reduction for this type+slot

		local typename = typ.name
		if typename == 'tank armour' then
			reduction_table = damage_reductions.tank[slot.name]
		elseif typename == 'power armour' or typename == 'hybrid armour' then
			reduction_table = damage_reductions.other[slot.name]
		elseif typename == 'pvp armour' then
			reduction_table = damage_reductions.pvp[slot.name]
		elseif typ.shield then
			reduction_table = damage_reductions.shield[slot.name]
		else
			reduction_table = damage_reductions.tank[slot]
		end
	end

	if reduction_table then
		return (reduction_table[pvx] or 0) * reductionlevel
	end

	-- didn't find anything
	return 0
end

function func.reductionstrarg(r)
	return tostring(r) .. '%'
end

function func.damagetierarg(damage_tier, tier)
	if infobox.isDefined(tier) then
		return tier
	end

	return func.tierarg(damage_tier)
end

-- speed
function func.speedarg(iswep, speed)
	if not iswep or not infobox.isDefined(speed) then
		return nil
	end

	local s = tonumber(speed)
	if s then
		return s
	end

	-- It could be something likes 'average', 'fast'
	speed = string.lower(speed)

	if speed == 'average' then
		return 6
	elseif speed == 'fast' then
		return 5
	elseif speed == 'fastest' then
		return 4
	end

	return nil
end

function func.speeddisp(s)
	if infobox.isDefined(s) then
		if s == 'no' then
			return 'N/A'
		else
			return tostring(attack_speed_bar(s):css("margin", "0 auto"))
		end
	end
	return nil
end

function func.intbonusarg(...)
	for _, v in ipairs { ... } do
		if paramtest.has_content(v) then
			if not v:match('%d%.%d') then
				return 'true'
			end
		end
	end
	return nil
end

function func.recolourarg(arg)
	-- string to ensure it correctly passes through infobox
	return tostring(infobox.isDefined(arg) and yesno(arg, false))
end

-- Removes all plus signs, commas, and percent signs
function func.clean(number)
	if not number then
		return nil
	else
		number = tostring(number)
		number = number:gsub('[+,%%]', '')
		return tonumber(number, 10)
	end
end

--[=[ 		{ name = 'bucketJSON', func = { name = bucketjsonarg, params = { 'class', 'slot', 'style_bucket', 'type', 'damage_bucket', 'accuracy_bucket', 'attackrangebucket',
			'armour_bucket', 'life_bucket', 'speedraw', 'prayer_bucket', 'strength_bucket', 'ranged_bucket', 'magic_bucket', 'necromancy_bucket', 'tier_bucket', 'tier_bucket_damage', 'tier_bucket_accuracy', 'tier_bucket_armour', 'tier_bucket_armour_damage', 'charges', 'invtier',
			'ability_damage_raw', 'ability_damage_disp', 'requirements', 'meleeaccuracy', 'rangedaccuracy', 'magicaccuracy', 'necromancyaccuracy' }, flag = 'd' } }
--]=]
function func.bucketjsonarg(class, slot, style, itype, damage, accuracy, attack_range,
							armour, life, speed, prayer, strength, ranged, magic, necromancy, tier, tier_damage, tier_accuracy, tier_armour, tier_armour_damage,
							charges, invtier, abilDmg, abilDmgNote, requirements, meleeaccuracy, rangedaccuracy, magicaccuracy, necromancyaccuracy)
	local json = {
		class = class,
		slot = slot,
		type = itype,
		damage = damage,
		accuracy = accuracy,
		style = style,
		attack_range = attack_range,
		armour = armour,
		lp = life,
		speed = speed,
		prayer = prayer,
		strength = strength,
		ranged = ranged,
		magic = magic,
		necromancy = necromancy,
		meleeaccuracy = meleeaccuracy,
		rangedaccuracy = rangedaccuracy,
		magicaccuracy = magicaccuracy,
		necromancyaccuracy = necromancyaccuracy,
		tier = tier,
		tier_damage = tier_damage,
		tier_accuracy = tier_accuracy,
		tier_armour = tier_armour,
		tier_armour_damage = tier_armour_damage,
		charges = charges,
		invention = invtier,
		ability_damage = abilDmg,
		ability_damage_note = abilDmgNote,
		requirements = requirements,
	}
	for k, v in pairs(json) do
		if not infobox.isDefined(v) then
			json[k] = nil
		elseif type(v) == "string" then
			json[k] = v:gsub(infobox.splitpoint, ", ")
		end
	end
	local jsonGood, encoded = pcall(mw.text.jsonEncode, json)
	if jsonGood then
		return encoded
	end
	return nil
end

-- categories
function func.addcategories(ibox, args, catargs)
	local cats = { 'Equipment' }
	local versions = ibox.versions
	local function forAllSwitches(func, param1, param2, param3)
		local r = {}
		param2 = param2 or {}
		param3 = param3 or {}
		local p1, p2, p3
		p1 = param1.d
		p2 = param2.d
		p3 = param3.d
		if versions == 0 or not (param1.switches or param2.switches or param3.switches) then
			table.insert(r, func(p1, p2, p3))
		else
			local p1s, p2s, p3s
			for i = 1, versions, 1 do
				p1s = p1
				if param1.switches then
					p1s = param1.switches[i]
					if p1s == infobox.nil_param then
						p1s = p1
					end
				end
				p2s = p2
				if param2.switches then
					p2s = param2.switches[i]
					if p2s == infobox.nil_param then
						p2s = p2
					end
				end
				p3s = p3
				if param3.switches then
					p3s = param3.switches[i]
					if p3s == infobox.nil_param then
						p3s = p3
					end
				end
				local ret = func(p1s, p2s, p3s)
				if type(ret) == 'table' then
					for ir, vr in ipairs(ret) do
						table.insert(r, vr)
					end
				else
					table.insert(r, ret)
				end
			end
		end
		return r
	end
	local function append(a)
		if type(a) == 'table' then
			for i, v in ipairs(a) do
				table.insert(cats, v)
			end
		else
			table.insert(cats, a)
		end
	end

	-- slot missing
	if not catargs.slot.all_defined then
		append('Missing slot information')
	end

	-- tiers
	append(forAllSwitches(function(v)
		if type(v) == 'number' then
			if v == 0 then
				return 'Tierless equipment'
			elseif v > 0 then
				return 'Tier ' .. v .. ' equipment'
			end
		end
		return 'Missing equipment tier'
	end, args.tier_bucket))

	-- type
	append(forAllSwitches(function(v)
		local out = {}
		if type(v) == 'string' then
			for i in mw.text.gsplit(v, infobox.splitpoint) do
				i = i:lower()
				if armour_types[i] then
					table.insert(out, armour_types[i][2])
				end
			end
		end
		return out
	end, args.type))

	-- slots
	append(forAllSwitches(function(v)
		v = string.lower(tostring(v))
		if v == 'off-hand weapon' then
			local k = mw.title.getCurrentTitle().fullText:gsub('[Oo]ff[%- ]?hand ?', '')
			return 'Off-hand slot weapons|' .. k
		elseif slot_cats[v] then
			return slot_cats[v]
		end
		return 'Missing slot information'
	end, args.slot))

	-- style
	append(forAllSwitches(function(v)
		return style_cats[v]
	end, args.style))

	-- degrades
	if catargs.normdegrades.one_defined then
		append('Degrading equipment')
	end

	-- class
	append(forAllSwitches(function(c, w, s)
		local cat = class_cats[c]
		if cat then
			if s == 'ammo' then
				return nil
			end
			if w == 'true' then
				if cat == 'Hybrid' then
					cat = 'Typeless'
				end
				return cat .. ' weapons'
			end
			return cat .. ' armour'
		end
		return nil
	end, args.class, args.isweapon, args.slot))

	-- prayer
	append(forAllSwitches(function(p)
		if tonumber(p) then
			if tonumber(p) > 0 then
				return 'Items with a prayer bonus'
			end
		end
		return nil
	end, args.prayer_bucket))

	-- range
	if not catargs.attackrange.all_defined then
		append('Missing attack range')
	end

	-- speed
	append(forAllSwitches(function(s)
		if s == '' then
			return 'Missing attack rate'
		end
		return nil
	end, args.speedraw))

	-- integer equipment bonuses
	if catargs.intbonus.one_defined then
		append('Integer equipment bonus')
	end

	-- equipped image
	append(forAllSwitches(function(i, s, n)
		if infobox.isDefined(n) then
			return nil
		end
		if s == 'ammo' or s == 'pocket' or s == 'ring' or s == 'sigil' then
			return nil
		end
		if not infobox.isDefined(i) then
			return 'Needs equipped image'
		end
		return nil
	end, args.image, args.slot, args.noimgcat))

	local _cats = {}
	for i, v in ipairs(cats) do
		if type(v) == 'table' then
			for j, u in ipairs(v) do
				if paramtest.has_content(u) then
					table.insert(_cats, string.format('[[Category:%s]]', u))
				end
			end
		elseif paramtest.has_content(v) then
			table.insert(_cats, string.format('[[Category:%s]]', v))
		end
	end
	return table.concat(_cats, '')
end

return p