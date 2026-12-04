-- <nowiki>
--[=[
Format explanation

['Collection name'] = {
    drops = { -- Items in this list will show as simple checkboxes
        -- All settings are optional. Items without a droprate need to be handled by a custom handler
        ['Item 1'] = { droprate=<number>, threshold=<number>, HMDroprate=<Hard mode droprate>, image=<image name without the .png>, group=<number, grouped items will be shown together instead of alphabetical ordered> },
        'Item 2',
    },
    params = {
        Duo = { -- Label name of the parameter
            -- Settings for the param in the style of [[RuneScape:Calculators/Form calculators]]
            type = <string>,
            range = <string>,
            default = <string/number>,
            toggles = <string>,
            help = <string>,
            order = <number> -- Order in which this param will be displayed. Params without an order will show after those with an order in alphabetical order
        },
    },
    handler = 'default', -- Handler to use
    genRange = 10000 -- Amount of kills used to calculate the average completion kc
},
]=]
return {
    ['config template'] = {
        module = 'Collection log calculator',
        modulefunc = 'calc',
        form = 'BossCollectionLogForm',
        result = 'BossCollectionLogResult',
        outputtype = 'basic',

        param1 = 'type',
        type1 = 'hidden',
        default1 = 'Boss',

        param2 = 'colName',
        label2 = 'Collection log',
        type2 = 'select',
        range2 = {},
        toggles2 = {},

        param3 = 'currentKc',
        label3 = 'Current kill count',
        type3 = 'int',
        range3 = '0-',
        help3 = 'Used to determine your current droprate multipliers for drops with thresholds'
    },
    collectionData = {
        ['Amascut'] = {
            drops = {
                ['Devourer\'s Guard'] = {droptype = 'weapon', group = 1},
                ['Tumeken\'s Light'] = {droptype = 'weapon', group = 2},
                ['Mask of Tumeken\'s resplendence'] = {droptype = 'armour', group = 3},
                ['Robe top of Tumeken\'s resplendence'] = {droptype = 'armour', group = 5},
                ['Robe bottom of Tumeken\'s resplendence'] = {droptype = 'armour', group = 6},
                ['Gloves of Tumeken\'s resplendence'] = {droptype = 'armour', group = 7},
                ['Boots of Tumeken\'s resplendence'] = {droptype = 'armour', group = 8},
                ['The Devourer\'s Nexus (unattuned)'] = {droptype = 'nexus', group = 9},
                ['Shard of Genesis Essence'] = {droptype = 'shard', group = 10},
                ['Memoirs of the Devourer'] = {droptype = 'book', group = 11},
                ['Amaskitty'] = {droptype = 'pet', group = 12},
            },
            params = {
                ['Enrage'] = {
                    type = 'buttonselect',
                    range = 'Normal,100%,500%,750%,1000%,2000%+',
                    toggles = '100%,500%,750%,1000%,2000%+=Shard of Genesis Essence',
                    help = 'Normal mode cannot drop the Shard of Genesis Essence.',
                }
            },
            handler = 'amascut',
            genRange = 50000 -- can be overwritten in handler
        },
        ['Araxxi'] = {
            drops = {
                ['Spider leg top'] = {group = 1},
                ['Spider leg middle'] = {group = 2},
                ['Spider leg bottom'] = {group = 3},
                ['Araxxi\'s fang'] = {group = 4},
                ['Araxxi\'s eye'] = {group = 5},
                ['Araxxi\'s web'] = {group = 6},
                ['Araxyte pet'] = {group = 7, image = 'Dave'},
                ['Barry'] = {group = 8},
                ['Mallory'] = {group = 9},
                ['Araxyte pheromone'] = {group = 10},
            },
            params = {
                ['Group size'] = {
                    type = 'buttonselect',
                    range = 'Solo,Duo',
                    default = 'Solo',
                    help = 'Duo groups have lower drop rates.',
                },
                ['Arraxor style'] = {
                    type = 'buttonselect',
                    range = 'Melee,Ranged,Magic',
                    help = 'Which style Araxxor used, can be controlled by wielding a weapon that is strong vs that style.',
                },
                ['Reset enrage after every n kills'] = {
                    type = 'int',
                    range = '1-',
                    default = 10,
                    help = 'Starting enrage increases Araxyte Pheremone drop rate.',
                },
            },
            handler = 'arraxi',
            genRange = 10000
        },
        ['Arch-Glacor'] = {
            drops = {
                ["Leng artefact"] = { droptype = 'dropped', group = 1 },
                ["Dark ice shard"] = { droptype = 'crafted', nilascost = 5, corecost = 0, group = 2 },
                ["Dark Shard of Leng"] = { droptype = 'crafted', nilascost = 10, corecost = 1, group = 3 },
                ["Dark ice sliver"] = { droptype = 'crafted', nilascost = 5, corecost = 0, group = 4 },
                ["Dark Sliver of Leng"] = { droptype = 'crafted', nilascost = 10, corecost = 1, group = 5 },
                ["Scripture of Wen"] = { droptype = 'dropped', group = 6 },
                ["Glacor\'s Adornment"] = { droptype = 'crafted', nilascost = 2, corecost = 0, group = 7 },
                ["Arch-Glacor\'s Adornment"] = { droptype = 'crafted', nilascost = 7, corecost = 0, group = 8 },
                ["Ur-Glacor\'s Adornment"] = { droptype = 'crafted', nilascost = 17, corecost = 0, group = 9 },
                ["Gladys"] = { droptype = 'pet', group = 10 },
            },
            params = {
                ['Mode group'] = {
                    type = 'group',
                    label = 'Mode options',
                    range = "Mode",
                    order=1,
                },
                ['Mode'] = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Hard',
                    help = 'Normal mode restricts many unique drops. Switching mode may cause some items to be displayed incorrectly, re-select the enrage or number of mechanics to resolve this.',
                    toggles = 'Normal=Normal group,Leng artefact,Scripture of Wen,Dark nilas,Dark ice shard,Dark ice sliver,Glacor\'s Adornment,Arch-Glacor\'s Adornment,Ur-Glacor\'s Adornment;Hard=Hard group,Frozen core of Leng,Dark Shard of Leng,Dark Sliver of Leng,Leng artefact,Scripture of Wen,Dark nilas,Dark ice shard,Dark ice sliver,Glacor\'s Adornment,Arch-Glacor\'s Adornment,Ur-Glacor\'s Adornment',
                },
                ['Normal group'] = {
                    type = 'group',
                    label = 'Normal mode options',
                    range = "Mechanics,Piles,Piles nochoice",
                    order=2,
                },
                ['Hard group'] = {
                    type = 'group',
                    label = 'Hard mode options',
                    range = "Enrage mode,Enrage",
                    order=3,
                },
                ['Mechanics'] = {
                    type = 'buttonselect',
                    range = '0,1,2,3,4,5',
                    default = 5,
                    help = 'The Artefact and Scripture can only drop in normal mode whan all 5 mechanics are enabled.',
                    toggles = '0,1=Piles nochoice;2,3,4=Piles,Dark nilas,Dark ice shard,Dark ice sliver,Glacor\'s Adornment,Arch-Glacor\'s Adornment,Ur-Glacor\'s Adornment;5=Piles,Leng artefact,Scripture of Wen,Dark nilas,Dark ice shard,Dark ice sliver,Glacor\'s Adornment,Arch-Glacor\'s Adornment,Ur-Glacor\'s Adornment',
                },
                ['Piles'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = 3,
                    help = 'Number of loot piles, up to 3 are received when there are 2 more more mechanics enabled.',
                },
                ['Piles nochoice'] = {
                    type = 'buttonselect',
                    label = 'Piles',
                    range = '1',
                    default = 1,
                    help = 'Number of loot piles, up to 3 are received when there are 2 more more mechanics enabled.',
                },
                ['Enrage mode'] = {
                    type = 'buttonselect',
                    range = 'Claims',
                    default = 'Claims',
                    help = 'Streaking is currently beyond the scope of this calculator.',
                },
                ['Enrage'] = {
                    type = 'int',
                    range = '0-4000',
                    default = 1000,
                    help = 'Higher enrage results in higher drop rates.',
                },
                ['Glacor remnants'] = {
                    type = 'check',
                    default = false,
                    label = '[[File:Glacor remnants.png|24x24pc]] Glacor remnants',
                    group = 4
                },
                ['Dark nilas'] = {
                    type = 'int',
                    range = '0-67',
                    label = '[[File:Dark nilas.png|24x24pc]] Dark nilas',
                    help = 'Number owned, not yet used in crafting',
                    group = 5
                },
                ['Frozen core of Leng'] = {
                    type = 'int',
                    range = '0-2',
                    label = '[[File:Frozen core of Leng.png|24x24pc]] Frozen core of Leng',
                    help = 'Number owned, not yet used in crafting',
                    group = 6
                }
            },
            handler = 'archGlacor',
            genRange = 100000 -- change by the handler at very low enrage or very high enrage
        },
        ['Barrows Brothers'] = {
        	displayname = 'The Barrows Brothers',
            drops = {
                'Corruption sigil',
                --'Amulet of the forsaken',
                ["Ahrim's hood"] = {group = 1},
                ["Ahrim's robe top"] = {group = 2},
                ["Ahrim's robe skirt"] = {group = 3},
                ["Ahrim's staff"] = {group = 4},
                ["Ahrim's wand"] = {group = 5},
                ["Ahrim's book of magic"] = {group = 6},
                ["Akrisae's hood"] = {group = 1},
                ["Akrisae's robe top"] = {group = 2},
                ["Akrisae's robe skirt"] = {group = 3},
                ["Akrisae's war mace"] = {group = 4},
                ["Dharok's helm"] = {group = 1},
                ["Dharok's platebody"] = {group = 2},
                ["Dharok's platelegs"] = {group = 3},
                ["Dharok's greataxe"] = {group = 4},
                ["Guthan's helm"] = {group = 1},
                ["Guthan's platebody"] = {group = 2},
                ["Guthan's chainskirt"] = {group = 3},
                ["Guthan's warspear"] = {group = 4},
                ["Karil's coif"] = {group = 1},
                ["Karil's top"] = {group = 2},
                ["Karil's skirt"] = {group = 3},
                ["Karil's crossbow"] = {group = 4},
                ["Karil's pistol crossbow"] = {group = 5},
                ["Karil's off-hand pistol crossbow"] = {group = 6},
                ["Torag's helm"] = {group = 1},
                ["Torag's platebody"] = {group = 2},
                ["Torag's platelegs"] = {group = 3},
                ["Torag's hammer"] = {group = 4},
                ["Verac's helm"] = {group = 1},
                ["Verac's brassard"] = {group = 2},
                ["Verac's plateskirt"] = {group = 3},
                ["Verac's flail"] = {group = 4},
                ["Linza's helm"] = {group = 1},
                ["Linza's cuirass"] = {group = 2},
                ["Linza's greaves"] = {group = 3},
                ["Linza's hammer"] = {group = 4},
                ["Linza's shield"] = {group = 5},
            },
            params = {
                ['kill group'] = {
                    type = 'group',
                    label = 'Select the killed brothers',
                    range = 'Kill Ahrim the Blighted?,Kill Akrisae the Doomed?,Kill Dharok the Wretched?,Kill Guthan the Infested?,Kill Karil the Tainted?,Kill Torag the Corrupted?,Kill Verac the Defiled?,Kill Linza the Disgraced?',
                    order = 1,
                    help = 'Uniques can only be gained from the brothers which are killed.',
                },
                ['Sigil group'] = {
                    type = 'group',
                    label = 'Corruption sigil',
                    range = "Corruption sigil",
                    order = 2
                },
                ['Ahrim group'] = {
                    type = 'group',
                    label = 'Ahrim',
                    range = "Ahrim's hood,Ahrim's robe top,Ahrim's robe skirt,Ahrim's staff,Ahrim's wand,Ahrim's book of magic",
                    order = 3
                },
                ['Akrisae group'] = {
                    type = 'group',
                    label = 'Akrisae',
                    range = "Akrisae's hood,Akrisae's robe top,Akrisae's robe skirt,Akrisae's war mace",
                    order = 4
                },
                ['Dharok group'] = {
                    type = 'group',
                    label = 'Dharok',
                    range = "Dharok's helm,Dharok's platebody,Dharok's platelegs,Dharok's greataxe",
                    order = 5
                },
                ['Guthan group'] = {
                    type = 'group',
                    label = 'Guthan',
                    range = "Guthan's helm,Guthan's platebody,Guthan's chainskirt,Guthan's warspear",
                    order = 6
                },
                ['Karil group'] = {
                    type = 'group',
                    label = 'Karil',
                    range = "Karil's coif,Karil's top,Karil's skirt,Karil's crossbow,Karil's pistol crossbow,Karil's off-hand pistol crossbow",
                    order = 7
                },
                ['Torag group'] = {
                    type = 'group',
                    label = 'Torag',
                    range = "Torag's helm,Torag's platebody,Torag's platelegs,Torag's hammer",
                    order = 8
                },
                ['Verac group'] = {
                    type = 'group',
                    label = 'Verac',
                    range = "Verac's helm,Verac's brassard,Verac's plateskirt,Verac's flail",
                    order = 9
                },
                ['Linza group'] = {
                    type = 'group',
                    label = 'Linza',
                    range = "Linza's helm,Linza's cuirass,Linza's greaves,Linza's hammer,Linza's shield",
                    order = 10
                },
                ['Amulet group'] = {
                    type = 'group',
                    label = 'Amulet of the forsaken',
                    range = "Amulet of the forsaken",
                    order = 11
                },
                ['Kill Ahrim the Blighted?'] = {
                    type = 'check',
                    toggles = "Ahrim group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Akrisae the Doomed?'] = {
                    type = 'check',
                    toggles = "Akrisae group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Dharok the Wretched?'] = {
                    type = 'check',
                    toggles = "Dharok group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Guthan the Infested?'] = {
                    type = 'check',
                    toggles = "Guthan group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Karil the Tainted?'] = {
                    type = 'check',
                    toggles = "Karil group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Torag the Corrupted?'] = {
                    type = 'check',
                    toggles = "Torag group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Verac the Defiled?'] = {
                    type = 'check',
                    toggles = "Verac group",
                    help = 'If not killed it is assumed you have all his gear already.'
                },
                ['Kill Linza the Disgraced?'] = {
                    type = 'check',
                    toggles = "Linza group",
                    help = 'If not killed it is assumed you have all her gear already.'
                },
                ['Amulet of the forsaken'] = {
                    type = 'fixed',
                    help = 'Amulet drop chance is not known, so this calculator cannot account for it',
                    default = '(unknown)'
                },

            },
            handler = 'barrows',
            genRange = 15000
        },
        ['Barrows: Rise of the Six'] = {
        	displayname = 'The Barrows: Rise of the Six',
            drops = {
                ['Malevolent kiteshield'] = { droprate=1/240, group=1 },
                ['Merciless kiteshield'] = { droprate=1/240, group=1 },
                ['Vengeful kiteshield'] = { droprate=1/240, group=1 },
                ['Verac the Bobbled'] = { image='Verac bobblehead' },
                ['Dharok the Bobbled'] = { image='Dharok bobblehead' },
                ['Torag the Bobbled'] = { image='Torag bobblehead' },
                ['Guthan the Bobbled'] = { image='Guthan bobblehead' },
                ['Karil the Bobbled'] = { image='Karil bobblehead' },
                ['Ahrim the Bobbled'] = { image='Ahrim bobblehead' },
            },
            params = {
                ['Malevolent energy'] = {
                    type = 'int',
                    range = '0-1500',
                    help = 'Quantity of energy already owned'
                }
            },
            handler = 'rots',
            genRange = 5000
        },
        ['Chaos Elemental'] = {
            drops = {
                ["Dragon 2h sword"] = { droprate=1/128 },
                ["Corrupt dragon helm"] = { droprate=1/28800, group = 1 },
                ["Corrupt dragon chainbody"] = { droprate=1/28800, group = 2 },
                ["Corrupt dragon platelegs"] = { droprate=1/28800, group = 3 },
                ["Corrupt dragon plateskirt"] = { droprate=1/28800, group = 4 },
                ["Corrupt dragon battleaxe"] = { droprate=1/28800, group = 5 },
                ["Corrupt dragon dagger"] = { droprate=1/28800, group = 6 },
                ["Corrupt dragon longsword"] = { droprate=1/28800, group = 7 },
                ["Corrupt dragon mace"] = { droprate=1/28800, group = 8 },
                ["Corrupt dragon scimitar"] = { droprate=1/28800, group = 9 },
                ["Corrupt dragon spear"] = { droprate=1/28800, group = 10 },
                ["Corrupt dragon sq shield"] = { droprate=1/28800, group = 11 },
                ["Statius's full helm"] = { droprate=2/28800, group = 1 },
                ["Statius's platebody"] = { droprate=2/28800, group = 2 },
                ["Statius's platelegs"] = { droprate=2/28800, group = 3 },
                ["Statius's warhammer"] = { droprate=2/28800, group = 4 },
                ["Vesta's chainbody"] = { droprate=2/28800, group = 1 },
                ["Vesta's plateskirt"] = { droprate=2/28800, group = 2 },
                ["Vesta's longsword"] = { droprate=2/28800, group = 3 },
                ["Vesta's spear"] = { droprate=2/28800, group = 4 },
                ["Zuriel's hood"] = { droprate=2/28800, group = 1 },
                ["Zuriel's robe top"] = { droprate=2/28800, group = 2 },
                ["Zuriel's robe bottom"] = { droprate=2/28800, group = 3 },
                ["Zuriel's staff"] = { droprate=2/28800, group = 4 },
                ["Morrigan's coif"] = { droprate=2/28800, group = 1 },
                ["Morrigan's leather body"] = { droprate=2/28800, group = 2 },
                ["Morrigan's leather chaps"] = { droprate=2/28800, group = 3 },
                ["Morrigan's javelin"] = { droprate=2/28800, group = 4 },
                ["Morrigan's throwing axe"] = { droprate=2/28800, group = 5 },
                ["Ellie"] = { droprate=1/2500, threshold=500 },
            },
            params = {
                ['Dragon group'] = {
                    type = 'group',
                    label = 'Dragon',
                    range = "Dragon 2h sword",
                    order = 1
                },
                ['Corrupt dragon group'] = {
                    type = 'group',
                    label = 'Corrupt dragon',
                    range = "Corrupt dragon helm,Corrupt dragon chainbody,Corrupt dragon platelegs,Corrupt dragon plateskirt,Corrupt dragon battleaxe,Corrupt dragon dagger,Corrupt dragon longsword,Corrupt dragon mace,Corrupt dragon scimitar,Corrupt dragon spear,Corrupt dragon sq shield",
                    order = 2
                },
                ['Statius group'] = {
                    type = 'group',
                    label = 'Statius',
                    range = "Statius's full helm,Statius's platebody,Statius's platelegs,Statius's warhammer",
                    order = 3
                },
                ['Vesta group'] = {
                    type = 'group',
                    label = 'Vesta',
                    range = "Vesta's chainbody,Vesta's plateskirt,Vesta's longsword,Vesta's spear",
                    order = 4
                },
                ['Zuriel group'] = {
                    type = 'group',
                    label = 'Zuriel',
                    range = "Zuriel's hood,Zuriel's robe top,Zuriel's robe bottom,Zuriel's staff",
                    order = 5
                },
                ['Morrigan group'] = {
                    type = 'group',
                    label = 'Morrigan',
                    range = "Morrigan's coif,Morrigan's leather body,Morrigan's leather chaps,Morrigan's javelin,Morrigan's throwing axe",
                    order = 6
                },
                ['Pet group'] = {
                    type = 'group',
                    label = 'Pet',
                    range = "Ellie",
                    order = 7
                },
            },
            handler = 'default',
            genRange = 500000
        },
        ['Commander Zilyana'] = {
            drops = {
                ["Saradomin's hiss"] =  { droprate=1/384, group = 1 },
                ["Saradomin's murmur"] =  { droprate=1/384, group = 1 },
                ["Saradomin's whisper"] =  { droprate=1/384, group = 1 },
                ["Saradomin hilt"] =  { droprate=1/384, group = 2 },
                ["Godsword shard 1"] =  { droprate=1/768, group = 3 },
                ["Godsword shard 2"] =  { droprate=1/768, group = 3 },
                ["Godsword shard 3"] =  { droprate=1/768, group = 3 },
                ["Saradomin sword"] =  { droprate=1/384, group = 4 },
                ["Armadyl crossbow"] =  { droprate=1/320, group=5 },
                ["Off-hand Armadyl crossbow"] =  { droprate=1/320, group=5 },
                ["Warpriest of Saradomin helm"] = { group = 6 },
                ["Warpriest of Saradomin cape"] = { group = 7 },
                ["Warpriest of Saradomin cuirass"] = { group = 8 },
                ["Warpriest of Saradomin greaves"] = { group = 9 },
                ["Warpriest of Saradomin gauntlets"] = { group = 10 },
                ["Warpriest of Saradomin boots"] = { group = 11 },
                ["Zilyana's Notes"] =  { droprate=1/64, group = 12 },
                ["Commander Miniana"] =  { droprate=1/2500, threshold=500, HMDroprate=1/1000, group = 13 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    help = 'Hard mode only affects the pet drop rate.',
                }
            },
            handler = 'gw1',
            genRange = 20000,
        },
        ['Corporeal Beast'] = {
            drops = {
                ["Spirit shield"] = { droprate=1/64, group=1 },
                ["Spectral sigil"] = { droprate=1/1024, group=2 },
                ["Arcane sigil"] = { droprate=1/1024, group=3 },
                ["Elysian sigil"] = { droprate=1/1024, group=4 },
                ["Divine sigil"] = { droprate=1/1024, group=5 },
                ["Holy elixir"] = { droprate=1/171, group=6 },
                ["Corporeal Puppy"] = { droprate=1/2000, threshold=400 },
            },
            handler = 'default',
            genRange = 30000,
        },
        ['Croesus'] = {
            drops = {
                ['Cryptbloom helm (incomplete)'] = {group = 1},
                ['Cryptbloom top (incomplete)'] = {group = 2},
                ['Cryptbloom bottoms (incomplete)'] = {group = 3},
                ['Cryptbloom gloves (incomplete)'] = {group = 4},
                ['Cryptbloom boots (incomplete)'] = {group = 5},
                ['Croesus sporehammer'] = {group = 6},
                ['Croesus foultorch'] = {group = 7},
                ['Croesus spore sack'] = {group = 8},
                ['Scripture of Bik'] = {group = 9},
                ['Little sus'] = { droprate=1/1000, threshold=200 },
            },
            params = {
                ['piles'] = {
                    type = 'int',
                    range = '1-12',
                    default = '12',
                    label = 'Loot rolls per kill',
                    help = 'Each loot roll gives an additional chance for any unique, besides the pet.',
                }
            },
            handler = 'croesus',
            genRange = 40000
        },
        ['Dagannoth Kings'] = {
            drops = {
                ["Seers' ring"] = { group=1 },
                ["Berserker ring"] = { group=2 },
                ["Warrior ring"] = { group=3 },
                ["Archers' ring"] = { group=4 },
                ["Mud battlestaff"] = { group=5 },
                ["Dragon hatchet"] = { group=6 },
                ["Seercull"] = { group=7 },
                ["Prime hatchling"] = { group=8 },
                ["Rex hatchling"] = { group=9 },
                ["Supreme hatchling"] = { group=10 },
            },
            params = {
                ['Kill style'] = {
                    type = 'buttonselect',
                    range = 'Always all three in a row,One at a time',
                    default = 'Always all three in a row',
                    toggles = 'One at a time=kill order',
                    order = 1,
                    help = 'Killing all Kings as they spawn, or killing one until its log is completed then killing the next.',
                },
                ['kill order'] = {
                    type = 'group',
                    range = 'Dagannoth Prime,Dagannoth Rex,Dagannoth Supreme',
                    label = 'Collection completion order',
                    order = 2,
                },
                ['Dagannoth Prime'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '1',
                    order = 3,
                    help = 'Which position in the collection order is Prime.',
                },
                ['Dagannoth Rex'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '2',
                    order = 4,
                    help = 'Which position in the collection order is Rex.',
                },
                ['Dagannoth Supreme'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '3',
                    order = 5,
                    help = 'Which position in the collection order is Supreme.',
                },
            },
            handler = 'dagannothKings',
            genRange = 30000 -- Has to be a multiple of 3
        },
        ['Dragonkin Laboratory'] = {
            drops = {
                ["Greater Flurry ability codex"] = {
                    Solo = { droprate=120/10000 },
                    Duo = { droprate=60/10000 },
                    Trio = { droprate=40/10000 },
                    group = 1
                },
                ["Greater Fury ability codex"] = {
                    Solo = { droprate=120/10000 },
                    Duo = { droprate=60/10000 },
                    Trio = { droprate=40/10000 },
                    group = 2
                },
                ["Greater Barge ability codex"] = {
                    Solo = { droprate=120/10000 },
                    Duo = { droprate=60/10000 },
                    Trio = { droprate=40/10000 },
                    group = 3
                },
                ["Redacted Dragonkin Research"] = {
                    Solo = { droprate=75/1000 },
                    Duo = { droprate=50/1000 },
                    Trio = { droprate=42/1000 },
                    droprateIncreasePerKill = 1/1000,
                    group = 4
                },
                ["Diary of an Overzealous Gnome"] = {
                    Solo = { droprate=75/1000 },
                    Duo = { droprate=50/1000 },
                    Trio = { droprate=42/1000 },
                    droprateIncreasePerKill = 1/1000,
                    group = 5
                },
                ["Draconic energy"] = {
                    Solo = { droprate=1 },
                    Duo = { droprate=1 },
                    Trio = { droprate=1 },
                    group = 6
                },
                ["Bisdi"] = {
                    Solo = { droprate=1/300, threshold=60 },
                    Duo = { droprate=1/1000, threshold=200 },
                    Trio = { droprate=1/1500, threshold=300 }
                }
            },
            params = {
                ['Group size'] = {
                    type = 'buttonselect',
                    range = 'Solo,Duo,Trio',
                    help = 'Drop rates are higher in smaller groups.',
                }
            },
            handler = 'eliteDungeons',
            genRange = 5000
        },
        ['Flesh-hatcher Mhekarnahz'] = {
            drops = {
                ["Stalker's charm"] = { droprate=1/128, group=1 },
                ["Dragon harpoon"] = { droprate=1/128, group=2 },
                ["Flesh-hatchling Mhekarnahz"] = { droprate=1/800, threshold=200 },
            },
            handler = 'default',
            genRange = 10000,
        },
        ['Gate of Elidinis'] = {
        	displayname = 'The Gate of Elidinis',
            drops = {
                ["Runic attuner"] = { droprate=1/256, group = 1 },
                ["Memory dowser"] = { droprate=1/256, group = 2 },
                ["Scripture of Elidinis"] = { droprate=1/256, group = 3 },
                ["Latent Offering"] = { droprate=1/71, group = 4 },
                ["After The Flood"] = { droprate=1/10, group = 5 },
                ["Eclipsed Soul prayer codex"] = { droprate=1/256, group = 6 },
                ["Edie"] = { droprate=1/1000, threshold=200 },
            },
            handler = 'default',
            genRange = 10000
        },
        ['General Graardor'] = {
            drops = {
                ["Bandos helmet"] = { droprate=1/320, group = 1 },
                ["Bandos chestplate"] = { droprate=1/320, group = 2 },
                ["Bandos tassets"] = { droprate=1/320, group = 3 },
                ["Bandos gloves"] = { droprate=1/320, group = 4 },
                ["Bandos boots"] = { droprate=1/320, group = 5 },
                ["Bandos hilt"] = { droprate=1/384, group = 6 },
                ["Godsword shard 1"] = { droprate=1/768, group = 7 },
                ["Godsword shard 2"] = { droprate=1/768, group = 7 },
                ["Godsword shard 3"] = { droprate=1/768, group = 7 },
                ["Bandos warshield"] = { droprate=1/320, group = 8 },
                ["Warpriest of Bandos helm"] = { group = 9 },
                ["Warpriest of Bandos cape"] = { group = 10 },
                ["Warpriest of Bandos cuirass"] = { group = 11 },
                ["Warpriest of Bandos greaves"] = { group = 12 },
                ["Warpriest of Bandos gauntlets"] = { group = 13 },
                ["Warpriest of Bandos boots"] = { group = 14 },
                ["The Glory of General Graardor"] = { droprate=1/64, group = 15 },
                ["General Awwdor"] = { droprate=1/2500, threshold=500, HMDroprate=1/1000 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    help = 'Hard mode only affects the pet drop rate.',
                }
            },
            handler = 'gw1',
            genRange = 20000
        },
        ['Giant Mole'] = {
            drops = {
                ["Dragon 2h sword"] = { droprate=1/64, HMDroprate=1/64, group = 1 },
                ["Clingy mole"] = { droprate=1/50, HMDroprate=1/50, group = 2 },
                ["Rotten fang"] = { droprate=1/1000, threshold=200, HMDroprate=1/500 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Hard',
                    help = 'Hard mode increases the drop rate of all log items.',
                }
            },
            handler = 'default',
            genRange = 10000
        },
        ['Gregorovic'] = {
            drops = {
                ["Crest of Sliske"] = { droprate=1/128, HMDroprate=1/90, group=1 },
                ["Dormant anima core helm"] = { droprate=1/256, HMDroprate=1/179, group=2 },
                ["Dormant anima core body"] = { droprate=1/256, HMDroprate=1/179, group=3 },
                ["Dormant anima core legs"] = { droprate=1/256, HMDroprate=1/179, group=4 },
                ["Sliskean essence"] = { droprate=1/64, HMDroprate=1/44, group=5 },
                ["Shadow glaive"] = { droprate=1/256, HMDroprate=1/179, group=6 },
                ["Off-hand shadow glaive"] = { droprate=1/256, HMDroprate=1/179, group=7 },
                ["Greg"] = { droprate=1/2000, threshold=400, HMDroprate=1/1000, group=8 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    help = 'Hard mode increases the drop rate of all log items.',
                }
            },
            handler = 'default',
            genRange = 10000
        },
        ['Helwyr'] = {
            drops = {
                ["Crest of Seren"] = { droprate=1/128, HMDroprate=1/90, group=1 },
                ["Dormant anima core helm"] = { droprate=1/256, HMDroprate=1/179, group=2 },
                ["Dormant anima core body"] = { droprate=1/256, HMDroprate=1/179, group=3 },
                ["Dormant anima core legs"] = { droprate=1/256, HMDroprate=1/179, group=4 },
                ["Serenic essence"] = { droprate=1/64, HMDroprate=1/44, group=5 },
                ["Wand of the Cywir elders"] = { droprate=1/256, HMDroprate=1/179, group=6 },
                ["Orb of the Cywir elders"] = { droprate=1/256, HMDroprate=1/179, group=7 },
                ["Lilwyr"] = { droprate=1/2000, threshold=400, HMDroprate=1/1000, group=8 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    help = 'Hard mode increases the drop rate of all log items.',
                }
            },
            handler = 'default',
            genRange = 10000
        },
        ['Hermod'] = {
            drops = {
                ["Hermodic plate"] = { droprate=1/9, group=1 },
                ["Animated drumsticks"] = { group=2 },
                ["Herman"] = { droprate=1/2000, threshold=400, group=3 },
            },
            handler = 'hermod',
            genRange = 10000
        },
        ['Ivar, King of Bones'] = {
            drops = {
                ["Bonecrusher maul"] = { droprate=1/64, group=1 },
                ["Magic skull mask"] = { droprate=1/64, group=2 },
                ["Ivarsson"] = { droprate=1/500, threshold=100 },
            },
            handler = 'default',
            genRange = 10000,
        },
        ['Kalphite King'] = {
            drops = {
                ["Drygore longsword"] = { droprate=1/256, group=1 },
                ["Off-hand drygore longsword"] = { droprate=1/256, group=1 },
                ["Drygore mace"] = { droprate=1/256, group=2 },
                ["Off-hand drygore mace"] = { droprate=1/256, group=2 },
                ["Drygore rapier"] = { droprate=1/256, group=3 },
                ["Off-hand drygore rapier"] = { droprate=1/256, group=3 },
                ["Perfect chitin"] = { droprate=1/50, group=4 },
                ["Kalphite Grubling"] = { droprate=1/1000, threshold=200 },
            },
            handler = 'default',
            genRange = 10000
        },
        ['Kalphite Queen'] = {
            drops = {
                ["Dragon chainbody"] = { droprate=1/64, group=1 },
                ["Dragon 2h sword"] = { droprate=1/64, group=2 },
                ["Kalphite queen head"] = { droprate=1/128, group=3 },
                ["Kalphite Grublet"] = { droprate=1/1000, threshold=200, group=4 },
            },
            handler = 'default',
            genRange = 10000
        },
        ['Kerapac'] = {
            drops = {
                ['Fractured Armadyl symbol'] = { group = 1 },
                ['Fractured stabilisation gem'] = { group = 1  },
                ['Staff of Armadyl\'s fractured shaft'] = { group = 1 },
                ['Kerapac\'s wrist wraps'] = { group = 2 },
                ['Greater Concentrated blast ability codex'] = { group = 3 },
                ['Scripture of Jas'] = { group = 4 },
                ['Kerry'] = { group = 5 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Hard',
                    toggles = 'Hard=Fractured Armadyl symbol,Fractured stabilisation gem,Staff of Armadyl\'s fractured shaft',
                    help = 'Staff pieces only drop in hard mode.',
                },
                ['piles'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '3',
                    label = 'Loot rolls per kill',
                    help = '3 piles in solo, 2 piles in duo as top dps, 1 pile in duo as bottom dps or in trio.',
                }
            },
            handler = 'kerapac',
            genRange = 20000
        },
        ['King Black Dragon'] = {
            drops = {
                ["Dragon Rider gloves"] = { droprate=1/100, group = 1 },
                ["Dragon Rider boots"] = { droprate=1/100, group = 2 },
                ["Draconic visage"] = { droprate=1/252, group = 3 },
                ["King black dragon head"] = { droprate=1/128, group = 4 },
                ["Last riders"] = { group = 5 },
                ["Dragon kite ornament kit (or)"] = { droprate=1/250, group = 6 },
                ["Dragon kite ornament kit (sp)"] = { droprate=1/250, group = 7 },
                ["King Black Dragonling"] = { droprate=1/1000, threshold=100, group = 8 },
            },
            handler = 'kingBlackDragon',
            genRange = 100000
        },
        ["Kree'arra"] = {
            drops = {
                ["Armadyl helmet"] = { droprate=1/320, group = 1 },
                ["Armadyl chestplate"] = { droprate=1/320, group = 2 },
                ["Armadyl chainskirt"] = { droprate=1/320, group = 3 },
                ["Armadyl gloves"] = { droprate=1/320, group = 4 },
                ["Armadyl boots"] = { droprate=1/320, group = 5 },
                ["Armadyl hilt"] = { droprate=1/384, group = 6 },
                ["Godsword shard 1"] = { droprate=1/768, group = 7 },
                ["Godsword shard 2"] = { droprate=1/768, group = 7 },
                ["Godsword shard 3"] = { droprate=1/768, group = 7 },
                ["Armadyl buckler"] = { droprate=1/320, group = 8 },
                ["Warpriest of Armadyl helm"] = { group = 9 },
                ["Warpriest of Armadyl cape"] = { group = 10 },
                ["Warpriest of Armadyl cuirass"] = { group = 11 },
                ["Warpriest of Armadyl greaves"] = { group = 12 },
                ["Warpriest of Armadyl gauntlets"] = { group = 13 },
                ["Warpriest of Armadyl boots"] = { group = 14 },
                ["Armadyl's Assault"] = { droprate=1/64, group = 15 },
                ["Chick'arra"] = { droprate=1/2500, threshold=500, HMDroprate=1/1000, group = 16 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    help = 'Hard mode only affects the pet drop rate.',
                }
            },
            handler = 'gw1',
            genRange = 20000
        },
        ["Kril Tsutsaroth"] = {
        	displayname = "K'ril Tsutsaroth",
            drops = {
                ["Hood of subjugation"] = { droprate=1/320, group=1 },
                ["Garb of subjugation"] = { droprate=1/320, group=2 },
                ["Gown of subjugation"] = { droprate=1/320, group=3 },
                ["Gloves of subjugation"] = { droprate=1/320, group=4 },
                ["Boots of subjugation"] = { droprate=1/320, group=5 },
                ["Zamorak hilt"] = { droprate=1/384, group=6 },
                ["Godsword shard 1"] = { droprate=1/768, group=7 },
                ["Godsword shard 2"] = { droprate=1/768, group=7 },
                ["Godsword shard 3"] = { droprate=1/768, group=7 },
                ["Zamorakian spear"] = { droprate=1/384, group=8 },
                ["Steam battlestaff"] = { droprate=1/64, group=9 },
                ["Ward of subjugation"] = { droprate=1/512, group=10 },
                ["Warpriest of Zamorak helm"] = { group = 11 },
                ["Warpriest of Zamorak cape"] = { group = 12 },
                ["Warpriest of Zamorak cuirass"] = { group = 13 },
                ["Warpriest of Zamorak greaves"] = { group = 14 },
                ["Warpriest of Zamorak gauntlets"] = { group = 15 },
                ["Warpriest of Zamorak boots"] = { group = 16 },
                ["Razulei's Tale"] = { droprate=1/64, group=17 },
                ["K'ril Tinyroth"] = { droprate=1/2500, threshold=500, HMDroprate=1/1000, group=18 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    help = 'Hard mode only affects the pet drop rate.',
                }
            },
            handler = 'gw1',
            genRange = 20000
        },
        ['Legiones'] = {
            drops = {
                ["Ascension signet I"] = { order=1 },
                ["Ascension signet II"] = { order=2 },
                ["Ascension signet III"] = { order=3 },
                ["Ascension signet IV"] = { order=4 },
                ["Ascension signet V"] = { order=5 },
                ["Ascension signet VI"] = { order=6 },
                ["Legio Primulus"] = { order=7 },
                ["Legio Secundulus"] = { order=8 },
                ["Legio Tertiolus"] = { order=9 },
                ["Legio Quartulus"] = { order=10 },
                ["Legio Quintulus"] = { order=11 },
                ["Legio Sextulus"] = { order=12 },
            },
            params = {
                ['group'] = {
                    type = 'group',
                    range = 'Legio Primus,Legio Secundus,Legio Tertius,Legio Quartus,Legio Quintus,Legio Sextus',
                    label = 'Collection completion order',
                    order = 1
                },
                ['Legio Primus'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6',
                    default = '1',
                    order = 2,
                    help = 'Which position in the collection order is Primus.',
                },
                ['Legio Secundus'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6',
                    default = '2',
                    order = 3,
                    help = 'Which position in the collection order is Secundus.',
                },
                ['Legio Tertius'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6',
                    default = '3',
                    order = 4,
                    help = 'Which position in the collection order is Tertius.',
                },
                ['Legio Quartus'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6',
                    default = '4',
                    order = 5,
                    help = 'Which position in the collection order is Quartus.',
                },
                ['Legio Quintus'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6',
                    default = '5',
                    order = 6,
                    help = 'Which position in the collection order is Quintus.',
                },
                ['Legio Sextus'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6',
                    default = '6',
                    order = 7,
                    help = 'Which position in the collection order is Sextus.',
                },
            },
            handler = 'legiones',
            genRange = 20000
        },
        ['Liberation of Mazcab'] = {
            drops = {
                ["Achto Primeval gloves"] = { droptype = 'bm', group = 1 },
                ["Achto Primeval boots"] = { droptype = 'bm', group = 2 },
                ["Achto Primeval mask"] = { droptype = 'bm', group = 3 },
                ["Achto Primeval robe legs"] = { droptype = 'yaka', group = 4 },
                ["Achto Primeval robe top"] = { droptype = 'yaka', group = 5 },
                ["Achto Tempest gloves"] = { droptype = 'bm', group = 6 },
                ["Achto Tempest boots"] = { droptype = 'bm', group = 7 },
                ["Achto Tempest cowl"] = { droptype = 'bm', group = 8 },
                ["Achto Tempest chaps"] = { droptype = 'yaka', group = 9 },
                ["Achto Tempest body"] = { droptype = 'yaka', group = 10 },
                ["Achto Teralith gauntlets"] = { droptype = 'bm', group = 11 },
                ["Achto Teralith boots"] = { droptype = 'bm', group = 12 },
                ["Achto Teralith helmet"] = { droptype = 'bm', group = 13 },
                ["Achto Teralith leggings"] = { droptype = 'yaka', group = 14 },
                ["Achto Teralith cuirass"] = { droptype = 'yaka', group = 15 },
                ["Mazcab ability codex"] = { group = 16 },
                ["Lil' Tuzzy"] = { group = 17 },
                ["Diddyzag"] = { group = 18 },
                ["Yakaminu"] = { group = 19 },
            },
            params = {
                ['Bosses killed'] = {
                    type = 'buttonselect',
                    range = 'Beastmaster,Yakamaru,Full Raid',
                    default = 'Full Raid',
                    help = 'Beastmaster drops boots, gloves, helmets, and its pets. Yakamaru drops legs, bodies, and its pets.',
                    toggles = 'Beastmaster=Achto Primeval gloves,Achto Primeval boots,Achto Primeval mask,Achto Tempest gloves,Achto Tempest boots,Achto Tempest cowl,Achto Teralith gauntlets,Achto Teralith boots,Achto Teralith helmet,Lil\' Tuzzy,Diddyzag;Yakamaru=Achto Primeval robe legs,Achto Primeval robe top,Achto Tempest chaps,Achto Tempest body,Achto Teralith leggings,Achto Teralith cuirass,Yakaminu;Full Raid=Achto Primeval gloves,Achto Primeval boots,Achto Primeval mask,Achto Tempest gloves,Achto Tempest boots,Achto Tempest cowl,Achto Teralith gauntlets,Achto Teralith boots,Achto Teralith helmet,Lil\' Tuzzy,Diddyzag,Achto Primeval robe legs,Achto Primeval robe top,Achto Tempest chaps,Achto Tempest body,Achto Teralith leggings,Achto Teralith cuirass,Yakaminu',
                },
                ['Maximum reputation'] = {
                    type = 'check',
                    help = 'Gives a 20% increase to armour drop rates.',
                },
            },
            handler = 'mazcab',
            genRange = 10000
        },
        ['Magister'] = {
        	displayname = 'The Magister',
            drops = {
                ["Phylactery"] = { droprate=1/10, group = 1 },
                ["Gloves of passage"] = { droprate=1/128, group = 1 },
                ["The Minister"] = { droprate=1/500, threshold=100, group = 1 },
                "The Magister's Journal 1",
                "The Magister's Journal 2",
                "The Magister's Journal 3",
                "The Magister's Journal 4",
                "The Magister's Journal 5",
            },
            params = {},
            handler = 'theMagister',
            genRange = 10000
        },
        ['Nex'] = {
            drops = {
                ["Torva full helm"] = { droprate=1/384, group = 1 },
                ["Torva platebody"] = { droprate=1/384, group = 2 },
                ["Torva platelegs"] = { droprate=1/384, group = 3 },
                ["Torva boots"] = { droprate=1/384, group = 4 },
                ["Torva gloves"] = { droprate=1/384, group = 5 },
                ["Pernix cowl"] = { droprate=1/384, group = 6 },
                ["Pernix body"] = { droprate=1/384, group = 7 },
                ["Pernix chaps"] = { droprate=1/384, group = 8 },
                ["Pernix boots"] = { droprate=1/384, group = 9 },
                ["Pernix gloves"] = { droprate=1/384, group = 10 },
                ["Virtus mask"] = { droprate=1/384, group = 11 },
                ["Virtus robe top"] = { droprate=1/384, group = 12 },
                ["Virtus robe legs"] = { droprate=1/384, group = 13 },
                ["Virtus boots"] = { droprate=1/384, group = 14 },
                ["Virtus gloves"] = { droprate=1/384, group = 15 },
                ["Virtus wand"] = { droprate=1/384, group = 16 },
                ["Virtus book"] = { droprate=1/384, group = 17 },
                ["Zaryte bow"] = { droprate=1/384, group = 18 },
                ["Ancient emblem"] = { droprate=1/50, group = 19 },
                ["Nex's Followers"] = { droprate=3/64, group = 20 },
                ["Nexterminator"] = { droprate=1/2000, threshold=400, group = 21 },
            },
            handler = 'default',
            genRange = 20000
        },
        ['Nex, Angel of Death'] = {
            drops = {
			    ["Wand of the praesul"] = { group=1 },
			    ["Imperium core"] = { group=2 },
			    ["Praesul codex"] = { group=3 },
			    ["Intricate shadow chest"] = { group=4 },
			    ["Intricate blood stained chest"] = { group=5 },
			    ["Intricate ice chest"] = { group=6 },
			    ["Intricate smoke-shrouded chest"] = { group=7 },
			    ["Reeves"] = { droprate=1/2500, threshold=500, group=8 },
			    ["The Promised Gift"] = { droprate=1, group=9 },
			    ["The Praesul"] = { droprate=1, group=10 },
			},
            params = {
                ['Group size'] = {
                    type = 'buttonselect',
                    range = '1,2,3,4,5,6,7,7+',
                    default = '7',
                    help = 'Smaller group sizes have higher drop rates of the wand, core, and codex.',
                },
                ['Title variant'] = {
                    type = 'buttonselect',
                    range= 'Normal,Golden',
                    default = 'Normal',
                    help = 'The normal title requires 1 chest, whereas the golden title requires all 4.',
                }
            },
            handler = 'nexAod',
            genRange = 100000
        },
        ['Queen Black Dragon'] = {
            drops = {
                ["Dragon kiteshield"] = { droprate=1/250, group = 1 },
                ["Royal bolt stabiliser"] = { droprate=1/50, group = 2 },
                ["Royal frame"] = { droprate=1/50, group = 3 },
                ["Royal sight"] = { droprate=1/50, group = 4 },
                ["Royal torsion spring"] = { droprate=1/50, group = 5 },
                ["Draconic visage"] = { droprate=1/109, group = 6 },
                ["Dragonbone upgrade kit"] = { droprate=1/125, group = 7 },
                ["Queen Black Dragonling"] = { droprate=1/1000, threshold=200, group = 8 },
                ["First dragonkin journal"] = { group = 9 },
                ["Second dragonkin journal"] = { group = 10 },
                ["Third dragonkin journal"] = { group = 11 },
                ["Fourth dragonkin journal"] = { group = 12 },
            },
            handler = 'queenBlackDragon',
            genRange = 10000
        },
        ['Raksha'] = {
            drops = {
                ["Fleeting boots"] = { droprate=1/130, group=1 },
                ["Shadow spike"] = { droprate=1/325, group=2 },
                ["Greater Ricochet ability codex"] = { droprate=1/325, group=3 },
                ["Greater Chain ability codex"] = { droprate=1/325, group=4 },
                ["Divert ability codex"] = { droprate=1/325, group=5 },
                ["Raklette"] = { droprate=1/1000, threshold=200 },
            },
            handler = 'default',
            genRange = 10000
        },
        ['Rasial'] = {
            drops = {
                ["Omni guard"] = { droprate=1/640, group=1 },
                ["Soulbound lantern"] = { droprate=1/640, group=2 },
                ["Crown of the First Necromancer"] = { droprate=1/640, group=3 },
                ["Robe top of the First Necromancer"] = { droprate=1/640, group=4 },
                ["Robe bottom of the First Necromancer"] = { droprate=1/640, group=5 },
                ["Hand wrap of the First Necromancer"] = { droprate=1/640, group=6 },
                ["Foot wraps of the First Necromancer"] = { droprate=1/640, group=7 },
                ["Miso"] = { droprate=1/1500, threshold=300 },
            },
            handler = 'default',
            genRange = 10000
        },
        ['Rex Matriarchs'] = {
            drops = {
                ["Savage spear tip"] = { group=1 },
                ["Savage spear shaft"] = { group=2 },
                ["Savage spear cap"] = { group=3 },
                ["Savage plume"] = { group=4 },
                ["Heart of the Archer"] = { group=5 },
                ["Heart of the Seer"] = { group=6 },
                ["Heart of the Warrior"] = { group=7 },
                ["Heart of the Berserker"] = { group=8 },
                ["Bagra"] = { group=9 },
                ["Corbi"] = { group=10 },
                ["Pavo"] = { group=11 },
            },
            params = {
                ['Kill style'] = {
                    type = 'buttonselect',
                    range = 'Always all three in a row,One at a time',
                    default = 'Always all three in a row',
                    toggles = 'One at a time=kill order',
                    order = 1,
                    help = 'Killing all Matriarchs as they spawn, or killing one until its log is completed then killing the next.',
                },
                ['kill order'] = {
                    type = 'group',
                    range = 'Orikalka,Rathis,Pthentraken',
                    label = 'Collection completion order',
                    order = 2,
                },
                ['Orikalka'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '1',
                    order = 3,
                    help = 'Which position in the collection order is Orikalka.',
                },
                ['Rathis'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '2',
                    order = 4,
                    help = 'Which position in the collection order is Rathis.',
                },
                ['Pthentraken'] = {
                    type = 'buttonselect',
                    range = '1,2,3',
                    default = '3',
                    order = 5,
                    help = 'Which position in the collection order is Pthentraken.',
                },
            },
            handler = 'rexMatriarchs',
            genRange = 30000 -- Has to be a multiple of 3
        },
        ['Rex Matriarchs: Osseous'] = {
        	displayname = 'Rex Matriarch: Osseous',
            drops = {
                ["Savage spear tip"] = { droprate=1/450, group=1 },
                ["Savage spear shaft"] = { droprate=1/450, group=2 },
                ["Savage spear cap"] = { droprate=1/450, group=3 },
                ["Savage plume"] = { droprate=1/450, group=4 },
                ["Heart of the Berserker"] = { droprate=1/225, group=5 },
                ["Baby Osseous"] = { droprate=1/2000, threshold=1000, group=6 },
                ["Jail cell key"] = { droprate=1/399, group=7 },
                ["Occultist's ring"] = { droprate=2/399, group=8 },
            },
            handler = 'default',
            genRange = 10000
        },
        ['Silverquill, the Dreadhog'] = {
            drops = {
                ["Sanguine spines"] = { droprate=1/2, group=1 },
                ["Silver spines"] = { droprate=1/2, group=2 },
                ["Needlemouse"] = { droprate=1/500, threshold=100 },
            },
            handler = 'default',
            genRange = 10000,
        },
        ['Telos'] = {
            drops = {
                ["Orb of pure anima"] = { droptype = 'orb', group=1 },
                ["Orb of corrupted anima"] = { droptype = 'orb', group=2 },
                ["Orb of volcanic anima"] = { droptype = 'orb', group=3 },
                ["Dormant Seren godbow"] = { droptype = 'dormant', group = 4 },
                ["Dormant staff of Sliske"] = { droptype = 'dormant', group = 5 },
                ["Dormant Zaros godsword"] = { droptype = 'dormant', group = 6 },
                ["Reprisal ability codex"] = { droptype = 'dormant', group = 7 },
                ["Tess"] = { droptype = 'pet', group = 8 },
            },
            params = {
                ['Mode'] = {
                    type = 'buttonselect',
                    range = 'Claims',
                    help = 'Streaking is currently beyond the scope of this calculator.',
                    group = 1
                },
                ['Enrage'] = {
                    type = 'int',
                    range = '0-4000',
                    default = 2449,
                    help = 'Higher enrage results in higher drop rates. Enrage below 100% has drastically reduced drop rates.',
                    group = 2
                }
            },
            handler = 'telos',
            genRange = 50000 -- change by the handler at very low enrage or very high enrage
        },
        ['Sanctum of Rebirth'] = {
            drops = {
                ['Roar of Awakening'] = { droprate=1/150, HMDroprate=1/120, group = 1 },
                ["Ode to Deceit"] = { droprate=1/150, HMDroprate=1/120, group = 2 },
                ['Shard of Genesis Essence'] = { droprate=0, HMDroprate=1/75, group = 3 },
                ["Scripture of Amascut"] = { droprate=1/250, HMDroprate=1/200, group = 4 },
                ["Divine Rage prayer codex"] = { droprate=1/250, HMDroprate=1/200, group = 5 },
                ["The Brood Mother"] = { group = 6 },
                ["The Beast of Darkness"] = { group = 7 },
                ["Death and Devourers"] = { group = 8 },
                ["Neffie"] = { droprate=1/400, HMDroprate=1/240, threshold=80 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Hard',
                    toggles = 'Hard=Shard of Genesis Essence',
                    help = 'Normal mode cannot drop the Shard of Genesis Essence.',
                },
            },
            handler = 'sanctum',
            genRange = 5000
        },
        ['Shadow Reef'] = {
        	displayname = 'The Shadow Reef',
            drops = {
                ["Eldritch crossbow limb"] = { droptype = 'multidrop', group = 1 },
                ["Eldritch crossbow mechanism"] = { droptype = 'multidrop', group = 1 },
                ["Eldritch crossbow stock"]  = { droptype = 'multidrop', group = 1 },
                ["Black stone heart"] = {
                   Solo = { droprate= 1-(1-100/1000)*(1-195/1000)*(1-5000/10000) }, -- amalgamated chance to get one from any of the 3 bosses
                   Duo = { droprate= 1-(1-75/1000)*(1-200/1000)*(1-5000/10000) }, -- amalgamated chance to get one from any of the 3 bosses
                   Trio = { droprate= 1-(1-50/1000)*(1-200/1000)*(1-5000/10000) }, -- amalgamated chance to get one from any of the 3 bosses
                   group = 2
                },
                ["The Last Offering"] = {
                    Solo = { droprate= 150/1000 },
                    Duo = { droprate= 150/1000 },
                    Trio = { droprate= 150/1000 },
                    droprateIncreasePerKill = 10/1000,
                    group = 3
                },
                ["Kranon's Ancient Journal"] = {
                    Solo = { droprate= 100/1000 },
                    Duo = { droprate= 100/1000 },
                    Trio = { droprate= 100/1000 },
                    droprateIncreasePerKill = 10/1000,
                    group = 4
                },
                ["Ambi"] = {
                    Solo = { droprate=1/300, threshold=60 },
                    Duo = { droprate=1/1000, threshold=200 },
                    Trio = { droprate=1/1500, threshold=300 },
                    group = 5
                }
            },
            params = {
                ['Group size'] = {
                    type = 'buttonselect',
                    range = 'Solo,Duo,Trio',
                    help = 'Drop rates are higher in smaller groups.',
                }
            },
            handler = 'ambassador',
            genRange = 5000
        },
        ['Solak'] = {
            drops = {
                ["Torn grimoire page"] = { droprate=1, group=1 },
                ["Blightbound crossbow"] = { droprate=1/200, group=2 },
                ["Off-hand Blightbound crossbow"] = { droprate=1/200, group=3 },
                ["Erethdor's grimoire"] = { droprate=1/200, group = 4, image = "Erethdor's grimoire (token)" },
                ["Purple mushroom"] = { droprate=1/500, group = 5 },
                ["Merethiel's stave"] = { droprate=1/500, group = 6 },
                ["Solly"] = { droprate=1/1000; threshold=200, group = 7 },
            },
            handler = 'default',
            genRange = 5000
        },
        ['Temple of Aminishi'] = {
            drops = {
                ["Fishy treat"] = {
                    Solo = { droprate=5/100 },
                    Duo = { droprate=3/100 },
                    Trio = { droprate=2/100 },
                    group = 1
                },
                ["Crassian Allegiance"] = {
                    Solo = { droprate=2/100 },
                    Duo = { droprate=1/100 },
                    Trio = { droprate=1/100 },
                    droprateIncreasePerKill = 1/100,
                    group = 2
                },
                ["Masuta's warspear"] = {
                    Solo = { droprate=5/100 },
                    Duo = { droprate=3/100 },
                    Trio = { droprate=2/100 },
                    group = 3
                },
                ["Himiko's Vision"] = {
                    Solo = { droprate=2/100 },
                    Duo = { droprate=1/100 },
                    Trio = { droprate=1/100 },
                    droprateIncreasePerKill = 1/100,
                    group = 4
                },
                ["Ancient scale"] = {
                    Solo = { droprate=1 },
                    Duo = { droprate=1 },
                    Trio = { droprate=1 },
                    group = 5
                },
                ["Kuroryu"] = {
                    Solo = { droprate=1/300, threshold=60 },
                    Duo = { droprate=1/1000, threshold=200 },
                    Trio = { droprate=1/1500, threshold=300 },
                    group = 6
                }
            },
            params = {
                ['Group size'] = {
                    type = 'buttonselect',
                    range = 'Solo,Duo,Trio',
                    help = 'Drop rates are higher in smaller groups.',
                }
            },
            handler = 'eliteDungeons',
            genRange = 5000
        },
        ['Twin Furies'] = {
        	displayname = 'The Twin Furies',
            drops = {
                ["Crest of Zamorak"] = { droprate=1/128, HMDroprate=1/90, group=1 },
                ["Dormant anima core helm"] = { droprate=1/256, HMDroprate=1/179, group=2 },
                ["Dormant anima core body"] = { droprate=1/256, HMDroprate=1/179, group=3 },
                ["Dormant anima core legs"] = { droprate=1/256, HMDroprate=1/179, group=4 },
                ["Zamorakian essence"] = { droprate=1/64, HMDroprate=1/44, group=5 },
                ["Blade of Nymora"] = { droprate=1/256, HMDroprate=1/179, group=6 },
                ["Blade of Avaryss"] = { droprate=1/256, HMDroprate=1/179, group=7 },
                ["Nylessa"] = { droprate=1/2000, threshold=400, HMDroprate=1/1000, group=8 },
                ["Ava"] = { droprate=1/2000, threshold=400, HMDroprate=1/1000, image='Ava (pet) icon', group=9 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal'
                }
            },
            handler = 'default',
            genRange = 10000
        },
        ['TzKal-Zuk'] = {
            drops = {
                ['Obsidian blade'] = { group = 1 },
                ['Magma core'] = { group = 2 },
                ['Ancient hilt'] = { group = 3 },
                ['Igneous stone'] = { droprate = 1, group = 4 },
                ['Magma Tempest ability codex'] = { droprate=1/100, HMDroprate=1/50, group = 5 },
                ['Scripture of Ful'] = { droprate=1/100, HMDroprate=1/50, group = 6 },
                ['Little Zuk'] = {droprate=1/500, HMDroprate=1/300, threshold=100, group=7 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Hard',
                    toggles = 'Hard=Obsidian blade,Magma core,Ancient hilt',
                    help = 'Sword pieces can only drop in hard mode.',
                },
                Checkpoints = {
                    type = 'buttonselect',
                    default = 'false',
                    label = 'With checkpoints',
                    range = 'With,Without',
                    toggles = 'Without=Igneous stone',
                    help = 'Not using checkpoints increases the drop rate of sword pieces, and awards Igneous Stones.',
                }
            },
	        handler = 'zuk',
            genRange = 3000
        },
        ['TzTok-Jad and Har-Aken'] = {
            drops = {
                ['Shrimpy'] = { droprate=1/200, threshold=40 }
            },
            handler = 'default',
            genRange = 5000
        },
        ['Vindicta & Gorvek'] = {
            drops = {
                ["Crest of Zaros"] = { droprate=1/128, HMDroprate=1/90, group=1 },
                ["Dormant anima core helm"] = { droprate=1/255, HMDroprate=1/179, group=2 },
                ["Dormant anima core body"] = { droprate=1/255, HMDroprate=1/179, group=3 },
                ["Dormant anima core legs"] = { droprate=1/255, HMDroprate=1/179, group=4 },
                ["Zarosian essence"] = { droprate=1/64, HMDroprate=1/44, group=5 },
                ["Dragon Rider lance"] = { droprate=1/255, HMDroprate=1/179, group=6 },
                ["Rawrvek"] = { droprate=1/2000, threshold=400, HMDroprate=1/1000, group=7 },
                ["Vindiddy"] = { droprate=1/2000, threshold=400, HMDroprate=1/1000, group=8 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal'
                }
            },
            handler = 'default',
            genRange = 10000
        },
        ['Vorago'] = {
            drops = {
                ['Seismic wand'] = { group = 1 },
                ['Seismic singularity'] = { group = 2 },
                ['Tectonic energy'] = { group = 3 },
                ['Vitalis']= { image='Vitalis (pet) icon', group = 4 },
                ['Bombi'] = { group = 5 }
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Normal',
                    toggles = 'Hard=Bombi',
                    help = 'Bombi can only drop in Hard mode.',
                },
                ['Lootpiles per kill'] = {
                    type = 'buttonselect',
                    range = '1,1.25,1.66,2,2.5,3,4,5',
                    default = '1',
                    help = 'Depends on group size and luck, but is exactly 5 in solo, or averages 1 in 5-player, 1.25 in 4-player, 1.66 in trio, or 2.5 in duo. Affects seismics but not pets.',
                }
            },
            handler = 'vorago',
            genRange = 10000
        },
        ['Zamorak'] = {
            drops = {
                ['Chaos Roar ability codex'] = {droptype = 'roar', group = 1},
                ['Top of the Last Guardian\'s bow'] = {droptype = 'bow', group = 2},
                ['Divine bowstring'] = {droptype = 'bow', group = 3},
                ['Bottom of the Last Guardian\'s bow'] = {droptype = 'bow', group = 4},
                ['Vestments of havoc robe top'] = {droptype = 'armour', group = 5},
                ['Vestments of havoc robe bottom'] = {droptype = 'armour', group = 6},
                ['Vestments of havoc hood'] = {droptype = 'armour', group = 7},
                ['Vestments of havoc boots'] = {droptype = 'armour', group = 8},
                ['Codex of lost knowledge'] = {droptype = 'dex', group = 9},
                ['Jewels of Zamorak'] = {droptype = 'pet', group = 10},
            },
            params = {
                ['Mode or Enrage'] = {
                    type = 'select',
                    range = 'Story,Normal,0%,20%,50%,100%,150%,200%,300%,400%,500%,750%,900%,1000%,1250%,1500%,2000%+',
                    default = '100%',
                    toggles = '100%,150%,200%,300%,400%,500%,750%,900%,1000%,1250%,1500%,2000%+=Include bad luck mitigation',
                    group = 1,
                },
                ['Include bad luck mitigation'] = {
                    type = 'buttonselect',
                    range = 'Yes,No',
                    default = 'Yes',
                    help = 'Bad luck mitigation only affects kills at 100% enrage or higher',
                    group = 2,
                },
                ['Group size'] = {
                    type = 'buttonselect',
                    range = 'Solo,Group',
                    default = 'Solo',
                    group = 3,
                    help = 'Group size only affects pet drop rate.',
                }
            },
            handler = 'zamorak',
            genRange = 80000 -- can be overwritten in handler
        },
        ['Zemouregal & Vorkath'] = {
            drops = {
                ['Vorkath\'s spike'] = { droprate=1/45, HMDroprate=1/15, group = 1 },
                ['Vorkath\'s scale'] = { droprate=0, HMDroprate=1/150, group = 2 },
                ['Invoke Lord of Bones incantation codex'] = { droprate=1/249, HMDroprate=1/150, group = 3 },
                ['Vorki'] = {droprate=1/2000, HMDroprate=1/1000, threshold=400, group=4 },
            },
            params = {
                Mode = {
                    type = 'buttonselect',
                    range = 'Normal,Hard',
                    default = 'Hard',
                    toggles = 'Hard=Vorkath\'s scale',
                    help = 'Vorkath\'s scale can only drop in hard mode.',
                },
            },
	        handler = 'default',
            genRange = 10000
        },
    }
}
-- </nowiki>