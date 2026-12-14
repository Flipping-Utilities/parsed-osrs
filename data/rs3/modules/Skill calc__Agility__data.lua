--[=[
     Notations found in this Module:
        * name:     Name of product
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * icon:     Alternate image location
        * iconSize: Used to modify large images into an icon
        * level:    Level required to complete
        * xp:       Experience gained
        * members:  Indicates whether an item is members-only content
--]=]
return function(trainMethod)

    -- Agility Courses
    if trainMethod == "Courses" then
        local methods = 
        {
            {
                name        = "Gnome Stronghold Agility Course",
                title       = "Gnome Agility Course",
                icon        = "Gnome Stronghold Agility Course icon",
                level       = 1,
                xp          = 130,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena#No requirement",
                title       = "Agility Arena",
                eLink       = "- Entry-level obstacles",
                icon        = "Brimhaven Agility Arena icon",
                level       = 1.1,
                xp          = 104,
                members     = true
            }, {
                name        = "Burthorpe Agility Course",
                icon        = "Burthorpe Agility Course icon",
                level       = 1.2,
                xp          = 139.2
            }, {
                name        = "Gnome Ball",
                icon        = "Gnomeball icon",
                eLink       = "(5 goals)",
                level       = 2,
                xp          = 30,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena#Level 20 obstacles",
                title       = "Agility Arena",
                eLink       = "- Medium-level obstacles",
                level       = 20,
                xp          = 176,
                icon        = "Brimhaven Agility Arena icon",
                members     = true
            }, {
                name        = "Werewolf Skullball",
                eLink       = "(under 3 minutes)",
                icon        = "Werewolf Skullball icon",
                level       = 25,
                xp          = 1200,
                members     = true
            }, {
                name        = "Agility Pyramid",
                icon        = "Agility Pyramid icon",
                level       = 30,
                xp          = 1500,
                members     = true
            }, {
                name        = "Penguin Agility Course",
                icon        = "Penguin Agility Course icon",
                level       = 30.1,
                xp          = 900,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
            	eLink       = "- Section A",
                icon        = "Dinosaur bones",
                level       = 30.2,
                xp          = 300,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
            	eLink       = "- Section G",
                icon        = "Dinosaur bones",
                level       = 30.3,
                xp          = 344,
                members     = true
            }, {
                name        = "Barbarian Outpost Agility Course",
                icon        = "Barbarian Outpost Agility Course icon",
                level       = 35,
                xp          = 350,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena#Level 40 obstacles",
                title       = "Agility Arena",
                eLink       = "- High-level obstacles",
                icon        = "Brimhaven Agility Arena icon",
                level       = 40,
                xp          = 234,
                members     = true
            }, {
                name        = "Ape Atoll Agility Course",
                icon        = "Ape Atoll Agility Course icon",
                level       = 48,
                xp          = 615,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
            	eLink       = "- Section B",
                icon        = "Dinosaur bones",
                level       = 50,
                xp          = 694,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
            	eLink       = "- Section F",
                icon        = "Dinosaur bones",
                level       = 50.1,
                xp          = 650,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 52,
                xp          = 571.4,
                members     = true
            }, {
                name        = "Werewolf Agility Course",
                icon        = "Werewolf Agility Course icon",
                level       = 60,
                xp          = 750,
                members     = true
            }, {
                name        = "Bandos's throne room",
                title       = "Bandos Throne Room Statues",
                icon        = "Bandos Throne Room icon",
                level       = 60.1,
                xp          = 585,
                members     = true
            }, {
                name        = "The Empty Throne Room#Agility",
                title       = "Empty Throne Room",
                icon        = "The Empty Throne Room icon 1",
                level       = 65,
                xp          = 3.8,
                members     = true
            }, {
                name        = "The Empty Throne Room#Agility",
                title       = "Empty Throne Room",
                icon        = "The Empty Throne Room icon 1",
                eLink       = "(Empowered)",
                level       = 65.1,
                xp          = 38.2,
                members     = true
            }, {
                name        = "Het's Oasis Agility Course",
                icon        = "Het_chathead",
                iconSize    = 16,
                level       = 65.2,
                xp          = 2045,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
                eLink       = "- Section C",
                icon        = "Dinosaur bones",
                level       = 70,
                xp          = 1300,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
            	eLink       = "- Section E",
                icon        = "Dinosaur bones",
                level       = 70.1,
                xp          = 1300,
                members     = true
            }, {
                name        = "Serenity posts",
                title       = "Hefin Serenity Posts",
                icon        = "Hefin Serenity Posts icon",
                iconSize    = 16,
                level       = 75,
                xp          = 58,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                level       = 77,
                xp          = 1200,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                eLink       = "([[Voice of Seren]])",
                icon        = "Hefin Agility Course icon",
                level       = 77.1,
                xp          = 1440,
                members     = true
            }, {
                name        = "Dorgesh-Kaan Agility Course",
                eLink       = "(Walk)",
                icon        = "Dorgesh-Kaan Agility Course icon",
                level       = 80,
                xp          = 5500,
                members     = true
            }, {
                name        = "Dorgesh-Kaan Agility Course",
                eLink       = "(Half grapple)",
                icon        = "Mith grapple",
                level       = 80.1,
                xp          = 2858,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                level       = 82,
                xp          = 1400,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                eLink       = "([[Voice of Seren]])",
                level       = 82.1,
                xp          = 1680,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
            	eLink       = "- Section D",
                icon        = "Dinosaur bones",
                level       = 85,
                xp          = 1676,
                members     = true
            }, {
            	name        = "Anachronia Agility Course",
                eLink       = "- Full Course",
                icon        = "Dinosaur bones",
                level       = 85.1,
                xp          = 28000,
                members     = true
            }, {
                name        = "Gnome Stronghold Agility Course#Advanced course",
                title       = "Advanced Gnome Stronghold Course",
                icon        = "Gnome Stronghold Agility Course icon",
                level       = 85.2,
                xp          = 1800,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                level       = 87,
                xp          = 1600,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                eLink       = "([[Voice of Seren]])",
                icon        = "Hefin Agility Course icon",
                level       = 87.1,
                xp          = 1920,
                members     = true
            }, {
                name        = "Barbarian Outpost#Advanced course",
                title       = "Advanced Barbarian Outpost",
                icon        = "Barbarian Outpost Agility Course icon",
                eLink       = "Course",
                level       = 90,
                xp          = 2000,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                level       = 92,
                xp          = 1800,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                eLink       = "([[Voice of Seren]])",
                level       = 92.1,
                xp          = 2160,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                level       = 97,
                xp          = 2000,
                members     = true
            }, {
                name        = "Hefin Agility Course",
                icon        = "Hefin Agility Course icon",
                eLink       = "([[Voice of Seren]])",
                level       = 97.1,
                xp          = 2400,
                members     = true
            }
        }
        return methods
    end
    
    if trainMethod == "Agility Arena" then
        local methods = 
        {
            {
                name        = "Brimhaven Agility Arena",
                title       = "1 Ticket",
                icon        = "Agility Arena ticket",
                level       = 1,
                xp          = 240,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "10 Tickets",
                icon        = "Agility Arena ticket",
                level       = 1.01,
                xp          = 2480,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "100 Tickets",
                icon        = "Agility Arena ticket",
                level       = 1.03,
                xp          = 28000,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "1,000 Tickets",
                icon        = "Agility Arena ticket",
                level       = 1.04,
                xp          = 320000,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "10 Tickets",
                eLink       = "- [[Karamja gloves 2]]",
                icon        = "Agility Arena ticket",
                level       = 15.01,
                xp          = 2728,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "1 Ticket",
                eLink       = "- [[Karamja gloves 2]]",
                icon        = "Agility Arena ticket",
                level       = 15,
                xp          = 264,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "100 Ticket",
                eLink       = "- [[Karamja gloves 2]]",
                icon        = "Agility Arena ticket",
                level       = 15.03,
                xp          = 30800,
                members     = true
            }, {
                name        = "Brimhaven Agility Arena",
                title       = "1,000 Ticket",
                eLink       = "- [[Karamja gloves 2]]",
                icon        = "Agility Arena ticket",
                level       = 15.04,
                xp          = 352000,
                members     = true
            }
        }
        return methods
    end

    -- Wilderness Agility Course
    if trainMethod == "Wilderness Agility Course" then
        local methods = 
        {
            {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 50,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 51,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 52,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 53,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 54,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 55,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 56,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 57,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 58,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 59,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 60,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 61,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 62,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 63,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 64,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 65,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 66,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 67,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 68,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 69,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 70,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 71,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 72,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 73,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 74,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 75,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 76,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 77,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 78,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 79,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 80,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 81,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 82,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 83,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 84,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 85,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 86,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 87,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 88,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 89,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 90,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 91,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 92,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 93,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 94,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 95,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 96,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 97,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 98,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 99,
                xp          = 72.5,
                members     = true
--[=[
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 100,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 101,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 102,
                xp          = 72.5,
                members     = true
            }, {
                name        = "Wilderness Agility Course",
                icon        = "Wilderness Agility Course icon",
                level       = 103,
                xp          = 72.5,
                members     = true
--]=]
            }
        }
        return methods
    end

    if trainMethod == "Misc" then
        local methods = 
        {
            {
                name        = "Toy mouse",
                title       = "Catch toy mouse",
                level       = 1,
                xp          = 15,
                members     = true
            }, {
                name        = "Leaping trout",
                level       = 15,
                xp          = 5,
                members     = true
            }, {
                name        = "Leaping salmon",
                level       = 30,
                xp          = 6,
                members     = true
            }, {
                name        = "Leaping sturgeon",
                level       = 45,
                xp          = 7,
                members     = true
            }, {
                name        = "Energy Transfer",
                eLink       = "- [[Livid Farm]]",
                icon        = "Energy Transfer icon",
                level       = 60,
                xp          = 169.7,
                members     = true
            }, {
                name        = "Energy Transfer",
                eLink       = "- [[Livid Farm|1 Cycle]]",
                icon        = "Energy Transfer icon",
                level       = 60.1,
                xp          = 509.1,
                members     = true
            }, {
                name        = "Brian points",
                icon        = "Rogue kit",
                level       = 75,
                xp          = 950,
                members     = true
            }, {
                name        = "Ruby harvest",
                eLink       = "- [[Barehanded]]",
                icon        = "Ruby harvest icon",
                level       = 75.1,
                xp          = 50,
                members     = true
            }, {
                name        = "Sapphire glacialis",
                eLink       = "- [[Barehanded]]",
                icon        = "Sapphire glacialis icon",
                level       = 80,
                xp          = 70,
                members     = true
            }, {
                name        = "Snowy knight",
                eLink       = "- [[Barehanded]]",
                icon        = "Snowy knight icon",
                level       = 85,
                xp          = 100,
                members     = true
            }, {
                name        = "Black warlock",
                eLink       = "- [[Barehanded]]",
                icon        = "Black warlock icon",
                level       = 90,
                xp          = 125,
                members     = true
            }
        }
        return methods
    end
end