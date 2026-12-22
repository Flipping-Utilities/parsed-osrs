-- Data module for Archaeology modules
--[[
     Notations found in this Module:
        * name:      Name of product
        * icon:      Alternate image location
        * level:     Level required to complete
        * xp:        Experience gained
        * collector: NPC that collects the item(s)
        * mats:      Materials required { #, "Item name", ...}
        * matsrc:    Materials required to complete from scratch
        * chronotes: The amount of Chronotes rewarded when handed in
            - {Default #}, {Default #, Bonus #}
            - Used to clarify the difference from a similar object or offer a cleaner name
        * relic:     One-time relic item recieved
        * reward:    Item's recieved each time it's handed in
        * noIconRel: Used if there's no relic icon (set to 0)
        * noIconRew: Used if there's no reward icon (set to 0)
        * source:    Where the item can be obtained from
        * itemtype:  Category type (Items, Collections, Screening)
        * cat:       Item category
        * currency:  Indicates an alternative currency being used
        * members:   Indicates that the item is a members-only item
--]]
-- <nowiki>

local p = {}

p.arch = {
    {
------------ Items - Armadylean ------------
        name      = "Ikovian gerege",
        level     = 70,
        xp        = 4666.7,
        mats      = {1, "Ikovian gerege (damaged)", 36, "Third Age iron", 30, "Wings of War"},
        chronotes = {602},
        source    = {"Aerated sediment", "Ancient casket", "Ikovian memorial"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Toy glider",
        level     = 70,
        xp        = 4666.7,
        mats      = {1, "Toy glider (damaged)", 36, "Stormguard steel", 30, "White oak"},
        chronotes = {602},
        source    = {"Aerated sediment", "Ancient casket", "Ikovian memorial"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Toy war golem",
        level     = 70,
        xp        = 4666.7,
        mats      = {1, "Toy war golem (damaged)", 36, "Third Age iron", 30, "White oak", 1, "Clockwork"},
        chronotes = {602},
        source    = {"Aerated sediment", "Ancient casket", "Ikovian memorial"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Avian song-egg player",
        level     = 76,
        xp        = 6066.7,
        mats      = {1, "Avian song-egg player (damaged)", 36, "Stormguard steel", 32, "Armadylean yellow", 1, "Diamond"},
        chronotes = {628},
        source    = {"Aerated sediment", "Ancient casket", "Keshik ger"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Keshik drum",
        level     = 76,
        xp        = 6066.7,
        mats      = {1, "Keshik drum (damaged)", 16, "Wings of War", 16, "Animal furs", 20, "White oak", 16, "Leather scraps"},
        chronotes = {628},
        source    = {"Aerated sediment", "Ancient casket", "Keshik ger"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Morin khuur",
        level     = 76,
        xp        = 6066.7,
        mats      = {1, "Morin khuur (damaged)", 36, "Armadylean yellow", 32, "White oak"},
        chronotes = {628},
        source    = {"Aerated sediment", "Ancient casket", "Keshik ger"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Aviansie dreamcoat",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Aviansie dreamcoat (damaged)", 20, "Armadylean yellow", 30, "Samite silk", 22, "Animal furs"},
        chronotes = {666},
        source    = {"Aerated sediment", "Ancient casket", "Tailory debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Ceremonial plume",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Ceremonial plume (damaged)", 38, "Armadylean yellow", 34, "Goldrune", 1, "Phoenix feather"},
        chronotes = {666},
        source    = {"Aerated sediment", "Ancient casket", "Tailory debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Peacocking parasol",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Peacocking parasol (damaged)", 22, "Armadylean yellow", 30, "Samite silk", 20, "White oak"},
        chronotes = {666},
        source    = {"Aerated sediment", "Ancient casket", "Tailory debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Hawkeye lens multi-vision scope",
        level     = 85,
        xp        = 8944.4,
        mats      = {1, "Hawkeye lens multi-vision scope (damaged)", 40, "Stormguard steel", 34, "Orthenglass"},
        chronotes = {688},
        source    = {"Aerated sediment", "Ancient casket", "Weapons research debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Talon-3 razor wing",
        level     = 85,
        xp        = 8944.4,
        mats      = {1, "Talon-3 razor wing (damaged)", 40, "Aetherium alloy", 34, "Wings of War", 1, "Rope"},
        chronotes = {688},
        source    = {"Aerated sediment", "Ancient casket", "Weapons research debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Prototype gravimeter",
        level     = 91,
        xp        = 11277.8,
        mats      = {1, "Prototype gravimeter (damaged)", 34, "Quintessence", 20, "Leather scraps", 26, "Third Age iron"},
        chronotes = {742},
        source    = {"Aerated sediment", "Ancient casket", "Gravitron research debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Songbird recorder",
        level     = 91,
        xp        = 11277.8,
        mats      = {1, "Songbird recorder (damaged)", 44, "Stormguard steel", 36, "Orthenglass", 1, "Diamond"},
        chronotes = {742},
        source    = {"Aerated sediment", "Gravitron research debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Stormguard gerege",
        level     = 95,
        xp        = 14166.7,
        mats      = {1, "Stormguard gerege (damaged)", 36, "Stormguard steel", 28, "Wings of War", 20, "Goldrune"},
        chronotes = {778},
        source    = {"Aerated sediment", "Ancient casket", "Keshik tower debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Dayguard shield",
        level     = 95,
        xp        = 14166.7,
        mats      = {1, "Dayguard shield (damaged)", 36, "Stormguard steel", 28, "Wings of War", 20, "White oak"},
        chronotes = {778},
        source    = {"Aerated sediment", "Ancient casket", "Keshik tower debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Golem heart",
        level     = 98,
        xp        = 16666.7,
        mats      = {1, "Golem heart (damaged)", 34, "Aetherium alloy", 24, "Quintessence", 16, "Orthenglass", 16, "Soapstone"},
        chronotes = {826},
        source    = {"Aerated sediment", "Ancient casket", "Destroyed golem"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Golem instruction",
        level     = 98,
        xp        = 16666.7,
        mats      = {1, "Golem instruction (damaged)", 46, "Quintessence", 44, "Vellum", 1, "Black mushroom ink"},
        chronotes = {826},
        source    = {"Aerated sediment", "Ancient casket", "Destroyed golem"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Blackfire lance",
        level     = 103,
        xp        = 22166.7,
        mats      = {1, "Blackfire lance (damaged)", 50, "Aetherium alloy", 46, "Quintessence"},
        chronotes = {878},
        source    = {"Aerated sediment", "Ancient casket", "Keshik weapon rack"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Nightguard shield",
        level     = 103,
        xp        = 22166.7,
        mats      = {1, "Nightguard shield (damaged)", 30, "Stormguard steel", 36, "Wings of War", 30, "White oak"},
        chronotes = {878},
        source    = {"Aerated sediment", "Ancient casket", "Keshik weapon rack"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Flat cap",
        level     = 111,
        xp        = 32333.3,
        mats      = {1, "Flat cap (damaged)", 60, "Armadylean yellow", 54, "Samite silk"},
        chronotes = {1020},
        source    = {"Aerated sediment", "Ancient casket", "Flight research debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Night owl flight goggles",
        level     = 111,
        xp        = 32333.3,
        mats      = {1, "Night owl flight goggles (damaged)", 44, "Armadylean yellow", 40, "Leather scraps", 30, "Orthenglass"},
        chronotes = {1020},
        source    = {"Aerated sediment", "Ancient casket", "Flight research debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Prototype godbow",
        level     = 112,
        xp        = 33666.7,
        mats      = {1, "Prototype godbow (damaged)", 50, "Aetherium alloy", 34, "Quintessence", 34, "Wings of War"},
        chronotes = {1050},
        source    = {"Aerated sediment", "Aetherium forge", "Ancient casket"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Prototype godstaff",
        level     = 112,
        xp        = 33666.7,
        mats      = {1, "Prototype godstaff (damaged)", 50, "Aetherium alloy", 34, "Quintessence", 34, "Wings of War"},
        chronotes = {1050},
        source    = {"Aerated sediment", "Aetherium forge", "Ancient casket"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Prototype godsword",
        level     = 112,
        xp        = 33666.7,
        mats      = {1, "Prototype godsword (damaged)", 50, "Aetherium alloy", 34, "Wings of War", 34, "Goldrune"},
        chronotes = {1050},
        source    = {"Aerated sediment", "Aetherium forge", "Ancient casket"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Chuluu stone",
        level     = 118,
        xp        = 43333.3,
        mats      = {1, "Chuluu stone (damaged)", 40, "Aetherium alloy", 30, "Quintessence", 40, "Soapstone", 24, "Goldrune"},
        chronotes = {1174},
        source    = {"Aerated sediment", "Ancient casket", "Howl's workshop debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Quintessence counter",
        level     = 118,
        xp        = 43333.3,
        mats      = {1, "Quintessence counter (damaged)", 54, "Quintessence", 40, "Stormguard steel", 40, "White oak"},
        chronotes = {1174},
        source    = {"Aerated sediment", "Ancient casket", "Howl's workshop debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Spherical astrolabe",
        level     = 118,
        xp        = 43333.3,
        mats      = {1, "Spherical astrolabe (damaged)", 46, "Aetherium alloy", 40, "Armadylean yellow", 48, "Orthenglass"},
        chronotes = {1174},
        source    = {"Aerated sediment", "Ancient casket", "Howl's workshop debris"},
        itemtype  = "Items",
        cat       = "Armadylean",
        members   = true
    }, {
------------ Items - Bandosian ------------
        name      = "Ekeleshuun blinder mask",
        level     = 76,
        xp        = 6066.7,
        mats      = {1, "Ekeleshuun blinder mask (damaged)", 24, "Vulcanised rubber", 20, "Malachite green", 24, "Vellum"},
        chronotes = {628},
        source    = {"Ancient casket", "Earthen clay", "Gladiatorial goblin remains"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Narogoshuun 'Hob-da-Gob' ball",
        level     = 76,
        xp        = 6066.7,
        mats      = {1, "Narogoshuun 'Hob-da-Gob' ball (damaged)", 36, "Vulcanised rubber", 32, "Mark of the Kyzaj"},
        chronotes = {628},
        source    = {"Ancient casket", "Earthen clay", "Gladiatorial goblin remains"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Rekeshuun war tether",
        level     = 76,
        xp        = 6066.7,
        mats      = {1, "Rekeshuun war tether (damaged)", 20, "Warforged bronze", 22, "Vulcanised rubber", 26, "Leather scraps"},
        chronotes = {628},
        source    = {"Ancient casket", "Earthen clay", "Gladiatorial goblin remains"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Ogre Kyzaj axe",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Ogre Kyzaj axe (damaged)", 28, "Warforged bronze", 20, "Mark of the Kyzaj", 24, "Fossilised bone"},
        chronotes = {666},
        source    = {"Ancient casket", "Crucible stands debris", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Ork cleaver sword",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Ork cleaver sword (damaged)", 36, "Warforged bronze", 36, "Fossilised bone"},
        chronotes = {666},
        source    = {"Ancient casket", "Crucible stands debris", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Thorobshuun battle standard",
        level     = 83,
        xp        = 8166.7,
        mats      = {1, "Thorobshuun battle standard (damaged)", 16, "Mark of the Kyzaj", 22, "Malachite green", 16, "White oak", 20, "Samite silk"},
        chronotes = {684},
        source    = {"Ancient casket", "Earthen clay", "Goblin dorm debris"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Yurkolgokh stink grenade",
        level     = 83,
        xp        = 8166.7,
        mats      = {1, "Yurkolgokh stink grenade (damaged)", 38, "Yu'biusk clay", 36, "Vulcanised rubber", 1, "Weapon poison (3)"},
        chronotes = {684},
        source    = {"Earthen clay", "Goblin dorm debris"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "High priest crozier",
        level     = 89,
        xp        = 10500,
        mats      = {1, "High priest crozier (damaged)", 26, "Mark of the Kyzaj", 24, "Malachite green", 28, "Goldrune"},
        chronotes = {724},
        source    = {"Ancient casket", "Big High War God shrine", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "High priest mitre",
        level     = 89,
        xp        = 10500,
        mats      = {1, "High priest mitre (damaged)", 26, "Mark of the Kyzaj", 24, "Malachite green", 28, "Samite silk"},
        chronotes = {724},
        source    = {"Ancient casket", "Big High War God shrine", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "High priest orb",
        level     = 89,
        xp        = 10500,
        mats      = {1, "High priest orb (damaged)", 26, "Mark of the Kyzaj", 24, "Malachite green", 28, "Goldrune"},
        chronotes = {724},
        source    = {"Ancient casket", "Big High War God shrine", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Beastkeeper helm",
        level     = 94,
        xp        = 13333.3,
        mats      = {1, "Beastkeeper helm (damaged)", 16, "Warforged bronze", 24, "Vulcanised rubber", 20, "Animal furs", 24, "Fossilised bone"},
        chronotes = {776},
        source    = {"Ancient casket", "Earthen clay", "Yu'biusk animal pen"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Idithuun horn ring",
        level     = 94,
        xp        = 13333.3,
        mats      = {1, "Idithuun horn ring (damaged)", 40, "Yu'biusk clay", 44, "Vulcanised rubber"},
        chronotes = {776},
        source    = {"Ancient casket", "Earthen clay", "Yu'biusk animal pen"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "'Nosorog!' sculpture",
        level     = 94,
        xp        = 13333.3,
        mats      = {1, "'Nosorog!' sculpture (damaged)", 30, "Yu'biusk clay", 24, "Malachite green", 30, "Soapstone"},
        chronotes = {776},
        source    = {"Ancient casket", "Earthen clay", "Yu'biusk animal pen"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Garagorshuun anchor",
        level     = 97,
        xp        = 15833.3,
        mats      = {1, "Garagorshuun anchor (damaged)", 32, "Warforged bronze", 26, "Mark of the Kyzaj", 30, "Third Age iron"},
        chronotes = {810},
        source    = {"Earthen clay", "Goblin trainee remains"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Ourg megahitter",
        level     = 97,
        xp        = 15833.3,
        mats      = {1, "Ourg megahitter (damaged)", 20, "White oak", 20, "Leather scraps", 26, "Orthenglass", 22, "Malachite green"},
        chronotes = {810},
        source    = {"Ancient casket", "Earthen clay", "Goblin trainee remains"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Ourg tower/goblin cower shield",
        level     = 97,
        xp        = 15833.3,
        mats      = {1, "Ourg tower/goblin cower shield (damaged)", 20, "Mark of the Kyzaj", 26, "Third Age iron", 22, "Leather scraps", 20, "White oak"},
        chronotes = {810},
        source    = {"Ancient casket", "Earthen clay", "Goblin trainee remains"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Dorgeshuun spear",
        level     = 100,
        xp        = 18666.7,
        mats      = {1, "Dorgeshuun spear (damaged)", 50, "Warforged bronze", 42, "White oak"},
        chronotes = {844},
        source    = {"Ancient casket", "Earthen clay", "Kyzaj champion's boudoir"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "'Forged in War' sculpture",
        level     = 100,
        xp        = 18666.7,
        mats      = {1, "'Forged in War' sculpture (damaged)", 50, "Warforged bronze", 42, "Yu'biusk clay", 1, "Emerald"},
        chronotes = {844},
        source    = {"Ancient casket", "Earthen clay", "Kyzaj champion's boudoir"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Huzamogaarb chaos crown",
        level     = 104,
        xp        = 23333.3,
        mats      = {1, "Huzamogaarb chaos crown (damaged)", 44, "Warforged bronze", 34, "Third Age iron", 20, "Eye of Dagon"},
        chronotes = {894},
        source    = {"Ancient casket", "Earthen clay", "Warforge scrap pile"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Saragorgak star crown",
        level     = 104,
        xp        = 23333.3,
        mats      = {1, "Saragorgak star crown (damaged)", 44, "Warforged bronze", 34, "Third Age iron", 20, "Star of Saradomin"},
        chronotes = {894},
        source    = {"Ancient casket", "Earthen clay", "Warforge scrap pile"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Drogokishuun hook sword",
        level     = 110,
        xp        = 31000,
        mats      = {1, "Drogokishuun hook sword (damaged)", 44, "Warforged bronze", 36, "Malachite green", 32, "Fossilised bone"},
        chronotes = {1004},
        source    = {"Ancient casket", "Earthen clay", "Warforge weapon rack"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Hobgoblin mansticker",
        level     = 110,
        xp        = 31000,
        mats      = {1, "Hobgoblin mansticker (damaged)", 66, "Warforged bronze", 46, "Fossilised bone"},
        chronotes = {1004},
        source    = {"Ancient casket", "Earthen clay", "Warforge weapon rack"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Kal-i-kra chieftain crown",
        level     = 115,
        xp        = 38333.3,
        mats      = {1, "Kal-i-kra chieftain crown (damaged)", 66, "Yu'biusk clay", 60, "Animal furs"},
        chronotes = {1112},
        source    = {"Ancient casket", "Bandos's sanctum debris", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Kal-i-kra mace",
        level     = 115,
        xp        = 38333.3,
        mats      = {1, "Kal-i-kra mace (damaged)", 42, "Vulcanised rubber", 44, "Third Age iron", 40, "Fossilised bone"},
        chronotes = {1112},
        source    = {"Ancient casket", "Bandos's sanctum debris", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Kal-i-kra warhorn",
        level     = 115,
        xp        = 38333.3,
        mats      = {1, "Kal-i-kra warhorn (damaged)", 44, "Vulcanised rubber", 42, "Fossilised bone", 40, "Animal furs"},
        chronotes = {1112},
        source    = {"Ancient casket", "Bandos's sanctum debris", "Earthen clay"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Horogothgar cooking pot",
        level     = 119,
        xp        = 45000,
        mats      = {1, "Horogothgar cooking pot (damaged)", 60, "Yu'biusk clay", 38, "Malachite green", 40, "Soapstone"},
        chronotes = {1204},
        source    = {"Ancient casket", "Earthen clay", "Makeshift pie oven"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "'Da Boss Man' sculpture",
        level     = 119,
        xp        = 45000,
        mats      = {1, "'Da Boss Man' sculpture (damaged)", 50, "Yu'biusk clay", 44, "Malachite green", 44, "Soapstone"},
        chronotes = {1204},
        source    = {"Earthen clay", "Makeshift pie oven"},
        itemtype  = "Items",
        cat       = "Bandosian",
        members   = true
    }, {
------------ Items - Dragonkin ------------
        name      = "Pasaha",
        level     = 90,
        xp        = 10888.9,
        collector = "Sharrigan",
        mats      = {1, "Pasaha (damaged)", 40, "Felt", 38, "Goldrune"},
        chronotes = {726},
        source    = {"Varanusaur remains", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Ritual bell",
        level     = 90,
        xp        = 10888.9,
        collector = "Sharrigan",
        mats      = {1, "Ritual bell (damaged)", 40, "Goldrune", 38, "Compass rose"},
        chronotes = {726},
        source    = {"Varanusaur remains", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Kilaya",
        level     = 96,
        xp        = 15000,
        collector = "Sharrigan",
        mats      = {1, "Kilaya (damaged)", 46, "Dragon metal", 40, "Compass rose"},
        chronotes = {794},
        source    = {"Dragonkin reliquary", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Vazara",
        level     = 96,
        xp        = 15000,
        collector = "Sharrigan",
        mats      = {1, "Vazara (damaged)", 30, "Dragon metal", 28, "Compass rose", 28, "Goldrune"},
        chronotes = {794},
        source    = {"Dragonkin reliquary", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Death mask",
        level     = 99,
        xp        = 17500,
        collector = "Sharrigan",
        mats      = {1, "Death mask (damaged)", 56, "Orgone", 34, "Soapstone"},
        chronotes = {828},
        source    = {"Dragonkin coffin", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragonkin calendar",
        level     = 99,
        xp        = 17500,
        collector = "Sharrigan",
        mats      = {1, "Dragonkin calendar (damaged)", 34, "Orgone", 28, "Carbon black", 28, "Compass rose"},
        chronotes = {828},
        source    = {"Dragonkin coffin", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragonkin staff",
        level     = 99,
        xp        = 17500,
        collector = "Sharrigan",
        mats      = {1, "Dragonkin staff (damaged)", 56, "Orgone", 34, "Compass rose"},
        chronotes = {828},
        source    = {"Dragonkin coffin", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragon scalpel",
        level     = 101,
        xp        = 19833.3,
        collector = "Sharrigan",
        mats      = {1, "Dragon scalpel (damaged)", 52, "Dragon metal", 42, "Felt"},
        chronotes = {860},
        source    = {"Autopsy table", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Protective goggles",
        level     = 101,
        xp        = 19833.3,
        collector = "Sharrigan",
        mats      = {1, "Protective goggles (damaged)", 42, "Felt", 52, "Orthenglass"},
        chronotes = {860},
        source    = {"Autopsy table", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragon burner",
        level     = 102,
        xp        = 21000,
        collector = "Sharrigan",
        mats      = {1, "Dragon burner (damaged)", 52, "Dragon metal", 42, "Orgone"},
        chronotes = {862},
        source    = {"Experiment workbench", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Orthenglass flask",
        level     = 102,
        xp        = 21000,
        collector = "Sharrigan",
        mats      = {1, "Orthenglass flask (damaged)", 34, "Dragon metal", 60, "Orthenglass"},
        chronotes = {862},
        source    = {"Experiment workbench", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Meditation pipe",
        level     = 106,
        xp        = 25666.7,
        collector = "Sharrigan",
        mats      = {1, "Meditation pipe (damaged)", 60, "Orgone", 40, "Dragon metal"},
        chronotes = {912},
        source    = {"Aughra remains", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Personal totem",
        level     = 106,
        xp        = 25666.7,
        collector = "Sharrigan",
        mats      = {1, "Personal totem (damaged)", 48, "Orgone", 26, "Carbon black", 26, "Compass rose"},
        chronotes = {912},
        source    = {"Aughra remains", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Singing bowl",
        level     = 106,
        xp        = 25666.7,
        collector = "Sharrigan",
        mats      = {1, "Singing bowl (damaged)", 60, "Orgone", 40, "Dragon metal"},
        chronotes = {912},
        source    = {"Aughra remains", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Lingam stone",
        level     = 108,
        xp        = 28333.3,
        collector = "Sharrigan",
        mats      = {1, "Lingam stone (damaged)", 44, "Orgone", 30, "Carbon black", 32, "Compass rose"},
        chronotes = {958},
        source    = {"Moksha device", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Master control",
        level     = 108,
        xp        = 28333.3,
        collector = "Sharrigan",
        mats      = {1, "Master control (damaged)", 30, "Orgone", 32, "Carbon black", 44, "Compass rose"},
        chronotes = {958},
        source    = {"Moksha device", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Xolo hard hat",
        level     = 113,
        xp        = 35000,
        collector = "Sharrigan",
        mats      = {1, "Xolo hard hat (damaged)", 54, "Goldrune", 66, "Dragon metal"},
        chronotes = {1066},
        source    = {"Volcanic ash", "Xolo mine"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Xolo pickaxe",
        level     = 113,
        xp        = 35000,
        collector = "Sharrigan",
        mats      = {1, "Xolo pickaxe (damaged)", 36, "Goldrune", 50, "Dragon metal", 34, "Orgone"},
        chronotes = {1066},
        source    = {"Volcanic ash", "Xolo mine"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Xolo shield",
        level     = 119,
        xp        = 45000,
        collector = "Sharrigan",
        mats      = {1, "Xolo shield (damaged)", 52, "Goldrune", 44, "Orgone", 42, "Felt"},
        chronotes = {1204},
        source    = {"Volcanic ash", "Xolo remains"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Xolo spear",
        level     = 119,
        xp        = 45000,
        collector = "Sharrigan",
        mats      = {1, "Xolo spear (damaged)", 74, "Dragon metal", 64, "Orgone"},
        chronotes = {1204},
        source    = {"Volcanic ash", "Xolo remains"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Gold dish",
        level     = 120,
        xp        = 46666.7,
        collector = "Sharrigan",
        mats      = {1, "Gold dish (damaged)", 86, "Goldrune", 54, "Dragon metal"},
        chronotes = {1220},
        source    = {"Saurthen debris", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "'Raksha' idol",
        level     = 120,
        xp        = 46666.7,
        collector = "Sharrigan",
        mats      = {1, "'Raksha' idol (damaged)", 56, "Orgone", 44, "Dragon metal", 40, "Goldrune"},
        chronotes = {1220},
        source    = {"Saurthen debris", "Volcanic ash"},
        itemtype  = "Items",
        cat       = "Dragonkin",
        members   = true
    }, {
------------ Items - Saradominist ------------
        name      = "'Frying pan'",
        level     = 42,
        xp        = 1073.3,
        mats      = {1, "'Frying pan' (damaged)", 20, "Third Age iron", 24, "White marble"},
        chronotes = {392},
        source    = {"Ancient casket", "Prodromoi remains", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Hallowed lantern",
        level     = 42,
        xp        = 1073.3,
        mats      = {1, "Hallowed lantern (damaged)", 20, "Third Age iron", 24, "Keramos", 1, "White candle"},
        chronotes = {392},
        source    = {"Ancient casket", "Prodromoi remains", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Ceremonial unicorn ornament",
        level     = 48,
        xp        = 1493.3,
        mats      = {1, "Ceremonial unicorn ornament (damaged)", 26, "Keramos", 20, "Cobalt blue"},
        chronotes = {418},
        source    = {"Ancient casket", "Monoceros remains", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Ceremonial unicorn saddle",
        level     = 48,
        xp        = 1493.3,
        mats      = {1, "Ceremonial unicorn saddle (damaged)", 24, "Leather scraps", 22, "Cobalt blue"},
        chronotes = {418},
        source    = {"Ancient casket", "Monoceros remains", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Everlight harp",
        level     = 51,
        xp        = 1703.3,
        mats      = {1, "Everlight harp (damaged)", 30, "Everlight silvthril", 22, "White oak"},
        chronotes = {466},
        source    = {"Amphitheatre debris", "Ancient casket", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Everlight trumpet",
        level     = 51,
        xp        = 1703.3,
        mats      = {1, "Everlight trumpet (damaged)", 28, "Everlight silvthril", 24, "Goldrune"},
        chronotes = {466},
        source    = {"Amphitheatre debris", "Ancient casket", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Everlight violin",
        level     = 51,
        xp        = 1703.3,
        mats      = {1, "Everlight violin (damaged)", 16, "Star of Saradomin", 20, "White oak", 16, "Samite silk"},
        chronotes = {466},
        source    = {"Amphitheatre debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Folded-arm figurine (female)",
        level     = 56,
        xp        = 2053.3,
        mats      = {1, "Folded-arm figurine (female)(damaged)", 30, "White marble", 24, "Goldrune"},
        chronotes = {490},
        source    = {"Ancient casket", "Ceramics studio debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Folded-arm figurine (male)",
        level     = 56,
        xp        = 2053.3,
        mats      = {1, "Folded-arm figurine (male)(damaged)", 30, "White marble", 24, "Goldrune"},
        chronotes = {490},
        source    = {"Ceramics studio debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Dominion discus",
        level     = 61,
        xp        = 2566.7,
        mats      = {1, "Dominion discus (damaged)", 4, "Keramos", 28, "Star of Saradomin"},
        chronotes = {556},
        source    = {"Ancient casket", "Saltwater mud", "Stadio debris"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Dominion javelin",
        level     = 61,
        xp        = 2566.7,
        mats      = {1, "Dominion javelin (damaged)", 32, "Keramos", 30, "Third Age iron"},
        chronotes = {556},
        source    = {"Ancient casket", "Saltwater mud", "Stadio debris"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Dominion pelte shield",
        level     = 61,
        xp        = 2566.7,
        mats      = {1, "Dominion pelte shield (damaged)", 34, "Star of Saradomin", 28, "Samite silk"},
        chronotes = {556},
        source    = {"Ancient casket", "Saltwater mud", "Stadio debris"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Bronze Dominion medal",
        level     = 69,
        xp        = 4433.3,
        mats      = {1, "Bronze Dominion medal (damaged)", 36, "Everlight silvthril", 26, "Star of Saradomin", 1, "Bronze bar"},
        chronotes = {572},
        source    = {"Ancient casket", "Dominion Games podium", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Silver Dominion medal",
        level     = 69,
        xp        = 4433.3,
        mats      = {1, "Silver Dominion medal (damaged)", 36, "Everlight silvthril", 26, "Star of Saradomin", 1, "Silver bar"},
        chronotes = {572},
        source    = {"Ancient casket", "Dominion Games podium", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Dominion torch",
        level     = 69,
        xp        = 4433.3,
        mats      = {1, "Dominion torch (damaged)", 12, "Goldrune", 12, "Orthenglass", 20, "Everlight silvthril", 18, "Star of Saradomin"},
        chronotes = {572},
        source    = {"Ancient casket", "Dominion Games podium", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Decorative vase",
        level     = 72,
        xp        = 5133.3,
        mats      = {1, "Decorative vase (damaged)", 36, "White marble", 30, "Cobalt blue"},
        chronotes = {606},
        source    = {"Ancient casket", "Oikos studio debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Patera bowl",
        level     = 72,
        xp        = 5133.3,
        mats      = {1, "Patera bowl (damaged)", 36, "Keramos", 30, "Goldrune", 1, "Sapphire"},
        chronotes = {606},
        source    = {"Ancient casket", "Oikos studio debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Kantharos cup",
        level     = 72,
        xp        = 5133.3,
        mats      = {1, "Kantharos cup (damaged)", 30, "Everlight silvthril", 36, "Orthenglass", 1, "Sapphire"},
        chronotes = {606},
        source    = {"Ancient casket", "Oikos studio debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Dominarian device",
        level     = 84,
        xp        = 8555.6,
        mats      = {1, "Dominarian device (damaged)", 30, "Everlight silvthril", 22, "Keramos", 22, "Third Age iron", 1, "Clockwork"},
        chronotes = {686},
        source    = {"Ancient casket", "Oikos fishing hut remnants", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Fishing trident",
        level     = 84,
        xp        = 8555.6,
        mats      = {1, "Fishing trident (damaged)", 22, "Star of Saradomin", 30, "Third Age iron", 22, "Goldrune"},
        chronotes = {686},
        source    = {"Ancient casket", "Oikos fishing hut remnants", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Amphora",
        level     = 92,
        xp        = 11666.7,
        mats      = {1, "Amphora (damaged)", 34, "Everlight silvthril", 46, "Keramos"},
        chronotes = {744},
        source    = {"Acropolis debris", "Ancient casket", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Rod of Asclepius",
        level     = 92,
        xp        = 11666.7,
        mats      = {1, "Rod of Asclepius (damaged)", 30, "White marble", 24, "Star of Saradomin", 26, "Goldrune"},
        chronotes = {744},
        source    = {"Acropolis debris", "Ancient casket", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Kopis dagger",
        level     = 100,
        xp        = 18666.7,
        mats      = {1, "Kopis dagger (damaged)", 50, "Everlight silvthril", 42, "Leather scraps"},
        chronotes = {844},
        source    = {"Ancient casket", "Icyene weapon rack", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Xiphos short sword",
        level     = 100,
        xp        = 18666.7,
        mats      = {1, "Xiphos short sword (damaged)", 46, "Everlight silvthril", 46, "Leather scraps"},
        chronotes = {844},
        source    = {"Ancient casket", "Icyene weapon rack", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "'The Pride of Padosan' painting",
        level     = 105,
        xp        = 24500,
        mats      = {1, "'The Pride of Padosan' painting (damaged)", 52, "Cobalt blue", 16, "White oak", 16, "Samite silk", 16, "Vellum"},
        chronotes = {810},
        source    = {"Ancient casket", "Saltwater mud", "Stockpiled art"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "'Hallowed Be the Everlight' painting",
        level     = 105,
        xp        = 24500,
        mats      = {1, "'Hallowed Be the Everlight' painting (damaged)", 52, "Cobalt blue", 16, "White oak", 16, "Samite silk", 16, "Vellum"},
        chronotes = {910},
        source    = {"Ancient casket", "Saltwater mud", "Stockpiled art"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "'The Lord of Light' painting",
        level     = 105,
        xp        = 24500,
        mats      = {1, "'The Lord of Light' painting (damaged)", 52, "Cobalt blue", 16, "White oak", 16, "Samite silk", 16, "Vellum"},
        chronotes = {910},
        source    = {"Ancient casket", "Saltwater mud", "Stockpiled art"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "'The Enlightened Soul' scroll",
        level     = 109,
        xp        = 29666.7,
        mats      = {1, "'The Enlightened Soul' scroll (damaged)", 50, "Star of Saradomin", 60, "Vellum"},
        chronotes = {988},
        source    = {"Ancient casket", "Bibliotheke debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "'The Eudoxian Elements' tablet",
        level     = 109,
        xp        = 29666.7,
        mats      = {1, "'The Eudoxian Elements' tablet (damaged)", 60, "White marble", 50, "Goldrune"},
        chronotes = {988},
        source    = {"Ancient casket", "Bibliotheke debris", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Kontos lance",
        level     = 117,
        xp        = 41666.7,
        mats      = {1, "Kontos lance (damaged)", 70, "Everlight silvthril", 62, "Samite silk"},
        chronotes = {1158},
        source    = {"Ancient casket", "Optimatoi remains", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Doru spear",
        level     = 117,
        xp        = 41666.7,
        mats      = {1, "Doru spear (damaged)", 70, "Everlight silvthril", 62, "White oak"},
        chronotes = {1158},
        source    = {"Ancient casket", "Optimatoi remains", "Saltwater mud"},
        itemtype  = "Items",
        cat       = "Saradominist",
        members   = true
    }, {
------------ Items - Zamorakian ------------
        name      = "Hookah pipe",
        level     = 20,
        xp        = 574.4,
        mats      = {1, "Hookah pipe (damaged)", 10, "Third Age iron", 12, "Goldrune", 8, "Orthenglass"},
        chronotes = {250},
        source    = {"Ancient casket", "Fiery brimstone", "Lodge bar storage"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Opulent wine goblet",
        level     = 20,
        xp        = 574.4,
        mats      = {1, "Opulent wine goblet (damaged)", 14, "Third Age iron", 16, "Goldrune"},
        chronotes = {250},
        source    = {"Ancient casket", "Fiery brimstone", "Lodge bar storage"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Crest of Dagon",
        level     = 24,
        xp        = 646.2,
        mats      = {1, "Crest of Dagon (damaged)", 14, "Goldrune", 18, "Orthenglass"},
        chronotes = {272},
        source    = {"Ancient casket", "Fiery brimstone", "Lodge art storage"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "'Disorder' painting",
        level     = 24,
        xp        = 646.2,
        mats      = {1, "'Disorder' painting (damaged)", 6, "Samite silk", 6, "White oak", 6, "Vellum", 14, "Cadmium red"},
        chronotes = {272},
        source    = {"Ancient casket", "Fiery brimstone", "Lodge art storage"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Imp mask",
        level     = 29,
        xp        = 735.9,
        mats      = {1, "Imp mask (damaged)", 10, "Leather scraps", 10, "Chaotic brimstone", 12, "Demonhide"},
        chronotes = {282},
        source    = {"Ancient casket", "Cultist footlocker", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Lesser demon mask",
        level     = 29,
        xp        = 735.9,
        mats      = {1, "Lesser demon mask (damaged)", 6, "Leather scraps", 8, "Chaotic brimstone", 12, "Demonhide", 6, "Cadmium red"},
        chronotes = {282},
        source    = {"Ancient casket", "Cultist footlocker", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Greater demon mask",
        level     = 29,
        xp        = 735.9,
        mats      = {1, "Greater demon mask (damaged)", 6, "Third Age iron", 6, "Leather scraps", 8, "Chaotic brimstone", 12, "Demonhide"},
        chronotes = {282},
        source    = {"Ancient casket", "Cultist footlocker", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Order of Dis robes",
        level     = 36,
        xp        = 861.5,
        mats      = {1, "Order of Dis robes (damaged)", 16, "Samite silk", 10, "Cadmium red", 14, "Eye of Dagon"},
        chronotes = {352},
        source    = {"Fiery brimstone", "Sacrificial altar"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Ritual dagger",
        level     = 36,
        xp        = 861.5,
        mats      = {1, "Ritual dagger (damaged)", 16, "Goldrune", 24, "Hellfire metal", 1, "Ruby"},
        chronotes = {352},
        source    = {"Ancient casket", "Fiery brimstone", "Sacrificial altar"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Branding iron",
        level     = 45,
        xp        = 1283.3,
        mats      = {1, "Branding iron (damaged)", 14, "Third Age iron", 12, "Eye of Dagon", 20, "Hellfire metal"},
        chronotes = {412},
        source    = {"Ancient casket", "Dis dungeon debris", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Manacles",
        level     = 45,
        xp        = 1283.3,
        mats      = {1, "Manacles (damaged)", 14, "Third Age iron", 18, "Chaotic brimstone", 14, "Eye of Dagon"},
        chronotes = {412},
        source    = {"Ancient casket", "Dis dungeon debris", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "'The Lake of Fire' painting",
        level     = 65,
        xp        = 3500,
        mats      = {1, "'The Lake of Fire' painting (damaged)", 10, "Samite silk", 10, "White oak", 10, "Vellum", 34, "Cadmium red"},
        chronotes = {578},
        source    = {"Ancient casket", "Fiery brimstone", "Infernal art"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "'Lust' metal sculpture",
        level     = 65,
        xp        = 3500,
        mats      = {1, "'Lust' metal sculpture (damaged)", 16, "Third Age iron", 24, "Eye of Dagon", 24, "Goldrune", 1, "Ruby"},
        chronotes = {578},
        source    = {"Ancient casket", "Fiery brimstone", "Infernal art"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Chaos star",
        level     = 68,
        xp        = 4200,
        mats      = {1, "Chaos star (damaged)", 28, "Chaotic brimstone", 36, "Hellfire metal"},
        chronotes = {584},
        source    = {"Ancient casket", "Fiery brimstone", "Shakroth remains"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Spiked dog collar",
        level     = 68,
        xp        = 4200,
        mats      = {1, "Spiked dog collar (damaged)", 24, "Third Age iron", 24, "Leather scraps", 16, "Chaotic brimstone"},
        chronotes = {584},
        source    = {"Ancient casket", "Fiery brimstone", "Shakroth remains"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Larupia trophy",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Larupia trophy (damaged)", 18, "Cadmium red", 28, "Animal furs", 26, "Orthenglass"},
        chronotes = {666},
        source    = {"Ancient casket", "Animal trophies", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Lion trophy",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Lion trophy (damaged)", 18, "Cadmium red", 28, "Animal furs", 26, "White oak"},
        chronotes = {666},
        source    = {"Ancient casket", "Animal trophies", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "She-wolf trophy",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "She-wolf trophy (damaged)", 26, "Chaotic brimstone", 18, "Cadmium red", 28, "Animal furs"},
        chronotes = {666},
        source    = {"Ancient casket", "Animal trophies", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "'Pandemonium' tapestry",
        level     = 89,
        xp        = 10500,
        mats      = {1, "'Pandemonium' tapestry (damaged)", 12, "White oak", 12, "Samite silk", 12, "Vellum", 42, "Cadmium red"},
        chronotes = {724},
        source    = {"Ancient casket", "Dis overspill", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "'Torment' metal sculpture",
        level     = 89,
        xp        = 10500,
        mats      = {1, "'Torment' metal sculpture (damaged)", 20, "Eye of Dagon", 20, "Third Age iron", 38, "Hellfire metal"},
        chronotes = {724},
        source    = {"Ancient casket", "Dis overspill", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Hellfire haladie",
        level     = 98,
        xp        = 16666.7,
        mats      = {1, "Hellfire haladie (damaged)", 44, "Hellfire metal", 26, "Third Age iron", 20, "Leather scraps"},
        chronotes = {826},
        source    = {"Ancient casket", "Byzroth remains", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Hellfire katar",
        level     = 98,
        xp        = 16666.7,
        mats      = {1, "Hellfire katar (damaged)", 50, "Hellfire metal", 40, "Leather scraps"},
        chronotes = {826},
        source    = {"Ancient casket", "Byzroth remains", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Hellfire zaghnal",
        level     = 98,
        xp        = 16666.7,
        mats      = {1, "Hellfire zaghnal (damaged)", 38, "Hellfire metal", 26, "White oak", 26, "Orthenglass"},
        chronotes = {826},
        source    = {"Ancient casket", "Byzroth remains", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "'Possession' metal sculpture",
        level     = 104,
        xp        = 23333.3,
        mats      = {1, "'Possession' metal sculpture (damaged)", 24, "Eye of Dagon", 30, "Chaotic brimstone", 44, "Third Age iron"},
        chronotes = {894},
        source    = {"Ancient casket", "Fiery brimstone", "Hellfire forge"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Trishula",
        level     = 104,
        xp        = 23333.3,
        mats      = {1, "Trishula (damaged)", 48, "Hellfire metal", 30, "Eye of Dagon", 20, "Third Age iron"},
        chronotes = {894},
        source    = {"Ancient casket", "Fiery brimstone", "Hellfire forge"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Tsutsaroth piercing",
        level     = 104,
        xp        = 23333.3,
        mats      = {1, "Tsutsaroth piercing (damaged)", 44, "Hellfire metal", 30, "Chaotic brimstone", 24, "Cadmium red"},
        chronotes = {894},
        source    = {"Ancient casket", "Fiery brimstone", "Hellfire forge"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Chaos Elemental trophy",
        level     = 110,
        xp        = 31000,
        mats      = {1, "Chaos Elemental trophy (damaged)", 52, "Chaotic brimstone", 30, "White oak", 30, "Hellfire metal"},
        chronotes = {1004},
        source    = {"Ancient casket", "Chthonian trophies", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Virius trophy",
        level     = 110,
        xp        = 31000,
        mats      = {1, "Virius trophy (damaged)", 44, "Demonhide", 34, "White oak", 34, "Orthenglass"},
        chronotes = {1004},
        source    = {"Ancient casket", "Chthonian trophies", "Fiery brimstone"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Tsutsaroth helm",
        level     = 116,
        xp        = 40000,
        mats      = {1, "Tsutsaroth helm (damaged)", 50, "Hellfire metal", 40, "Eye of Dagon", 40, "Goldrune"},
        chronotes = {1142},
        source    = {"Ancient casket", "Fiery brimstone", "Tsutsaroth remains"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Tsutsaroth pauldron",
        level     = 116,
        xp        = 40000,
        mats      = {1, "Tsutsaroth pauldron (damaged)", 40, "Hellfire metal", 50, "Goldrune", 40, "Eye of Dagon"},
        chronotes = {1142},
        source    = {"Ancient casket", "Fiery brimstone", "Tsutsaroth remains"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Tsutsaroth urumi",
        level     = 116,
        xp        = 40000,
        mats      = {1, "Tsutsaroth urumi (damaged)", 50, "Hellfire metal", 40, "Eye of Dagon", 40, "Third Age iron"},
        chronotes = {1142},
        source    = {"Ancient casket", "Fiery brimstone", "Tsutsaroth remains"},
        itemtype  = "Items",
        cat       = "Zamorakian",
        members   = true
    }, {
------------ Items - Zarosian ------------
        name      = "Venator dagger",
        level     = 5,
        xp        = 305.1,
        mats      = {1, "Venator dagger (damaged)", 16, "Third Age iron", 12, "Zarosian insignia"},
        chronotes = {206},
        source    = {"Ancient casket", "Ancient gravel", "Venator remains"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Venator light crossbow",
        level     = 5,
        xp        = 305.1,
        mats      = {1, "Venator light crossbow (damaged)", 12, "Third Age iron", 16, "Zarosian insignia"},
        chronotes = {206},
        source    = {"Ancient casket", "Ancient gravel", "Venator remains"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Legionary gladius",
        level     = 12,
        xp        = 430.8,
        mats      = {1, "Legionary gladius (damaged)", 10, "Third Age iron", 6, "Zarosian insignia", 12, "Imperial steel"},
        chronotes = {220},
        source    = {"Ancient casket", "Ancient gravel", "Legionary remains"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Legionary square shield",
        level     = 12,
        xp        = 430.8,
        mats      = {1, "Legionary square shield (damaged)", 8, "Third Age iron", 8, "Zarosian insignia", 12, "Imperial steel"},
        chronotes = {220},
        source    = {"Ancient casket", "Ancient gravel", "Legionary remains"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Primis Elementis standard",
        level     = 12,
        xp        = 430.8,
        mats      = {1, "Primis Elementis standard (damaged)", 16, "Samite silk", 12, "Third Age iron"},
        chronotes = {220},
        source    = {"Ancient casket", "Ancient gravel", "Legionary remains"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Zaros effigy",
        level     = 17,
        xp        = 520.5,
        mats      = {1, "Zaros effigy (damaged)", 8, "Samite silk", 10, "White oak", 12, "Zarosian insignia"},
        chronotes = {244},
        source    = {"Ancient casket", "Ancient gravel", "Castra debris"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Zarosian training dummy",
        level     = 17,
        xp        = 520.5,
        mats      = {1, "Zarosian training dummy (damaged)", 16, "Third Age iron", 14, "White oak"},
        chronotes = {244},
        source    = {"Ancient casket", "Ancient gravel", "Castra debris"},
        itemtype  = "Items",
        cat       = "Zarosian"
    }, {
        name      = "Legatus Maximus figurine",
        level     = 25,
        xp        = 664.1,
        mats      = {1, "Legatus Maximus figurine (damaged)", 8, "Goldrune", 14, "Zarosian insignia", 10, "Ancient vis"},
        chronotes = {274},
        source    = {"Administratum debris", "Ancient casket", "Ancient gravel"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Solem in Umbra' painting",
        level     = 25,
        xp        = 664.1,
        mats      = {1, "'Solem in Umbra' painting (damaged)", 8, "Samite silk", 10, "White oak", 14, "Tyrian purple"},
        chronotes = {274},
        source    = {"Administratum debris", "Ancient casket"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Ancient timepiece",
        level     = 47,
        xp        = 1423.3,
        mats      = {1, "Ancient timepiece (damaged)", 12, "Goldrune", 16, "Imperial steel", 18, "Ancient vis"},
        chronotes = {416},
        source    = {"Ancient casket", "Ancient gravel", "Praesidio remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Legatus pendant",
        level     = 47,
        xp        = 1423.3,
        mats      = {1, "Legatus pendant (damaged)", 16, "Third Age iron", 18, "Goldrune", 12, "Ancient vis", 1, "Dragonstone"},
        chronotes = {416},
        source    = {"Ancient casket", "Ancient gravel", "Praesidio remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Pontifex signet ring",
        level     = 58,
        xp        = 2193.3,
        mats      = {1, "Pontifex signet ring (damaged)", 16, "Third Age iron", 18, "Goldrune", 22, "Ancient vis", 1, "Dragonstone"},
        chronotes = {508},
        source    = {"Ancient casket", "Ancient gravel", "Carcerem debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Incite Fear' spell scroll",
        level     = 58,
        xp        = 2193.3,
        mats      = {1, "'Incite Fear' spell scroll (damaged)", 20, "Vellum", 18, "Ancient vis", 18, "Blood of Orcus"},
        chronotes = {508},
        source    = {"Ancient gravel", "Carcerem debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Ceremonial mace",
        level     = 74,
        xp        = 5600,
        mats      = {1, "Ceremonial mace (damaged)", 20, "Imperial steel", 20, "Third Age iron", 28, "Goldrune"},
        chronotes = {624},
        source    = {"Ancient casket", "Ancient gravel", "Kharid-et chapel debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Consensus ad Idem' painting",
        level     = 74,
        xp        = 5600,
        mats      = {1, "'Consensus ad Idem' painting", 10, "White oak", 10, "Samite silk", 50, "Tyrian purple"},
        chronotes = {638},
        source    = {"Ancient casket", "Ancient gravel", "Kharid-et chapel debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Pontifex Maximus figurine",
        level     = 74,
        xp        = 5600,
        mats      = {1, "Pontifex Maximus figurine (damaged)", 24, "Zarosian insignia", 16, "Ancient vis", 28, "Goldrune", 1, "Dragonstone"},
        chronotes = {624},
        source    = {"Ancient casket", "Ancient gravel", "Kharid-et chapel debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Pontifex censer",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Pontifex censer (damaged)", 20, "Third Age iron", 20, "Ancient vis", 32, "Goldrune", 1, "Dragonstone"},
        chronotes = {666},
        source    = {"Ancient gravel", "Pontifex remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Pontifex crozier",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Pontifex crozier (damaged)", 20, "Imperial steel", 20, "Zarosian insignia", 32, "Goldrune"},
        chronotes = {666},
        source    = {"Ancient casket", "Ancient gravel", "Pontifex remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Pontifex mitre",
        level     = 81,
        xp        = 7388.9,
        mats      = {1, "Pontifex mitre (damaged)", 32, "Samite silk", 20, "Ancient vis", 20, "Zarosian insignia"},
        chronotes = {666},
        source    = {"Ancient casket", "Ancient gravel", "Pontifex remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Necromantic focus",
        level     = 86,
        xp        = 9333.3,
        mats      = {1, "Necromantic focus (damaged)", 20, "Imperial steel", 26, "Blood of Orcus", 30, "Ancient vis"},
        chronotes = {704},
        source    = {"Ancient casket", "Ancient gravel", "Orcus altar"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Exsanguinate' spell scroll",
        level     = 86,
        xp        = 9333.3,
        mats      = {1, "'Exsanguinate' spell scroll (damaged)", 40, "Vellum", 36, "Blood of Orcus"},
        chronotes = {704},
        source    = {"Ancient casket", "Ancient gravel", "Orcus altar"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Zarosian ewer",
        level     = 93,
        xp        = 12500,
        mats      = {1, "Zarosian ewer (damaged)", 52, "Third Age iron", 30, "Zarosian insignia"},
        chronotes = {760},
        source    = {"Ancient casket", "Ancient gravel", "Armarium debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Zarosian stein",
        level     = 93,
        xp        = 12500,
        mats      = {1, "Zarosian stein (damaged)", 16, "Third Age iron", 36, "Imperial steel", 30, "Zarosian insignia"},
        chronotes = {760},
        source    = {"Ancient casket", "Ancient gravel", "Armarium debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Smoke Cloud' spell scroll",
        level     = 100,
        xp        = 18666.7,
        mats      = {1, "'Smoke Cloud' spell scroll (damaged)", 40, "Vellum", 20, "Ancient vis", 32, "Blood of Orcus"},
        chronotes = {844},
        source    = {"Ancient casket", "Ancient gravel", "Culinarum debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Vigorem vial",
        level     = 100,
        xp        = 18666.7,
        mats      = {1, "Vigorem vial (damaged)", 54, "Imperial steel", 38, "Ancient vis", 1, "Molten glass"},
        chronotes = {844},
        source    = {"Ancient casket", "Ancient gravel", "Culinarum debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Ancient magic tablet",
        level     = 107,
        xp        = 27000,
        mats      = {1, "Ancient magic tablet (damaged)", 40, "Ancient vis", 64, "Blood of Orcus"},
        chronotes = {942},
        source    = {"Ancient casket", "Ancient gravel", "Ancient magick munitions"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Portable phylactery",
        level     = 107,
        xp        = 27000,
        mats      = {1, "Portable phylactery (damaged)", 48, "Imperial steel", 36, "Blood of Orcus", 20, "Ancient vis"},
        chronotes = {942},
        source    = {"Ancient casket", "Ancient gravel", "Ancient magick munitions"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Animate Dead' spell scroll",
        level     = 107,
        xp        = 27000,
        mats      = {1, "'Animate Dead' spell scroll (damaged)", 40, "Vellum", 24, "Ancient vis", 40, "Blood of Orcus"},
        chronotes = {942},
        source    = {"Ancient casket", "Ancient gravel", "Ancient magick munitions"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Praetorian hood",
        level     = 114,
        xp        = 36666.7,
        mats      = {1, "Praetorian hood (damaged)", 36, "Ancient vis", 48, "Samite silk", 40, "Zarosian insignia", 30, "Death rune"},
        chronotes = {1096},
        source    = {"Ancient casket", "Ancient gravel", "Praetorian remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Praetorian robes",
        level     = 114,
        xp        = 36666.7,
        mats      = {1, "Praetorian robes (damaged)", 30, "Ancient vis", 54, "Samite silk", 40, "Zarosian insignia", 50, "Death rune"},
        chronotes = {1096},
        source    = {"Ancient casket", "Ancient gravel", "Praetorian remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Praetorian staff",
        level     = 114,
        xp        = 36666.7,
        mats      = {1, "Praetorian staff (damaged)", 36, "Imperial steel", 58, "Ancient vis", 30, "Zarosian insignia", 100, "Death rune"},
        chronotes = {1096},
        source    = {"Ancient casket", "Ancient gravel", "Praetorian remains"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Ancient globe",
        level     = 118,
        xp        = 43333.3,
        mats      = {1, "Ancient globe (damaged)", 20, "White oak", 54, "Tyrian purple", 60, "Ancient vis"},
        chronotes = {1174},
        source    = {"Ancient casket", "Ancient gravel", "War table debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Battle plans",
        level     = 118,
        xp        = 43333.3,
        mats      = {1, "Battle plans (damaged)", 40, "Vellum", 60, "Tyrian purple", 34, "Ancient vis"},
        chronotes = {1174},
        source    = {"Ancient casket", "Ancient gravel", "War table debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "'Prima Legio' painting",
        level     = 118,
        xp        = 43333.3,
        mats      = {1, "'Prima Legio' painting (damaged)", 20, "White oak", 20, "Samite silk", 74, "Tyrian purple", 20, "Zarosian insignia"},
        chronotes = {1174},
        source    = {"Ancient casket", "Ancient gravel", "War table debris"},
        itemtype  = "Items",
        cat       = "Zarosian",
        members   = true
    }, {
------------ Items - Miscellaneous ------------
        name      = "Tetracompass (unpowered)",
        level     = 50,
        xp        = 2065,
        mats      = {1, "Tetracompass piece (left)", 1, "Tetracompass piece (right)", 1, "Tetracompass piece (dial)", 1, "Tetracompass piece (needle)", 30, "Malachite green", 30, "Cadmium red", 30, "Cobalt blue", 30, "Armadylean yellow", 30, "Tyrian purple"},
        itemtype  = "Items",
        cat       = "Miscellaneous",
        members   = true
    }, {
        name      = "Wingsuit v1",
        level     = 76,
        xp        = 10000,
        mats      = {1, "Wingsuit v1 (damaged)", 40, "Samite silk", 20, "Leather scraps", 9, "Stormguard steel", 1, "Armadylean yellow"},
        itemtype  = "Items",
        cat       = "Miscellaneous",
        members   = true
    }, {
        name      = "Spear of Annihilation with shaft",
        level     = 115,
        xp        = 38333.3,
        mats      = {1, "Spear of Annihilation tip", 500, "Third Age iron", 500, "White oak", 300, "Goldrune"},
        itemtype  = "Items",
        cat       = "Miscellaneous",
        members   = true
    }, {
        name      = "Spear of Annihilation with shaft + spokes",
        level     = 115,
        xp        = 38333.3,
        mats      = {1, "Spear of Annihilation with shaft", 500, "Aetherium alloy", 500, "Warforged bronze", 5, "Chaotic spike"},
        itemtype  = "Items",
        cat       = "Miscellaneous",
        members   = true
    }, {
        name      = "Spear of Annihilation",
        level     = 115,
        xp        = 38333.3,
        mats      = {1, "Spear of Annihilation with shaft + spokes", 500, "Vulcanised rubber", 500, "Malachite green", 500, "Goldrune"},
        itemtype  = "Items",
        cat       = "Miscellaneous",
        members   = true
    }, {
------------ Collections - Armadylean ------------
        name      = "Armadylean I",
        level     = 81,
        xp        = 54366.9,
        collector = "Lowse",
        mats      = {1, "Avian song-egg player", 1, "Aviansie dreamcoat", 1, "Ceremonial plume", 1, "Ikovian gerege", 1, "Keshik drum", 1, "Morin khuur", 1, "Peacocking parasol", 1, "Toy glider", 1, "Toy war golem"},
        matsrc    = {1, "Avian song-egg player (damaged)", 1, "Aviansie dreamcoat (damaged)", 1, "Ceremonial plume (damaged)", 1, "Ikovian gerege (damaged)", 1, "Keshik drum (damaged)", 1, "Morin khuur (damaged)", 1, "Peacocking parasol (damaged)", 1, "Toy glider (damaged)", 1, "Toy war golem (damaged)", 38, "Animal furs", 148, "Armadylean yellow", 1, "Clockwork", 1, "Diamond", 34, "Goldrune", 16, "Leather scraps", 1, "Phoenix feather", 60, "Samite silk", 72, "Stormguard steel", 72, "Third Age iron", 132, "White oak", 46, "Wings of War"},
        chronotes = {5688, 5688},
        relic     = "King Oberon's moonshroom spores",
        reward    = {50, "Torn blueprint fragments (Howl's workshop)"},
        itemtype  = "Collections",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Museum - Armadylean I",
        level     = 81,
        xp        = 54366.9,
        collector = "Velucia",
        mats      = {1, "Avian song-egg player", 1, "Aviansie dreamcoat", 1, "Ceremonial plume", 1, "Ikovian gerege", 1, "Keshik drum", 1, "Morin khuur", 1, "Peacocking parasol", 1, "Toy glider", 1, "Toy war golem"},
        matsrc    = {1, "Avian song-egg player (damaged)", 1, "Aviansie dreamcoat (damaged)", 1, "Ceremonial plume (damaged)", 1, "Ikovian gerege (damaged)", 1, "Keshik drum (damaged)", 1, "Morin khuur (damaged)", 1, "Peacocking parasol (damaged)", 1, "Toy glider (damaged)", 1, "Toy war golem (damaged)", 38, "Animal furs", 148, "Armadylean yellow", 1, "Clockwork", 1, "Diamond", 34, "Goldrune", 16, "Leather scraps", 1, "Phoenix feather", 60, "Samite silk", 72, "Stormguard steel", 72, "Third Age iron", 132, "White oak", 46, "Wings of War"},
        chronotes = {5688, 7110},
        itemtype  = "Collections",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Armadylean II",
        level     = 98,
        xp        = 102111.2,
        collector = "Lowse",
        mats      = {1, "Dayguard shield", 1, "Golem heart", 1, "Golem instruction", 1, "Hawkeye lens multi-vision scope", 1, "Prototype gravimeter", 1, "Songbird recorder", 1, "Stormguard gerege", 1, "Talon-3 razor wing"},
        matsrc    = {1, "Dayguard shield (damaged)", 1, "Golem heart (damaged)", 1, "Golem instruction (damaged)", 1, "Hawkeye lens multi-vision scope (damaged)", 1, "Prototype gravimeter (damaged)", 1, "Songbird recorder (damaged)", 1, "Stormguard gerege (damaged)", 1, "Talon-3 razor wing (damaged)", 74, "Aetherium alloy", 1, "Black mushroom ink", 1, "Diamond", 20, "Goldrune",20, "Leather scraps", 86, "Orthenglass", 1, "Rope", 104, "Quintessence", 16, "Soapstone", 156, "Stormguard steel", 26, "Third Age iron", 44, "Vellum", 90, "Wings of War", 20, "White oak"},
        chronotes = {6068, 6068},
        reward    = {75, "Torn blueprint fragments (Howl's workshop)"},
        itemtype  = "Collections",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Museum - Armadylean II",
        level     = 98,
        xp        = 102111.2,
        collector = "Velucia",
        mats      = {1, "Dayguard shield", 1, "Golem heart", 1, "Golem instruction", 1, "Hawkeye lens multi-vision scope", 1, "Prototype gravimeter", 1, "Songbird recorder", 1, "Stormguard gerege", 1, "Talon-3 razor wing"},
        matsrc    = {1, "Dayguard shield (damaged)", 1, "Golem heart (damaged)", 1, "Golem instruction (damaged)", 1, "Hawkeye lens multi-vision scope (damaged)", 1, "Prototype gravimeter (damaged)", 1, "Songbird recorder (damaged)", 1, "Stormguard gerege (damaged)", 1, "Talon-3 razor wing (damaged)", 74, "Aetherium alloy", 1, "Black mushroom ink", 1, "Diamond", 20, "Goldrune", 20, "Leather scraps", 86, "Orthenglass", 104, "Quintessence", 1, "Rope", 16, "Soapstone", 156, "Stormguard steel", 26, "Third Age iron", 44, "Vellum", 20, "White oak", 90, "Wings of War"},
        chronotes = {6068, 7585},
        itemtype  = "Collections",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Armadylean III",
        level     = 118,
        xp        = 340000,
        collector = "Lowse",
        mats      = {1, "Blackfire lance", 1, "Chuluu stone", 1, "Flat cap", 1, "Night owl flight goggles", 1, "Nightguard shield", 1, "Prototype godbow", 1, "Prototype godstaff", 1, "Prototype godsword", 1, "Quintessence counter", 1, "Spherical astrolabe"},
        matsrc    = {1, "Blackfire lance (damaged)", 1, "Chuluu stone (damaged)", 1, "Flat cap (damaged)", 1, "Night owl flight goggles (damaged)", 1, "Nightguard shield (damaged)", 1, "Prototype godbow (damaged)", 1, "Prototype godstaff (damaged)", 1, "Prototype godsword (damaged)", 1, "Quintessence counter (damaged)", 1, "Spherical astrolabe (damaged)", 286, "Aetherium alloy", 144, "Armadylean yellow", 92, "Goldrune", 40, "Leather scraps", 78, "Orthenglass", 164, "Quintessence", 54, "Samite silk", 40, "Soapstone", 70, "Stormguard steel", 70, "White oak", 138, "Wings of War"},
        chronotes = {10468, 10468},
        relic     = "Howl's Thinking Cap",
        reward    = {150, "Torn blueprint fragments (Howl's workshop)"},
        itemtype  = "Collections",
        cat       = "Armadylean",
        members   = true
    }, {
        name      = "Museum - Armadylean III",
        level     = 118,
        xp        = 340000,
        collector = "Velucia",
        mats      = {1, "Blackfire lance", 1, "Chuluu stone", 1, "Flat cap", 1, "Night owl flight goggles", 1, "Nightguard shield", 1, "Prototype godbow", 1, "Prototype godstaff", 1, "Prototype godsword", 1, "Quintessence counter", 1, "Spherical astrolabe"},
        matsrc    = {1, "Blackfire lance (damaged)", 1, "Nightguard shield (damaged)", 1, "Flat cap (damaged)", 1, "Night owl flight goggles (damaged)", 1, "Prototype godbow (damaged)", 1, "Prototype godstaff (damaged)", 1, "Prototype godsword (damaged)", 1, "Chuluu stone (damaged)", 1, "Quintessence counter (damaged)", 1, "Spherical astrolabe (damaged)", 286, "Aetherium alloy", 144, "Armadylean yellow", 92, "Goldrune", 40, "Leather scraps", 78, "Orthenglass", 164, "Quintessence", 54, "Samite silk", 40, "Soapstone", 70, "Stormguard steel", 70, "White oak", 138, "Wings of War"},
        chronotes = {10468, 13085},
        itemtype  = "Collections",
        cat       = "Armadylean",
        members   = true
    }, {
------------ Collections - Bandosian ------------
        name      = "Green Gobbo Goodies I",
        level     = 83,
        xp        = 34533.5,
        collector = "General Wartface",
        mats      = {1, "Ekeleshuun blinder mask", 1, "Narogoshuun 'Hob-da-Gob' ball", 1, "Rekeshuun war tether", 1, "Thorobshuun battle standard", 1, "Yurkolgokh stink grenade"},
        matsrc    = {1, "Ekeleshuun blinder mask (damaged)", 1, "Narogoshuun 'Hob-da-Gob' ball (damaged)", 1, "Rekeshuun war tether (damaged)", 1, "Thorobshuun battle standard (damaged)", 1, "Yurkolgokh stink grenade (damaged)", 26, "Leather scraps", 42, "Malachite green", 48, "Mark of the Kyzaj", 20, "Samite silk", 24, "Vellum", 118, "Vulcanised rubber", 20, "Warforged bronze", 1, "Weapon poison (3)", 16, "White oak", 38, "Yu'biusk clay"},
        chronotes = {3252, 3252},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Museum - Bandosian I",
        level     = 89,
        xp        = 80811.3,
        collector = "Velucia",
        mats      = {1, "Ekeleshuun blinder mask", 1, "High priest crozier", 1, "High priest mitre", 1, "High priest orb", 1, "Narogoshuun 'Hob-da-Gob' ball", 1, "Ogre Kyzaj axe", 1, "Ork cleaver sword", 1, "Rekeshuun war tether", 1, "Thorobshuun battle standard", 1, "Yurkolgokh stink grenade"},
        matsrc    = {1, "Ekeleshuun blinder mask (damaged)", 1, "High priest crozier (damaged)", 1, "High priest mitre (damaged)", 1, "High priest orb (damaged)", 1, "Narogoshuun 'Hob-da-Gob' ball (damaged)", 1, "Ogre Kyzaj axe (damaged)", 1, "Ork cleaver sword (damaged)", 1, "Rekeshuun war tether (damaged)", 1, "Thorobshuun battle standard (damaged)", 1, "Yurkolgokh stink grenade (damaged)", 60, "Fossilised bone", 56, "Goldrune", 26, "Leather scraps", 114, "Malachite green", 146, "Mark of the Kyzaj", 48, "Samite silk", 24, "Vellum", 118, "Vulcanised rubber", 84, "Warforged bronze", 1, "Weapon poison (3)", 16, "White oak", 38, "Yu'biusk clay"},
        chronotes = {6756, 8445},
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Red Rum Relics I",
        level     = 94,
        xp        = 41444.4,
        collector = "General Bentnoze",
        mats      = {1, "Beastkeeper helm", 1, "Ogre Kyzaj axe", 1, "Ork cleaver sword", 1, "'Nosorog!' sculpture"},
        matsrc    = {1, "Beastkeeper helm (damaged)", 1, "Ogre Kyzaj axe (damaged)", 1, "Ork cleaver sword (damaged)", 1, "'Nosorog!' sculpture (damaged)", 20, "Animal furs", 84, "Fossilised bone", 24, "Malachite green", 20, "Mark of the Kyzaj", 30, "Soapstone", 24, "Vulcanised rubber", 80, "Warforged bronze", 30, "Yu'biusk clay"},
        chronotes = {2884, 2884},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Green Gobbo Goodies II",
        level     = 97,
        xp        = 60666.6,
        collector = "General Wartface",
        mats      = {1, "Garagorshuun anchor", 1, "High priest crozier", 1, "High priest mitre", 1, "High priest orb", 1, "Idithuun horn ring"},
        matsrc    = {1, "Garagorshuun anchor (damaged)", 1, "High priest crozier (damaged)", 1, "High priest mitre (damaged)", 1, "High priest orb (damaged)", 1, "Idithuun horn ring (damaged)", 56, "Goldrune", 72, "Malachite green", 104, "Mark of the Kyzaj", 28, "Samite silk", 30, "Third Age iron", 44, "Vulcanised rubber", 32, "Warforged bronze", 40, "Yu'biusk clay"},
        chronotes = {3758, 3758},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Museum - Bandosian II",
        level     = 100,
        xp        = 124833.2,
        collector = "Velucia",
        mats      = {1, "Beastkeeper helm", 1, "Dorgeshuun spear", 1, "Garagorshuun anchor", 1, "Idithuun horn ring", 1, "Ourg megahitter", 1, "Ourg tower/goblin cower shield", 1, "'Forged in War' sculpture", 1, "'Nosorog!' sculpture"},
        matsrc    = {1, "Beastkeeper helm (damaged)", 1, "Garagorshuun anchor (damaged)", 1, "Idithuun horn ring (damaged)", 1, "'Nosorog!' sculpture (damaged)", 20, "Animal furs", 24, "Fossilised bone", 24, "Malachite green", 26, "Mark of the Kyzaj", 30, "Soapstone", 30, "Third Age iron", 68, "Vulcanised rubber", 48, "Warforged bronze", 70, "Yu'biusk clay"},
        chronotes = {6446, 8057},
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Red Rum Relics II",
        level     = 110,
        xp        = 81333.3,
        collector = "General Bentnoze",
        mats      = {1, "Hobgoblin mansticker", 1, "Ourg megahitter", 1, "Ourg tower/goblin cower shield", 1, "'Forged in War' sculpture"},
        matsrc    = {1, "Hobgoblin mansticker (damaged)", 1, "Ourg megahitter (damaged)", 1, "Ourg tower/goblin cower shield (damaged)", 1, "'Forged in War' sculpture (damaged)", 1, "Emerald", 46, "Fossilised bone", 42, "Leather scraps", 22, "Malachite green", 20, "Mark of the Kyzaj", 26, "Orthenglass", 26, "Third Age iron", 116, "Warforged bronze", 40, "White oak", 42, "Yu'biusk clay"},
        chronotes = {3468, 3468},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Green Gobbo Goodies III",
        level     = 119,
        xp        = 186333.3,
        collector = "General Wartface",
        mats      = {1, "Dorgeshuun spear", 1, "Drogokishuun hook sword", 1, "Horogothgar cooking pot", 1, "Huzamogaarb chaos crown", 1, "Saragorgak star crown", 1, "'Da Boss Man' sculpture"},
        matsrc    = {1, "Dorgeshuun spear (damaged)", 1, "Drogokishuun hook sword (damaged)", 1, "Horogothgar cooking pot (damaged)", 1, "Huzamogaarb chaos crown (damaged)", 1, "Saragorgak star crown (damaged)", 1, "'Da Boss Man' sculpture (damaged)", 20, "Eye of Dagon", 32, "Fossilised bone", 118, "Malachite green", 84, "Soapstone", 20, "Star of Saradomin", 68, "Third Age iron", 182, "Warforged bronze", 42, "White oak", 110, "Yu'biusk clay"},
        chronotes = {6044, 6044},
        relic     = "Helm of Terror (outside)",
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Museum - Bandosian III",
        level     = 119,
        xp        = 313666.5,
        collector = "Velucia",
        mats      = {1, "Drogokishuun hook sword", 1, "Hobgoblin mansticker", 1, "Horogothgar cooking pot", 1, "Huzamogaarb chaos crown", 1, "Kal-i-kra chieftain crown", 1, "Kal-i-kra mace", 1, "Kal-i-kra warhorn", 1, "Saragorgak star crown", 1, "'Da Boss Man' sculpture"},
        matsrc    = {1, "Drogokishuun hook sword (damaged)", 1, "Hobgoblin mansticker (damaged)", 1, "Horogothgar cooking pot (damaged)", 1, "Huzamogaarb chaos crown (damaged)", 1, "Kal-i-kra chieftain crown (damaged)", 1, "Kal-i-kra mace (damaged)", 1, "Kal-i-kra warhorn (damaged)", 1, "Saragorgak star crown (damaged)", 1, "'Da Boss Man' sculpture (damaged)", 100, "Animal furs", 20, "Eye of Dagon", 160, "Fossilised bone", 118, "Malachite green", 84, "Soapstone", 20, "Star of Saradomin", 112, "Third Age iron", 86, "Vulcanised rubber", 198, "Warforged bronze", 176, "Yu'biusk clay"},
        chronotes = {9540, 11925},
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
        name      = "Red Rum Relics III",
        level     = 119,
        xp        = 159999.9,
        collector = "General Bentnoze",
        mats      = {1, "Kal-i-kra chieftain crown", 1, "Kal-i-kra mace", 1, "Kal-i-kra warhorn", 1, "'Da Boss Man' sculpture"},
        matsrc    = {1, "Kal-i-kra chieftain crown (damaged)", 1, "Kal-i-kra mace (damaged)", 1, "Kal-i-kra warhorn (damaged)", 1, "'Da Boss Man' sculpture (damaged)", 100, "Animal furs", 82, "Fossilised bone", 44, "Malachite green", 44, "Soapstone", 44, "Third Age iron", 86, "Vulcanised rubber", 116, "Yu'biusk clay"},
        chronotes = {4540, 4540},
        relic     = "Helm of Terror (inside)",
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Bandosian",
        members   = true
    }, {
------------ Collections - Dragonkin ------------
        name      = "Dragonkin I",
        level     = 99,
        xp        = 104277.8,
        collector = "Sharrigan",
        mats      = {1, "Pasaha", 1, "Ritual bell", 1, "Kilaya", 1, "Vazara", 1, "Death mask", 1, "Dragonkin calendar", 1, "Dragonkin staff"},
        matsrc    = {1, "Pasaha (damaged)", 1, "Ritual bell (damaged)", 1, "Kilaya (damaged)", 1, "Vazara (damaged)", 1, "Death mask (damaged)", 1, "Dragonkin calendar (damaged)", 1, "Dragonkin staff (damaged)", 34, "Soapstone", 106, "Goldrune", 28, "Carbon black", 146, "Orgone", 168, "Compass rose", 40, "Felt", 76, "Dragon metal"},
        chronotes = {5524, 5524},
        reward    = {6, "Anachronia resource pack"},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Museum - Dragonkin I",
        level     = 99,
        xp        = 104277.8,
        collector = "Velucia",
        mats      = {1, "Pasaha", 1, "Ritual bell", 1, "Kilaya", 1, "Vazara", 1, "Death mask", 1, "Dragonkin calendar", 1, "Dragonkin staff"},
        matsrc    = {1, "Pasaha (damaged)", 1, "Ritual bell (damaged)", 1, "Kilaya (damaged)", 1, "Vazara (damaged)", 1, "Death mask (damaged)", 1, "Dragonkin calendar (damaged)", 1, "Dragonkin staff (damaged)", 34, "Soapstone", 106, "Goldrune", 28, "Carbon black", 146, "Orgone", 168, "Compass rose", 40, "Felt", 76, "Dragon metal"},
        chronotes = {5524, 6905},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragonkin II",
        level     = 102,
        xp        = 81666.6,
        collector = "Sharrigan",
        mats      = {1, "Dragon scalpel", 1, "Protective goggles", 1, "Dragon burner", 1, "Orthenglass flask"},
        matsrc    = {1, "Dragon scalpel (damaged)", 1, "Protective goggles (damaged)", 1, "Dragon burner (damaged)", 1, "Orthenglass flask (damaged)", 42, "Orgone", 112, "Orthenglass", 84, "Felt", 138, "Dragon metal"},
        chronotes = {3444, 3444},
        reward    = {75, "Rex skeleton fragments"},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Museum - Dragonkin II",
        level     = 102,
        xp        = 81666.6,
        collector = "Velucia",
        mats      = {1, "Dragon scalpel", 1, "Protective goggles", 1, "Dragon burner", 1, "Orthenglass flask"},
        matsrc    = {1, "Dragon scalpel (damaged)", 1, "Protective goggles (damaged)", 1, "Dragon burner (damaged)", 1, "Orthenglass flask (damaged)", 42, "Orgone", 112, "Orthenglass", 84, "Felt", 138, "Dragon metal"},
        chronotes = {3444, 4305},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragonkin III",
        level     = 108,
        xp        = 133666.7,
        collector = "Sharrigan",
        mats      = {1, "Meditation pipe", 1, "Personal totem", 1, "Singing bowl", 1, "Lingam stone", 1, "Master control"},
        matsrc    = {1, "Meditation pipe (damaged)", 1, "Personal totem (damaged)", 1, "Singing bowl (damaged)", 1, "Lingam stone (damaged)", 1, "Master control (damaged)", 242, "Orgone", 102, "Compass rose", 88, "Carbon black", 80, "Dragon metal"},
        chronotes = {4652, 4652},
        relic     = "Kaladanda",
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Museum - Dragonkin III",
        level     = 108,
        xp        = 133666.7,
        collector = "Velucia",
        mats      = {1, "Meditation pipe", 1, "Personal totem", 1, "Singing bowl", 1, "Lingam stone", 1, "Master control"},
        matsrc    = {1, "Meditation pipe (damaged)", 1, "Personal totem (damaged)", 1, "Singing bowl (damaged)", 1, "Lingam stone (damaged)", 1, "Master control (damaged)", 242, "Orgone", 102, "Compass rose", 88, "Carbon black", 80, "Dragon metal"},
        chronotes = {4652, 5815},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Dragonkin IV",
        level     = 120,
        xp        = 253333.4,
        collector = "Sharrigan",
        mats      = {1, "Xolo hard hat", 1, "Xolo pickaxe", 1, "Xolo shield", 1, "Xolo spear", 1, "Gold dish", 1, "'Raksha' idol"},
        matsrc    = {1, "Xolo hard hat (damaged)", 1, "Xolo pickaxe (damaged)", 1, "Xolo shield (damaged)", 1, "Xolo spear (damaged)", 1, "Gold dish (damaged)", 1, "'Raksha' idol (damaged)", 198, "Orgone", 42, "Felt", 268, "Goldrune", 288, "Dragon metal"},
        chronotes = {6980, 6980},
        reward    = {150, "Rex skeleton fragments"},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
        name      = "Museum - Dragonkin IV",
        level     = 120,
        xp        = 253333.4,
        collector = "Velucia",
        mats      = {1, "Xolo hard hat", 1, "Xolo pickaxe", 1, "Xolo shield", 1, "Xolo spear", 1, "Gold dish", 1, "'Raksha' idol"},
        matsrc    = {1, "Xolo hard hat (damaged)", 1, "Xolo pickaxe (damaged)", 1, "Xolo shield (damaged)", 1, "Xolo spear (damaged)", 1, "Gold dish (damaged)", 1, "'Raksha' idol (damaged)", 198, "Orgone", 42, "Felt", 268, "Goldrune", 288, "Dragon metal"},
        chronotes = {6980, 8725},
        itemtype  = "Collections",
        cat       = "Dragonkin",
        members   = true
    }, {
------------ Collections - Saradominist ------------
        name      = "Museum - Saradominist I",
        level     = 56,
        xp        = 14349.7,
        collector = "Velucia",
        mats      = {1, "Ceremonial unicorn ornament", 1, "Ceremonial unicorn saddle", 1, "Everlight harp", 1, "Everlight trumpet", 1, "Everlight violin", 1, "Folded-arm figurine (female)", 1, "Folded-arm figurine (male)", 1, "Hallowed lantern", 1, "'Frying pan'"},
        matsrc    = {1, "Ceremonial unicorn ornament (damaged)", 1, "Ceremonial unicorn saddle (damaged)", 1, "Everlight harp (damaged)", 1, "Everlight trumpet (damaged)", 1, "Everlight violin (damaged)", 1, "Folded-arm figurine (female)(damaged)", 1, "Folded-arm figurine (male)(damaged)", 1, "Hallowed lantern (damaged)", 1, "'Frying pan' (damaged)", 42, "Cobalt blue", 58, "Everlight silvthril", 72, "Goldrune", 50, "Keramos", 24, "Leather scraps", 16, "Samite silk", 16, "Star of Saradomin", 40, "Third Age iron", 1, "White candle", 84, "White marble", 42, "White oak"},
        chronotes = {3998, 4997},
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Saradominist I",
        level     = 56,
        xp        = 14349.7,
        collector = "Sir Atcha",
        mats      = {1, "Ceremonial unicorn ornament", 1, "Ceremonial unicorn saddle", 1, "Everlight harp", 1, "Everlight trumpet", 1, "Everlight violin", 1, "Folded-arm figurine (female)", 1, "Folded-arm figurine (male)", 1, "Hallowed lantern", 1, "'Frying pan'"},
        matsrc    = {1, "Ceremonial unicorn ornament (damaged)", 1, "Ceremonial unicorn saddle (damaged)", 1, "Everlight harp (damaged)", 1, "Everlight trumpet (damaged)", 1, "Everlight violin (damaged)", 1, "Folded-arm figurine (female)(damaged)", 1, "Folded-arm figurine (male)(damaged)", 1, "Hallowed lantern (damaged)", 1, "'Frying pan' (damaged)", 42, "Cobalt blue", 58, "Everlight silvthril", 72, "Goldrune", 50, "Keramos", 24, "Leather scraps", 16, "Samite silk", 16, "Star of Saradomin", 40, "Third Age iron", 1, "White candle", 84, "White marble", 42, "White oak"},
        chronotes = {3998, 3998},
        relic     = "Lock of hair",
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Museum - Saradominist II",
        level     = 72,
        xp        = 36399.9,
        collector = "Velucia",
        mats      = {1, "Bronze Dominion medal", 1, "Decorative vase", 1, "Dominion discus", 1, "Dominion javelin", 1, "Dominion pelte shield", 1, "Dominion torch", 1, "Kantharos cup", 1, "Patera bowl", 1, "Silver Dominion medal"},
        matsrc    = {1, "Bronze Dominion medal (damaged)", 1, "Decorative vase (damaged)", 1, "Dominion discus (damaged)", 1, "Dominion javelin (damaged)", 1, "Dominion pelte shield (damaged)", 1, "Dominion torch (damaged)", 1, "Kantharos cup (damaged)", 1, "Patera bowl (damaged)", 1, "Silver Dominion medal (damaged)", 1, "Bronze bar", 30, "Cobalt blue", 122, "Everlight silvthril", 42, "Goldrune", 72, "Keramos", 48, "Orthenglass", 28, "Samite silk",2, "Sapphire",1, "Silver bar", 132, "Star of Saradomin", 30, "Third Age iron", 36, "White marble"},
        chronotes = {5202, 6502},
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Saradominist II",
        level     = 72,
        xp        = 36399.9,
        collector = "Sir Atcha",
        mats      = {1, "Bronze Dominion medal", 1, "Decorative vase", 1, "Dominion discus", 1, "Dominion javelin", 1, "Dominion pelte shield", 1, "Dominion torch", 1, "Kantharos cup", 1, "Patera bowl", 1, "Silver Dominion medal"},
        matsrc    = {1, "Bronze Dominion medal (damaged)", 1, "Decorative vase (damaged)", 1, "Dominion discus (damaged)", 1, "Dominion javelin (damaged)", 1, "Dominion pelte shield (damaged)", 1, "Dominion torch (damaged)", 1, "Kantharos cup (damaged)", 1, "Patera bowl (damaged)", 1, "Silver Dominion medal (damaged)", 1, "Bronze bar", 30, "Cobalt blue", 122, "Everlight silvthril", 42, "Goldrune", 72, "Keramos", 48, "Orthenglass", 28, "Samite silk",2, "Sapphire",1, "Silver bar", 132, "Star of Saradomin", 30, "Third Age iron", 36, "White marble"},
        chronotes = {5202, 5202},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Wise Am the Music Man",
        level     = 91,
        xp        = 34587.8,
        collector = "Wise Old Man",
        mats      = {1, "Avian song-egg player", 1, "Everlight harp", 1, "Everlight trumpet", 1, "Everlight violin", 1, "Keshik drum", 1, "Morin khuur", 1, "Songbird recorder"},
        matsrc    = {1, "Avian song-egg player (damaged)", 1, "Everlight harp (damaged)", 1, "Everlight trumpet (damaged)", 1, "Everlight violin (damaged)", 1, "Keshik drum (damaged)", 1, "Morin khuur (damaged)", 16, "Animal furs", 68, "Armadylean yellow", 1, "Diamond", 58, "Everlight silvthril", 24, "Goldrune", 16, "Leather scraps", 16, "Samite silk", 16, "Star of Saradomin", 36, "Stormguard steel", 94, "White oak", 16, "Wings of War"},
        chronotes = {4024, 4024},
        relic     = "Koschei's needle",
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Museum - Saradominist III",
        level     = 100,
        xp        = 77778,
        collector = "Velucia",
        mats      = {1, "Amphora", 1, "Dominarian device", 1, "Fishing trident", 1, "Kopis dagger", 1, "Rod of Asclepius", 1, "Xiphos short sword"},
        matsrc    = {1, "Amphora (damaged)", 1, "Dominarian device (damaged)", 1, "Fishing trident (damaged)", 1, "Kopis dagger (damaged)", 1, "Rod of Asclepius (damaged)", 1, "Xiphos short sword (damaged)", 1, "Clockwork", 160, "Everlight silvthril", 48, "Goldrune", 68, "Keramos", 88, "Leather scraps", 46, "Star of Saradomin", 52, "Third Age iron", 30, "White marble"},
        chronotes = {4548, 5685},
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Saradominist III",
        level     = 100,
        xp        = 77778,
        collector = "Sir Atcha",
        mats      = {1, "Amphora", 1, "Dominarian device", 1, "Fishing trident", 1, "Kopis dagger", 1, "Rod of Asclepius", 1, "Xiphos short sword"},
        matsrc    = {1, "Amphora (damaged)", 1, "Dominarian device (damaged)", 1, "Fishing trident (damaged)", 1, "Kopis dagger (damaged)", 1, "Rod of Asclepius (damaged)", 1, "Xiphos short sword (damaged)", 1, "Clockwork", 160, "Everlight silvthril", 48, "Goldrune", 68, "Keramos", 88, "Leather scraps", 46, "Star of Saradomin", 52, "Third Age iron", 30, "White marble"},
        chronotes = {4548, 4548},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Radiant Renaissance",
        level     = 105,
        xp        = 73500,
        collector = "Art Critic Jacques",
        mats      = {1, "'Hallowed Be the Everlight' painting", 1, "'The Lord of Light' painting", 1, "'The Pride of Padosan' painting"},
        matsrc    = {1, "'Hallowed Be the Everlight' painting (damaged)", 1, "'The Lord of Light' painting (damaged)", 1, "'The Pride of Padosan' painting (damaged)", 156, "Cobalt blue", 48, "White oak", 48, "Samite silk", 48, "Vellum"},
        chronotes = {2730, 2730},
        relic     = "Replica Saradominist art",
        noIconRel = 0,
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Museum - Saradominist IV",
        level     = 117,
        xp        = 216166.8,
        collector = "Velucia",
        mats      = {1, "Doru spear", 1, "Kontos lance", 1, "'Hallowed Be the Everlight' painting", 1, "'The Enlightened Soul' scroll", 1, "'The Eudoxian Elements' tablet", 1, "'The Lord of Light' painting", 1, "'The Pride of Padosan' painting"},
        matsrc    = {1, "Doru spear (damaged)", 1, "Kontos lance (damaged)", 1, "'Hallowed Be the Everlight' painting (damaged)", 1, "'The Enlightened Soul' scroll (damaged)", 1, "'The Eudoxian Elements' tablet (damaged)", 1, "'The Lord of Light' painting (damaged)", 1, "'The Pride of Padosan' painting (damaged)", 156, "Cobalt blue", 140, "Everlight silvthril", 50, "Goldrune", 110, "Samite silk", 50, "Star of Saradomin", 108, "Vellum", 110, "White oak", 60, "White marble"},
        chronotes = {7022, 8777},
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
        name      = "Saradominist IV",
        level     = 117,
        xp        = 216166.8,
        collector = "Sir Atcha",
        mats      = {1, "Doru spear", 1, "Kontos lance", 1, "'Hallowed Be the Everlight' painting", 1, "'The Enlightened Soul' scroll", 1, "'The Eudoxian Elements' tablet", 1, "'The Lord of Light' painting", 1, "'The Pride of Padosan' painting"},
        matsrc    = {1, "Doru spear (damaged)", 1, "Kontos lance (damaged)", 1, "'Hallowed Be the Everlight' painting (damaged)", 1, "'The Enlightened Soul' scroll (damaged)", 1, "'The Eudoxian Elements' tablet (damaged)", 1, "'The Lord of Light' painting (damaged)", 1, "'The Pride of Padosan' painting (damaged)", 156, "Cobalt blue", 140, "Everlight silvthril", 50, "Goldrune", 110, "Samite silk", 50, "Star of Saradomin", 108, "Vellum", 110, "White oak", 60, "White marble"},
        chronotes = {7022, 7022},
        relic     = "Petasos",
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Saradominist",
        members   = true
    }, {
------------ Collections - Zamorakian ------------
        name      = "Museum - Zamorakian I",
        level     = 36,
        xp        = 6371.9,
        collector = "Velucia",
        mats      = {1, "Crest of Dagon", 1, "Greater demon mask", 1, "Hookah pipe", 1, "Imp mask", 1, "Lesser demon mask", 1, "Opulent wine goblet", 1, "Order of Dis robes", 1, "Ritual dagger", 1, "'Disorder' painting"},
        matsrc    = {1, "Crest of Dagon (damaged)", 1, "Greater demon mask (damaged)", 1, "Hookah pipe (damaged)", 1, "Imp mask (damaged)", 1, "Lesser demon mask (damaged)", 1, "Opulent wine goblet (damaged)", 1, "Order of Dis robes (damaged)", 1, "Ritual dagger (damaged)", 1, "'Disorder' painting (damaged)", 30, "Cadmium red", 26, "Chaotic brimstone", 36, "Demonhide", 14, "Eye of Dagon", 58, "Goldrune", 24, "Hellfire metal", 22, "Leather scraps", 26, "Orthenglass", 1, "Ruby", 22, "Samite silk", 30, "Third Age iron", 6, "Vellum", 6, "White oak"},
        chronotes = {2594, 3242},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Zamorakian I",
        level     = 36,
        xp        = 6371.9,
        collector = "Isaura",
        mats      = {1, "Crest of Dagon", 1, "Greater demon mask", 1, "Hookah pipe", 1, "Imp mask", 1, "Lesser demon mask", 1, "Opulent wine goblet", 1, "Order of Dis robes", 1, "Ritual dagger", 1, "'Disorder' painting"},
        matsrc    = {1, "Crest of Dagon (damaged)", 1, "Greater demon mask (damaged)", 1, "Hookah pipe (damaged)", 1, "Imp mask (damaged)", 1, "Lesser demon mask (damaged)", 1, "Opulent wine goblet (damaged)", 1, "Order of Dis robes (damaged)", 1, "Ritual dagger (damaged)", 1, "'Disorder' painting (damaged)", 30, "Cadmium red", 26, "Chaotic brimstone", 36, "Demonhide", 14, "Eye of Dagon", 58, "Goldrune", 24, "Hellfire metal", 22, "Leather scraps", 26, "Orthenglass", 1, "Ruby", 22, "Samite silk", 30, "Third Age iron", 6, "Vellum", 6, "White oak"},
        chronotes = {2594, 2594},
        relic     = "Abyssal thread",
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Museum - Zamorakian II",
        level     = 81,
        xp        = 40133.3,
        collector = "Velucia",
        mats      = {1, "Branding iron", 1, "Chaos star", 1, "Larupia trophy", 1, "Lion trophy", 1, "Manacles", 1, "She-wolf trophy", 1, "Spiked dog collar", 1, "'Lust' metal sculpture", 1, "'The Lake of Fire' painting"},
        matsrc    = {1, "Branding iron (damaged)", 1, "Chaos star (damaged)", 1, "Larupia trophy (damaged)", 1, "Lion trophy (damaged)", 1, "Manacles (damaged)", 1, "She-wolf trophy (damaged)", 1, "Spiked dog collar (damaged)", 1, "'Lust' metal sculpture (damaged)", 1, "'The Lake of Fire' painting (damaged)", 84, "Animal furs", 88, "Cadmium red", 88, "Chaotic brimstone", 50, "Eye of Dagon", 24, "Goldrune", 56, "Hellfire metal", 24, "Leather scraps", 26, "Orthenglass", 1, "Ruby", 10, "Samite silk", 68, "Third Age iron", 10, "Vellum", 36, "White oak"},
        chronotes = {6432},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Smoky Fings",
        level     = 81,
        xp        = 14674.3,
        collector = "Chief Tess",
        mats      = {1, "Dominion torch", 1, "Everlight trumpet", 1, "Hookah pipe", 1, "Opulent wine goblet", 1, "Pontifex censer"},
        matsrc    = {1, "Dominion torch (damaged)", 1, "Everlight trumpet (damaged)", 1, "Hookah pipe (damaged)", 1, "Opulent wine goblet (damaged)", 1, "Pontifex censer (damaged)", 20, "Ancient vis", 1, "Dragonstone", 48, "Everlight silvthril", 96, "Goldrune", 20, "Orthenglass", 18, "Star of Saradomin", 44, "Third Age iron"},
        chronotes = {2204, 2204},
        relic     = "Oo'glog Wellspring",
        reward    = {40, "Robust glass"},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Zamorakian II",
        level     = 81,
        xp        = 40133.3,
        collector = "Isaura",
        mats      = {1, "Branding iron", 1, "Chaos star", 1, "Larupia trophy", 1, "Lion trophy", 1, "Manacles", 1, "She-wolf trophy", 1, "Spiked dog collar", 1, "'Lust' metal sculpture", 1, "'The Lake of Fire' painting"},
        matsrc    = {1, "Branding iron (damaged)", 1, "Chaos star (damaged)", 1, "Larupia trophy (damaged)", 1, "Lion trophy (damaged)", 1, "Manacles (damaged)", 1, "She-wolf trophy (damaged)", 1, "Spiked dog collar (damaged)", 1, "'Lust' metal sculpture (damaged)", 1, "'The Lake of Fire' painting (damaged)", 84, "Animal furs", 88, "Cadmium red", 88, "Chaotic brimstone", 50, "Eye of Dagon", 24, "Goldrune", 56, "Hellfire metal", 24, "Leather scraps", 26, "Orthenglass", 1, "Ruby", 10, "Samite silk", 68, "Third Age iron", 10, "Vellum", 36, "White oak"},
        chronotes = {5146},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Anarchic Abstraction",
        level     = 89,
        xp        = 14646.2,
        collector = "Art Critic Jacques",
        mats      = {1, "'Disorder' painting", 1, "'Pandemonium' tapestry", 1, "'The Lake of Fire' painting"},
        matsrc    = {1, "'Disorder' painting (damaged)", 1, "'Pandemonium' tapestry (damaged)", 1, "'The Lake of Fire' painting (damaged)", 90, "Cadmium red", 28, "Samite silk", 28, "Vellum", 28, "White oak"},
        chronotes = {1574, 1574},
        relic     = "Replica Zamorakian art",
        noIconRel = 0,
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Showy Fings",
        level     = 92,
        xp        = 29465.9,
        collector = "Chief Tess",
        mats      = {1, "Ceremonial plume", 1, "Crest of Dagon", 1, "Legatus Maximus figurine", 1, "Rod of Asclepius", 1, "Pontifex Maximus figurine", 1, "'Lust' metal sculpture"},
        matsrc    = {1, "Ceremonial plume (damaged)", 1, "Crest of Dagon (damaged)", 1, "Legatus Maximus figurine (damaged)", 1, "Rod of Asclepius (damaged)", 1, "Pontifex Maximus figurine (damaged)", 1, "'Lust' metal sculpture (damaged)", 26, "Ancient vis", 38, "Armadylean yellow", 1, "Dragonstone", 24, "Eye of Dagon", 134, "Goldrune", 18, "Orthenglass", 1, "Phoenix feather", 1, "Ruby", 24, "Star of Saradomin", 16, "Third Age iron", 30, "White marble", 38, "Zarosian insignia"},
        chronotes = {3158, 3158},
        reward    = {40, "Robust glass"},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Museum - Zamorakian III",
        level     = 104,
        xp        = 141000,
        collector = "Velucia",
        mats      = {1, "Hellfire haladie", 1, "Hellfire katar", 1, "Hellfire zaghnal", 1, "Trishula", 1, "Tsutsaroth piercing", 1, "'Pandemonium' tapestry", 1, "'Possession' metal sculpture", 1, "'Torment' metal sculpture"},
        matsrc    = {1, "Hellfire haladie (damaged)", 1, "Hellfire katar (damaged)", 1, "Hellfire zaghnal (damaged)", 1, "Trishula (damaged)", 1, "Tsutsaroth piercing (damaged)", 1, "'Pandemonium' tapestry (damaged)", 1, "'Possession' metal sculpture (damaged)", 1, "'Torment' metal sculpture (damaged)", 66, "Cadmium red", 60, "Chaotic brimstone", 74, "Eye of Dagon", 262, "Hellfire metal", 60, "Leather scraps", 26, "Orthenglass", 12, "Samite silk", 110, "Third Age iron", 12, "Vellum", 38, "White oak"},
        chronotes = {6608, 8260},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Zamorakian III",
        level     = 104,
        xp        = 141000,
        collector = "Isaura",
        mats      = {1, "Hellfire haladie", 1, "Hellfire katar", 1, "Hellfire zaghnal", 1, "Trishula", 1, "Tsutsaroth piercing", 1, "'Pandemonium' tapestry", 1, "'Possession' metal sculpture", 1, "'Torment' metal sculpture"},
        matsrc    = {1, "Hellfire haladie (damaged)", 1, "Hellfire katar (damaged)", 1, "Hellfire zaghnal (damaged)", 1, "Trishula (damaged)", 1, "Tsutsaroth piercing (damaged)", 1, "'Pandemonium' tapestry (damaged)", 1, "'Possession' metal sculpture (damaged)", 1, "'Torment' metal sculpture (damaged)", 66, "Cadmium red", 60, "Chaotic brimstone", 74, "Eye of Dagon", 262, "Hellfire metal", 60, "Leather scraps", 26, "Orthenglass", 12, "Samite silk", 110, "Third Age iron", 12, "Vellum", 38, "White oak"},
        chronotes = {6608, 6608},
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Hat Problem",
        level     = 114,
        xp        = 122969.2,
        collector = "Wise Old Man",
        mats      = {1, "Beastkeeper helm", 1, "Ekeleshuun blinder mask", 1, "Flat cap", 1, "High priest mitre", 1, "Huzamogaarb chaos crown", 1, "Imp mask", 1, "Praetorian hood"},
        matsrc    = {1, "Beastkeeper helm (damaged)", 1, "Ekeleshuun blinder mask (damaged)", 1, "Flat cap (damaged)", 1, "High priest mitre (damaged)", 1, "Huzamogaarb chaos crown (damaged)", 1, "Imp mask (damaged)", 1, "Praetorian hood (damaged)", 36, "Ancient vis", 20, "Animal furs", 60, "Armadylean yellow", 10, "Chaotic brimstone", 30, "Death rune", 12, "Demonhide", 20, "Eye of Dagon", 24, "Fossilised bone", 10, "Leather scraps", 44, "Malachite green", 26, "Mark of the Kyzaj", 130, "Samite silk", 34, "Third Age iron", 24, "Vellum", 48, "Vulcanised rubber", 60, "Warforged bronze", 40, "Zarosian insignia"},
        chronotes = {5420, 6775},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Hat Hoarder",
        level     = 116,
        xp        = 112020.6,
        collector = "Wise Old Man",
        mats      = {1, "Ceremonial unicorn ornament", 1, "Greater demon mask", 1, "Kal-i-kra chieftain crown", 1, "Lesser demon mask", 1, "Pontifex mitre", 1, "Saragorgak star crown", 1, "Tsutsaroth helm"},
        matsrc    = {1, "Ceremonial unicorn ornament (damaged)", 1, "Greater demon mask (damaged)", 1, "Kal-i-kra chieftain crown (damaged)", 1, "Lesser demon mask (damaged)", 1, "Pontifex mitre (damaged)", 1, "Saragorgak star crown (damaged)", 1, "Tsutsaroth helm (damaged)", 20, "Ancient vis", 60, "Animal furs", 6, "Cadmium red", 16, "Chaotic brimstone", 20, "Cobalt blue", 24, "Demonhide", 40, "Eye of Dagon", 40, "Goldrune", 50, "Hellfire metal", 26, "Keramos", 12, "Leather scraps", 32, "Samite silk", 20, "Star of Saradomin", 40, "Third Age iron", 44, "Warforged bronze", 66, "Yu'biusk clay", 20, "Zarosian insignia"},
        chronotes = {4796, 5995},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Museum - Zamorakian IV",
        level     = 116,
        xp        = 182000,
        collector = "Velucia",
        mats      = {1, "Chaos Elemental trophy", 1, "Tsutsaroth helm", 1, "Tsutsaroth pauldron", 1, "Tsutsaroth urumi", 1, "Virius trophy"},
        matsrc    = {1, "Chaos Elemental trophy (damaged)", 1, "Tsutsaroth helm (damaged)", 1, "Tsutsaroth pauldron (damaged)", 1, "Tsutsaroth urumi (damaged)", 1, "Virius trophy (damaged)", 52, "Chaotic brimstone", 44, "Demonhide", 120, "Eye of Dagon", 90, "Goldrune", 170, "Hellfire metal", 34, "Orthenglass", 40, "Third Age iron", 64, "White oak"},
        chronotes = {5434, 6792},
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Zamorakian IV",
        level     = 116,
        xp        = 182000,
        collector = "Isaura",
        mats      = {1, "Chaos Elemental trophy", 1, "Tsutsaroth helm", 1, "Tsutsaroth pauldron", 1, "Tsutsaroth urumi", 1, "Virius trophy"},
        matsrc    = {1, "Chaos Elemental trophy (damaged)", 1, "Tsutsaroth helm (damaged)", 1, "Tsutsaroth pauldron (damaged)", 1, "Tsutsaroth urumi (damaged)", 1, "Virius trophy (damaged)", 52, "Chaotic brimstone", 44, "Demonhide", 120, "Eye of Dagon", 90, "Goldrune", 170, "Hellfire metal", 34, "Orthenglass", 40, "Third Age iron", 64, "White oak"},
        chronotes = {5434, 5434},
        relic     = "Ariadne's Diadem",
        reward    = {1, "Tetracompass piece"},
        noIconRew = 0,
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
        name      = "Knowledge is Power",
        level     = 119,
        xp        = 135646.3,
        collector = "Wise Old Man",
        mats      = {1, "Crest of Dagon", 1, "Golem instruction", 1, "Ikovian gerege", 1, "Necromantic focus", 1, "'Da Boss Man' sculpture", 1, "'The Enlightened Soul' scroll", 1, "'The Eudoxian Elements' tablet"},
        matsrc    = {1, "Crest of Dagon (damaged)", 1, "Golem instruction (damaged)", 1, "Ikovian gerege (damaged)", 1, "Necromantic focus (damaged)", 1, "'Da Boss Man' sculpture (damaged)", 1, "'The Enlightened Soul' scroll (damaged)", 1, "'The Eudoxian Elements' tablet (damaged)", 30, "Ancient vis", 1, "Black mushroom ink", 26, "Blood of Orcus", 64, "Goldrune", 20, "Imperial steel", 44, "Malachite green", 18, "Orthenglass", 46, "Quintessence", 44, "Soapstone", 50, "Star of Saradomin", 36, "Third Age iron", 104, "Vellum", 60, "White marble", 30, "Wings of War", 50, "Yu'biusk clay"},
        chronotes = {5584, 5584},
        relic     = "Amascut's Enchanted Gem",
        itemtype  = "Collections",
        cat       = "Zamorakian",
        members   = true
    }, {
------------ Collections - Zarosian ------------
        name      = "Museum - Zarosian I",
        level     = 25,
        xp        = 4271.8,
        collector = "Velucia",
        mats      = {1, "Legatus Maximus figurine", 1, "Legionary gladius", 1, "Legionary square shield", 1, "Primis Elementis standard", 1, "Venator dagger", 1, "Venator light crossbow", 1, "Zaros effigy", 1, "Zarosian training dummy", 1, "'Solem in Umbra' painting"},
        matsrc    = {1, "Legatus Maximus figurine (damaged)", 1, "Legionary gladius (damaged)", 1, "Legionary square shield (damaged)", 1, "Primis Elementis standard (damaged)", 1, "Venator dagger (damaged)", 1, "Venator light crossbow (damaged)", 1, "Zaros effigy (damaged)", 1, "Zarosian training dummy (damaged)", 1, "'Solem in Umbra' painting (damaged)", 10, "Ancient vis", 8, "Goldrune", 24, "Imperial steel", 12, "Imperial steel", 32, "Samite silk", 74, "Third Age iron", 14, "Tyrian purple", 34, "White oak", 68, "Zarosian insignia"},
        chronotes = {2108, 2635},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Zarosian I",
        level     = 25,
        xp        = 4271.8,
        collector = "Soran",
        mats      = {1, "Legatus Maximus figurine", 1, "Legionary gladius", 1, "Legionary square shield", 1, "Primis Elementis standard", 1, "Venator dagger", 1, "Venator light crossbow", 1, "Zaros effigy", 1, "Zarosian training dummy", 1, "'Solem in Umbra' painting"},
        matsrc    = {1, "Legatus Maximus figurine (damaged)", 1, "Legionary gladius (damaged)", 1, "Legionary square shield (damaged)", 1, "Primis Elementis standard (damaged)", 1, "Venator dagger (damaged)", 1, "Venator light crossbow (damaged)", 1, "Zaros effigy (damaged)", 1, "Zarosian training dummy (damaged)", 1, "'Solem in Umbra' painting (damaged)", 10, "Ancient vis", 8, "Goldrune", 24, "Imperial steel", 12, "Imperial steel", 32, "Samite silk", 74, "Third Age iron", 14, "Tyrian purple", 34, "White oak", 68, "Zarosian insignia"},
        chronotes = {2108, 2108},
        relic     = "Seal of the Praefectus Praetorio",
        reward    = {20, "Pylon battery"},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Blingy Fings",
        level     = 69,
        xp        = 13906.5,
        collector = "Chief Tess",
        mats      = {1, "Ancient timepiece", 1, "Bronze Dominion medal", 1, "Legatus pendant", 1, "Pontifex signet ring", 1, "Silver Dominion medal"},
        matsrc    = {1, "Ancient timepiece (damaged)", 1, "Bronze Dominion medal (damaged)", 1, "Legatus pendant (damaged)", 1, "Pontifex signet ring (damaged)", 1, "Silver Dominion medal (damaged)", 52, "Ancient vis", 1, "Bronze bar", 2, "Dragonstone", 72, "Everlight silvthril", 48, "Goldrune", 16, "Imperial steel", 1, "Silver bar", 52, "Star of Saradomin", 32, "Third Age iron"},
        chronotes = {2484, 2484},
        reward    = {20, "Robust glass"},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Museum - Zarosian II",
        level     = 81,
        xp        = 46199.9,
        collector = "Velucia",
        mats      = {1, "Ancient timepiece", 1, "Ceremonial mace", 1, "Legatus pendant", 1, "Pontifex censer", 1, "Pontifex crozier", 1, "Pontifex Maximus figurine", 1, "Pontifex mitre", 1, "Pontifex signet ring", 1, "'Consensus ad Idem' painting", 1, "'Incite Fear' spell scroll"},
        matsrc    = {1, "Ancient timepiece (damaged)", 1, "Ceremonial mace (damaged)", 1, "Legatus pendant (damaged)", 1, "Pontifex censer (damaged)", 1, "Pontifex crozier (damaged)", 1, "Pontifex Maximus figurine (damaged)", 1, "Pontifex mitre (damaged)", 1, "Pontifex signet ring (damaged)", 1, "'Consensus ad Idem' painting", 1, "'Incite Fear' spell scroll (damaged)", 126, "Ancient vis", 18, "Blood of Orcus", 4, "Dragonstone", 168, "Goldrune", 56, "Imperial steel", 42, "Samite silk", 72, "Third Age iron", 50, "Tyrian purple", 20, "Vellum", 10, "White oak", 64, "Zarosian insignia"},
        chronotes = {5732, 7165},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Zarosian II",
        level     = 81,
        xp        = 46199.9,
        collector = "Soran",
        mats      = {1, "Ancient timepiece", 1, "Ceremonial mace", 1, "Legatus pendant", 1, "Pontifex censer", 1, "Pontifex crozier", 1, "Pontifex Maximus figurine", 1, "Pontifex mitre", 1, "Pontifex signet ring", 1, "'Consensus ad Idem' painting", 1, "'Incite Fear' spell scroll"},
        matsrc    = {1, "Ancient timepiece (damaged)", 1, "Ceremonial mace (damaged)", 1, "Legatus pendant (damaged)", 1, "Pontifex censer (damaged)", 1, "Pontifex crozier (damaged)", 1, "Pontifex Maximus figurine (damaged)", 1, "Pontifex mitre (damaged)", 1, "Pontifex signet ring (damaged)", 1, "'Consensus ad Idem' painting", 1, "'Incite Fear' spell scroll (damaged)", 126, "Ancient vis", 18, "Blood of Orcus", 4, "Dragonstone", 168, "Goldrune", 56, "Imperial steel", 42, "Samite silk", 72, "Third Age iron", 50, "Tyrian purple", 20, "Vellum", 10, "White oak", 64, "Zarosian insignia"},
        chronotes = {5732, 5732}, 
        reward    = {50, "Pylon battery"},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Hitty Fings",
        level     = 89,
        xp        = 42544.5,
        collector = "Chief Tess",
        mats      = {1, "Ceremonial mace", 1, "Fishing trident", 1, "High priest crozier", 1, "High priest orb", 1, "Pontifex crozier"},
        matsrc    = {1, "Ceremonial mace (damaged)", 1, "Fishing trident (damaged)", 1, "High priest crozier (damaged)", 1, "High priest orb (damaged)", 1, "Pontifex crozier (damaged)", 138, "Goldrune", 40, "Imperial steel", 48, "Malachite green", 52, "Mark of the Kyzaj", 22, "Star of Saradomin", 50, "Third Age iron", 20, "Zarosian insignia"},
        chronotes = {3424, 5136},
        reward    = {40, "Robust glass"},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Museum - Zarosian III",
        level     = 107,
        xp        = 162000,
        collector = "Velucia",
        mats      = {1, "Ancient magic tablet", 1, "Necromantic focus", 1, "Portable phylactery", 1, "Vigorem vial", 1, "Zarosian ewer", 1, "Zarosian stein", 1, "'Animate Dead' spell scroll", 1, "'Exsanguinate' spell scroll", 1, "'Smoke Cloud' spell scroll"},
        matsrc    = {1, "Ancient magic tablet (damaged)", 1, "Necromantic focus (damaged)", 1, "Portable phylactery (damaged)", 1, "Vigorem vial (damaged)", 1, "Zarosian ewer (damaged)", 1, "Zarosian stein (damaged)", 1, "'Animate Dead' spell scroll (damaged)", 1, "'Exsanguinate' spell scroll (damaged)", 1, "'Smoke Cloud' spell scroll (damaged)", 172, "Ancient vis", 234, "Blood of Orcus", 158, "Imperial steel", 1, "Molten glass", 68, "Third Age iron", 120, "Vellum", 60, "Zarosian insignia"},
        chronotes = {7442, 9302},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Zarosian III",
        level     = 107,
        xp        = 162000,
        collector = "Soran",
        mats      = {1, "Ancient magic tablet", 1, "Necromantic focus", 1, "Portable phylactery", 1, "Vigorem vial", 1, "Zarosian ewer", 1, "Zarosian stein", 1, "'Animate Dead' spell scroll", 1, "'Exsanguinate' spell scroll", 1, "'Smoke Cloud' spell scroll"},
        matsrc    = {1, "Ancient magic tablet (damaged)", 1, "Necromantic focus (damaged)", 1, "Portable phylactery (damaged)", 1, "Vigorem vial (damaged)", 1, "Zarosian ewer (damaged)", 1, "Zarosian stein (damaged)", 1, "'Animate Dead' spell scroll (damaged)", 1, "'Exsanguinate' spell scroll (damaged)", 1, "'Smoke Cloud' spell scroll (damaged)", 172, "Ancient vis", 234, "Blood of Orcus", 158, "Imperial steel", 1, "Molten glass", 68, "Third Age iron", 120, "Vellum", 60, "Zarosian insignia"},
        chronotes = {7442, 7442},
        reward    = {100, "Pylon battery"},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Imperial Impressionism",
        level     = 118,
        xp        = 49597.4,
        collector = "Art Critic Jacques",
        mats      = {1, "'Consensus ad Idem' painting", 1, "'Prima Legio' painting", 1, "'Solem in Umbra' painting"},
        matsrc    = {1, "'Consensus ad Idem' painting", 1, "'Prima Legio' painting (damaged)", 1, "'Solem in Umbra' painting (damaged)", 38, "Samite silk", 138, "Tyrian purple", 40, "White oak", 20, "Zarosian insignia"},
        chronotes = {2086, 2086},
        relic     = "Replica Zarosian art",
        noIconRel = 0,
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Magic Man",
        level     = 118,
        xp        = 140975.5,
        collector = "Wise Old Man",
        mats      = {1, "Ancient timepiece", 1, "Chuluu stone", 1, "High priest mitre", 1, "Legatus Maximus figurine", 1, "Ritual dagger", 1, "Portable phylactery", 1, "'Animate Dead' spell scroll", 1, "'Exsanguinate' spell scroll", 1, "'Incite Fear' spell scroll", 1, "'Smoke Cloud' spell scroll"},
        matsrc    = {1, "Ancient timepiece (damaged)", 1, "Chuluu stone (damaged)", 1, "High priest mitre (damaged)", 1, "Legatus Maximus figurine (damaged)", 1, "Ritual dagger (damaged)", 1, "Portable phylactery (damaged)", 1, "'Animate Dead' spell scroll (damaged)", 1, "'Exsanguinate' spell scroll (damaged)", 1, "'Incite Fear' spell scroll (damaged)", 1, "'Smoke Cloud' spell scroll (damaged)", 40, "Aetherium alloy", 110, "Ancient vis", 162, "Blood of Orcus", 60, "Goldrune", 24, "Hellfire metal", 64, "Imperial steel", 24, "Malachite green", 26, "Mark of the Kyzaj", 30, "Quintessence", 1, "Ruby", 28, "Samite silk", 40, "Soapstone", 140, "Vellum",14, "Zarosian insignia"},
        chronotes = {6880, 8600},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Museum - Zarosian IV",
        level     = 118,
        xp        = 240000,
        collector = "Velucia",
        mats      = {1, "Ancient globe", 1, "Battle plans", 1, "Praetorian hood", 1, "Praetorian robes", 1, "Praetorian staff", 1, "'Prima Legio' painting"},
        matsrc    = {1, "Ancient globe (damaged)", 1, "Battle plans (damaged)", 1, "Praetorian hood (damaged)", 1, "Praetorian robes (damaged)", 1, "Praetorian staff (damaged)", 1, "'Prima Legio' painting (damaged)", 218, "Ancient vis", 180, "Death rune", 36, "Imperial steel", 122, "Samite silk", 188, "Tyrian purple", 40, "Vellum", 40, "White oak", 130, "Zarosian insignia"},
        chronotes = {6810, 8512},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
        name      = "Zarosian IV",
        level     = 118,
        xp        = 240000,
        collector = "Soran",
        mats      = {1, "Ancient globe", 1, "Battle plans", 1, "Praetorian hood", 1, "Praetorian robes", 1, "Praetorian staff", 1, "'Prima Legio' painting"},
        matsrc    = {1, "Ancient globe (damaged)", 1, "Battle plans (damaged)", 1, "Praetorian hood (damaged)", 1, "Praetorian robes (damaged)", 1, "Praetorian staff (damaged)", 1, "'Prima Legio' painting (damaged)", 218, "Ancient vis", 180, "Death rune", 36, "Imperial steel", 122, "Samite silk", 188, "Tyrian purple", 40, "Vellum", 40, "White oak", 130, "Zarosian insignia"},
        chronotes = {6810, 6810},
        relic     = "Inquisitor staff piece",
        noIconRel = 0,
        reward    = {100, "Pylon battery"},
        itemtype  = "Collections",
        cat       = "Zarosian",
        members   = true
    }, {
------------ Screening ------------
        name      = "Senntisten soil",
        level     = 1,
        xp        = 1,
        mats      = {1, "Senntisten soil"},
        location  = "Varrock Dig Site",
        itemtype  = "Screening"
    }, {
        name      = "Ancient gravel",
        level     = 5,
        xp        = 1,
        mats      = {1, "Ancient gravel"},
        location  = "Kharid-et",
        itemtype  = "Screening"
    }, {
        name      = "Fiery brimstone",
        level     = 20,
        xp        = 1,
        mats      = {1, "Fiery brimstone"},
        location  = "Infernal Source",
        itemtype  = "Screening",
        members   = true
    }, {
        name      = "Saltwater mud",
        level     = 42,
        xp        = 3,
        mats      = {1, "Saltwater mud"},
        location  = "Everlight",
        itemtype  = "Screening",
        members   = true
    }, {
        name      = "Aerated sediment",
        level     = 70,
        xp        = 3,
        mats      = {1, "Aerated sediment"},
        location  = "Stormguard Citadel",
        itemtype  = "Screening",
        members   = true
    }, {
        name      = "Earthen clay",
        level     = 76,
        xp        = 5,
        mats      = {1, "Earthen clay"},
        location  = "Warforge",
        itemtype  = "Screening",
        members   = true
    }, {
        name      = "Volcanic ash",
        level     = 90,
        xp        = 12,
        mats      = {1, "Volcanic ash"},
        location  = "Orthen Dig Site",
        itemtype  = "Screening",
        members   = true
    }
}

p.urns = {
    ['None']                = 0,
    ['Urns']                = 0.2,
    ['Urns + Enhancer']     = 0.25
}

p.outfit = {    -- Skilling outfit
    ['None']        = 0,
    ['1 Piece']     = 0.01,
    ['2 Pieces']    = 0.02,
    ['3 Pieces']    = 0.03,
    ['4 Pieces']    = 0.04,
    ['5 Pieces']    = 0.06
}

p.avatar = {
    ['None']    = 0,
    ['3%']      = 0.03,
    ['4%']      = 0.04,
    ['5%']      = 0.05,
    ['6%']      = 0.06,
}

return p