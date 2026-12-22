--[=[
     Notations found in this Module:
        * name:     Name of product
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * mtrade:   Indicates whether the materials needed can be found in the GE
        * trade:    Indicates whether the product can be found in the GE
        * currency: Indicates an alternative currency being used
        * value:    Specifies the products value in alternative currency
--]=]
local skillData = {}
 
return function(trainMethod)
    -- All training methods
    if trainMethod == "All" then
        local methods =
        {
            {
                name        = "Logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Logs"}
            }, {
                name        = "Logs",
                title       = "Logs (bonfire)",
                level       = 1,
                xp          = 50,
                material    = {1, "Logs"}
            }, {
                name        = "Achey tree logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Achey tree logs"},
                members     = true
            }, {
                name        = "Achey tree logs",
                title       = "Achey tree logs (bonfire)",
                level       = 1,
                xp          = 50,
                material    = {1, "Achey tree logs"},
                members     = true
            }, {
                name        = "Oak logs",
                level       = 15,
                xp          = 60,
                material    = {1, "Oak logs"}
            }, {
                name        = "Oak logs",
                title       = "Oak logs (bonfire)",
                level       = 15,
                xp          = 85,
                material    = {1, "Oak logs"}
            }, {
                name        = "Willow logs",
                level       = 30,
                xp          = 90,
                material    = {1, "Willow logs"}
            }, {
                name        = "Willow logs",
                title       = "Willow logs (bonfire)",
                level       = 30,
                xp          = 105,
                material    = {1, "Willow logs"}
            }, {
                name        = "Teak logs",
                level       = 35,
                xp          = 105,
                material    = {1, "Teak logs"}
            }, {
                name        = "Teak logs",
                title       = "Teak logs (bonfire)",
                level       = 35,
                xp          = 120,
                material    = {1, "Teak logs"}
            }, {
                name        = "Arctic pine logs",
                level       = 42,
                xp          = 125,
                material    = {1, "Arctic pine logs"},
                members     = true
            }, {
                name        = "Arctic pine logs",
                title       = "Arctic pine logs (bonfire)",
                level       = 42,
                xp          = 130,
                material    = {1, "Arctic pine logs"},
                members     = true
            }, {
                name        = "Maple logs",
                level       = 45,
                xp          = 135,
                material    = {1, "Maple logs"}
            }, {
                name        = "Maple logs",
                title       = "Maple logs (bonfire)",
                level       = 45,
                xp          = 165,
                material    = {1, "Maple logs"}
            }, {
                name        = "Acadia logs",
                level       = 47,
                xp          = 140,
                material    = {1, "Acadia logs"},
                members     = true
            }, {
                name        = "Acadia logs",
                title       = "Acadia logs (bonfire)",
                level       = 47,
                xp          = 180,
                material    = {1, "Acadia logs"},
                members     = true
            }, {
                name        = "Mahogany logs",
                level       = 50,
                xp          = 157.5,
                material    = {1, "Mahogany logs"}
            }, {
                name        = "Mahogany logs",
                title       = "Mahogany logs (bonfire)",
                level       = 50,
                xp          = 180,
                material    = {1, "Mahogany logs"}
            }, {
                name        = "Eucalyptus logs",
                level       = 58,
                xp          = 193.5,
                material    = {1, "Eucalyptus logs"},
                members     = true
            }, {
                name        = "Eucalyptus logs",
                title       = "Eucalyptus logs (bonfire)",
                level       = 58,
                xp          = 195,
                material    = {1, "Eucalyptus logs"},
                members     = true
            }, {
                name        = "Yew logs",
                level       = 60,
                xp          = 202.5,
                material    = {1, "Yew logs"}
            }, {
                name        = "Yew logs",
                title       = "Yew logs (bonfire)",
                level       = 60,
                xp          = 260,
                material    = {1, "Yew logs"}
            }, {
                name        = "Magic logs",
                level       = 75,
                xp          = 303.8,
                material    = {1, "Magic logs"}
            }, {
                name        = "Magic logs",
                title       = "Magic logs (bonfire)",
                level       = 75,
                xp          = 309.5,
                material    = {1, "Magic logs"}
            }, {
                name        = "Corrupted magic logs",
                level       = 75,
                xp          = 319,
                material    = {1, "Corrupted magic logs"}
            }, {
                name        = "Corrupted magic logs",
                title       = "Corrupted magic logs (bonfire)",
                level       = 75,
                xp          = 321.9,
                material    = {1, "Corrupted magic logs"},
                members     = true
            }, {
                name        = "Blisterwood logs",
                level       = 76,
                xp          = 303.8,
                material    = {1, "Blisterwood logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Blisterwood logs",
                title       = "Blisterwood logs (bonfire)",
                level       = 76,
                xp          = 309.5,
                material    = {1, "Blisterwood logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Cursed magic logs",
                level       = 82,
                xp          = 303.8,
                material    = {1, "Cursed magic logs"},
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Cursed magic logs",
                title       = "Cursed magic logs (bonfire)",
                level       = 82,
                xp          = 309.5,
                material    = {1, "Cursed magic logs"},
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Bad egg",
                level       = 87,
                xp          = 276.4,
                material    = {1, "Bad egg"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Good egg",
                level       = 87,
                xp          = 276.4,
                material    = {1, "Good egg"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Sharp shell shard",
                level       = 87,
                xp          = 341.9,
                material    = {1, "Sharp shell shard"},
                members     = true
            }, {
                name        = "Curly root",
                level       = 83,
                xp          = 378.7,
                material    = {1, "Curly root"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder logs",
                level       = 90,
                xp          = 434.3,
                material    = {1, "Elder logs"},
                members     = true
            }, {
                name        = "Elder logs",
                title       = "Elder logs (bonfire)",
                level       = 90,
                xp          = 449,
                material    = {1, "Elder logs"},
                members     = true
            }, {
                name        = "Driftwood",
                level       = 92,
                xp          = 454,
                material    = {1, "Driftwood"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Eternal magic logs",
                level       = 100,
                xp          = 552,
                material    = {1, "Eternal magic logs"},
                members     = true
            }, {
                name        = "Eternal magic logs",
                title       = "Eternal magic logs (bonfire)",
                level       = 100,
                xp          = 553,
                material    = {1, "Eternal magic logs"},
                members     = true
            }
        }
        return methods
    end

    -- Bonfire method
    if trainMethod == "Bonfire" then
        local methods =
        {
            {
                name        = "Logs",
                level       = 1,
                xp          = 50,
                material    = {1, "Logs"}
            }, {
                name        = "Achey tree logs",
                level       = 1,
                xp          = 50,
                material    = {1, "Achey tree logs"},
                members     = true
            }, {
                name        = "Oak logs",
                level       = 15,
                xp          = 85,
                material    = {1, "Oak logs"}
            }, {
                name        = "Willow logs",
                level       = 30,
                xp          = 105,
                material    = {1, "Willow logs"},
            }, {
                name        = "Teak logs",
                level       = 35,
                xp          = 120,
                material    = {1, "Teak logs"}
            }, {
                name        = "Arctic pine logs",
                level       = 42,
                xp          = 130,
                material    = {1, "Arctic pine logs"},
                members     = true
            }, {
                name        = "Maple logs",
                level       = 45,
                xp          = 165,
                material    = {1, "Maple logs"}
            }, {
                name        = "Acadia logs",
                level       = 47,
                xp          = 180,
                material    = {1, "Acadia logs"},
                members     = true
            }, {
                name        = "Mahogany logs",
                level       = 50,
                xp          = 180,
                material    = {1, "Mahogany logs"}
            }, {
                name        = "Eucalyptus logs",
                level       = 58,
                xp          = 195,
                material    = {1, "Eucalyptus logs"},
                members     = true
            }, {
                name        = "Yew logs",
                level       = 60,
                xp          = 260,
                material    = {1, "Yew logs"}
            }, {
                name        = "Magic logs",
                level       = 75,
                xp          = 309.5,
                material    = {1, "Magic logs"}
            }, {
                name        = "Corrupted magic logs",
                level       = 75,
                xp          = 321.9,
                material    = {1, "Corrupted magic logs"},
                members     = true
            }, {
                name        = "Blisterwood logs",
                level       = 76,
                xp          = 309.5,
                material    = {1, "Blisterwood logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Cursed magic logs",
                level       = 82,
                xp          = 309.5,
                material    = {1, "Cursed magic logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Curly root",
                level       = 83,
                xp          = 378.7,
                material    = {1, "Curly root"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder logs",
                level       = 90,
                xp          = 449,
                material    = {1, "Elder logs"},
                members     = true
            }, {
                name        = "Driftwood",
                level       = 92,
                xp          = 454,
                material    = {1, "Driftwood"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Eternal magic logs",
                level       = 100,
                xp          = 553,
                material    = {1, "Eternal magic logs"},
                members     = true
            }
        }
        return methods
    end
    
    -- Cremating bones on a bonfire/portable brazier
    if trainMethod == "Cremation" then
    	local methods =
		{
			{
                name        = "Bones",
                level       = 1,
                xp          = 9,
                material    = {1, "Bones"},
                trade       = 0
            }, {
                name        = "Wolf bones",
                level       = 1,
                xp          = 9,
                material    = {1, "Wolf bones"},
                trade       = 0
            }, {
                name        = "Burnt bones",
                level       = 1,
                xp          = 9,
                material    = {1, "Burnt bones"},
                trade       = 0
            }, {
                name        = "Monkey bones",
                level       = 1,
                xp          = 10,
                material    = {1, "Monkey bones"},
                trade       = 0
            }, {
                name        = "Large zombie monkey bones",
                level       = 1,
                xp          = 9,
                material    = {1, "Large zombie monkey bones"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Bat bones",
                level       = 1,
                xp          = 10.6,
                material    = {1, "Bat bones"},
                trade       = 0
            }, {
                name        = "Big bones",
                level       = 1,
                xp          = 30,
                material    = {1, "Big bones"},
                trade       = 0
            }, {
                name        = "Long bone",
                level       = 1,
                xp          = 30,
                material    = {1, "Long bone"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Curved bone",
                level       = 1,
                xp          = 30,
                material    = {1, "Curved bone"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Jogre bones",
                level       = 1,
                xp          = 30,
                material    = {1, "Jogre bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Gorilla bones",
                level       = 1,
                xp          = 36,
                material    = {1, "Gorilla bones"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Zogre bones",
                level       = 1,
                xp          = 45,
                material    = {1, "Zogre bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Shaikahan bones",
                level       = 1,
                xp          = 50,
                material    = {1, "Shaikahan bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Baby dragon bones",
                level       = 1,
                xp          = 60,
                material    = {1, "Baby dragon bones"},
                trade       = 0
            }, {
                name        = "Wyvern bones",
                level       = 1,
                xp          = 100,
                material    = {1, "Wyvern bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Dragon bones",
                level       = 1,
                xp          = 144,
                material    = {1, "Dragon bones"},
                trade       = 0
            }, {
                name        = "Fayrg bones",
                level       = 1,
                xp          = 168,
                material    = {1, "Fayrg bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Raurg bones",
                level       = 1,
                xp          = 192,
                material    = {1, "Raurg bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Dagannoth bones",
                level       = 1,
                xp          = 250,
                material    = {1, "Dagannoth bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Airut bones",
                level       = 1,
                xp          = 265,
                material    = {1, "Airut bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Ourg bones",
                level       = 1,
                xp          = 280,
                material    = {1, "Ourg bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Hardened dragon bones",
                level       = 1,
                xp          = 288,
                material    = {1, "Hardened dragon bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Frost dragon bones",
                level       = 1,
                xp          = 360,
                material    = {1, "Frost dragon bones"},
                trade       = 0,
                members     = true
            }, {
                name        = "Reinforced dragon bones",
                level       = 1,
                xp          = 380,
                material    = {1, "Reinforced dragon bones"},
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    -- Logs in a line method
    if trainMethod == "Fire-line" then
        local methods =
        {
            {
                name        = "Logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Logs"}
            }, {
                name        = "Achey tree logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Achey tree logs"},
                members     = true
            }, {
                name        = "Oak logs",
                level       = 15,
                xp          = 60,
                material    = {1, "Oak logs"}
            }, {
                name        = "Willow logs",
                level       = 30,
                xp          = 90,
                material    = {1, "Willow logs"}
            }, {
                name        = "Teak logs",
                level       = 35,
                xp          = 105,
                material    = {1, "Teak logs"}
            }, {
                name        = "Arctic pine logs",
                level       = 42,
                xp          = 125,
                material    = {1, "Arctic pine logs"},
                members     = true
            }, {
                name        = "Maple logs",
                level       = 45,
                xp          = 135,
                material    = {1, "Maple logs"}
            }, {
                name        = "Acadia logs",
                level       = 47,
                xp          = 140,
                material    = {1, "Acadia logs"},
                members     = true
            }, {
                name        = "Mahogany logs",
                level       = 50,
                xp          = 157.5,
                material    = {1, "Mahogany logs"}
            }, {
                name        = "Eucalyptus logs",
                level       = 58,
                xp          = 193.5,
                material    = {1, "Eucalyptus logs"},
                members     = true
            }, {
                name        = "Yew logs",
                level       = 60,
                xp          = 202.5,
                material    = {1, "Yew logs"}
            }, {
                name        = "Magic logs",
                level       = 75,
                xp          = 303.8,
                material    = {1, "Magic logs"}
            }, {
                name        = "Corrupted magic logs",
                level       = 75,
                xp          = 319,
                material    = {1, "Corrupted magic logs"},
                members     = true
            }, {
                name        = "Blisterwood logs",
                level       = 76,
                xp          = 303.8,
                material    = {1, "Blisterwood logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Cursed magic logs",
                level       = 82,
                xp          = 303.8,
                material    = {1, "Cursed magic logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Curly root",
                level       = 83,
                xp          = 378.7,
                material    = {1, "Curly root"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder logs",
                level       = 90,
                xp          = 434,
                material    = {1, "Elder logs"},
                members     = true
            }, {
                name        = "Driftwood",
                level       = 92,
                xp          = 454,
                material    = {1, "Driftwood"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Eternal magic logs",
                level       = 100,
                xp          = 552,
                material    = {1, "Eternal magic logs"},
                members     = true
            }
        }
        return methods
    end

    -- Char's training cave (once per week)
    if trainMethod == "Char" then
        local methods =
        {
            {
                name        = "Char's training cave#Square",
                title       = "Square",
                --icon        = "Char (Square)",
                icon        = "Firemaking-icon",
                level       = 91,
                xp          = 14770,
                trade       = 0,
                members     = true
            }, {
                name        = "Char's training cave#Concentric Squares",
                title       = "Concentric Squares",
                --icon        = "Char (Concentric Squares)",
                icon        = "Firemaking-icon",
                level       = 91.1,
                xp          = 17730,
                trade       = 0,
                members     = true
            }, {
                name        = "Char's training cave#Cross",
                title       = "Cross",
                --icon        = "Char (Cross)",
                icon        = "Firemaking-icon",
                level       = 91.2,
                xp          = 7387,
                trade       = 0,
                members     = true
            }, {
                name        = "Char's training cave#Spiral",
                title       = "Spiral",
                --icon        = "Char (Spiral)",
                icon        = "Firemaking-icon",
                level       = 91.3,
                xp          = 22145,
                trade       = 0,
                members     = true
            }, {
                name        = "Char's training cave#Symbol of Zaros",
                title       = "Symbol of Zaros",
                --icon        = "Char (Symbol of Zaros)",
                icon        = "Firemaking-icon",
                level       = 91.4,
                xp          = 7387,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    -- Level unlocks below this
    -- Milestones
    if trainMethod == "Milestones" then
        local methods =
        {
            {
                name        = "Logs",
                title       = "Norma logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Logs"}
            }, {
                name        = "Oak logs",
                level       = 15,
                xp          = 60,
                material    = {1, "Oak logs"}
            }, {
                name        = "Willow logs",
                level       = 30,
                xp          = 90,
                material    = {1, "Willow logs"}
            }, {
                name        = "Teak logs",
                level       = 35,
                xp          = 105,
                material    = {1, "Teak logs"}
            }, {
                name        = "Maple logs",
                level       = 45,
                xp          = 135,
                material    = {1, "Maple logs"}
            }, {
                name        = "Mahogany logs",
                level       = 50,
                xp          = 157.5,
                material    = {1, "Mahogany logs"}
            }, {
                name        = "Eucalyptus logs",
                level       = 58,
                xp          = 193.5,
                material    = {1, "Eucalyptus logs"},
                members     = true
            }, {
                name        = "Yew logs",
                level       = 60,
                xp          = 202.5,
                material    = {1, "Yew logs"}
            }, {
                name        = "Magic logs",
                level       = 75,
                xp          = 303.8,
                material    = {1, "Magic logs"}
            }, {
                name        = "Elder logs",
                level       = 90,
                xp          = 434,
                material    = {1, "Elder logs"},
                members     = true
            }, {
                name        = "Eternal magic logs",
                level       = 100,
                xp          = 552,
                material    = {1, "Eternal magic logs"},
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Standard" then
        local methods =
        {
            {
                name        = "Logs",
                title       = "Normal logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Logs"}
            }, {
                name        = "Achey tree logs",
                title       = "Achey logs",
                level       = 1,
                xp          = 40,
                material    = {1, "Achey tree logs"},
                members     = true
            }, {
                name        = "Pyre logs",
                level       = 6,
                xp          = 50.5,
                material    = {1, "Pyre logs"},
                members     = true
            }, {
                name        = "Oak logs",
                level       = 15,
                xp          = 60,
                material    = {1, "Oak logs"}
            }, {
                name        = "Oak pyre logs",
                level       = 20,
                xp          = 70,
                material    = {1, "Oak pyre logs"},
                members     = true
            }, {
                name        = "Willow logs",
                level       = 30,
                xp          = 90,
                material    = {1, "Willow logs"}
            }, {
                name        = "Willow pyre logs",
                level       = 35,
                xp          = 100,
                material    = {1, "Willow pyre logs"},
                members     = true
            }, {
                name        = "Teak logs",
                level       = 35.1,
                xp          = 105,
                material    = {1, "Teak logs"},
                members     = true
            }, {
                name        = "Teak pyre logs",
                level       = 40,
                xp          = 120,
                material    = {1, "Teak pyre logs"},
                members     = true
            }, {
                name        = "Arctic pine logs",
                level       = 42,
                xp          = 125,
                material    = {1, "Arctic pine logs"},
                members     = true
            }, {
                name        = "Maple logs",
                level       = 45,
                xp          = 135,
                material    = {1, "Maple logs"}
            }, {
                name        = "Arctic pyre logs",
                title       = "Arctic pine pyre logs",
                level       = 47,
                xp          = 158,
                material    = {1, "Arctic pyre logs"},
                members     = true
            }, {
                name        = "Acadia logs",
                level       = 47.1,
                xp          = 140,
                material    = {1, "Acadia logs"},
                members     = true
            }, {
                name        = "Maple pyre logs",
                level       = 50,
                xp          = 175,
                material    = {1, "Maple pyre logs"},
                members     = true
            }, {
                name        = "Mahogany logs",
                level       = 50.1,
                xp          = 157.5,
                material    = {1, "Mahogany logs"},
                game        = 1
            }, {
                sLink       = "Replace Dorgeshuun",
                name        = "Light orb",
                title       = "light orb",
                level       = 52,
                xp          = 1000,
                material    = {1, "Cave goblin wire", 1, "Light orb"},
                members     = true
            }, {
                name        = "Mahogany pyre logs",
                level       = 55,
                xp          = 210,
                material    = {1, "Mahogany pyre logs"},
                members     = true
            }, {
                name        = "Eucalyptus logs",
                level       = 58,
                xp          = 193.5,
                material    = {1, "Eucalyptus logs"},
                members     = true
            }, {
                name        = "Yew logs",
                level       = 60,
                xp          = 202.5,
                material    = {1, "Yew logs"}
            }, {
                name        = "Eucalyptus pyre logs",
                level       = 63,
                xp          = 216.5,
                material    = {1, "Eucalyptus pyre logs"},
                members     = true
            }, {
                name        = "Yew pyre logs",
                level       = 65,
                xp          = 225,
                material    = {1, "Yew pyre logs"},
                members     = true
            }, {
                name        = "Magic logs",
                level       = 75,
                xp          = 303.75,
                material    = {1, "Magic logs"}
            }, {
                name        = "Blisterwood logs",
                level       = 76,
                xp          = 303.8,
                material    = {1, "Blisterwood logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Magic pyre logs",
                level       = 80,
                xp          = 404.5,
                material    = {1, "Magic pyre logs"},
                members     = true
            }, {
                name        = "Curly root",
                level       = 83,
                xp          = 378.7,
                material    = {1, "Curly root"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder logs",
                level       = 90,
                xp          = 450,
                material    = {1, "Elder logs"},
                members     = true
            }, {
                name        = "Elder pyre logs",
                level       = 95,
                xp          = 550,
                material    = {1, "Elder pyre logs"},
                members     = true
            }, {
                name        = "Eternal magic logs",
                level       = 100,
                xp          = 553,
                material    = {1, "Eternal magic logs"},
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Barbarian" then
        local methods =
        {
            {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Wooden pyre ship",
                icon        = "Logs",
                level       = 11,
                xp          = 40,
                material    = {1, "Logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Achey pyre ship",
                icon        = "Achey tree logs",
                level       = 11.1,
                xp          = 40,
                material    = {1, "Achey tree logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Normal logs",
                icon        = "Logs",
                level       = 21,
                xp          = 40,
                material    = {1, "Logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Achey tree logs",
                icon        = "Achey tree logs",
                level       = 21.1,
                xp          = 40,
                material    = {1, "Achey tree logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Oak pyre ship",
                icon        = "Oak logs",
                level       = 25,
                xp          = 60,
                material    = {1, "Oak logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Oak logs",
                icon        = "Oak logs",
                level       = 35,
                xp          = 60,
                material    = {1, "Oak logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Willow pyre ship",
                icon        = "Willow logs",
                level       = 40,
                xp          = 90,
                material    = {1, "Willow logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Teak pyre ship",
                icon        = "Teak logs",
                level       = 45,
                xp          = 105,
                material    = {1, "Teak logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Willow logs",
                icon        = "Willow logs",
                level       = 50,
                xp          = 90,
                material    = {1, "Willow logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Arctic pine pyre ship",
                icon        = "Arctic pine logs",
                level       = 52,
                xp          = 125,
                material    = {1, "Arctic pine logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Teak logs",
                icon        = "Teak logs",
                level       = 55,
                xp          = 105,
                material    = {1, "Teak logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Maple pyre ship",
                icon        = "Maple logs",
                level       = 55.1,
                xp          = 135,
                material    = {1, "Maple logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Mahogany pyre ship",
                icon        = "Mahogany logs",
                level       = 60,
                xp          = 157.5,
                material    = {1, "Mahogany logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Arctic pine logs",
                icon        = "Arctic pine logs",
                level       = 62,
                xp          = 125,
                material    = {1, "Arctic pine logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Maple logs",
                icon        = "Maple logs",
                level       = 65,
                xp          = 135,
                material    = {1, "Maple logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Eucalyptus pyre ship",
                icon        = "Eucalyptus logs",
                level       = 68,
                xp          = 171,
                material    = {1, "Eucalyptus logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Mahogany logs",
                icon        = "Mahogany logs",
                level       = 70,
                xp          = 157.5,
                material    = {1, "Mahogany logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Yew pyre ship",
                icon        = "Yew logs",
                level       = 70.1,
                xp          = 202.5,
                material    = {1, "Yew logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Eucalyptus logs",
                icon        = "Eucalyptus logs",
                level       = 78,
                xp          = 193.5,
                material    = {1, "Eucalyptus logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Yew logs",
                icon        = "Yew logs",
                level       = 80,
                xp          = 202.5,
                material    = {1, "Yew logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Magic pyre ship",
                icon        = "Magic logs",
                level       = 85,
                xp          = 303.8,
                material    = {1, "Magic logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Magic logs",
                icon        = "Magic logs",
                level       = 95,
                xp          = 303.8,
                material    = {1, "Magic logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Bow fires",
                title       = "Elder logs",
                icon        = "Elder logs",
                level       = 99,
                xp          = 450,
                material    = {1, "Elder logs"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Barbarian Firemaking#Pyre ships",
                title       = "Elder pyre ship",
                icon        = "Elder logs",
                level       = 99.1,
                xp          = 435,
                material    = {1, "Elder logs", 1, "Chewed bones"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Incense Sticks (scratch + ashing)" then
        local methods =
        {
            {
                name        = "Impious incense sticks",
                level       = 1,
                xp          = 32,
                material    = {2, "Logs", 2, "Impious ashes"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Impious oak incense sticks",
                level       = 20,
                xp          = 48,
                material    = {2, "Oak logs", 2, "Impious ashes"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Impious willow incense sticks",
                level       = 30,
                xp          = 72,
                material    = {2, "Willow logs",  2, "Impious ashes"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Accursed maple incense sticks",
                level       = 40,
                xp          = 108.4,
                material    = {2, "Maple logs", 2, "Accursed ashes"},
                mcount      = 2,
                members     = true
                            }, {
                name        = "Accursed acadia incense sticks",
                level       = 48,
                xp          = 112,
                material    = {2, "Acadia logs", 2, "Accursed ashes"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Infernal yew incense sticks",
                level       = 65,
                xp          = 162,
                material    = {2, "Yew logs", 2, "Infernal ashes"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Infernal magic incense sticks",
                level       = 75,
                xp          = 243,
                material    = {2, "Magic logs", 2, "Infernal ashes"},
                mcount      = 2,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Other" then
        local methods =
        {
            {
                name        = "Evil oak tree",
                material    = {1, "Evil tree kindling"},
                iconSize    = 21,
                level       = 15,
                xp          = 300,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Evil willow tree",
                material    = {1, "Evil tree kindling"},
                iconSize    = 21,
                level       = 30,
                xp          = 450,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "All Fired Up (minigame)",
                title       = "River Salve beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 43,
                xp          = 216.2,
                bonus       = 579.4,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Rag & Bone Man beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 43.1,
                xp          = 235.8,
                bonus       = 1545.1,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Evil maple tree",
                material    = {1, "Evil tree kindling"},
                iconSize    = 21,
                xp          = 675,
                level       = 45,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Jolly Boar Inn beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 48,
                xp          = 193.8,
                bonus       = 1892.8,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Varrock Palace beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 53,
                xp          = 178.5,
                bonus       = 2047.2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Phoenix Lair",
                icon        = "Phoenix chathead",
                iconSize    = 21,
                level       = 55,
                xp          = 3750,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Grand Exchange beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 59,
                xp          = 194.3,
                bonus       = 2047.2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Edgeville beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 62.1,
                xp          = 86.7,
                bonus       = 2394.9,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Edgeville Monastery beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 68,
                xp          = 224.4,
                bonus       = 2433.5,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Goblin Village beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 72,
                xp          = 194.8,
                bonus       = 2626.7,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Evil magic tree",
                material    = {1, "Evil tree kindling"},
                iconSize    = 21,
                level       = 75,
                xp          = 1517,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Burthorpe beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 76,
                xp          = 195.3,
                bonus       = 2703.9,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Death Plateau beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 79.1,
                xp          = 249.9,
                bonus       = 2897,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Trollheim beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 83,
                xp          = 201,
                bonus       = 2974.3,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "God Wars Dungeon beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 87,
                xp          = 255,
                bonus       = 3090.2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Bad egg",
                level       = 87,
                xp          = 276.4,
                material    = {1, "Bad egg"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Good egg",
                level       = 87,
                xp          = 276.4,
                material    = {1, "Good egg"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Sharp shell shard",
                level       = 87,
                xp          = 341.9,
                material    = {1, "Sharp shell shard"},
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Chaos Temple beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 89,
                xp          = 198.9,
                bonus       = 3206.1,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Evil elder tree",
                material    = {1, "Evil tree kindling"},
                iconSize    = 21,
                level       = 90,
                xp          = 2600,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Starved ancient effigy",
                level       = 91,
                xp          = 15000,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "All Fired Up (minigame)",
                title       = "Frozen Waste Plateau beacon",
                icon        = "Beacon map icon",
                material    = {20, "Magic logs"},
                level       = 92.1,
                xp          = 147.9,
                bonus       = 4635.3,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Driftwood",
                material    = {1, "Driftwood"},
                level       = 92.2,
                xp          = 454,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Nourished ancient effigy",
                level       = 93,
                xp          = 20000,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Sated ancient effigy",
                level       = 95,
                xp          = 25000,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Gorged ancient effigy",
                level       = 97,
                xp          = 30000,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    -- Daemonheim items
    if trainMethod == "Daemonheim" then
        local methods =
        {
            {
                name        = "Tangle gum branches",
                level       = 1,
                xp          = 25,
                material    = {1, "Tangle gum branches"},
                currency    = "rusty",
                value       = 225,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Seeping elm branches",
                level       = 10,
                xp          = 44.5,
                material    = {1, "Seeping elm branches"},
                currency    = "rusty",
                value       = 600,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Blood spindle branches",
                level       = 20,
                xp          = 65.6,
                material    = {1, "Blood spindle branches"},
                currency    = "rusty",
                value       = 1650,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Utuku branches",
                level       = 30,
                xp          = 88.3,
                material    = {1, "Utuku branches"},
                currency    = "rusty",
                value       = 3750,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Spinebeam branches",
                level       = 40,
                xp          = 112.6,
                material    = {1, "Spinebeam branches"},
                currency    = "rusty",
                value       = 7875,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Bovistrangler branches",
                level       = 50,
                xp          = 138.5,
                material    = {1, "Bovistrangler branches"},
                currency    = "rusty",
                value       = 12500,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Thigat branches",
                level       = 60,
                xp          = 166,
                material    = {1, "Thigat branches"},
                currency    = "rusty",
                value       = 22500,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Corpsethorn branches",
                level       = 70,
                xp          = 195.1,
                material    = {1, "Corpsethorn branches"},
                currency    = "rusty",
                value       = 35000,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Entgallow branches",
                level       = 80,
                xp          = 226,
                material    = {1, "Entgallow branches"},
                currency    = "rusty",
                value       = 60000,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Grave creeper branches",
                level       = 90,
                xp          = 258,
                material    = {1, "Grave creeper branches"},
                currency    = "rusty",
                value       = 117500,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end
end