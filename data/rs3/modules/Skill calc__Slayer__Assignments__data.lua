--[=[
     Notations found in this Module:
        * name:     Name of product
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * icon:     Alternate image location
        * iconSize: Used to modify large images into an icon
        * level:    Creature level
        * level2:   Slayer Level required to complete
        * xp:       Experience gained
        * noStrat:  Used if there is no /Strategies page
            - no strat if not present
            - 0 located on /Strategies page
            - 1 located on the main page
            - 2 custom page
        * strat:    Used for custom page
        * single:   Can only be killed once
--]=]
local subMethods = {};

    --Assignments (some missing, some missing the XP value)
subMethods["Unassigned"] =
            {
                {
                    name        = "Wild jade vine",
                    icon        = "Wild jade vine (stage 1)",
                    iconSize    = 27,
                    level       = 72,
                    level2      = 59,
                    xp          = 2500,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Night spider",
                    icon        = "Night spider icon",
                    level       = 73,
                    level2      = 41,
                    xp          = 0
                }, {
                    name        = "Phoenix",
                    icon        = "Phoenix (monster) chathead",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 51,
                    xp          = 500
                }, {
                    name        = "Phoenix",
                    icon        = "Phoenix (monster) chathead",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 51,
                    xp          = 5000,
                    single      = 0
                }, {
                    name        = "'Rum'-pumped crab",
                    icon        = "'Rum'-pumped crab icon",
                    level       = 84,
                    level2      = 61,
                    xp          = 0
                }
            };

subMethods["Aberrant Spectres"] =
            {
                {
                    name        = "Aberrant spectre",
                    icon        = "Aberrant spectre icon",
                    level       = 72,
                    level2      = 60,
                    xp          = 109.6
                }, {
                    name        = "Aberrant spectre#Smoke Dungeon",
                    icon        = "Aberrant spectre",
                    iconSize    = 27,
                    title       = "Aberrant spectre (Smoke Dungeon)",
                    level       = 78,
                    level2      = 60,
                    xp          = 123
                }, {
                    name        = "Aberrant Spectre Champion",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 60,
                    xp          = 45.4
                }
            };

subMethods["Abyssal Demons"] =
            {
                {
                    name        = "Abyssal demon",
                    icon        = "Abyssal demon icon",
                    level       = 98,
                    level2      = 85,
                    xp          = 278,
                    noStrat     = 0
                }, {
                    name        = "Abyssal demon (elite)",
                    icon        = "Abyssal demon icon",
                    level       = 107,
                    level2      = 85,
                    xp          = 1069
                }, {
                    name        = "Abyssal demon (Heart of Gielinor)",
                    icon        = "Abyssal demon icon",
                    title       = "Abyssal demon",
                    eLink       = "([[Heart of Gielinor]])",
                    level       = 108,
                    level2      = 85,
                    xp          = 334.2
                }
            };

subMethods["Acheron Mammoths"] =
            {
                {
                    name        = "Acheron mammoth",
                    icon        = "Acheron mammoth icon",
                    level       = 135,
                    level2      = 96,
                    xp          = 4215,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }
            };

subMethods["Acolytes Of Seiryu"] =
            {
                {
                    name        = "Anagami",
                    iconSize    = 27,
                    level       = 124,
                    level2      = 96,
                    xp          = 0, --"Varies"
                }, {
                    name        = "Arhat",
                    iconSize    = 27,
                    level       = 126,
                    level2      = 96,
                    xp          = 0, --"Varies"
                }, {
                    name        = "Sakadagami",
                    iconSize    = 27,
                    level       = 118,
                    level2      = 93,
                    xp          = 0
                }
            };

subMethods["Adamant Dragons"] =
            {
                {
                    name        = "Adamant dragon",
                    iconSize    = 27,
                    level       = 116,
                    level2      = 1,
                    xp          = 655.6,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Airuts"] =
            {
                {
                    name        = "Airut",
                    icon        = "Airut icon",
                    level       = 122,
                    level2      = 92,
                    xp          = 800.2,
                    noStrat     = 0
                }, { -- Needs to be checked
                    name        = "Sickly airut",
                    page        = "Sickly airut#Poisoned",
                    eLink       = "(Poisoned)",
                    icon        = "Airut icon",
                    level       = 122,
                    level2      = 1,
                    xp          = 0,
                    noStrat     = 0
                }, {
                    name        = "Sickly airut",
                    page        = "Sickly airut#Nemi Forest (Melee)",
                    eLink       = "(Melee)",
                    icon        = "Airut icon",
                    level       = 1,
                    level2      = 1,
                    xp          = 0,
                    noStrat     = 0
                }, {
                    name        = "Sickly airut",
                    page        = "Sickly airut#Nemi Forest (Ranged)",
                    eLink       = "(Ranged)",
                    icon        = "Airut icon",
                    level       = 1,
                    level2      = 1,
                    xp          = 0,
                    noStrat     = 0
                }
            };

subMethods["Aquanites"] =
            {
                {
                    name        = "Aquanite",
                    icon        = "Aquanite icon",
                    level       = 95,
                    level2      = 78,
                    xp          = 212.6,
                    noStrat     = 0
                }, {
                    name        = "Aquanite (elite)",
                    icon        = "Aquanite icon",
                    level       = 104,
                    level2      = 78,
                    xp          = 968
                }
            };

subMethods["Automatons"] =
            {
                {
                    name        = "Automaton Generator",
                    icon        = "Automaton Guardian icon",
                    level       = 115,
                    level2      = 67,
                    xp          = 624,
                    strat       = "Automaton/Strategies|Strategy",
                    noStrat     = 2
                }, {
                    name        = "Automaton Guardian",
                    icon        = "Automaton Guardian icon",
                    level       = 115,
                    level2      = 67,
                    xp          = 624,
                    strat       = "Automaton/Strategies|Strategy",
                    noStrat     = 2
                },  {
                    name        = "Automaton Tracer",
                    icon        = "Automaton Guardian icon",
                    level       = 115,
                    level2      = 67,
                    xp          = 624,
                    strat       = "Automaton/Strategies|Strategy",
                    noStrat     = 2
                }
            };

subMethods["Aviansies"] =
            {
                {
                    name        = "Aviansie",
                    eLink       = "(melee)",
                    iconSize    = 27,
                    level       = 89,
                    level2      = 1,
                    xp          = 171,
                    noStrat     = 0
                }, {
                    name        = "Aviansie",
                    eLink       = "(melee)",
                    iconSize    = 27,
                    level       = 92,
                    level2      = 1,
                    xp          = 187,
                    noStrat     = 0
                }, {
                    name        = "Aviansie",
                    eLink       = "(melee)",
                    iconSize    = 27,
                    level       = 95,
                    level2      = 1,
                    xp          = 207,
                    noStrat     = 0
                }, {
                    name        = "Aviansie",
                    eLink       = "(ranged)",
                    iconSize    = 27,
                    level       = 89,
                    level2      = 1,
                    xp          = 171,
                    noStrat     = 0
                }, {
                    name        = "Aviansie",
                    eLink       = "(ranged)",
                    iconSize    = 27,
                    level       = 92,
                    level2      = 1,
                    xp          = 187,
                    noStrat     = 0
                }, {
                    name        = "Aviansie",
                    eLink       = "(ranged)",
                    iconSize    = 27,
                    level       = 95,
                    level2      = 1,
                    xp          = 207,
                    noStrat     = 0
                }
            };

subMethods["Banshees"] =
            {
                {
                    name        = "Banshee",
                    icon        = "Banshee icon",
                    level       = 37,
                    level2      = 15,
                    xp          = 15.2,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Basilisks"] =
            {
                {
                    name        = "Basilisk",
                    eLink       = "(Large)",
                    icon        = "Basilisk icon",
                    level       = 77,
                    level2      = 40,
                    xp          = 79.6
                }, {
                    name        = "Basilisk",
                    eLink       = "(Small)",
                    icon        = "Basilisk icon",
                    level       = 70,
                    level2      = 40,
                    xp          = 47.6
                }, {
                    name        = "Basilisk boss",
                    icon        = "Basilisk icon",
                    level       = 96,
                    level2      = 40,
                    xp          = 1000,
                    single      = 0,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Black Demons"] =
            {
                {
                    name        = "Black demon",
                    icon        = "Black demon chathead",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 294.4,
                    noStrat     = 0
                }
            };

subMethods["Black Dragons"] =
            {
                {
                    name        = "Black dragon",
                    iconSize    = 27,
                    level       = 100,
                    level2      = 1,
                    xp          = 245,
                    noStrat     = 0
                }, {
                    name        = "King Black Dragon",
                    icon        = "King Black Dragon chathead",
                    iconSize    = 27,
                    level       = 276,
                    level2      = 1,
                    xp          = 1050.6,
                    noStrat     = 0
                }, {
                    name        = "Queen Black Dragon",
                    icon        = "Queen Black Dragon Head Detail",
                    iconSize    = 27,
                    level       = 900,
                    level2      = 1,
                    xp          = 1693.5,
                    noStrat     = 0
                }
            };

subMethods["Blue Dragons"] =
            {
                {
                    name        = "Baby blue dragon",
                    iconSize    = 27,
                    level       = 44,
                    level2      = 1,
                    xp          = 18.8
                }, {
                    name        = "Blue dragon",
                    icon        = "Blue dragon (1)",
                    iconSize    = 27,
                    level       = 74,
                    level2      = 1,
                    xp          = 93.8,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Bloodvelds"] =
            {
                {
                    name        = "Bloodveld",
                    icon        = "Bloodveld icon",
                    level       = 61,
                    level2      = 50,
                    xp          = 36.8,
                    noStrat     = 0
                }, {
                    name        = "Bloodveld",
                    icon        = "Bloodveld icon",
                    level       = 68,
                    level2      = 50,
                    xp          = 84.4,
                    noStrat     = 0
                }, {
                    name        = "Bloodveld",
                    eLink       = "([[God Wars Dungeon|GWD]])",
                    icon        = "Bloodveld icon",
                    level       = 92,
                    level2      = 50,
                    xp          = 188,
                    noStrat     = 0
                }, {
                    name        = "Bloodveld",
                    eLink       = "([[Meiyerditch]])",
                    icon        = "Bloodveld icon",
                    level       = 92,
                    level2      = 50,
                    xp          = 188,
                    noStrat     = 0
                }
            };

subMethods["Bronze Dragons"] =
            {
                {
                    name        = "Bronze dragon",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 1,
                    xp          = 124.5,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Camel Warriors"] =
            {
                {
                    name        = "Camel Warrior",
                    icon        = "Camel Warrior icon",
                    level       = 132,
                    level2      = 96,
                    xp          = 4768.8,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }
            };

subMethods["Cave Bugs"] =
            {
                {
                    name        = "Cave bug",
                    icon        = "Cave bug icon",
                    level       = 8,
                    level2      = 7,
                    xp          = 7
                }
            };

subMethods["Cave Crawlers"] =
            {
                {
                    name        = "Cave crawler",
                    icon        = "Cave crawler icon",
                    level       = 53,
                    level2      = 10,
                    xp          = 24.5
                }, {
                    name        = "Cave crawler",
                    icon        = "Cave crawler icon",
                    level       = 74,
                    level2      = 10,
                    xp          = 49.5
                }, {
                    name        = "Cave crawler",
                    icon        = "Cave crawler icon",
                    level       = 78,
                    level2      = 10,
                    xp          = 57.6
                }, {
                    name        = "Cave crawler (Dungeoneering)",
                    icon        = "Cave crawler icon",
                    level       = 29,
                    level2      = 10,
                    xp          = 24.8
                }, {
                    name        = "Monstrous cave crawler",
                    icon        = "Cave crawler icon",
                    level       = 96,
                    level2      = 10,
                    xp          = 854,
                    single      = 0
                }
            };

subMethods["Cave Horrors"] =
            {
                {
                    name        = "Cave horror",
                    icon        = "Cave horror icon",
                    level       = 77,
                    level2      = 58,
                    xp          = 58
                }, {
                    name        = "Cave horror (elite)",
                    icon        = "Cave horror icon",
                    level       = 86,
                    level2      = 58,
                    xp          = 509
                }, {
                    name        = "Unspeakable horror",
                    title       = "Unspeakable horrors",
                    icon        = "Unspeakable horror icon",
                    level       = 105,
                    level2      = 58,
                    xp          = 440
                }, {
                    name        = "Unspeakable horror (elite)",
                    title       = "Unspeakable horrors (elite)",
                    icon        = "Unspeakable horror icon",
                    level       = 105, --?
                    level2      = 58,
                    xp          = 0, --?
                }
            };

subMethods["Cave Slimes"] =
            {
                {
                    name        = "Cave slime",
                    icon        = "Cave slime icon",
                    level       = 26,
                    level2      = 17,
                    xp          = 11
                }
            };

subMethods["Celestial Dragons"] =
            {
                {
                    name        = "Celestial dragon",
                    icon        = "Celestial dragon chathead",
                    iconSize    = 27,
                    level       = 127,
                    level2      = 1,
                    xp          = 976.3
                }
            };

subMethods["Chaeldar Slayer Challenges"] =
            {
                {
                    name        = "Chaeldar#Slayer Challenge",
                    title       = "Chaeldar Slayer Challenge",
                    icon        = "Chaeldar chathead",
                    iconSize    = 27,
                    level       = 58,
                    level2      = 57,
                    xp          = 10000
                }
            };

subMethods["Cockatrice"] =
            {
                {
                    name        = "Cockatrice",
                    icon        = "Cockatrice icon",
                    level       = 44,
                    level2      = 25,
                    xp          = 23.4
                }
            };

subMethods["Corrupted Creatures"] =
            {
                {
                    name        = "Corrupted dust devil",
                    icon        = "Corrupted dust devil icon",
                    level       = 107,
                    level2      = 97,
                    xp          = 714
                }, {
                    name        = "Corrupted kalphite guardian",
                    icon        = "Corrupted kalphite icon",
                    level       = 110,
                    level2      = 100,
                    xp          = 494
                }, {
                    name        = "Corrupted kalphite marauder",
                    icon        = "Corrupted kalphite icon",
                    level       = 110,
                    level2      = 100,
                    xp          = 494
                }, {
                    name        = "Corrupted lizard",
                    icon        = "Corrupted lizard icon",
                    level       = 105,
                    level2      = 94,
                    xp          = 560
                }, {
                    name        = "Corrupted scarab",
                    iconSize    = 27,
                    level       = 101,
                    level2      = 91,
                    xp          = 408
                }, {
                    name        = "Corrupted scorpion",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 88,
                    xp          = 371
                }, {
                    name        = "Corrupted worker",
                    icon        = "Corrupted worker icon",
                    level       = 113,
                    level2      = 103,
                    xp          = 653
                }
            };

subMethods["Crocodiles"] =
            {
                {
                    name        = "Crocodile akh",
                    icon        = "Crocodile akh icon",
                    level       = 115,
                    level2      = 111,
                    xp          = 799
                }
            };

subMethods["Crystal Shapeshifters"] =
            {
                {
                    name        = "Crystal Shapeshifter",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 80,
                    xp          = 1269.8
                }
            };

subMethods["Dagannoths"] =
            {
                {
                    name        = "Dagannoth (Waterbirth Island)",
                    title       = "Dagannoth",
                    eLink       = "(melee)",
                    icon        = "Dagannoth melee",
                    iconSize    = 27,
                    level       = 78,
                    level2      = 1,
                    xp          = 57.6
                }, {
                    name        = "Dagannoth (Waterbirth Island)",
                    title       = "Dagannoth",
                    eLink       = "(melee)",
                    icon        = "Dagannoth melee",
                    iconSize    = 27,
                    level       = 79,
                    level2      = 1,
                    xp          = 61
                }, {
                    name        = "Dagannoth (Waterbirth Island)",
                    title       = "Dagannoth",
                    eLink       = "([[Blood Runs Deep]])",
                    icon        = "Dagannoth melee",
                    iconSize    = 27,
                    level       = 78,
                    level2      = 1,
                    xp          = 0, --"?"
                }, {
                    name        = "Dagannoth (Waterbirth Island, ranged)",
                    title       = "Dagannoth",
                    eLink       = "(ranged)",
                    icon        = "Dagannoth ranged",
                    iconSize    = 27,
                    level       = 78,
                    level2      = 1,
                    xp          = 57.6
                }, {
                    name        = "Dagannoth (Waterbirth Island, ranged)",
                    title       = "Dagannoth",
                    eLink       = "(ranged)",
                    icon        = "Dagannoth ranged",
                    iconSize    = 27,
                    level       = 79,
                    level2      = 1,
                    xp          = 64
                }, {
                    name        = "Dagannoth guardian",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 326.6
                }, {
                    name        = "Dagannoth Mother (Blood Runs Deep)",
                    title       = "Dagannoth Mother",
                    icon        = "Dagannoth mother chathead",
                    iconSize    = 27,
                    level       = 102,
                    level2      = 65,
                    xp          = 249
                }, {
                    name        = "Dagannoth Prime",
                    iconSize    = 27,
                    level       = 303,
                    level2      = 1,
                    xp          = 1068,
                    strat       = "Dagannoth Kings/Strategies|Strategy",
                    noStrat     = 2
                }, {
                    name        = "Dagannoth Rex",
                    iconSize    = 27,
                    level       = 303,
                    level2      = 1,
                    xp          = 1068,
                    strat       = "Dagannoth Kings/Strategies|Strategy",
                    noStrat     = 2
                }, {
                    name        = "Dagannoth sentinel",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 250
                }, {
                    name        = "Dagannoth spawn",
                    iconSize    = 27,
                    level       = 65,
                    level2      = 1,
                    xp          = 39.4
                }, {
                    name        = "Dagannoth Supreme",
                    iconSize    = 27,
                    level       = 303,
                    level2      = 1,
                    xp          = 1068,
                    strat       = "Dagannoth Kings/Strategies|Strategy",
                    noStrat     = 2
                }
            };

subMethods["Dark Beasts"] =
            {
                {
                    name        = "Dark beast",
                    icon        = "Dark beast icon",
                    level       = 105,
                    level2      = 90,
                    xp          = 331.4,
                    noStrat     = 0
                }, {
                    name        = "Dark beast (elite)",
                    icon        = "Dark beast icon",
                    level       = 114,
                    level2      = 90,
                    xp          = 1372.8
                }, {
                    name        = "Revenant dark beast",
                    icon        = "Rev dark beast",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 1,
                    xp          = 415.6
                }
            };

subMethods["Desert Lizards"] =
            {
                {
                    name        = "Desert Lizard",
                    icon        = "Desert Lizard icon",
                    level       = 35,
                    level2      = 22,
                    xp          = 14
                }, {
                    name        = "Desert Lizard",
                    icon        = "Desert Lizard icon",
                    level       = 49,
                    level2      = 22,
                    xp          = 21.6
                }, {
                    name        = "Desert Lizard",
                    icon        = "Desert Lizard icon",
                    level       = 63,
                    level2      = 22,
                    xp          = 34.2
                }, {
                    sLink       = "Corrupted Creature:",
                    name        = "Corrupted lizard",
                    title       = "Desert lizard",
                    icon        = "Corrupted lizard icon",
                    level       = 105,
                    level2      = 94,
                    xp          = 560
                }
            };

subMethods["Desert Strykewyrms"] =
            {
                {
                    name        = "Desert strykewyrm",
                    icon        = "Desert strykewyrm icon",
                    level       = 103,
                    level2      = 77,
                    xp          = 376.5
                }
            }

        --Dinosaurs
subMethods["Dinosaurs"] =
            {
                {
                    name        = "Feral Dinosaur",
                    icon		= "Feral Dinosaur icon",
                    level       = 160,
                    level2      = 90,
                    xp          = 1810
                }, {
                    name        = "Brutish dinosaur",
                    icon		= "Brutish dinosaur icon",
                    level       = 164,
                    level2      = 99,
                    xp          = 2757
                }, {
                    name        = "Venomous dinosaur",
                    icon		= "Venomous dinosaur icon",
                    level       = 172,
                    level2      = 105,
                    xp          = 1332
                }, {
                    name        = "Ripper dinosaur",
                    icon		= "Ripper dinosaur icon",
                    level       = 176,
                    level2      = 114,
                    xp          = 1961
                }
            };

subMethods["Dust Devils"] =
            {
                {
                    name        = "Corrupted dust devil",
                    icon        = "Corrupted dust devil icon",
                    level       = 107,
                    level2      = 97,
                    xp          = 714
                }, {
                    name        = "Dust devil",
                    icon        = "Dust devil icon",
                    level       = 85,
                    level2      = 65,
                    xp          = 192.8
                }, {
                    name        = "Dust devil (elite)",
                    icon        = "Dust devil icon",
                    level       = 95,
                    level2      = 65,
                    xp          = 684
                }
            };

subMethods["Edimmu"] =
            {
                {
                    name        = "Edimmu",
                    icon        = "Edimmu icon",
                    level       = 122,
                    level2      = 90,
                    xp          = 880.2
                }, {
                    name        = "Edimmu (Dungeoneering)",
                    icon        = "Edimmu icon",
                    level       = 122,
                    level2      = 90,
                    xp          = 2056
                }, {
                    name        = "Edimmu (elite)",
                    icon        = "Edimmu icon",
                    level       = 125,
                    level2      = 90,
                    xp          = 2044
                }
            };

subMethods["Elves"] =
            {
                {
                    name        = "Elf warrior",
                    eLink       = "(melee)",
                    icon        = "Elf warrior (Iorwerth warrior)",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 0,
                    xp          = 73.6,
                    strat       = "#Slayer Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Elf warrior",
                    eLink       = "(range)",
                    icon        = "Elf warrior (Iorwerth ranger)",
                    iconSize    = 27,
                    level       = 89,
                    level2      = 0,
                    xp          = 89.4,
                    strat       = "#Slayer Strategy|Strategy",
                    noStrat     = 1
                }
            }

do
	local feverSpider =
                {
                    name        = "Fever spider",
                    icon        = "Fever spider icon",
                    level       = 70,
                    level2      = 42,
                    xp          = 86.6
                };
	subMethods["Fever Spiders"] = { feverSpider };
	subMethods["Spiders"] = { feverSpider };
end

subMethods["Fire Giants"] =
            {
                {
                    name        = "Fire giant",
                    iconSize    = 27,
                    level       = 85,
                    level2      = 1,
                    xp          = 161.2
                }
            };

subMethods["Fungal Magis"] =
            {
                {
                    name        = "Fungal mage",
                    iconSize    = 27,
                    level       = 81,
                    level2      = 1,
                    xp          = 63.6
                }
            };

subMethods["Ganodermic Creatures"] =
            {
                {
                    name        = "Ganodermic beast",
                    icon        = "Ganodermic beast icon",
                    level       = 112,
                    level2      = 95,
                    xp          = 565,
                    noStrat     = 0
                }, {
                    name        = "Ganodermic runt",
                    icon        = "Ganodermic runt icon",
                    level       = 112,
                    level2      = 95,
                    xp          = 565
                }
            };

subMethods["Gargoyles"] =
            {
                {
                    name        = "Gargoyle",
                    icon        = "Gargoyle icon",
                    level       = 93,
                    level2      = 75,
                    xp          = 197.4
                }
            };

subMethods["Gelatinous Abominations"] =
            {
                {
                    name        = "Gelatinous abomination",
                    icon        = "Gelatinous Abomination icon",
                    level       = 4,
                    level2      = 1,
                    xp          = 6.6
                }
            };

subMethods["Gemstone Dragons"] =
            {
                {
                    name        = "Dragonstone dragon",
                    icon        = "Dragonstone dragon icon",
                    level       = 119,
                    level2      = 95,
                    xp          = 1448.4
                }, {
                    name        = "Hydrix dragon",
                    icon        = "Hydrix dragon icon",
                    level       = 133,
                    level2      = 101,
                    xp          = 4768.8
                }, {
                    name        = "Onyx dragon",
                    icon        = "Onyx dragon icon",
                    level       = 126,
                    level2      = 98,
                    xp          = 1858.8
                }
            };

subMethods["Ghosts"] =
            {
                {
                    name        = "Revenant cyclops",
                    iconSize    = 27,
                    level       = 60,
                    level2      = 1,
                    xp          = 93.2,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant dark beast",
                    icon        = "Rev dark beast",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 1,
                    xp          = 415.6,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant demon",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 1,
                    xp          = 175,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant dragon",
                    iconSize    = 27,
                    level       = 126,
                    level2      = 1,
                    xp          = 712.4,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant goblin",
                    iconSize    = 27,
                    level       = 16,
                    level2      = 1,
                    xp          = 27.8,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant goblin",
                    iconSize    = 27,
                    level       = 19,
                    level2      = 1,
                    xp          = 28.4,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant goblin",
                    iconSize    = 27,
                    level       = 22,
                    level2      = 1,
                    xp          = 29.6
                }, {
                    name        = "Revenant goblin",
                    iconSize    = 27,
                    level       = 28,
                    level2      = 1,
                    xp          = 34.6,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Spiritual guardian",
                    icon        = "Spiritual guardian icon",
                    level       = 82,
                    level2      = 63,
                    xp          = 239.8
                }, {
                    name        = "Revenant hellhound",
                    iconSize    = 27,
                    level       = 70,
                    level2      = 1,
                    xp          = 122.2,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant hobgoblin",
                    iconSize    = 27,
                    level       = 44,
                    level2      = 1,
                    xp          = 56.6,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant icefiend",
                    iconSize    = 27,
                    level       = 37,
                    level2      = 1,
                    xp          = 45.6,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant imp",
                    iconSize    = 27,
                    level       = 14,
                    level2      = 1,
                    xp          = 25,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant knight",
                    iconSize    = 27,
                    level       = 119,
                    level2      = 1,
                    xp          = 552.8,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant ork",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 269.2,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant pyrefiend",
                    iconSize    = 27,
                    level       = 40,
                    level2      = 1,
                    xp          = 50.2,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant vampyre",
                    iconSize    = 27,
                    level       = 47,
                    level2      = 1,
                    xp          = 62.2,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Revenant werewolf",
                    iconSize    = 27,
                    level       = 53,
                    level2      = 1,
                    xp          = 74.4,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }, {
                    name        = "Tormented wraith",
                    iconSize    = 27,
                    level       = 42,
                    level2      = 1,
                    xp          = 52,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Goraks"] =
            {
                {
                    name        = "Gorak",
                    iconSize    = 27,
                    level       = 74,
                    level2      = 1,
                    xp          = 49.8
                }
            };

subMethods["Greater Demons"] =
            {
                {
                    name        = "Greater demon",
                    iconSize    = 27,
                    level       = 82,
                    level2      = 1,
                    xp          = 135.4,
                    noStrat     = 0
                }, {
                    name        = "Greater demon (elite)",
                    icon        = "Greater demon",
                    iconSize    = 27,
                    level       = 92,
                    level2      = 1,
                    xp          = 620
                }, {
                    name        = "Greater demon (Dungeoneering)",
                    iconSize    = 27,
                    level       = 43,
                    level2      = 1,
                    xp          = 0, --"?"
                }, {
                    name        = "K'ril Tsutsaroth#The World Wakes",
                    title       = "K'ril Tsutsaroth",
                    icon        = "K'ril Tsutsaroth (The World Wakes)",
                    eLink       = "([[The World Wakes]])",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 1804
                }, {
                    name        = "K'ril Tsutsaroth#Normal",
                    title       = "K'ril Tsutsaroth",
                    icon        = "K'ril Tsutsaroth",
                    eLink       = "(Normal)",
                    iconSize    = 27,
                    level       = 650,
                    level2      = 1,
                    xp          = 2151.5,
                    strat       = "K'ril Tsutsaroth/Strategies|Strategy",
                    noStrat     = 2
                }, {
                    name        = "K'ril Tsutsaroth#Hard mode",
                    title       = "K'ril Tsutsaroth",
                    icon        = "K'ril Tsutsaroth",
                    eLink       = "(Hard mode)",
                    iconSize    = 27,
                    level       = 650,
                    level2      = 1,
                    xp          = 3912.4,
                    strat       = "K'ril Tsutsaroth/Strategies/Hard mode|Strategy",
                    noStrat     = 2
                }
            };

subMethods["Green Dragons"] =
            {
                {
                    name        = "Brutal green dragon",
                    iconSize    = 27,
                    level       = 105,
                    level2      = 1,
                    xp          = 440
                }, {
                    name        = "Green dragon",
                    icon        = "Green dragon 1",
                    iconSize    = 27,
                    level       = 63,
                    level2      = 1,
                    xp          = 75,
                    noStrat     = 0
                }
            };

subMethods["Grifolapines"] =
            {
                {
                    name        = "Grifolapine",
                    icon        = "Grifolapine icon",
                    level       = 103,
                    level2      = 88,
                    xp          = 279
                }
            };

subMethods["Grifolaroos"] =
            {
                {
                    name        = "Grifolaroo",
                    icon        = "Grifolaroo icon",
                    level       = 107,
                    level2      = 82,
                    xp          = 323.2,
                    noStrat     = 0
                }
            };

subMethods["Grotworms"] =
            {
                {
                    name        = "Giant worm",
                    icon        = "Grotworm",
                    iconSize    = 27,
                    level       = 72,
                    level2      = 1,
                    xp          = 117.4
                }, {
                    name        = "Grotworm",
                    iconSize    = 27,
                    level       = 63,
                    level2      = 1,
                    xp          = 102.8
                }, {
                    name        = "Mature grotworm",
                    icon        = "Mature Grotworm",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 343.6,
                    noStrat     = 0
                }, {
                    name        = "Young grotworm",
                    iconSize    = 27,
                    level       = 28,
                    level2      = 1,
                    xp          = 11.4
                }
            };

subMethods["Harpie Bug Swarms"] =
            {
                {
                    name        = "Harpie Bug Swarm",
                    title       = "Harpie bug swarm",
                    icon        = "Harpie Bug Swarm icon",
                    level       = 63,
                    level2      = 33,
                    xp          = 34
                }, {
                    name        = "Harpie Bug Swarm (elite)",
                    title       = "Harpie bug swarm (elite)",
                    icon        = "Harpie Bug Swarm icon",
                    level       = 72,
                    level2      = 33,
                    xp          = 313
                }, 
            };

subMethods["Hellhounds"] =
            {
                {
                    name        = "Hellhound",
                    iconSize    = 27,
                    level       = 92,
                    level2      = 1,
                    xp          = 93.8,
                    noStrat     = 0
                }, {
                    name        = "Hellhound",
                    eLink       = "([[GWD]])",
                    iconSize    = 27,
                    level       = 95,
                    level2      = 1.1,
                    xp          = 207.4,
                    noStrat     = 0
                }, {
                    name        = "Hellhound (Heart of Gielinor)",
                    title       = "Hellhound",
                    eLink       = "([[Heart of Gielinor]])",
                    iconSize    = 27,
                    level       = 108,
                    level2      = 1.2,
                    xp          = 334.2
                }, {
                    name        = "Hellhound (Dungeoneering)",
                    title       = "Hellhound",
                    eLink       = "([[Dungeoneering]])",
                    icon        = "Hellhound",
                    iconSize    = 27,
                    level       = 70,
                    level2      = 1.3,
                    xp          = 0, --"?"
                }, {
                    name        = "Revenant hellhound",
                    iconSize    = 27,
                    level       = 70,
                    level2      = 1,
                    xp          = 122.2,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }
            };

subMethods["Icefiends"] =
            {
                {
                    name        = "Icefiend",
                    eLink       = "(normal)",
                    iconSize    = 27,
                    level       = 35,
                    level2      = 1,
                    xp          = 7
                }, {
                    name        = "Icefiend",
                    eLink       = "([[God Wars Dungeon|GWD]])",
                    iconSize    = 27,
                    level       = 35,
                    level2      = 1,
                    xp          = 140
                }, {
                    name        = "Icefiend",
                    eLink       = "(melting)",
                    iconSize    = 27,
                    level       = 35,
                    level2      = 1,
                    xp          = 7
                }, {
                    name        = "Revenant icefiend",
                    iconSize    = 27,
                    level       = 37,
                    level2      = 1,
                    xp          = 45.6,
                    strat       = "Revenant hunting guide",
                    noStrat     = 2
                }
            };

subMethods["Ice Strykewyrms"] =
            {
                {
                    name        = "Ice strykewyrm",
                    icon        = "Ice strykewyrm icon",
                    level       = 106,
                    level2      = 93,
                    xp          = 693.2,
                    strat       = "#Strategies|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Infernal Mages"] =
            {
                {
                    name        = "Infernal Mage",
                    title       = "Infernal mage",
                    icon        = "Infernal Mage icon",
                    level       = 72,
                    level2      = 45,
                    xp          = 91
                }, {
                    name        = "Infernal Mage",
                    title       = "Infernal mage",
                    icon        = "Infernal Mage icon",
                    level       = 72,
                    level2      = 45,
                    xp          = 95
                }, {
                    name        = "Infernal Mage (elite)",
                    title       = "Infernal mage",
                    icon        = "Infernal Mage icon",
                    level       = 82,
                    level2      = 45,
                    xp          = 596
                }
            };

subMethods["Iron Dragons"] =
            {
                {
                    name        = "Iron dragon",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 245
                }
            };

subMethods["Jellies"] =
            {
                {
                    name        = "Jelly",
                    eLink       = "([[Ritual of Rejuvenation]] Cavern)",
                    icon        = "Jelly icon",
                    level       = 63,
                    level2      = 52,
                    xp          = 43.2
                }, {
                    name        = "Jelly",
                    icon        = "Jelly icon",
                    level       = 68,
                    level2      = 52,
                    xp          = 75.5
                }, {
                    name        = "Jelly",
                    eLink       = "([[Dungeoneering]])",
                    icon        = "Jelly icon",
                    level       = 63,
                    level2      = 52,
                    xp          = 0, --?
                }
            };

subMethods["Jungle Horrors"] =
            {
                {
                    name        = "Jungle horror",
                    icon        = "Jungle horror icon",
                    level       = 67,
                    level2      = 1,
                    xp          = 41.5,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Jungle Strykewyrms"] =
            {
                {
                    name        = "Jungle strykewyrm",
                    icon        = "Jungle strykewyrm icon",
                    level       = 93,
                    level2      = 73,
                    xp          = 250
                }
            };

subMethods["Kalphites"] =
            {
                {
                    name        = "Corrupted kalphite guardian",
                    icon        = "Corrupted kalphite icon",
                    level       = 110,
                    level2      = 100,
                    xp          = 494
                }, {
                    name        = "Corrupted kalphite marauder",
                    icon        = "Corrupted kalphite icon",
                    level       = 110,
                    level2      = 100,
                    xp          = 494
                }, {
                    name        = "Exiled kalphite guardian",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 229
                }, {
                    name        = "Kalphite Guardian",
                    iconSize    = 27,
                    level       = 72,
                    level2      = 1,
                    xp          = 95,
                    strat       = "#Strategies|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Kalphite King",
                    icon        = "Kalphite King Head Detail",
                    iconSize    = 27,
                    level       = 2,500,
                    level2      = 1,
                    xp          = 3963,
                    noStrat     = 0
                }, {
                    name        = "Kalphite Queen",
                    iconSize    = 27,
                    level       = 333,
                    level2      = 1,
                    xp          = 1309.4,
                    noStrat     = 0
                }, {
                    name        = "Kalphite Soldier",
                    iconSize    = 27,
                    level       = 65,
                    level2      = 1,
                    xp          = 78.8,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Kalphite Worker",
                    iconSize    = 27,
                    level       = 58,
                    level2      = 1,
                    xp          = 59.3
                }
            };

subMethods["Killerwatts"] =
            {
                {
                    name        = "Killerwatt",
                    icon        = "Killerwatt icon",
                    level       = 61,
                    level2      = 37,
                    xp          = 32.6,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Kuradal Slayer Challenges"] =
            {
                {
                    name        = "Kuradal#Slayer Challenge",
                    title       = "Kuradal Slayer Challenge",
                    eLink       = "(max XP)",
                    icon        = "Kuradal chathead",
                    iconSize    = 27,
                    level       = 108,
                    level2      = 75,
                    xp          = 77523
                }
            };

subMethods["Kurasks"] =
            {
                {
                    name        = "Kurask",
                    icon        = "Kurask icon",
                    level       = 78,
                    level2      = 70,
                    xp          = 115.2,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Kurask overlord",
                    iconSize    = 27,
                    level       = 96,
                    level2      = 70,
                    xp          = 1000,
                    single      = 0
                }
            };

subMethods["Lapalok Slayer Challenges"] =
            {
                {
                    name        = "Lapalok#Slayer Challenge",
                    title       = "Lapalok Slayer Challenge",
                    eLink       = "(max XP)",
                    icon        = "Lapalok chathead",
                    iconSize    = 27,
                    level       = 11,
                    level2      = 85,
                    xp          = 24640
                }
            };

subMethods["Lava Strykewyrms"] =
            {
                {
                    name        = "Lava strykewyrm",
                    icon        = "Lava strykewyrm icon",
                    level       = 115,
                    level2      = 94,
                    xp          = 1872,
                    noStrat     = 0
                }
            };

subMethods["Lost Grove Creatures"] =
            {
                {
                    sLink       = "Lost Grove creature:",
                    name        = "Vinecrawler",
                    icon        = "Vinecrawler icon",
                    level       = 140,
                    level2      = 104,
                    xp          = 2086,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    sLink       = "Lost Grove creature:",
                    name        = "Bulbous crawler",
                    icon        = "Bulbous crawler icon",
                    level       = 140,
                    level2      = 106,
                    xp          = 2360,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    sLink       = "Lost Grove creature:",
                    name        = "Moss golem",
                    icon        = "Moss golem icon",
                    level       = 140,
                    level2      = 108,
                    xp          = 2408.8,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }
            };

subMethods["Mithril Dragons"] =
            {
                {
                    name        = "Mithril dragon",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 1,
                    xp          = 564.4,
                    noStrat     = 0
                }
            };

subMethods["Mogres"] =
            {
                {
                    name        = "Mogre",
                    icon        = "Mogre icon",
                    level       = 54,
                    level2      = 32,
                    xp          = 27
                }
            };

subMethods["Molanisks"] =
            {
                {
                    name        = "Molanisk",
                    icon        = "Molanisk icon",
                    level       = 53,
                    level2      = 39,
                    xp          = 52,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Muspahs"] =
            {
                {
                    name        = "Bladed muspah",
                    iconSize    = 27,
                    level       = 150,
                    level2      = 76,
                    xp          = 469
                }, {
                    name        = "Force muspah",
                    iconSize    = 27,
                    level       = 150,
                    level2      = 76,
                    xp          = 469
                }, {
                    name        = "Throwing muspah",
                    iconSize    = 27,
                    level       = 150,
                    level2      = 76,
                    xp          = 469
                }
            };

subMethods["Mutated Jadinkos"] =
            {
                {
                    name        = "Mutated jadinko baby",
                    icon        = "Mutated jadinko baby icon",
                    level       = 93,
                    level2      = 80,
                    xp          = 98.6,
                    strat       = "#Strategies|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Mutated jadinko guard",
                    icon        = "Mutated jadinko guard icon",
                    level       = 96,
                    level2      = 86,
                    xp          = 188.4,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Mutated jadinko male",
                    icon        = "Mutated jadinko male icon",
                    level       = 100,
                    level2      = 91,
                    xp          = 209.6,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Mutated Zygomites"] =
            {
                {
                    name        = "Mutated zygomite",
                    icon        = "Mutated zygomite icon",
                    level       = 58,
                    level2      = 57,
                    xp          = 31
                }, {
                    name        = "Mutated zygomite",
                    icon        = "Mutated zygomite icon",
                    level       = 58,
                    level2      = 57,
                    xp          = 31
                }
            };

subMethods["Nechryaels"] =
            {
                {
                    name        = "Nechryael",
                    icon        = "Nechryael icon",
                    level       = 96,
                    level2      = 80,
                    xp          = 251.6,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Nechryael (elite)",
                    icon        = "Nechryael icon",
                    level       = 106,
                    level2      = 80,
                    xp          = 1120
                }, {
                    name        = "Nechryael (Heart of Gielinor)",
                    title       = "Nechryael",
                    eLink       = "([[Heart of Gielinor]])",
                    icon        = "Nechryael icon",
                    level       = 108,
                    level2      = 80,
                    xp          = 251.6
                }, {
                    name        = "Nechryael (Dungeoneering)",
                    title       = "Nechryael",
                    eLink       = "([[Dungeoneering]])",
                    icon        = "Nechryael icon",
                    level       = 112,
                    level2      = 80,
                    xp          = 1505
                }
            };

subMethods["Nightmare Creatures"] =
            {
                {
                    name        = "Nightmare",
                    title       = "Nightmare creature",
                    iconSize    = 27,
                    level       = 128,
                    level2      = 80,
                    xp          = 1540,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }
            };

subMethods["Nihils"] =
            {
                {
                    name        = "Blood nihil",
                    iconSize    = 27,
                    level       = 160,
                    level2      = 76,
                    xp          = 423
                }, {
                    name        = "Ice nihil",
                    iconSize    = 27,
                    level       = 160,
                    level2      = 76,
                    xp          = 564
                }, {
                    name        = "Shadow nihil",
                    iconSize    = 27,
                    level       = 160,
                    level2      = 76,
                    xp          = 423
                }, {
                    name        = "Smoke nihil",
                    iconSize    = 27,
                    level       = 108,
                    level2      = 76,
                    xp          = 564
                }
            };

subMethods["Order Of Ascensions"] =
            {
                {
                    name        = "Capsarius",
                    icon        = "Capsarius icon",
                    level       = 105,
                    level2      = 81,
                    xp          = 146.6,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }, {
                    name        = "Gladius",
                    icon        = "Gladius icon",
                    level       = 91,
                    level2      = 81,
                    xp          = 220.2,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }, {
                    name        = "Legio Primus",
                    icon        = "Legio Primus chathead",
                    iconSize    = 27,
                    level       = 304,
                    level2      = 95,
                    xp          = 1938.8,
                    noStrat     = 0
                }, {
                    name        = "Legio Quartus",
                    icon        = "Legio Quartus chathead",
                    iconSize    = 27,
                    level       = 304,
                    level2      = 95,
                    xp          = 1829.2,
                    noStrat     = 0
                }, {
                    name        = "Legio Quintus",
                    icon        = "Legio Quintus chathead",
                    iconSize    = 27,
                    level       = 304,
                    level2      = 95,
                    xp          = 1829.2,
                    noStrat     = 0
                }, {
                    name        = "Legio Secundus",
                    icon        = "Legio Secundus chathead",
                    iconSize    = 27,
                    level       = 304,
                    level2      = 95,
                    xp          = 1829.2,
                    noStrat     = 0
                }, {
                    name        = "Legio Sextus",
                    icon        = "Legio Sextus chathead",
                    iconSize    = 27,
                    level       = 304,
                    level2      = 95,
                    xp          = 1829.2,
                    noStrat     = 0
                }, {
                    name        = "Legio Tertius",
                    icon        = "Legio Tertius chathead",
                    iconSize    = 27,
                    level       = 304,
                    level2      = 95,
                    xp          = 1829.2,
                    noStrat     = 0
                }, {
                    name        = "Rorarius",
                    icon        = "Rorarius icon",
                    level       = 84,
                    level2      = 81,
                    xp          = 140,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }, {
                    name        = "Scutarius",
                    icon        = "Scutarius icon",
                    level       = 105,
                    level2      = 81,
                    xp          = 390.2,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }
            };

subMethods["Pyrefiends"] =
            {
                {
                    name        = "Pyrefiend",
                    icon        = "Pyrefiend icon",
                    level       = 61,
                    level2      = 30,
                    xp          = 32.6
                }, {
                    name        = "Pyrefiend",
                    icon        = "Pyrefiend icon",
                    level       = 67,
                    level2      = 30,
                    xp          = 39.4
                }, {
                    name        = "Pyrefiend",
                    icon        = "Pyrefiend icon",
                    level       = 63,
                    level2      = 30,
                    xp          = 32.6
                }, {
                    name        = "Pyrefiend",
                    icon        = "Pyrefiend icon",
                    level       = 92,
                    level2      = 30,
                    xp          = 187.8
                }
            };

subMethods["Rats"] =
            {
                {
                    name        = "Brine rat",
                    icon        = "Brine rat icon",
                    level       = 49,
                    level2      = 47,
                    xp          = 43.2,
                    strat       = "#Tips|Tips",
                    noStrat     = 1
                }
            };

subMethods["Red Dragons"] =
            {
                {
                    name        = "Red dragon",
                    icon        = "Red dragon face",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 1,
                    xp          = 220.8,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Red dragon (Dungeoneering)",
                    title       = "Red dragon",
                    eLink       = "([[Dungeoneering]])",
                    icon        = "Red dragon face",
                    iconSize    = 27,
                    level       = 106,
                    level2      = 0,
                    xp          = 0, --"?"
                }
            };

subMethods["Ripper Demons"] =
            {
                {
                    name        = "Ripper Demon",
                    icon        = "Ripper Demon icon",
                    level       = 131,
                    level2      = 96,
                    xp          = 2721.5,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }, {
                    name        = "Slasher Demon",
                    icon        = "Ripper Demon icon",
                    level       = 138,
                    level2      = 96,
                    xp          = 3203
                }
            };

subMethods["Rock slugs"] =
            {
                {
                    name        = "Rock slug",
                    icon        = "Rock slug icon",
                    level       = 42,
                    level2      = 20,
                    xp          = 20
                }, {
                    name        = "Rock slug",
                    icon        = "Rock slug icon",
                    level       = 49,
                    level2      = 20,
                    xp          = 22
                }
            };

subMethods["Rune Dragons"] =
            {
                {
                    name        = "Elite rune dragon",
                    icon        = "Elite rune dragon (armoured)",
                    iconSize    = 27,
                    level       = 130,
                    level2      = 1,
                    xp          = 3399,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Rune dragon",
                    icon        = "Rune dragon (armoured)",
                    iconSize    = 27,
                    level       = 127,
                    level2      = 1,
                    xp          = 2051,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Scabarites"] =
            {
                {
                    name        = "Giant scarab",
                    icon        = "Giant scarab (contact!)",
                    iconSize    = 27,
                    eLink       = "([[Contact!]])",
                    level       = 86,
                    level2      = 0,
                    xp          = 130
                }, {
                    name        = "Giant scarab (Dealing with Scabaras)",
                    title       = "Giant scarab",
                    eLink       = "([[Dealing with Scabaras]])",
                    icon        = "Giant scarab",
                    iconSize    = 27,
                    level       = 92,
                    level2      = 1,
                    xp          = 0, --"?"
                }, {
                    name        = "Insectoid assassin",
                    icon        = "Insectoid assassin chathead",
                    iconSize    = 27,
                    level       = 81,
                    level2      = 1,
                    xp          = 0, --"?"
                }, {
                    name        = "Locust lancer",
                    title       = "Locust lancers",
                    icon        = "Locustlancer",
                    iconSize    = 27,
                    level       = 77,
                    level2      = 1,
                    xp          = 91
                }, {
                    name        = "Locust ranger",
                    title       = "Locust rangers",
                    icon        = "LocustRanger",
                    iconSize    = 27,
                    level       = 77,
                    level2      = 1,
                    xp          = 100
                }, {
                    name        = "Scarab swarm",
                    iconSize    = 27,
                    level       = 12,
                    level2      = 1,
                    xp          = 37.5
                }, {
                    name        = "Scarab swarm",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 1,
                    xp          = 37.5
                }, {
                    name        = "Scarab mage",
                    iconSize    = 27,
                    level       = 75,
                    level2      = 0,
                    xp          = 55
                }, {
                    name        = "Scarabs",
                    icon        = "Scarab swarm",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 1,
                    xp          = 77.2
                }, {
                    name        = "Scabaras lancer",
                    title       = "Scabaras lancers",
                    iconSize    = 27,
                    level       = 77,
                    level2      = 1,
                    xp          = 55
                }, {
                    name        = "Scabaras mage",
                    title       = "Scabaras mages",
                    iconSize    = 27,
                    level       = 77,
                    level2      = 1,
                    xp          = 55
                }, {
                    name        = "Scabaras ranger",
                    title       = "Scabaras rangers",
                    iconSize    = 27,
                    level       = 77,
                    level2      = 1,
                    xp          = 109.5
                }, {
                    name        = "Small scarab",
                    title       = "Small scarabs",
                    icon        = "Small scarab (Uzer Mastaba 1)",
                    iconSize    = 27,
                    level       = 42,
                    level2      = 0,
                    xp          = 17
                }
            };

subMethods["Scorpions"] =
            {
                {
                    name        = "Corrupted scorpion",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 88,
                    xp          = 371
                }, {
                    name        = "Scorpion",
                    iconSize    = 27,
                    level       = 14,
                    level2      = 1,
                    xp          = 8.2
                }, {
                    name        = "Scorpion",
                    icon        = "Poison Scorpion",
                    iconSize    = 27,
                    level       = 26,
                    level2      = 1,
                    xp          = 33.2
                }, {
                    name        = "Scorpion",
                    iconSize    = 27,
                    level       = 25,
                    level2      = 1,
                    xp          = 31.8
                }
            };

subMethods["Shadow Creatures"] =
            {
                {
                    name        = "Blissful shadow",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 1,
                    xp          = 565
                }, {
                    name        = "Manifest shadow",
                    iconSize    = 27,
                    level       = 126,
                    level2      = 1,
                    xp          = 930
                }, {
                    name        = "Truthful shadow",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 343
                }
            };

subMethods["Shadow Warriors"] =
            {
                {
                    name        = "Shadow warrior",
                    iconSize    = 27,
                    level       = 65,
                    level2      = 0,
                    xp          = 39
                }
            };

subMethods["Skeletal Wyverns"] =
            {
                {
                    name        = "Skeletal Wyvern",
                    icon        = "Skeletal Wyvern icon",
                    level       = 109,
                    level2      = 72,
                    xp          = 510.8,
                    noStrat     = 0
                }
            };

subMethods["Soul Devourers"] =
            {
                {
                    name        = "Crocodile akh",
                    icon        = "Crocodile akh icon",
                    level       = 115,
                    level2      = 111,
                    xp          = 799
                }, {
                    name        = "Feline akh",
                    icon        = "Feline akh icon",
                    level       = 109,
                    level2      = 107,
                    xp          = 536.2
                }, {
                    name        = "Gorilla akh",
                    icon        = "Gorilla akh icon",
                    level       = 111,
                    level2      = 113,
                    xp          = 748
                }, {
                    name        = "Imperial mage akh",
                    iconSize    = 27,
                    level       = 130,
                    level2      = 117,
                    xp          = 1780.5
                }, {
                    name        = "Imperial ranger akh",
                    iconSize    = 27,
                    level       = 130,
                    level2      = 117,
                    xp          = 1780.5
                }, {
                    name        = "Imperial warrior akh",
                    icon        = "Imperial warrior akh icon",
                    level       = 130,
                    level2      = 117,
                    xp          = 1780.5
                }, {
                    name        = "The Magister",
                    icon        = "The Magister icon",
                    level       = 899,
                    level2      = 115,
                    xp          = 8000,
                    noStrat     = 0
                }, {
                    name        = "Salawa akh",
                    icon        = "Salawa akh icon",
                    level       = 106,
                    level2      = 105,
                    xp          = 504
                }, {
                    name        = "Scarab akh",
                    icon        = "Scarab akh icon",
                    level       = 122,
                    level2      = 109,
                    xp          = 714.8
                }
            };

subMethods["Spiritual Magi"] =
            {
                {
                    name        = "Spiritual mage",
                    icon        = "Spiritual mage icon",
                    level       = 98,
                    level2      = 83,
                    xp          = 229,
                    noStrat     = 0
                }
            };

subMethods["Spiritual Rangers"] =
            {
                {
                    name        = "Spiritual ranger",
                    icon        = "Spiritual ranger icon",
                    level       = 98,
                    level2      = 63,
                    xp          = 229, --?
                }
            };

subMethods["Spiritual Warriors"] =
            {
                {
                    name        = "Spiritual warrior",
                    icon        = "Spiritual warrior icon",
                    level       = 98,
                    level2      = 68,
                    xp          = 240.4
                }
            };

subMethods["Stalker Creatures"] =
            {
                {
                    name        = "Seeker",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 71,
                    xp          = 440.6
                }
            };

subMethods["Steel Dragons"] =
            {
                {
                    name        = "Steel dragon",
                    iconSize    = 27,
                    level       = 100,
                    level2      = 1,
                    xp          = 350
                }
            };

subMethods["Sumona Slayer Challenges"] =
            {
                {
                    name        = "Sumona#Slayer Challenge",
                    title       = "Sumona Slayer Challenge",
                    eLink       = "([[Kalphite Queen]])",
                    icon        = "Sumona chathead",
                    iconSize    = 27,
                    level       = 333,
                    level2      = 1,
                    xp          = 15000,
                    strat       = "Kalphite Queen/Strategies|Strategy",
                    noStrat     = 2
                }
            };

subMethods["Suqahs"] =
            {
                {
                    name        = "Suqah",
                    iconSize    = 27,
                    level       = 73,
                    level2      = 1,
                    xp          = 47.4
                }, {
                    name        = "Suqah",
                    iconSize    = 27,
                    level       = 74,
                    level2      = 1,
                    xp          = 49.8
                }, {
                    name        = "Suqah",
                    iconSize    = 27,
                    level       = 79,
                    level2      = 1,
                    xp          = 57.6
                }
            };

subMethods["Terror Dogs"] =
            {
                {
                    name        = "Terror dog",
                    icon        = "Terror dog icon",
                    level       = 61,
                    level2      = 40,
                    xp          = 65.2,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Terror dog",
                    icon        = "Terror dog icon",
                    level       = 65,
                    level2      = 40,
                    xp          = 75.4,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Trolls"] =
            {
                {
                    name        = "Ice troll",
                    icon        = "Ice troll npc",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 38,
                    xp          = 53
                }, {
                    name        = "Ice troll (Dungeoneering)",
                    title       = "Ice troll",
                    eLink       = "([[Dungeoneering]])",
                    icon        = "Ice Troll Daemonheim",
                    iconSize    = 27,
                    level       = 35,
                    level2      = 1,
                    xp          = 0, --"?"
                }, {
                    name        = "Kraka",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 1,
                    xp          = 70
                }, {
                    name        = "Mountain troll",
                    icon        = "Lalli chathead",
                    iconSize    = 27,
                    level       = 75,
                    level2      = 1,
                    xp          = 55,
                    strat       = "#Strategy and Advantages|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Mountain troll (Troll Invasion)",
                    title       = "Mountain troll",
                    eLink       = "([[Troll Invasion]])",
                    icon        = "Mountain Troll",
                    iconSize    = 27,
                    level       = 30,
                    level2      = 1,
                    xp          = 52.5
                }, {
                    name        = "Pee Hat",
                    icon        = "Pee hat",
                    iconSize    = 27,
                    level       = 84,
                    level2      = 0,
                    xp          = 70
                }, {
                    name        = "River troll",
                    icon        = "River troll court",
                    iconSize    = 27,
                    level       = 0, --"?"
                    level2      = 1,
                    xp          = 89.4
                }, {
                    name        = "Thrower Troll",
                    icon        = "Thrower troll",
                    iconSize    = 27,
                    level       = 77,
                    level2      = 1,
                    xp          = 54.8
                }, {
                    name        = "Thrower troll (Dungeoneering)",
                    title       = "Thrower troll",
                    eLink       = "([[Dungeoneering]])",
                    icon        = "Thrower Troll (d)",
                    iconSize    = 27,
                    level       = 30,
                    level2      = 1,
                    xp          = 0, --"?"
                }, {
                    name        = "Troll ranger",
                    iconSize    = 27,
                    level       = 30,
                    level2      = 1,
                    xp          = 0, --"?"
                }
            };

subMethods["Turoths"] =
            {
                {
                    name        = "Turoth",
                    icon        = "Turoth icon",
                    level       = 64,
                    level2      = 55,
                    xp          = 35.8,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Turoth",
                    icon        = "Turoth icon",
                    level       = 66,
                    level2      = 55,
                    xp          = 39.4,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Turoth",
                    icon        = "Turoth icon",
                    level       = 68,
                    level2      = 55,
                    xp          = 41.4,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Turoth",
                    icon        = "Turoth icon",
                    level       = 69,
                    level2      = 55,
                    xp          = 43.2,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Turoth",
                    icon        = "Turoth icon",
                    level       = 71,
                    level2      = 55,
                    xp          = 47,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Mightiest turoth",
                    iconSize    = 27,
                    level       = 96,
                    level2      = 55,
                    xp          = 1000,
                    single      = 0
                }
            };

subMethods["TzHaar Creatures"] =
            {
                {
                    name        = "TokHaar-Hur",
                    eLink       = "([[Fight Cauldron]], [[Fight Kiln]])",
                    iconSize    = 27,
                    level       = 112,
                    level2      = 1,
                    xp          = 198
                }, {
                    name        = "TzHaar-Hur",
                    icon        = "TzHaar-Hur chathead",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 1,
                    xp          = 77.5
                }, {
                    name        = "TzHaar-Hur",
                    icon        = "TzHaar-Hur chathead",
                    iconSize    = 27,
                    level       = 98,
                    level2      = 1,
                    xp          = 0
                }, {
                    name        = "TzHaar-Ket",
                    icon        = "TzHaar-Ket chathead",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 1,
                    xp          = 77.5
                }, {
                    name        = "TzHaar-Mej",
                    icon        = "TzHaar-Mej chathead",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 1,
                    xp          = 77.5
                }, {
                    name        = "TzHaar-Xil",
                    icon        = "TzHaar-Xil (Hardened) chathead",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 1,
                    xp          = 77.5
                }
            };

subMethods["Wall Beasts"] =
            {
                {
                    name        = "Wall beast",
                    icon        = "Wall beast icon",
                    level       = 47,
                    level2      = 35,
                    xp          = 20.6
                }
            };

subMethods["Warped Terrorbirds"] =
            {
                {
                    name        = "Warped terrorbird",
                    icon        = "Warped terrorbird icon",
                    level       = 82,
                    level2      = 56,
                    xp          = 133.4,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Warped Tortoises"] =
            {
                {
                    name        = "Warped tortoise",
                    icon        = "Warped tortoise icon",
                    level       = 72,
                    level2      = 56,
                    xp          = 95,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }
            };

subMethods["Waterfiends"] =
            {
                {
                    name        = "Waterfiend#Ghorrock",
                    title       = "Waterfiend",
                    icon        = "Waterfiend icon",
                    level       = 102,
                    level2      = 1,
                    xp          = 290.8,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Waterfiend#Ancient Cavern",
                    title       = "Waterfiend",
                    icon        = "Waterfiend icon",
                    level       = 107,
                    level2      = 1,
                    xp          = 335,
                    strat       = "#Strategy|Strategy",
                    noStrat     = 1
                }, {
                    name        = "Waterfiend (elite)",
                    icon        = "Waterfiend icon",
                    level       = 111,
                    level2      = 1,
                    xp          = 1181.5
                }
            };

subMethods["Wyverns"] =
            {
                {
                    name        = "Wyvern",
                    icon        = "Wyvern icon",
                    level       = 127,
                    level2      = 96,
                    xp          = 1878.8,
                    strat       = "#Mechanics|Mechanics",
                    noStrat     = 1
                }, {
                    name        = "Wyvern (elite)",
                    icon        = "Wyvern icon",
                    level       = 133,
                    level2      = 96,
                    xp          = 2654
                }
            };

subMethods["Vyrewatchs"] =
            {
                {
                    name        = "Vyrewatch",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 70,
                    level2      = 0,
                    xp          = 43.2
                }, {
                    name        = "Vyrewatch",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 72,
                    level2      = 0,
                    xp          = 47.4
                }, {
                    name        = "Vyrewatch",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 75,
                    level2      = 0,
                    xp          = 52.2
                }, {
                    name        = "Vyrewatch",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 78,
                    level2      = 0,
                    xp          = 57.6
                }, {
                    name        = "Vyrewatch",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 86,
                    level2      = 0,
                    xp          = 0, --"?"
                }, {
                    name        = "Vyrewatch",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 91,
                    level2      = 0,
                    xp          = 89.4
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(Temple Trekking East Route)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 49,
                    level2      = 0,
                    xp          = 0, --"?"
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(Temple Trekking Medium Route)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 91,
                    level2      = 0,
                    xp          = 0, --"?"
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(Temple Trekking Hard Route)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 97,
                    level2      = 0,
                    xp          = 0, --"?"
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(East of Burgh de Rott)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 70,
                    level2      = 0,
                    xp          = 130
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(East of Burgh de Rott)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 72,
                    level2      = 0,
                    xp          = 142.6
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(East of Burgh de Rott)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 75,
                    level2      = 0,
                    xp          = 157
                }, {
                    name        = "Vyrewatch",
                    eLink       = "(East of Burgh de Rott)",
                    icon        = "Vyrewatch chathead male",
                    iconSize    = 27,
                    level       = 78,
                    level2      = 0,
                    xp          = 172.8
                }
            };

return subMethods;