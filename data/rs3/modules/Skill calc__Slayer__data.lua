--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:     Alternate image location
        * title:     Alternate link location
            - Used to clarify the difference from a similar object or offer a cleaner name
        * level:    Level required to complete
        * xp:       Experience gained
        * iconSize: Used to modify large images into an icon
        * members:  Indicates whether an item is members-only content
--]=]

return function(trainMethod,subMethod)
    --Milestones
    if trainMethod == "Milestones" then
        local methods = 
        {
            {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Mazchna/Achtryn",
                title       = "Canifis",
                icon        = "Mazchna chathead",
                iconSize    = 27,
                level       = 1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Vannaka",
                title       = "Edgeville Dungeon",
                icon        = "Vannaka chathead",
                iconSize    = 27,
                level       = 1.1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Chaeldar",
                title       = "Zanaris",
                icon        = "Chaeldar chathead",
                iconSize    = 27,
                level       = 1.2,
                xp          = 0,
                members     = true
            }, {
                name        = "Crawling hand",
                icon        = "Crawling hand icon",
                level       = 5,
                xp          = 0,
                members     = true
            }, {
                name        = "Banshee",
                icon        = "Banshee icon",
                level       = 15,
                xp          = 0,
                members     = true
            }, {
                name        = "Rock slug",
                icon        = "Rock slug icon",
                level       = 20,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Sumona",
                title       = "Pollnivneach",
                icon        = "Sumona chathead",
                iconSize    = 27,
                level       = 35,
                xp          = 0,
                members     = true
            }, {
                name        = "Basilisk",
                icon        = "Basilisk icon",
                level       = 40,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Duradel/Lapalok",
                title       = "Shilo Village",
                icon        = "Duradel chathead",
                iconSize    = 27,
                level       = 50,
                xp          = 0,
                members     = true
            }, {
                name        = "Jelly",
                icon        = "Jelly icon",
                level       = 52,
                xp          = 0,
                members     = true
            }, {
                name        = "Aberrant spectre",
                icon        = "Aberrant spectre icon",
                level       = 60,
                xp          = 0,
                members     = true
            }, {
                name        = "Dust devil",
                icon        = "Dust devil icon",
                level       = 65,
                xp          = 0,
                members     = true
            }, {
                name        = "Jungle strykewyrm",
                icon        = "Jungle strykewyrm icon",
                level       = 73,
                xp          = 0,
                members     = true
            }, {
                name        = "Gargoyle",
                icon        = "Gargoyle icon",
                level       = 75,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Kuradal",
                title       = "Ancient Cavern",
                icon        = "Kuradal chathead",
                iconSize    = 27,
                level       = 75.1,
                xp          = 0,
                members     = true
            }, {
                name        = "Desert strykewyrm",
                icon        = "Desert strykewyrm icon",
                level       = 77,
                xp          = 0,
                members     = true
            }, {
                name        = "Nechryael",
                icon        = "Nechryael icon",
                level       = 80,
                xp          = 0,
                members     = true
            }, {
                name        = "Abyssal demon",
                icon        = "Abyssal demon icon",
                level       = 85,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Morvran",
                title       = "Prifddinas",
                icon        = "Morvran chathead",
                iconSize    = 27,
                level       = 85.1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Bronze",
                title       = "Bronze Challenge",
                icon        = "Enchanted gem",
                level       = 85.2,
                xp          = 0,
                members     = true
            }, {
                name        = "Grifolapine",
                icon        = "Grifolapine icon",
                level       = 88,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted scorpion",
                title       = "Scorpion",
                iconSize    = 27,
                level       = 88.1,
                xp          = 0,
                members     = true
            }, {
                name        = "Dark beast",
                icon        = "Dark beast icon",
                level       = 90,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Silver",
                title       = "Silver Challenge",
                icon        = "Enchanted gem",
                level       = 90.1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Sotapanna",
                iconSize    = 27,
                level       = 90.2,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Ports Adventurer:",
                name        = "The Assassin",
                title       = "The Assassin",
                icon        = "The Assassin chathead",
                iconSize    = 27,
                level       = 90.3,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted scarab",
                title       = "Scarab",
                iconSize    = 27,
                level       = 91,
                xp          = 0,
                members     = true
            }, {
                name        = "Ice strykewyrm",
                icon        = "Ice strykewyrm icon",
                level       = 93,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Sakadagami",
                iconSize    = 27,
                level       = 93.1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted lizard",
                title       = "Desert lizard",
                icon        = "Corrupted lizard icon",
                level       = 94,
                xp          = 0,
                members     = true
            }, {
                name        = "Ganodermic",
                title       = "Ganodermic creatures",
                icon        = "Ganodermic beast icon",
                level       = 95,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Gold",
                title       = "Gold Challenge",
                icon        = "Enchanted gem",
                level       = 95.1,
                xp          = 0,
                members     = true
            }, {
                name        = "Wyverns",
                title       = "Living wyverns",
                icon        = "Wyvern icon",
                level       = 96,
                xp          = 0,
                members     = true
            }, {
                name        = "Ripper Demon",
                title       = "Ripper demons",
                icon        = "Ripper Demon icon",
                level       = 96.01,
                xp          = 0,
                members     = true
            }, {
                name        = "Camel Warrior",
                title       = "Camel warriors",
                icon        = "Camel Warrior icon",
                level       = 96.02,
                xp          = 0,
                members     = true
            }, {
                name        = "Acheron mammoth",
                title       = "Acheron mammoths",
                icon        = "Acheron mammoth icon",
                level       = 96.03,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Anagami",
                iconSize    = 27,
                level       = 96.04,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Arhat",
                iconSize    = 27,
                level       = 96.05,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted dust devil",
                title       = "Dust devil",
                icon        = "Corrupted dust devil icon",
                level       = 97,
                xp          = 0,
                members     = true
            }, {
                name        = "Slayer cape",
                title       = "Skill mastery",
                level       = 99,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Platinum",
                title       = "Platinum Challenge",
                icon        = "Enchanted gem",
                level       = 99.1,
                xp          = 0,
                members     = true
            }, {
                name        = "Slayer Codex",
                iconSize    = 27,
                level       = 99.2,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted kalphite",
                title       = "Kalphite",
                icon        = "Corrupted kalphite icon",
                level       = 100,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted worker",
                icon        = "Corrupted worker icon",
                level       = 103,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Soul Devourer:",
                name        = "Salawa akh",
                icon        = "Salawa akh icon",
                level       = 105,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Soul Devourer:",
                name        = "Feline akh",
                icon        = "Feline akh icon",
                level       = 107,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Soul Devourer:",
                name        = "Scarab akh",
                icon        = "Scarab akh icon",
                level       = 109,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Soul Devourer:",
                name        = "Crocodile akh",
                icon        = "Crocodile akh icon",
                level       = 111,
                xp          = 0,
                members     = true
            }, {
                name        = "Gorilla akh",
                title       = "Soul Devourer: Gorilla akh",
                icon        = "Gorilla akh icon",
                level       = 113,
                xp          = 0,
                members     = true
            }, {
                name        = "The Magister",
                icon        = "The Magister icon",
                level       = 115,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Soul Devourer:",
                name        = "Imperial guard akh",
                icon        = "Imperial warrior akh icon",
                level       = 117,
                xp          = 0,
                members     = true
            }, {
                name        = "Slayer master cape",
                title       = "True skill mastery",
                level       = 120,
                xp          = 0,
                members     = true
            }
        }
        return methods
    end

    --Items
    if trainMethod == "Items" then
        local methods = 
        {
            {
                name        = "Enchanted gem",
                level       = 1,
                xp          = 0
            }, {
                name        = "Spiked gauntlets",
                level       = 1,
                xp          = 0
            }, {
                name        = "Face mask",
                level       = 10,
                xp          = 0,
                members     = true
            }, {
                name        = "Earmuffs",
                level       = 15,
                xp          = 0,
                members     = true
            }, {
                name        = "Mirror shield",
                level       = 25,
                xp          = 0,
                members     = true
            }, {
                name        = "Fishing explosive",
                level       = 32,
                xp          = 0,
                members     = true
            }, {
                name        = "Unlit bug lantern",
                title       = "Harpie bug lantern",
                level       = 33,
                xp          = 0,
                members     = true
            }, {
                name        = "Witchwood icon",
                level       = 35,
                xp          = 0,
                members     = true
            }, {
                name        = "Insulated boots",
                level       = 37,
                xp          = 0,
                members     = true
            }, {
                name        = "Slayer bell",
                level       = 39,
                xp          = 0,
                members     = true
            }, {
                name        = "Dragon slayer gloves",
                level       = 40,
                xp          = 0,
                members     = true
            }, {
                name        = "Slayer gloves",
                level       = 42,
                xp          = 0,
                members     = true
            }, {
                name        = "Leaf-bladed spear",
                level       = 55,
                xp          = 0,
                members     = true
            }, {
                name        = "Broad arrow",
                title       = "Broad arrows",
                icon        = "Broad arrow 5",
                level       = 55,
                xp          = 0,
                members     = true
            }, {
                name        = "Broad-tipped bolts",
                icon        = "Broad-tipped bolts 5",
                level       = 55,
                xp          = 0,
                members     = true
            }, {
                name        = "Slayer's staff",
                level       = 55,
                xp          = 0,
                members     = true
            }, {
                name        = "Leaf-bladed sword",
                level       = 55,
                xp          = 0,
                members     = true
            }, {
                name        = "Crystal chime",
                level       = 56,
                xp          = 0,
                members     = true
            }, {
                name        = "Fungicide spray",
                icon        = "Fungicide spray 0",
                level       = 57,
                xp          = 0,
                members     = true
            }, {
                name        = "Nose peg",
                level       = 60,
                xp          = 0,
                members     = true
            }, {
                name        = "Abyssal vine whip",
                level       = 80,
                xp          = 0,
                members     = true
            }
        }
        return methods
    end

    --Monsters
    if trainMethod == "Monsters" then
        local methods = 
        {
            {
                name        = "Gelatinous abomination",
                icon        = "Gelatinous Abomination icon",
                level       = 1,
                level2      = 1,
                xp          = 6.6
            }, {
                name        = "Crawling hand",
                icon        = "Crawling hand icon",
                level       = 11,
                level2      = 5,
                xp          = 7.6,
                members     = true
            }, {
                name        = "Cave bug",
                icon        = "Cave bug icon",
                level       = 8,
                level2      = 7,
                xp          = 7
            }, {
                name        = "Cave crawler",
                icon        = "Cave crawler icon",
                level       = 53,
                level2      = 10,
                xp          = 24.5
            }, {
                name        = "Banshee",
                icon        = "Banshee icon",
                level       = 37,
                level2      = 15,
                xp          = 15.2
            }, {
                name        = "Cave slime",
                icon        = "Cave slime icon",
                level       = 26,
                level2      = 17,
                xp          = 11
            }, {
                name        = "Rockslug",
                icon        = "Rockslug icon",
                level       = 42,
                level2      = 20,
                xp          = 20
            }, {
                name        = "Desert lizard",
                icon        = "Desert Lizard icon",
                level       = 63,
                level2      = 22,
                xp          = 34.2
            }, {
                name        = "Cockatrice",
                icon        = "Cockatrice icon",
                level       = 44,
                level2      = 25,
                xp          = 23.4
            }, {
                name        = "Pyrefiend",
                icon        = "Pyrefiend icon",
                level       = 63,
                level2      = 30,
                xp          = 32.6
            }, {
                name        = "Mogre",
                icon        = "Mogre icon",
                level       = 54,
                level2      = 32,
                xp          = 27
            }, {
                name        = "Harpie Bug Swarm",
                title       = "Harpie bug swarm",
                icon        = "Harpie Bug Swarm icon",
                level       = 63,
                level2      = 33,
                xp          = 34
            }, {
                name        = "Wall beast",
                icon        = "Wall beast icon",
                level       = 47,
                level2      = 35,
                xp          = 20.6
            }, {
                name        = "Killerwatt",
                icon        = "Killerwatt icon",
                level       = 61,
                level2      = 37,
                xp          = 32.6
            }, {
                name        = "Molanisk",
                icon        = "Molanisk icon",
                level       = 53,
                level2      = 39,
                xp          = 52
            }, {
                name        = "Basilisk",
                icon        = "Basilisk icon",
                level       = 70,
                level2      = 40,
                xp          = 47.6
            }, {
                name        = "Terror dog",
                icon        = "Terror dog icon",
                level       = 61,
                level2      = 40,
                xp          = 65.2
            }, {
                name        = "Night spider",
                icon        = "Night spider icon",
                level       = 72,
                level2      = 41,
                xp          = 0
            }, {
                name        = "Fever spider",
                icon        = "Fever spider icon",
                level       = 70,
                level2      = 42,
                xp          = 86.6
            }, {
                name        = "Infernal Mage",
                title       = "Infernal mage",
                icon        = "Infernal Mage icon",
                level       = 72,
                level2      = 45,
                xp          = 91
            }, {
                name        = "Brine rat",
                icon        = "Brine rat icon",
                level       = 49,
                level2      = 47,
                xp          = 43.2
            }, {
                name        = "Bloodveld",
                icon        = "Bloodveld icon",
                level       = 61,
                level2      = 50,
                xp          = 36.8
            }, {
                name        = "Phoenix",
                icon        = "Phoenix (monster) chathead",
                iconSize    = 27,
                level       = 84,
                level2      = 51,
                xp          = 5000,
                single      = 0
            }, {
                name        = "Phoenix",
                icon        = "Phoenix (monster) chathead",
                iconSize    = 27,
                level       = 84,
                level2      = 51.1,
                xp          = 500
            }, {
                name        = "Jelly",
                icon        = "Jelly icon",
                level       = 68,
                level2      = 52,
                xp          = 75.5
            }, {
                name        = "Turoth",
                icon        = "Turoth icon",
                level       = 64,
                level2      = 55,
                xp          = 35.8
            }, {
                name        = "Warped terrorbird",
                icon        = "Warped terrorbird icon",
                level       = 82,
                level2      = 56,
                xp          = 133.4
            }, {
                name        = "Warped tortoise",
                icon        = "Warped tortoise icon",
                level       = 72,
                level2      = 56,
                xp          = 95
            }, {
                name        = "Mutated zygomite",
                icon        = "Mutated zygomite icon",
                level       = 58,
                level2      = 57,
                xp          = 31
            }, {
                name        = "Cave horror",
                icon        = "Cave horror icon",
                level       = 77,
                level2      = 58,
                xp          = 58
            }, {
                name        = "Unspeakable horror",
                title       = "Unspeakable horrors",
                icon        = "Unspeakable horror icon",
                level       = 105,
                level2      = 58,
                xp          = 440
            }, {
                name        = "Wild jade vine",
                icon        = "Wild jade vine 1",
                iconSize    = 27,
                level       = 72,
                level2      = 59,
                xp          = 2500
            }, {
                name        = "Aberrant spectre",
                icon        = "Aberrant spectre icon",
                level       = 72,
                level2      = 60,
                xp          = 109.6
            }, {
                name        = "'Rum'-pumped crab",
                icon        = "'Rum'-pumped crab icon",
                level       = 84,
                level2      = 61,
                xp          = 0
            }, {
                name        = "Spiritual ranger",
                icon        = "Spiritual ranger icon",
                level       = 98,
                level2      = 63,
                xp          = 229 --?
            }, {
                name        = "Spiritual guardian",
                icon        = "Spiritual guardian icon",
                level       = 82,
                level2      = 63,
                xp          = 239.8
            }, {
                name        = "Dust devil",
                icon        = "Dust devil icon",
                level       = 85,
                level2      = 65,
                xp          = 192.8
            }, {
                name        = "Automaton (monster)",
                title       = "Cresbots",
                eLink       = "([[Automaton Generator|Generator]], [[Automaton Guardian|Guardian]], [[Automaton Tracer|Tracer]])",
                icon        = "Automaton Guardian icon",
                level       = 115,
                level2      = 67,
                xp          = 624
            }, {
                name        = "Spiritual warrior",
                icon        = "Spiritual warrior icon",
                level       = 98,
                level2      = 68,
                xp          = 240.4
            }, {
                name        = "Kurask",
                icon        = "Kurask icon",
                level       = 78,
                level2      = 70,
                xp          = 115.2
            }, {
                name        = "Seeker",
                iconSize    = 27,
                level       = 86,
                level2      = 71,
                xp          = 440.6
            }, {
                name        = "Skeletal Wyvern",
                title       = "Skeletal wyvern",
                icon        = "Skeletal Wyvern icon",
                level       = 109,
                level2      = 72,
                xp          = 510.8
            }, {
                name        = "Jungle strykewyrm",
                icon        = "Jungle strykewyrm icon",
                level       = 93,
                level2      = 73,
                xp          = 250
            }, {
                name        = "Gargoyle",
                icon        = "Gargoyle icon",
                level       = 93,
                level2      = 75,
                xp          = 197.4
            }, {
                name        = "Muspah",
                eLink       = "([[Force muspah|Force]], [[Bladed muspah|Bladed]], [[Throwing muspah|Throwing]])",
                icon        = "Muspah icon",
                level       = 150,
                level2      = 76,
                xp          = 469
            }, {
                name        = "Nihil",
                eLink       = "([[Blood nihil|Blood]], [[Ice nihil|Ice]], [[Shadow nihil|Shadow]], [[Smoke nihil|Smoke]])",
                icon        = "Blood nihil icon",
                level       = 160,
                level2      = 76,
                xp          = 423
            }, {
                name        = "Desert strykewyrm",
                icon        = "Desert strykewyrm icon",
                level       = 103,
                level2      = 77,
                xp          = 376.5,
            }, {
                name        = "Aquanite",
                icon        = "Aquanite icon",
                level       = 95,
                level2      = 78,
                xp          = 212.6
            }, {
                name        = "Nechryael",
                icon        = "Nechryael icon",
                level       = 96,
                level2      = 80,
                xp          = 251.6
            }, {
                name        = "Mutated jadinko baby",
                icon        = "Mutated jadinko baby icon",
                level       = 93,
                level2      = 80,
                xp          = 98.6
            }, {
                name        = "Nightmare",
                title       = "Nightmare creature",
                iconSize    = 27,
                level       = 128,
                level2      = 80,
                xp          = 1540
            }, {
                name        = "Rorarius",
                title       = "Rorarii",
                icon        = "Rorarius icon",
                level       = 84,
                level2      = 81,
                xp          = 140
            }, {
                name        = "Gladius",
                title       = "Gladii",
                icon        = "Gladius icon",
                level       = 91,
                level2      = 81,
                xp          = 220.2
            }, {
                name        = "Capsarius",
                title       = "Capsarii",
                icon        = "Capsarius icon",
                level       = 105,
                level2      = 81,
                xp          = 146.6
            }, {
                name        = "Scutarius",
                title       = "Scutarii",
                icon        = "Scutarius icon",
                level       = 105,
                level2      = 81,
                xp          = 390.2
            }, {
                name        = "Grifolaroo",
                icon        = "Grifolaroo icon",
                level       = 107,
                level2      = 82,
                xp          = 323.2
            }, {
                name        = "Spiritual mage",
                icon        = "Spiritual mage icon",
                level       = 98,
                level2      = 83,
                xp          = 229
            }, {
                name        = "Abyssal demon",
                icon        = "Abyssal demon icon",
                level       = 98,
                level2      = 85,
                xp          = 278
            }, {
                name        = "Mutated jadinko guard",
                icon        = "Mutated jadinko guard icon",
                level       = 96,
                level2      = 86,
                xp          = 188.4
            }, {
                name        = "Grifolapine",
                icon        = "Grifolapine icon",
                level       = 103,
                level2      = 88,
                xp          = 279
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted scorpion",
                icon        = "Corrupted scorpion",
                title       = "Scorpion",
                iconSize    = 27,
                level       = 98,
                level2      = 88,
                xp          = 371
            }, {
                name        = "Dark beast",
                icon        = "Dark beast icon",
                level       = 105,
                level2      = 90,
                xp          = 331.4
            }, {
                name        = "Edimmu",
                icon        = "Edimmu icon",
                level       = 122,
                level2      = 90,
                xp          = 880.2
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Sotapanna",
                iconSize    = 27,
                level       = 111,
                level2      = 90,
                xp          = 0
            }, {
                name        = "Mutated jadinko male",
                icon        = "Mutated jadinko male icon",
                level       = 100,
                level2      = 91,
                xp          = 209.6
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted scarab",
                iconSize    = 27,
                title       = "Scarab",
                level       = 101,
                level2      = 91,
                xp          = 408
            }, {
                name        = "Airut",
                icon        = "Airut icon",
                level       = 122,
                level2      = 92,
                xp          = 800.2
            }, {
                name        = "Ice strykewyrm",
                icon        = "Ice strykewyrm icon",
                level       = 106,
                level2      = 93,
                xp          = 693.2
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Sakadagami",
                iconSize    = 27,
                level       = 118,
                level2      = 93,
                xp          = 0
            }, {
                name        = "Lava strykewyrm",
                title       = "Lava strykewyrms",
                icon        = "Lava strykewyrm icon",
                level       = 115,
                level2      = 94,
                xp          = 1872
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted lizard",
                title       = "Desert lizard",
                icon        = "Corrupted lizard icon",
                level       = 105,
                level2      = 94,
                xp          = 560
            }, {
                name        = "Ganodermic beast",
                title       = "Ganodermic creatures",
                icon        = "Ganodermic beast icon",
                eLink       = "([[Ganodermic beast]], [[Ganodermic runt]])",
                level       = 112,
                level2      = 95,
                xp          = 565
            }, {
                name        = "Dragonstone dragon",
                title       = "Gemstone dragon (dragonstone)",
                icon        = "Dragonstone dragon icon",
                level       = 119,
                level2      = 95,
                xp          = 1448.4
            }, {
                name        = "Wyvern",
                title       = "Living wyverns",
                icon        = "Wyvern icon",
                level       = 127,
                level2      = 96,
                xp          = 1878.8
            }, {
                name        = "Ripper Demon",
                title       = "Ripper demons",
                icon        = "Ripper Demon icon",
                level       = 131,
                level2      = 96,
                xp          = 2721.5
            }, {
                name        = "Camel Warrior",
                title       = "Camel warriors",
                icon        = "Camel Warrior icon",
                level       = 132,
                level2      = 96,
                xp          = 4768.8
            }, {
                name        = "Acheron mammoth",
                title       = "Acheron mammoths",
                icon        = "Acheron mammoth icon",
                level       = 135,
                level2      = 96,
                xp          = 421
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Anagami",
                icon        = "Anagami",
                iconSize    = 27,
                level       = 124,
                level2      = 96,
                xp          = 0
            }, {
                sLink       = "Acolyte of Seiryu -",
                name        = "Arhat",
                icon        = "Arhat",
                iconSize    = 27,
                level       = 126,
                level2      = 96,
                xp          = 0
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted dust devil",
                title       = "Dust devil",
                icon        = "Corrupted dust devil icon",
                level       = 107,
                level2      = 97,
                xp          = 714
            }, {
                name        = "Onyx dragon",
                title       = "Gemstone dragon (onyx)",
                icon        = "Onyx dragon icon",
                level       = 126,
                level2      = 98,
                xp          = 1858.8
            }, {
                name        = "Soulgazer",
                iconSize    = 27,
                level       = 128,
                level2      = 99,
                xp          = 1950
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted creature",
                title       = "Kalphite",
                eLink       = "([[Corrupted kalphite guardian|Guardian]], [[Corrupted kalphite marauder|Marauder]])",
                icon        = "Corrupted worker icon",
                level       = 113,
                level2      = 100,
                xp          = 653
            }, {
                name        = "Hydrix dragon",
                title       = "Gemstone dragon (hydrix)",
                icon        = "Hydrix dragon icon",
                level       = 133,
                level2      = 101,
                xp          = 4768.8
            }, {
                sLink       = "Corrupted Creature:",
                name        = "Corrupted worker",
                title       = "Menaphite worker",
                icon        = "Corrupted worker icon",
                level       = 113,
                level2      = 103,
                xp          = 653
            }, {
                sLink       = "Lost Grove creature:",
                name        = "Vinecrawler",
                icon        = "Vinecrawler icon",
                level       = 140,
                level2      = 104,
                xp          = 2086
            }, {
                sLink       = "Soul Devourer:",
                name        = "Salawa akh",
                icon        = "Salawa akh icon",
                level       = 106,
                level2      = 105,
                xp          = 504
            }, {
                sLink       = "Lost Grove creature:",
                name        = "Bulbous crawler",
                icon        = "Bulbous crawler icon",
                level       = 140,
                level2      = 106,
                xp          = 2360
            }, {
                sLink       = "Soul Devourer:",
                name        = "Feline akh",
                icon        = "Feline akh icon",
                level       = 109,
                level2      = 107,
                xp          = 536.2
            }, {
                sLink       = "Lost Grove creature:",
                name        = "Moss golem",
                icon        = "Moss golem icon",
                level       = 140,
                level2      = 108,
                xp          = 2408.8
            }, {
                sLink       = "Soul Devourer:",
                name        = "Scarab akh",
                icon        = "Scarab akh icon",
                level       = 122,
                level2      = 109,
                xp          = 714.8
            }, {
                sLink       = "Soul Devourer:",
                name        = "Crocodile akh",
                icon        = "Crocodile akh icon",
                level       = 115,
                level2      = 111,
                xp          = 799
            }, {
                sLink       = "Soul Devourer:",
                name        = "Gorilla akh",
                icon        = "Gorilla akh icon",
                level       = 111,
                level2      = 113,
                xp          = 748
            }, {
                name        = "The Magister",
                icon        = "The Magister icon",
                level       = 899,
                level2      = 115,
                xp          = 8000
            }, {
                sLink       = "Soul Devourer:",
                name        = "Imperial guard akh",
                icon        = "Imperial warrior akh icon",
                level       = 130,
                level2      = 117,
                xp          = 1780.5
            }
        }
        return methods
    end

    --Masters
    if trainMethod == "Masters" then
        local methods = 
        {
            {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Mazchna/Achtryn",
                title       = "Canifis",
                icon        = "Mazchna chathead",
                iconSize    = 27,
                level       = 1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Vannaka",
                title       = "Edgeville Dungeon",
                icon        = "Vannaka chathead",
                iconSize    = 27,
                level       = 1.1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Chaeldar",
                title       = "Zanaris",
                icon        = "Chaeldar chathead",
                iconSize    = 27,
                level       = 1.2,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Sumona",
                title       = "Pollnivneach",
                icon        = "Sumona chathead",
                iconSize    = 27,
                level       = 35,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Duradel/Lapalok",
                title       = "Shilo Village",
                icon        = "Duradel chathead",
                iconSize    = 27,
                level       = 50,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Kuradal",
                title       = "Ancient Cavern",
                icon        = "Kuradal chathead",
                iconSize    = 27,
                level       = 75,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Slayer master:",
                name        = "Slayer Master#Morvran",
                title       = "Prifddinas",
                icon        = "Morvran chathead",
                iconSize    = 27,
                level       = 85,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Bronze",
                title       = "Bronze Challenge",
                icon        = "Enchanted gem",
                level       = 85.1,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Silver",
                title       = "Silver Challenge",
                icon        = "Enchanted gem",
                level       = 90,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Gold",
                title       = "Gold Challenge",
                icon        = "Enchanted gem",
                level       = 95,
                xp          = 0,
                members     = true
            }, {
                sLink       = "Rush of Blood -",
                name        = "Rush of Blood#Platinum",
                title       = "Platinum Challenge",
                icon        = "Enchanted gem",
                level       = 99,
                xp          = 0,
                members     = true
            }
        }
        return methods
    end
    --Assignments moved to /Slayer/Assignments/data
end