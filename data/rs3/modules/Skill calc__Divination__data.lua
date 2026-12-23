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

local recipe_utils = require("Module:Skill calc/recipeUtils")

local function sign_and_portent_methods()
    local recipes = recipe_utils.single_recipes("Divination", {
        "Portent of restoration I#Portent of restoration I_1",
        "Portent of restoration I#Portent of restoration I_2",
        "Portent of restoration I#Portent of restoration I_3",
        "Portent of restoration I#Portent of restoration I_4",
        "Portent of restoration I#Portent of restoration I_5",
        "Portent of restoration I#Portent of restoration I_6",
        "Attuned portent of restoration I#Attuned portent of restoration I_1",
        "Attuned portent of restoration I#Attuned portent of restoration I_2",
        "Attuned portent of restoration I#Attuned portent of restoration I_3",
        "Attuned portent of restoration I#Attuned portent of restoration I_4",
        "Attuned portent of restoration I#Attuned portent of restoration I_5",
        "Attuned portent of restoration I#Attuned portent of restoration I_6",
        "Sign of the porter I",
        "Sign of respite I",
        "Sign of respite I#Sign of respite I_2",
        "Portent of restoration II",
        "Attuned portent of restoration II",
        "Sign of respite II",
        "Sign of respite II#Sign of respite II_2",
        "Portent of restoration III",
        "Attuned portent of restoration III",
        "Sign of the porter II",
        "Portent of restoration IV",
        "Attuned portent of restoration IV",
        "Sign of respite III",
        "Sign of respite III#Sign of respite III_2",
        "Portent of restoration V",
        "Attuned portent of restoration V",
        "Sign of the porter III",
        "Portent of restoration VI",
        "Attuned portent of restoration VI",
        "Portent of restoration VII",
        "Attuned portent of restoration VII",
        "Sign of the porter IV",
        "Sign of the porter IV#Sign of the porter IV_2",
        "Sign of item protection",
        "Sign of item protection#Sign of item protection_2",
        "Portent of restoration VIII",
        "Portent of degradation I",
        "Attuned portent of restoration VIII",
        "Attuned portent of degradation I",
        "Sign of life",
        "Sign of life#Sign of life_2",
        "Sign of death",
        "Portent of restoration IX",
        "Portent of degradation II",
        "Attuned portent of restoration IX",
        "Attuned portent of degradation II",
        "Sign of the porter V",
        "Sign of the porter V#Sign of the porter V_2",
        "Portent of item protection",
        "Sign of the porter VI",
        "Sign of the porter VI#Sign of the porter VI_2",
        "Portent of restoration X",
        "Portent of degradation III",
        "Attuned portent of restoration X",
        "Attuned portent of degradation III",
        "Portent of life",
        "Sign of the porter VII",
        "Sign of the porter VII#Sign of the porter VII_2",
        "Portent of death",
    })
    return recipe_utils.format_for_calculator(recipes)
end

local function transmutation_methods()
    local recipes = recipe_utils.single_recipes("Divination", {
        "Broken memento",
        "Oak logs",
        "Iron ore#Iron ore_1",
        "Iron ore#Iron ore_2",
        "Raw trout#Raw trout_1",
        "Raw trout#Raw trout_2",
        "Raw trout#Raw trout_3",
        "Raw trout#Raw trout_4",
        "Fragile memento",
        "Silver ore",
        "Coal",
        "Uncut emerald",
        "Willow logs",
        "Uncut ruby",
        "Raw tuna",
        "Mithril ore",
        "Gold ore",
        "Uncut diamond",
        "Luminite",
        "Raw bass",
        "Adamantite ore",
        "Maple logs",
        "Runite ore#Runite ore_1",
        "Runite ore#Runite ore_2",
        "Uncut dragonstone",
        "Spirit memento",
        "Orichalcite ore",
        "Green charm#Green charm_2",
        "Drakolith",
        "Raw monkfish",
        "Necrite ore",
        "Yew logs",
        "Crimson charm#Crimson charm_2",
        "Raw shark",
        "Phasmatite",
        "Aviansie talons#Aviansie talons_1",
        "Aviansie talons#Aviansie talons_2",
        "Aviansie talons#Aviansie talons_3",
        "Demon horn#Demon horn_1",
        "Demon horn#Demon horn_2",
        "Demon horn#Demon horn_3",
        "Icyene feather#Icyene feather_1",
        "Icyene feather#Icyene feather_2",
        "Icyene feather#Icyene feather_3",
        "Vampyre fangs#Vampyre fangs_1",
        "Vampyre fangs#Vampyre fangs_2",
        "Vampyre fangs#Vampyre fangs_3",
        "Raw sea turtle",
        "Blue charm#Blue charm_2",
        "Banite ore#Banite ore_1",
        "Banite ore#Banite ore_2",
        "Raw cavefish",
        "Robust memento",
        "Uncut moonstone",
        "Magic logs#Magic logs_2",
        "Raw manta ray",
        "Dark animica",
        "Powerful memento",
        "Light animica",
        "Uncut onyx",
        "Raw rocktail",
    })
    return recipe_utils.format_for_calculator(recipes)
end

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

    if trainMethod == "Signs and Portents" then
        return sign_and_portent_methods()
    end

    if trainMethod == "Transmutation" then
        return transmutation_methods()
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