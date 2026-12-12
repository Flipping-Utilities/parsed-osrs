--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * urns:     Indicates whether the item fills urns
        * maxLevel: Highest level of an item an urn can be filled
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * mtrade:   Indicates whether the materials needed can be found in the GE
        * trade:    Indicates whether the product can be found in the GE
--]=]
local skillData = {}

return function(trainMethod)

    -- Harvest
    if trainMethod == "Harvest" then
        local methods =
        {
            {
                name        = "Pale wisp",
                icon        = "Pale energy",
                level       = 1,
                xp          = 1.3
            }, {
                name        = "Flickering wisp",
                icon        = "Flickering energy",
                level       = 10,
                xp          = 2.3,
                members     = true
            }, {
                name        = "Bright wisp",
                icon        = "Bright energy",
                level       = 20,
                xp          = 3.5,
                members     = true
            }, {
                name        = "Glowing wisp",
                icon        = "Glowing energy",
                level       = 30,
                xp          = 4.6,
                members     = true
            }, {
                name        = "Sparkling wisp",
                icon        = "Sparkling energy",
                level       = 40,
                xp          = 5.5,
                members     = true
            }, {
                name        = "Gleaming wisp",
                icon        = "Gleaming energy",
                level       = 50,
                xp          = 6,
                members     = true
            }, {
                name        = "Vibrant wisp",
                icon        = "Vibrant energy",
                level       = 60,
                xp          = 7,
                members     = true
            }, {
                name        = "Lustrous wisp",
                icon        = "Lustrous energy",
                level       = 70,
                xp          = 8,
                members     = true
            }, {
                name        = "Elder wisp",
                icon        = "Elder energy",
                level       = 75,
                xp          = 8.5,
                members     = true
            }, {
                name        = "Brilliant wisp",
                icon        = "Brilliant energy",
                level       = 80,
                xp          = 9,
                members     = true
            }, {
                name        = "Radiant wisp",
                icon        = "Radiant energy",
                level       = 85,
                xp          = 10,
                members     = true
            }, {
                name        = "Luminous wisp",
                icon        = "Luminous energy",
                level       = 90,
                xp          = 11,
                members     = true
            }, {
                name        = "Incandescent wisp",
                icon        = "Incandescent energy",
                level       = 95,
                xp          = 12,
                members     = true
            }
        }
        return methods
    end

    -- Convert to experience without energy
    if trainMethod == "Conversion" then
        local methods =
        {
            {
                name        = "Pale memory",
                level       = 1,
                xp          = 4,
                material    = {1, "Pale memory"},
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Flickering memory",
                level       = 10,
                xp          = 4.6,
                material    = {1, "Flickering memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Bright memory",
                level       = 20,
                xp          = 5.6,
                material    = {1, "Bright memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Glowing memory",
                level       = 30,
                xp          = 7.8,
                material    = {1, "Glowing memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Sparkling memory",
                level       = 40,
                xp          = 13,
                material    = {1, "Sparkling memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Gleaming memory",
                level       = 50,
                xp          = 19,
                material    = {1, "Gleaming memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Vibrant memory",
                level       = 60,
                xp          = 25,
                material    = {1, "Vibrant memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Lustrous memory",
                level       = 70,
                xp          = 32,
                material    = {1, "Lustrous memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder memory",
                level       = 75,
                xp          = 33.5,
                material    = {1, "Elder memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Brilliant memory",
                level       = 80,
                xp          = 35,
                material    = {1, "Brilliant memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Radiant memory",
                level       = 85,
                xp          = 38,
                material    = {1, "Radiant memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Luminous memory",
                level       = 90,
                xp          = 42,
                material    = {1, "Luminous memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Incandescent memory",
                level       = 95,
                xp          = 45,
                material    = {1, "Incandescent memory"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    -- Convert to experience with energy
    if trainMethod == "Conversion /w Energy" then
        local methods =
        {
            {
                name        = "Pale memory",
                material    = {5, "Pale energy", 1, "Pale memory"},
                level       = 1,
                xp          = 5,
                trade       = 0
            }, {
                name        = "Flickering memory",
                material    = {5, "Flickering energy", 1, "Flickering memory"},
                level       = 10,
                xp          = 5.7,
                trade       = 0,
                members     = true
            }, {
                name        = "Bright memory",
                material    = {5, "Bright energy", 1, "Bright memory"},
                level       = 20,
                xp          = 7,
                trade       = 0,
                members     = true
            }, {
                name        = "Glowing memory",
                material    = {5, "Glowing energy", 1, "Glowing memory"},
                level       = 30,
                xp          = 9.7,
                trade       = 0,
                members     = true
            }, {
                name        = "Sparkling memory",
                material    = {5, "Sparkling energy", 1, "Sparkling memory"},
                level       = 40,
                xp          = 16.2,
                trade       = 0,
                members     = true
            }, {
                name        = "Gleaming memory",
                material    = {5, "Gleaming energy", 1, "Gleaming memory"},
                level       = 50,
                xp          = 23.7,
                trade       = 0,
                members     = true
            }, {
                name        = "Vibrant memory",
                material    = {5, "Vibrant energy", 1, "Vibrant memory"},
                level       = 60,
                xp          = 31.2,
                trade       = 0,
                members     = true
            }, {
                name        = "Lustrous memory",
                material    = {5, "Lustrous energy", 1, "Lustrous memory"},
                level       = 70,
                xp          = 40,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder memory",
                material    = {5, "Elder energy", 1, "Elder memory"},
                level       = 75,
                xp          = 41.8,
                trade       = 0,
                members     = true
            }, {
                name        = "Brilliant memory",
                material    = {5, "Brilliant energy", 1, "Brilliant memory"},
                level       = 80,
                xp          = 43.7,
                trade       = 0,
                members     = true
            }, {
                name        = "Radiant memory",
                material    = {5, "Radiant energy", 1, "Radiant memory"},
                level       = 85,
                xp          = 47.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Luminous memory",
                material    = {5, "Luminous energy", 1, "Luminous memory"},
                level       = 90,
                xp          = 52.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Incandescent memory",
                material    = {5, "Incandescent energy", 1, "Incandescent memory"},
                level       = 95,
                xp          = 56.2,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end


    if trainMethod == "Milestones" then
        local methods =
        {
            {
                name        = "Pale wisp",
                title       = "Pale wisps",
                icon        = "Pale energy",
                level       = 1,
                xp          = 1.3,
                trade       = 0
            }, {
                name        = "Divine crayfish bubble",
                level       = 1.2,
                xp          = 1,
                urns        = false,
                material    = {5, "Pale energy", 20, "Raw crayfish"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Divine bronze rock",
                level       = 3,
                xp          = 1.2,
                urns        = false,
                material    = {20, "Pale energy", 10, "Tin ore", 10, "Copper ore"},
                mcount      = 3,
                trade       = 0
            }, {
                name        = "Sign of the porter I",
                level       = 6,
                xp          = 1.7,
                material    = {30, "Pale energy", 1, "Sapphire necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Flickering wisp",
                title       = "Flickering wisps",
                icon        = "Flickering energy",
                level       = 10,
                xp          = 2.3,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of flickering energy",
                level       = 10,
                xp          = 3,
                urns        = false,
                material    = {100, "Pale energy"},
                trade       = 0,
                members     = true,
                boon        = 0
            }, {
                name        = "Boon of flickering energy",
                level       = 10,
                xp          = 3,
                urns        = false,
                material    = {100, "Flickering energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine herring bubble",
                level       = 11,
                xp          = 3,
                urns        = false,
                material    = {15, "Flickering energy", 20, "Raw herring"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine herb patch I",
                level       = 12,
                xp          = 3.1,
                urns        = false,
                material    = {5, "Flickering energy", 10, "Clean guam"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine iron rock",
                level       = 19,
                xp          = 4,
                urns        = false,
                material    = {20, "Flickering energy", 20, "Iron ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Bright wisp",
                title       = "Bright wisps",
                icon        = "Bright energy",
                level       = 20,
                xp          = 3.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of bright energy",
                level       = 20.1,
                xp          = 5,
                urns        = false,
                material    = {300, "Bright energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of bright energy",
                level       = 20.2,
                xp          = 5,
                urns        = false,
                material    = {300, "Flickering energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine trout bubble",
                level       = 20.3,
                xp          = 5,
                urns        = false,
                material    = {15, "Bright energy", 20, "Raw trout"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine bird snare",
                level       = 24,
                xp          = 5.4,
                urns        = false,
                material    = {30, "Bright energy", 20, "Raw bird meat"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Glowing wisp",
                title       = "Glowing wisps",
                icon        = "Glowing energy",
                level       = 30,
                xp          = 4.6,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of glowing energy",
                level       = 30.1,
                xp          = 7,
                urns        = false,
                material    = {500, "Bright energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of glowing energy",
                level       = 30.2,
                xp          = 7,
                urns        = false,
                material    = {500, "Glowing energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine salmon bubble",
                level       = 30.3,
                xp          = 7,
                urns        = false,
                material    = {45, "Glowing energy", 20, "Raw salmon"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine willow tree",
                level       = 31,
                xp          = 7.2,
                urns        = false,
                material    = {20, "Glowing energy", 20, "Willow logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sparkling wisp",
                title       = "Sparkling wisps",
                icon        = "Sparkling energy",
                level       = 40,
                xp          = 5.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of sparkling energy",
                level       = 40,
                xp          = 9,
                urns        = false,
                material    = {600, "Glowing energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of sparkling energy",
                level       = 40,
                xp          = 9,
                urns        = false,
                material    = {600, "Sparkling energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine lobster bubble",
                level       = 41,
                xp          = 10,
                urns        = false,
                material    = {70, "Sparkling energy", 20, "Raw lobster"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine maple tree",
                level       = 44,
                xp          = 9.3,
                urns        = false,
                material    = {25, "Sparkling energy", 20, "Maple logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter III",
                level       = 48,
                xp          = 9.9,
                material    = {40, "Sparkling energy", 1, "Emerald necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Gleaming wisp",
                title       = "Gleaming wisps",
                icon        = "Gleaming energy",
                level       = 50,
                xp          = 6,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of gleaming energy",
                level       = 50.1,
                xp          = 11,
                urns        = false,
                material    = {800, "Sparkling energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of gleaming energy",
                level       = 50.2,
                xp          = 11,
                urns        = false,
                material    = {800, "Gleaming energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine herb patch II",
                level       = 51,
                xp          = 11.3,
                urns        = false,
                material    = {20, "Gleaming energy", 20, "Clean irit"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine swordfish bubble",
                level       = 53,
                xp          = 13,
                urns        = false,
                material    = {70, "Gleaming energy", 20, "Raw swordfish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Vibrant wisp",
                title       = "Vibrant wisps",
                icon        = "Vibrant energy",
                level       = 60,
                xp          = 7,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of vibrant energy",
                level       = 60.1,
                xp          = 13,
                urns        = false,
                material    = {1000, "Gleaming energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of vibrant energy",
                level       = 60.2,
                xp          = 13,
                urns        = false,
                material    = {1000, "Vibrant energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine yew tree",
                level       = 62,
                xp          = 13.2,
                urns        = false,
                material    = {30, "Lustrous energy", 20, "Yew logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                sLink       = "Access to",
                name        = "The Empty Throne Room",
                title       = "the Empty Throne Room",
                iconSize    = 27,
                level       = 65,
                xp          = 0,
                urns        = false,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Lustrous wisp",
                title       = "Lustrous wisps",
                icon        = "Lustrous energy",
                level       = 70,
                xp          = 8,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of lustrous energy",
                level       = 70.1,
                xp          = 15,
                urns        = false,
                material    = {1250, "Vibrant energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of lustrous energy",
                level       = 70.2,
                xp          = 15,
                urns        = false,
                material    = {1250, "Lustrous energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                sLink       = "Can collect",
                name        = "Divination fragments",
                title       = "simulacrum fragments",
                level       = 70.3,
                xp          = 0,
                urns        = false,
                trade       = 0,
                members     = true
            }, {
                name        = "Truthful shadow core",
                title       = "Truthful shadow cores",
                level       = 71,
                xp          = 325,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine adamantite rock",
                level       = 73,
                xp          = 15.3,
                urns        = false,
                material    = {40, "Sparkling energy", 25, "Adamantite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder wisp",
                title       = "Elder wisps",
                icon        = "Elder energy",
                level       = 75,
                xp          = 8.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of elder energy",
                level       = 75.1,
                xp          = 16,
                urns        = false,
                material    = {1375, "Lustrous energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of elder energy",
                level       = 75.2,
                xp          = 16,
                urns        = false,
                material    = {1375, "Elder energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Sign of life",
                level       = 78,
                xp          = 16,
                material    = {100, "Lustrous energy", 1, "Diamond ring"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of life",
                level       = 78.1,
                xp          = 16,
                material    = {30, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine shark bubble",
                level       = 79,
                xp          = 16,
                urns        = false,
                material    = {60, "Lustrous energy", 20, "Raw shark"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Brilliant wisp",
                title       = "Brilliant wisps",
                icon        = "Brilliant energy",
                level       = 80,
                xp          = 9,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of brilliant energy",
                level       = 80.1,
                xp          = 17,
                urns        = false,
                material    = {1500, "Lustrous energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of brilliant energy",
                level       = 80.2,
                xp          = 17,
                urns        = false,
                material    = {1500, "Brilliant energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                sLink       = "Elite skill:",
                name        = "Invention",
                icon        = "Invention-icon",
                level       = 80.3,
                xp          = 0,
                urns        = false,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                sLink       = "Can create",
                name        = "Divination outfit",
                title       = "divination outfit",
                eLink       = "pieces",
                icon        = "Divination chronicle head",
                level       = 80.4,
                xp          = 0,
                urns        = false,
                trade       = 0,
                members     = true
            }, {
                name        = "Blissful shadow core",
                title       = "Blissful shadow cores",
                level       = 81,
                xp          = 455,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine herb patch III",
                level       = 82,
                xp          = 17.5,
                urns        = false,
                material    = {10, "Brilliant energy", 5, "Clean cadantine"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine magic tree",
                level       = 83,
                xp          = 18,
                urns        = false,
                material    = {40, "Brilliant energy", 5, "Magic logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Radiant wisp",
                title       = "Radiant wisps",
                icon        = "Radiant energy",
                level       = 85,
                xp          = 10,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of radiant energy",
                level       = 85.1,
                xp          = 19,
                urns        = false,
                material    = {1750, "Brilliant energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of radiant energy",
                level       = 85.2,
                xp          = 19,
                urns        = false,
                material    = {1750, "Radiant energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Divine cavefish bubble",
                level       = 89,
                xp          = 20,
                urns        = false,
                material    = {70, "Radiant energy", 15, "Raw cavefish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Luminous wisp",
                icon        = "Luminous energy",
                title       = "Luminous wisps",
                level       = 90,
                xp          = 11,
                trade       = 0,
                members     = true
            }, {
                name        = "Negative energy",
                level       = 90.01,
                xp          = 33.5,
                material    = {1, "Negative energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Positive energy",
                level       = 90.02,
                xp          = 33.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of luminous energy",
                level       = 90.03,
                xp          = 21,
                urns        = false,
                material    = {2000, "Radiant energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of luminous energy",
                level       = 90.04,
                xp          = 21,
                urns        = false,
                material    = {2000, "Luminous energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                sLink       = "Ports Adventurer:",
                name        = "The Memory",
                icon        = "The Memory chathead",
                iconSize    = 27,
                level       = 90.05,
                xp          = 0,
                urns        = false,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine rocktail bubble",
                level       = 91,
                xp          = 21,
                urns        = false,
                material    = {80, "Luminous energy", 10, "Raw rocktail"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Manifest shadow core",
                title       = "Manifest shadow cores",
                level       = 91.1,
                xp          = 650,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of item protection",
                level       = 92,
                xp          = 21.3,
                material    = {60, "Luminous energy", 4, "Prayer potion (4)"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine runite rock",
                level       = 94,
                xp          = 22,
                urns        = false,
                material    = {80, "Gleaming energy", 25, "Runite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter VI",
                level       = 94.1,
                xp          = 24,
                material    = {80, "Luminous energy", 1, "Diamond necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter VI",
                level       = 94.2,
                xp          = 24,
                material    = {30, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Ancestral energy",
                level       = 95,
                xp          = 53.5,
                material    = {3, "Negative energy", 3, "Positive energy"},
                mcount      = 2,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Incandescent wisp",
                icon        = "Incandescent energy",
                title       = "Incandescent wisps",
                level       = 95.1,
                xp          = 12,
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of incandescent energy",
                level       = 95.2,
                xp          = 23,
                urns        = false,
                material    = {2250, "Luminous energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Boon of incandescent energy",
                level       = 95.3,
                xp          = 23,
                urns        = false,
                material    = {2250, "Incandescent energy"},
                trade       = 0,
                boon        = 0,
                members     = true
            }, {
                name        = "Portent of life",
                level       = 99,
                xp          = 24,
                material    = {100, "Incandescent energy", 1, "Diamond ring"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divination master cape",
                title       = "Skill mastery",
                level       = 99.3,
                xp          = 0,
                urns        = false,
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of death",
                level       = 99.4,
                xp          = 24,
                material    = {100, "Elder energy", 1, "Diamond ring"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                sLink       = "Will collect",
                name        = "Divination fragments",
                title       = "simulacrum fragments",
                eLink       = "at double the rate",
                level       = 99.41,
                xp          = 0,
                urns        = false,
                trade       = 0,
                members     = true
            }, {
                sLink       = "Will collect",
                name        = "Divination fragments",
                title       = "simulacrum fragments",
                eLink       = "at triple the rate",
                level       = 120,
                xp          = 0,
                urns        = false,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Gathering" then
        local methods =
        {
            {
                name        = "Pale wisp",
                title       = "Pale wisps",
                icon        = "Pale energy",
                level       = 1,
                xp          = 1.3
            }, {
                name        = "Flickering wisp",
                title       = "Flickering wisps",
                icon        = "Flickering energy",
                level       = 10,
                xp          = 2.3,
                members     = true
            }, {
                name        = "Bright wisp",
                title       = "Bright wisps",
                icon        = "Bright energy",
                level       = 20,
                xp          = 3.5,
                members     = true
            }, {
                name        = "Glowing wisp",
                title       = "Glowing wisps",
                icon        = "Glowing energy",
                level       = 30,
                xp          = 4.6,
                members     = true
            }, {
                name        = "Cobalt skillchompa",
                level       = 31,
                xp          = 0,
                members     = true
            }, {
                name        = "Sparkling wisp",
                title       = "Sparkling wisps",
                icon        = "Sparkling energy",
                level       = 40,
                xp          = 5.5,
                members     = true
            }, {
                name        = "Viridian skillchompa",
                level       = 41,
                xp          = 0,
                members     = true
            }, {
                name        = "Gleaming wisp",
                title       = "Gleaming wisps",
                icon        = "Gleaming energy",
                level       = 50,
                xp          = 6,
                members     = true
            }, {
                name        = "Azure skillchompa",
                level       = 51,
                xp          = 0,
                members     = true
            }, {
                name        = "Vibrant wisp",
                title       = "Vibrant wisps",
                icon        = "Vibrant energy",
                level       = 60,
                xp          = 7,
                members     = true
            }, {
                name        = "Crimson skillchompa",
                level       = 61,
                xp          = 0,
                members     = true
            }, {
                name        = "Memory-crushing scrimshaw",
                level       = 70,
                xp          = 0,
                members     = true
            }, {
                name        = "Lustrous wisp",
                title       = "Lustrous wisps",
                icon        = "Lustrous energy",
                level       = 70.1,
                xp          = 8,
                members     = true
            }, {
                name        = "Truthful shadow core",
                title       = "Truthful shadow cores",
                level       = 71,
                xp          = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Elder wisp",
                title       = "Elder wisps",
                icon        = "Elder energy",
                level       = 75,
                xp          = 8.5,
                members     = true
            }, {
                name        = "Brilliant wisp",
                title       = "Brilliant wisps",
                icon        = "Brilliant energy",
                level       = 80,
                xp          = 9,
                members     = true
            }, {
                name        = "Energy-gathering scrimshaw",
                level       = 80.1,
                xp          = 0,
                members     = true
            }, {
                name        = "Blissful shadow core",
                title       = "Blissful shadow cores",
                level       = 81,
                xp          = 455,
                trade       = 0,
                members     = true
            }, {
                name        = "Radiant wisp",
                title       = "Radiant wisps",
                icon        = "Radiant energy",
                level       = 85,
                xp          = 10,
                members     = true
            }, {
                name        = "Luminous wisp",
                title       = "Luminous wisps",
                icon        = "Luminous energy",
                level       = 90,
                xp          = 11,
                members     = true
            }, {
                name        = "Negative energy",
                level       = 90.1,
                xp          = 33.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Positive energy",
                level       = 90.2,
                xp          = 33.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Manifest shadow core",
                title       = "Manifest shadow cores",
                level       = 91,
                xp          = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Ancestral energy",
                level       = 95,
                xp          = 53.5,
                trade       = 0,
                members     = true
            }, {
                name        = "Incandescent wisp",
                title       = "Incandescent wisps",
                icon        = "Incandescent energy",
                level       = 95.1,
                xp          = 12,
                members     = true
            }
        }
        return methods
    end

     if trainMethod == "Urns" then
         local methods =
         {
             {
                 name        = "Cracked divination urn",
                icon        = "Cracked divination urn",
                xp          = 1060,
                urns        = false,
                maxLevel    = 10,
                material    = {1, "Cracked divination urn (no rune)", 1, "Mind rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Cracked divination urn",
                icon        = "Cracked divination urn",
                title		= "Cracked divination urn (Urn Enhancer)",
                xp          = 1312.5,
                urns        = false,
                maxLevel    = 10,
                material    = {1, "Cracked divination urn (no rune)", 1, "Mind rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Fragile divination urn",
                icon        = "Fragile divination urn",
                xp          = 2200,
                urns        = false,
                maxLevel    = 30,
                material    = {1, "Fragile divination urn (no rune)", 1, "Mind rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Fragile divination urn",
                icon        = "Fragile divination urn",
                title		= "Fragile divination urn (Urn Enhancer)",
                xp          = 2187.5,
                urns        = false,
                maxLevel    = 30,
                material    = {1, "Fragile divination urn (no rune)", 1, "Mind rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Plain divination urn",
                icon        = "Plain divination urn",
                xp          = 3000,
                urns        = false,
                maxLevel    = 50,
                material    = {1, "Plain divination urn (no rune)", 1, "Mind rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Plain divination urn",
                icon        = "Plain divination urn",
                title		= "Plain divination urn (Urn Enhancer)",
                xp          = 3125,
                urns        = false,
                maxLevel    = 50,
                material    = {1, "Plain divination urn (no rune)", 1, "Mind rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Strong divination urn",
                icon        = "Strong divination urn",
                xp          = 4800,
                urns        = false,
                maxLevel    = 70,
                material    = {1, "Strong divination urn (no rune)", 1, "Mind rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Strong divination urn",
                icon        = "Strong divination urn",
                title		= "Strong divination urn (Urn Enhancer)",
                xp          = 5000,
                urns        = false,
                maxLevel    = 70,
                material    = {1, "Strong divination urn (no rune)", 1, "Mind rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Decorated divination urn",
                icon        = "Decorated divination urn",
                xp          = 11400,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Decorated divination urn (no rune)", 1, "Mind rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Decorated divination urn",
                icon        = "Decorated divination urn",
                title		= "Decorated divination urn (Urn Enhancer)",
                xp          = 11875,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Decorated divination urn (no rune)", 1, "Mind rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Exquisite divination urn",
                icon        = "Exquisite divination urn",
                xp          = 16225,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Exquisite divination urn (no rune)", 1, "Mind rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
             },
             {
                 name        = "Exquisite divination urn",
                icon        = "Exquisite divination urn",
                title		= "Exquisite divination urn (Urn Enhancer)",
                xp          = 17036.25,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Exquisite divination urn (no rune)", 1, "Mind rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
             }
         }
         return methods
    end

    if trainMethod == "Boons" then
        local methods =
        {
            {
                name        = "Boon of flickering energy",
                level       = 10,
                xp          = 3,
                urns        = false,
                material    = {100, "Pale energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of flickering energy",
                level       = 10,
                xp          = 3,
                urns        = false,
                material    = {100, "Flickering energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of bright energy",
                level       = 20.1,
                xp          = 5,
                urns        = false,
                material    = {300, "Flickering energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of bright energy",
                level       = 20.2,
                xp          = 5,
                urns        = false,
                material    = {300, "Bright energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of glowing energy",
                level       = 30.1,
                xp          = 7,
                urns        = false,
                material    = {500, "Bright energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of glowing energy",
                level       = 30.2,
                xp          = 7,
                urns        = false,
                material    = {500, "Glowing energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of sparkling energy",
                level       = 40,
                xp          = 9,
                urns        = false,
                material    = {600, "Glowing energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of sparkling energy",
                level       = 40,
                xp          = 9,
                urns        = false,
                material    = {600, "Sparkling energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of gleaming energy",
                level       = 50.1,
                xp          = 11,
                urns        = false,
                material    = {800, "Sparkling energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of gleaming energy",
                level       = 50.2,
                xp          = 11,
                urns        = false,
                material    = {800, "Gleaming energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of vibrant energy",
                level       = 60.1,
                xp          = 13,
                urns        = false,
                material    = {1000, "Gleaming energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of vibrant energy",
                level       = 60.2,
                xp          = 13,
                urns        = false,
                material    = {1000, "Vibrant energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of lustrous energy",
                level       = 70.1,
                xp          = 15,
                urns        = false,
                material    = {1250, "Vibrant energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of lustrous energy",
                level       = 70.2,
                xp          = 15,
                urns        = false,
                material    = {1250, "Lustrous energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of elder energy",
                level       = 75.1,
                xp          = 16,
                urns        = false,
                material    = {1375, "Lustrous energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of elder energy",
                level       = 75.2,
                xp          = 16,
                urns        = false,
                material    = {1375, "Elder energy"},
                trade       = 0,
                members     = true,
            }, {
                name        = "Boon of brilliant energy",
                level       = 80.1,
                xp          = 17,
                urns        = false,
                material    = {1500, "Lustrous energy"},
                trade       = 0,
                members     = true,
            }, {
                name        = "Boon of brilliant energy",
                level       = 80.2,
                xp          = 17,
                urns        = false,
                material    = {1500, "Brilliant energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of radiant energy",
                level       = 85.1,
                xp          = 19,
                urns        = false,
                material    = {1750, "Brilliant energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of radiant energy",
                level       = 85.2,
                xp          = 19,
                urns        = false,
                material    = {1750, "Radiant energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of luminous energy",
                level       = 90.03,
                xp          = 21,
                urns        = false,
                material    = {2000, "Radiant energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of luminous energy",
                level       = 90.04,
                xp          = 21,
                urns        = false,
                material    = {2000, "Luminous energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of incandescent energy",
                level       = 95.2,
                xp          = 23,
                urns        = false,
                material    = {2250, "Luminous energy"},
                trade       = 0,
                members     = true
            }, {
                name        = "Boon of incandescent energy",
                level       = 95.4,
                xp          = 23,
                urns        = false,
                material    = {2250, "Incandescent energy"},
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Signs and Portents" then
        local methods =
        {
            {
                name        = "Portent of restoration I",
                level       = 2,
                xp          = 1,
                material    = {30, "Pale energy", 1, "Crayfish"},
                mcount      = 2
            }, {
                name        = "Portent of restoration I",
                level       = 2.01,
                xp          = 1,
                material    = {30, "Pale energy", 1, "Anchovies"},
                mcount      = 2
            }, {
                name        = "Portent of restoration I",
                level       = 2.02,
                xp          = 1,
                material    = {30, "Pale energy", 1, "Shrimps"},
                mcount      = 2
            }, {
                name        = "Portent of restoration I",
                level       = 2.03,
                xp          = 1,
                material    = {30, "Pale energy", 1, "Sardine"},
                mcount      = 2
            }, {
                name        = "Portent of restoration I",
                level       = 2.04,
                xp          = 1,
                material    = {30, "Pale energy", 1, "Cooked chicken"},
                mcount      = 2
            }, {
                name        = "Portent of restoration I",
                level       = 2.05,
                xp          = 1,
                material    = {30, "Pale energy", 1, "Cooked meat"},
                mcount      = 2
            }, {
                name        = "Attuned portent of restoration I",
                level       = 5,
                xp          = 1.5,
                material    = {30, "Pale energy", 1, "Crayfish"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Attuned portent of restoration I",
                level       = 5.01,
                xp          = 1.5,
                material    = {30, "Pale energy", 1, "Anchovies"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Attuned portent of restoration I",
                level       = 5.02,
                xp          = 1.5,
                material    = {30, "Pale energy", 1, "Shrimps"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Attuned portent of restoration I",
                level       = 5.03,
                xp          = 1.5,
                material    = {30, "Pale energy", 1, "Sardine"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Attuned portent of restoration I",
                level       = 5.04,
                xp          = 1.5,
                material    = {30, "Pale energy", 1, "Cooked chicken"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Attuned portent of restoration I",
                level       = 5.05,
                xp          = 1.5,
                material    = {30, "Pale energy", 1, "Cooked meat"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Sign of the porter I",
                level       = 6,
                xp          = 1.7,
                material    = {30, "Pale energy", 1, "Sapphire necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of respite I",
                level       = 8,
                xp          = 2,
                material    = {25, "Pale energy", 4, "Limestone"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Sign of respite I",
                level       = 8.1,
                xp          = 2,
                material    = {1, "Memory shard"},
                mtrade      = 0,
                members     = true
            }, {
                name        = "Portent of restoration II",
                level       = 15,
                xp          = 3.4,
                material    = {30, "Flickering energy", 1, "Trout"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration II",
                level       = 18,
                xp          = 3.9,
                material    = {30, "Flickering energy", 1, "Trout"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of respite II",
                level       = 23,
                xp          = 5.3,
                material    = {30, "Bright energy", 4, "Limestone"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of respite II",
                level       = 23.1,
                xp          = 5.3,
                material    = {2, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration III",
                level       = 25,
                xp          = 5.6,
                material    = {30, "Bright energy", 1, "Salmon"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration III",
                level       = 27,
                xp          = 5.8,
                material    = {30, "Bright energy", 1, "Salmon"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter II",
                level       = 28,
                xp          = 5.9,
                material    = {35, "Bright energy", 1, "Sapphire necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration IV",
                level       = 35,
                xp          = 7.6,
                material    = {30, "Glowing energy", 1, "Tuna"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration IV",
                level       = 37,
                xp          = 7.8,
                material    = {30, "Glowing energy", 1, "Tuna"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of respite III",
                level       = 38,
                xp          = 7.9,
                material    = {35, "Glowing energy", 4, "Limestone"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Sign of respite III",
                level       = 38.1,
                xp          = 7.9,
                material    = {3, "Memory shard"},
                mtrade      = 0,
                members     = true
            }, {
                name        = "Portent of restoration V",
                level       = 45,
                xp          = 9.4,
                material    = {35, "Sparkling energy", 1, "Lobster"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration V",
                level       = 47,
                xp          = 9.7,
                material    = {35, "Sparkling energy", 1, "Lobster"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter III",
                level       = 48,
                xp          = 9.9,
                material    = {40, "Sparkling energy", 1, "Emerald necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration VI",
                level       = 55,
                xp          = 11.5,
                material    = {40, "Gleaming energy", 1, "Swordfish"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration VI",
                level       = 57,
                xp          = 11.8,
                material    = {40, "Gleaming energy", 1, "Swordfish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration VII",
                level       = 65,
                xp          = 13.6,
                material    = {45, "Vibrant energy", 1, "Monkfish"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration VII",
                level       = 67,
                xp          = 13.8,
                material    = {45, "Vibrant energy", 1, "Monkfish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter IV",
                level       = 68,
                xp          = 13.9,
                material    = {45, "Vibrant energy", 1, "Emerald necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter IV",
                level       = 68.1,
                xp          = 13.9,
                material    = {16, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of item protection",
                level       = 69,
                xp          = 14,
                material    = {45, "Vibrant energy", 4, "Prayer potion (4)"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Sign of item protection",
                level       = 69.1,
                xp          = 14,
                material    = {10, "Memory shard"},
                mtrade      = 0,
                members     = true
            }, {
                name        = "Portent of restoration VIII",
                level       = 75,
                xp          = 15.5,
                material    = {50, "Lustrous energy", 1, "Shark"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Portent of degradation I",
                level       = 75.1,
                xp          = 15.5,
                material    = {50, "Elder energy", 1, "Shark"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration VIII",
                level       = 77,
                xp          = 15.8,
                material    = {50, "Lustrous energy", 1, "Shark"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Attuned portent of degradation I",
                level       = 77.1,
                xp          = 15.8,
                material    = {50, "Elder energy", 1, "Shark"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of life",
                level       = 78,
                xp          = 16,
                material    = {100, "Lustrous energy", 1, "Diamond ring"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Sign of life",
                level       = 78.1,
                xp          = 16,
                material    = {30, "Memory shard"},
                mtrade      = 0,
                members     = true
            }, {
                name        = "Sign of death",
                level       = 79,
                xp          = 16,
                material    = {100, "Elder energy", 1, "Diamond ring"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Portent of restoration IX",
                level       = 86,
                xp          = 19.3,
                material    = {50, "Radiant energy", 1, "Cavefish"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Portent of degradation II",
                level       = 86.1,
                xp          = 19.3,
                material    = {50, "Elder energy", 1, "Cavefish"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration IX",
                level       = 87,
                xp          = 19.7,
                material    = {50, "Radiant energy", 1, "Cavefish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Attuned portent of degradation II",
                level       = 87.1,
                xp          = 19.7,
                material    = {50, "Elder energy", 1, "Cavefish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter V",
                level       = 88,
                xp          = 20,
                material    = {60, "Radiant energy", 1, "Ruby necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter V",
                level       = 88.1,
                xp          = 20,
                material    = {22, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of item protection",
                level       = 92,
                xp          = 21.3,
                material    = {60, "Luminous energy", 4, "Prayer potion (4)"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter VI",
                level       = 94,
                xp          = 24,
                material    = {80, "Luminous energy", 1, "Diamond necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter VI",
                level       = 94.1,
                xp          = 24,
                material    = {30, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration X",
                level       = 97,
                xp          = 23.4,
                material    = {60, "Incandescent energy", 1, "Rocktail"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Portent of degradation III",
                level       = 97.1,
                xp          = 23.4,
                material    = {60, "Elder energy", 1, "Rocktail"},
                mcount      = 2,
                members     = true
            }, {
                name        = "Attuned portent of restoration X",
                level       = 98,
                xp          = 23.6,
                material    = {60, "Incandescent energy", 1, "Rocktail"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Attuned portent of degradation III",
                level       = 98.1,
                xp          = 23.6,
                material    = {60, "Elder energy", 1, "Rocktail"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of life",
                level       = 99,
                xp          = 24,
                material    = {100, "Incandescent energy", 1, "Diamond ring"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter VII",
                level       = 99.1,
                xp          = 30,
                material    = {120, "Incandescent energy", 1, "Dragonstone necklace"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Sign of the porter VII",
                level       = 99.2,
                xp          = 30,
                material    = {50, "Memory shard"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of death",
                level       = 99.3,
                xp          = 24,
                material    = {100, "Elder energy", 1, "Diamond ring"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Transmutation" then
        local methods =
        {
            {
                sLink       = "Transmute:",
                name        = "Oak logs",
                level       = 13,
                xp          = 3.3,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Logs"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw trout",
                level       = 16,
                xp          = 3.6,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Raw sardine"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw trout",
                level       = 16.1,
                xp          = 3.6,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Raw crayfish"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw trout",
                level       = 16.2,
                xp          = 3.6,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Raw anchovies"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw trout",
                level       = 16.3,
                xp          = 3.6,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Raw shrimps"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Iron ore",
                level       = 17,
                xp          = 3.7,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Copper ore"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Iron ore",
                level       = 17.1,
                xp          = 3.7,
                urns        = false,
                material    = {2, "Flickering energy", 3, "Tin ore"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Silver ore",
                level       = 22,
                xp          = 5.2,
                urns        = false,
                material    = {2, "Bright energy", 3, "Iron ore"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Uncut emerald",
                level       = 26,
                xp          = 5.7,
                urns        = false,
                material    = {2, "Bright energy", 3, "Uncut sapphire"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Coal",
                level       = 29,
                xp          = 6,
                urns        = false,
                material    = {2, "Bright energy", 3, "Iron ore"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Willow logs",
                level       = 32,
                xp          = 7.3,
                urns        = false,
                material    = {2, "Glowing energy", 3, "Oak logs"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Uncut ruby",
                level       = 33,
                xp          = 7.4,
                urns        = false,
                material    = {2, "Glowing energy", 3, "Uncut emerald"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw tuna",
                level       = 36,
                xp          = 7.7,
                urns        = false,
                material    = {2, "Glowing energy", 4, "Raw trout"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Gold ore",
                level       = 39,
                xp          = 8,
                urns        = false,
                material    = {2, "Glowing energy", 3, "Silver ore"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Uncut diamond",
                level       = 42,
                xp          = 9.1,
                urns        = false,
                material    = {2, "Sparkling energy", 3, "Uncut ruby"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw bass",
                level       = 46,
                xp          = 9.6,
                urns        = false,
                material    = {2, "Sparkling energy", 3, "Raw tuna"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Maple logs",
                level       = 49,
                xp          = 10,
                urns        = false,
                material    = {2, "Sparkling energy", 3, "Willow logs"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Uncut dragonstone",
                level       = 58,
                xp          = 12,
                urns        = false,
                material    = {2, "Gleaming energy", 5, "Uncut diamond"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Mithril ore",
                level       = 63,
                xp          = 13.3,
                urns        = false,
                material    = {2, "Vibrant energy", 3, "Coal"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute: 10 ×",
                name        = "Green charm",
                level       = 64,
                xp          = 134,
                urns        = false,
                material    = {250, "Vibrant energy", 20, "Gold charm"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Raw monkfish",
                level       = 66,
                xp          = 13.7,
                urns        = false,
                material    = {2, "Vibrant energy", 3, "Raw bass"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Yew logs",
                level       = 72,
                xp          = 15.2,
                urns        = false,
                material    = {2, "Lustrous energy", 3, "Maple logs"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute: 10 ×",
                name        = "Crimson charm",
                level       = 74,
                xp          = 154,
                urns        = false,
                material    = {750, "Lustrous energy", 30, "Green charm"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Adamantite ore",
                level       = 76,
                xp          = 15.7,
                urns        = false,
                material    = {2, "Lustrous energy", 3, "Mithril ore"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Aviansie talons",
                level       = 81,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Demon horn"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Aviansie talons",
                level       = 81.01,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Icyene feather"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Aviansie talons",
                level       = 81.02,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Vampyre fangs"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Demon horn",
                level       = 81.03,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Aviansie talons"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Demon horn",
                level       = 81.04,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Icyene feather"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Demon horn",
                level       = 81.05,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Vampyre fangs"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Icyene feather",
                level       = 81.06,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Aviansie talons"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Icyene feather",
                level       = 81.07,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Demon horn"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Icyene feather",
                level       = 81.08,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Vampyre fangs"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Vampyre fangs",
                level       = 81.09,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Aviansie talons"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Vampyre fangs",
                level       = 81.10,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Demon horn"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Vampyre fangs",
                level       = 81.11,
                xp          = 1,
                urns        = false,
                material    = {10, "Elder energy", 1, "Icyene feather"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute: 10 ×",
                name        = "Blue charm",
                level       = 84,
                xp          = 174,
                urns        = false,
                material    = {1500, "Brilliant energy", 20, "Crimson charm"},
                trade       = 0,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Magic logs",
                level       = 93,
                xp          = 21.7,
                urns        = false,
                material    = {2, "Luminous energy", 3, "Yew logs"},
                mcount      = 2,
                members     = true
            }, {
                sLink       = "Transmute:",
                name        = "Runite ore",
                level       = 96,
                xp          = 23.2,
                urns        = false,
                material    = {10, "Incandescent energy", 6, "Adamantite ore"},
                mcount      = 2,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Divine locations" then
        local methods =
        {
            {
                name        = "Divine crayfish bubble",
                level       = 1,
                xp          = 1,
                urns        = false,
                material    = {5, "Pale energy", 20, "Raw crayfish"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Divine bronze rock",
                level       = 1.1,
                xp          = 1.2,
                urns        = false,
                material    = {20, "Pale energy", 10, "Tin ore", 10, "Copper ore"},
                mcount      = 3,
                trade       = 0
            }, {
                name        = "Divine kebbit burrow",
                level       = 4,
                xp          = 1.3,
                urns        = false,
                material    = {25, "Pale energy", 20, "Raw beast meat"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Divine tree",
                level       = 7,
                xp          = 1.8,
                urns        = false,
                material    = {5, "Pale energy", 20, "Logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine iron rock",
                level       = 10,
                xp          = 4,
                urns        = false,
                material    = {20, "Flickering energy", 20, "Iron ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine herring bubble",
                level       = 11,
                xp          = 3,
                urns        = false,
                material    = {15, "Flickering energy", 20, "Raw herring"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine herb patch I",
                level       = 12,
                xp          = 3.1,
                urns        = false,
                material    = {5, "Flickering energy", 10, "Clean guam"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine trout bubble",
                level       = 20,
                xp          = 5,
                urns        = false,
                material    = {15, "Bright energy", 20, "Raw trout"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine coal rock",
                level       = 20.1,
                xp          = 7.2,
                urns        = false,
                material    = {30, "Bright energy", 20, "Coal"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine oak tree",
                level       = 21,
                xp          = 5.1,
                urns        = false,
                material    = {15, "Flickering energy", 20, "Oak logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine bird snare",
                level       = 24,
                xp          = 5.4,
                urns        = false,
                material    = {30, "Bright energy", 20, "Raw bird meat"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine salmon bubble",
                level       = 30,
                xp          = 7,
                urns        = false,
                material    = {45, "Glowing energy", 20, "Raw salmon"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine mithril rock",
                level       = 30.1,
                xp          = 13.1,
                urns        = false,
                material    = {30, "Glowing energy", 20, "Mithril ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine willow tree",
                level       = 31.1,
                xp          = 7.2,
                urns        = false,
                material    = {20, "Bright energy", 20, "Willow logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine deadfall trap",
                level       = 34,
                xp          = 7.5,
                urns        = false,
                material    = {45, "Glowing energy", 24, "Kebbit claws"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine adamantite rock",
                level       = 40,
                xp          = 15.3,
                urns        = false,
                material    = {40, "Sparkling energy", 25, "Adamantite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine luminite rock",
                level       = 40,
                xp          = 22,
                urns        = false,
                material    = {80, "Sparkling energy", 25, "Luminite"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine lobster bubble",
                level       = 41,
                xp          = 10,
                urns        = false,
                material    = {70, "Sparkling energy", 20, "Raw lobster"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine maple tree",
                level       = 44,
                xp          = 9.3,
                urns        = false,
                material    = {25, "Sparkling energy", 20, "Maple logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine runite rock",
                level       = 50,
                xp          = 22,
                urns        = false,
                material    = {80, "Gleaming energy", 25, "Runite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine herb patch II",
                level       = 51,
                xp          = 11.3,
                urns        = false,
                material    = {20, "Gleaming energy", 20, "Clean irit"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine swordfish bubble",
                level       = 53,
                xp          = 13,
                urns        = false,
                material    = {70, "Gleaming energy", 20, "Raw swordfish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine orichalcite rock",
                level       = 60,
                xp          = 30,
                urns        = false,
                material    = {120, "Vibrant energy", 25, "Orichalcite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine drakolith rock",
                level       = 60.1,
                xp          = 30,
                urns        = false,
                material    = {120, "Vibrant energy", 25, "Drakolith"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine yew tree",
                level       = 62,
                xp          = 13.2,
                urns        = false,
                material    = {30, "Vibrant energy", 20, "Yew logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine box trap",
                level       = 64,
                xp          = 13.4,
                urns        = false,
                material    = {45, "Vibrant energy", 20, "Chinchompa"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine necrite rock",
                level       = 70,
                xp          = 36,
                urns        = false,
                material    = {120, "Lustrous energy", 25, "Necrite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine phasmatite rock",
                level       = 70.1,
                xp          = 36,
                urns        = false,
                material    = {120, "Lustrous energy", 25, "Phasmatite"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine simulacrum I",
                level       = 75,
                xp          = 16,
                urns        = false,
                material    = {100, "Elder energy"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine shark bubble",
                level       = 79,
                xp          = 16,
                urns        = false,
                material    = {60, "Lustrous energy", 20, "Raw shark"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine banite rock",
                level       = 80,
                xp          = 45,
                urns        = false,
                material    = {160, "Brilliant energy", 25, "Banite ore"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine herb patch III",
                level       = 82,
                xp          = 17.5,
                urns        = false,
                material    = {10, "Brilliant energy", 5, "Clean cadantine"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine magic tree",
                level       = 83,
                xp          = 18,
                urns        = false,
                material    = {40, "Brilliant energy", 5, "Magic logs"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine cavefish bubble",
                level       = 89,
                xp          = 20,
                urns        = false,
                material    = {70, "Radiant energy", 15, "Raw cavefish"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine light animica rock",
                level       = 90,
                xp          = 60,
                urns        = false,
                material    = {200, "Luminous energy", 25, "Light animica"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine dark animica rock",
                level       = 90.1,
                xp          = 60,
                urns        = false,
                material    = {200, "Luminous energy", 25, "Dark animica"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine rocktail bubble",
                level       = 91,
                xp          = 21,
                urns        = false,
                material    = {80, "Luminous energy", 10, "Raw rocktail"},
                mcount      = 2,
                trade       = 0,
                members     = true
            }, {
                name        = "Divine simulacrum II",
                level       = 92,
                xp          = 16,
                urns        = false,
                material    = {100, "Elder energy"},
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Dungeoneering" then
        local methods =
        {
            {
                name        = "Portent of restoration I",
                eLink       = "in [[Daemonheim]]",
                level       = 2,
                xp          = 10,
                urns        = false,
                material    = {30, "Pale energy", 1, "Heim crab"},
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Portent of passage I",
                level       = 2,
                xp          = 10,
                urns        = false,
                material    = {30, "Pale energy"},
                mtrade      = 0,
                trade       = 0
            }, {
                name        = "Portent of restoration II",
                eLink       = "in [[Daemonheim]]",
                level       = 15,
                xp          = 20,
                urns        = false,
                material    = {30, "Flickering energy", 1, "Red-eye"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage II",
                level       = 15,
                xp          = 20,
                urns        = false,
                material    = {30, "Flickering energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration III",
                eLink       = "in [[Daemonheim]]",
                level       = 25,
                xp          = 30,
                urns        = false,
                material    = {30, "Bright energy", 1, "Dusk eel"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage III",
                level       = 25,
                xp          = 30,
                urns        = false,
                material    = {30, "Bright energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration IV",
                eLink       = "in [[Daemonheim]]",
                level       = 35,
                xp          = 40,
                urns        = false,
                material    = {30, "Glowing energy", 1, "Giant flatfish"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage IV",
                level       = 35,
                xp          = 40,
                urns        = false,
                material    = {30, "Glowing energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration V",
                eLink       = "in [[Daemonheim]]",
                level       = 45,
                xp          = 50,
                urns        = false,
                material    = {35, "Sparkling energy", 1, "Short-finned eel"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage V",
                level       = 45,
                xp          = 50,
                urns        = false,
                material    = {35, "Sparkling energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration VI",
                eLink       = "in [[Daemonheim]]",
                level       = 55,
                xp          = 60,
                urns        = false,
                material    = {40, "Gleaming energy", 1, "Web snipper"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage VI",
                level       = 55,
                xp          = 60,
                urns        = false,
                material    = {40, "Gleaming energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration VII",
                eLink       = "in [[Daemonheim]]",
                level       = 65,
                xp          = 70,
                urns        = false,
                material    = {45, "Vibrant energy", 1, "Bouldabass"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage VII",
                level       = 65,
                xp          = 70,
                urns        = false,
                material    = {45, "Vibrant energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration VIII",
                eLink       = "in [[Daemonheim]]",
                level       = 75,
                xp          = 80,
                urns        = false,
                material    = {50, "Lustrous energy", 1, "Salve eel"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage VIII",
                level       = 75,
                xp          = 80,
                urns        = false,
                material    = {50, "Lustrous energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration IX",
                eLink       = "in [[Daemonheim]]",
                level       = 86,
                xp          = 90,
                urns        = false,
                material    = {50, "Brilliant energy", 1, "Blue crab"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of passage IX",
                level       = 86,
                xp          = 90,
                urns        = false,
                material    = {50, "Brilliant energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Portent of restoration X",
                eLink       = "in [[Daemonheim]]",
                level       = 97,
                xp          = 100,
                urns        = false,
                material    = {60, "Radiant energy", 1, "Cave moray"},
                members     = true
            }, {
                name        = "Portent of passage X",
                level       = 97,
                xp          = 100,
                urns        = false,
                material    = {60, "Radiant energy"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Hall of Memories" then
        local methods =
        {
            {
                name        = "Lustrous memories",
                icon		= "Lustrous memory",
                level       = 70,
                xp          = 845.88,
                material    = {0.1862, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Brilliant memories",
                icon		= "Brilliant memory",
                level       = 80,
                xp          = 1053.36,
                material    = {0.2394, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Radiant memories",
                icon		= "Radiant memory",
                level       = 85,
                xp          = 1306.06,
                material    = {0.3059, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Luminous memories",
                icon		= "Luminous memory",
                level       = 90,
                xp          = 1603.98,
                material    = {0.3857, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Incandescent memories",
                icon		= "Incandescent memory",
                level       = 95,
                xp          = 2037.56,
                material    = {0.5054, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Aagi",
                icon		= "Memory bud (Aagi)",
                iconSize	= "30",
                level       = 70,
                xp          = 5977.2,
                material    = {1.17, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Seren",
                icon		= "Memory bud (Seren)",
                iconSize	= "30",
                level       = 80,
                xp          = 7099.2,
                material    = {1.5, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Juna",
                icon		= "Memory bud (Juna)",
                iconSize	= "30",
                level       = 85,
                xp          = 8527.2,
                material    = {1.92, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Sword of Edicts",
                icon		= "Memory bud (Sword of Edicts)",
                iconSize	= "30",
                level       = 90,
                xp          = 10227.2,
                material    = {2.42, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Cres",
                icon		= "Memory bud (Cres)",
                iconSize	= "30",
                level       = 95,
                xp          = 12743.2,
                material    = {3.16, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Hall of Memories (2 tick)" then
        local methods =
        {
            {
                name        = "Lustrous memories",
                icon		= "Lustrous memory",
                level       = 70,
                xp          = 1272,
                material    = {0.28, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Brilliant memories",
                icon		= "Brilliant memory",
                level       = 80,
                xp          = 1584,
                material    = {0.36, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Radiant memories",
                icon		= "Radiant memory",
                level       = 85,
                xp          = 1964,
                material    = {0.46, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Luminous memories",
                icon		= "Luminous memory",
                level       = 90,
                xp          = 2412,
                material    = {0.58, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Incandescent memories",
                icon		= "Incandescent memory",
                level       = 95,
                xp          = 3064,
                material    = {0.76, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Aagi",
                icon		= "Memory bud (Aagi)",
                iconSize	= "30",
                level       = 70,
                xp          = 8950,
                material    = {1.75, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Seren",
                icon		= "Memory bud (Seren)",
                iconSize	= "30",
                level       = 80,
                xp          = 10650,
                material    = {2.25, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Juna",
                icon		= "Memory bud (Juna)",
                iconSize	= "30",
                level       = 85,
                xp          = 12792,
                material    = {2.88, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Sword of Edicts",
                icon		= "Memory bud (Sword of Edicts)",
                iconSize	= "30",
                level       = 90,
                xp          = 15342,
                material    = {3.63, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            },
            {
                name        = "Hall of Memories",
                title       = "Cres",
                icon		= "Memory bud (Cres)",
                iconSize	= "30",
                level       = 95,
                xp          = 19150,
                material    = {4.75, "Memory jar"},
                mtrade      = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end

    if trainMethod == "Other" then
        local methods =
        {
            {
                sLink       = "[[Menaphos]]",
                name        = "Shifting Tombs",
                title       = "shifting tombs",
                icon        = "Shifting Tombs obelisk",
                iconSize    = 27,
                level       = 50,
                xp          = 0,
                trade       = 0,
                members     = true
            }, {
                name        = "Hall of Memories",
                icon        = "Guthixian butterfly",
                iconSize    = 27,
                level       = 70,
                xp          = 0,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end


    if trainMethod == "Memory-storage bots" then
        local methods =
        {
            {
                name     = "Memory-storage bot (Aagi)",
                level    = 70,
                material = {250, "Lustrous memories"},
                xp       = 10000,
                urns     = false,
                mtrade   = 0,
                trade    = 0,
                single   = 0,
                members     = true
            }, {
                name     = "Memory-storage bot (Seren)",
                level    = 80,
                material = {250, "Brilliant memories"},
                xp       = 20000,
                urns     = false,
                mtrade   = 0,
                trade    = 0,
                single   = 0,
                members     = true
            }, {
                name     = "Memory-storage bot (Juna)",
                level    = 85,
                material = {250, "Radiant memories"},
                xp       = 30000,
                urns     = false,
                mtrade   = 0,
                trade    = 0,
                single   = 0,
                members     = true
            }, {
                name     = "Memory-storage bot (Edicts)",
                level    = 90,
                material = {250, "Luminous memories"},
                xp       = 40000,
                urns     = false,
                mtrade   = 0,
                trade    = 0,
                single   = 0,
                members     = true
            }, {
                name     = "Memory-storage bot (Cres)",
                level    = 95,
                material = {250, "Incandescent memories"},
                xp       = 50000,
                urns     = false,
                mtrade   = 0,
                trade    = 0,
                single   = 0,
                members     = true
            }, {
                name     = "Memory-storage bot",
                level    = 70,
                material = {50, "Lustrous memories", 50, "Brilliant memories", 50, "Radiant memories", 50, "Luminous memories",
                            50, "Incandescent memories"},
                xp       = 10000,
                urns     = false,
                mtrade   = 0,
                trade    = 0,
                members     = true
            }
        }
        return methods
    end
end