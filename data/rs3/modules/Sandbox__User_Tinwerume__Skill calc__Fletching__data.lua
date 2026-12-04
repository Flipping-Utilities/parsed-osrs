--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * ticks:    Number of game ticks to create
        * multiplier: How many are created at a time
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * mtrade:   Indicates whether the materials needed can be found in the GE
        * trade:    Indicates whether the product can be found in the GE
        * currency: Indicates an alternative currency being used
        * value:    Specifies the products value in alternative currency
        * members:  Indicates wheather the object can be made by members only
--]=]
local skillData = {}
local recipe_utils = require("Module:Sandbox/User:Tinwerume/Skill calc/recipe_utils")

--------------------------------------------------------------------------------
-- Materials
--------------------------------------------------------------------------------

local arrowhead_materials = {
    "Bronze", "Iron", "Steel", "Mithril", "Adamant", "Rune", "Broad",
    "Orikalkum", "Dragon", "Necronium", "Bane", "Elder rune", "Dark",
}
local nail_materials = { "Bronze", "Iron", "Steel", "Black", "Mithril", "Adamant", "Rune" }
local bolt_materials = {
    "Bronze", "Iron", "Steel", "Blurite", "Mithril", "Silver", "Adamant",
    "Rune", "Orikalkum", "Necronium", "Bane", "Elder rune", "Primal",
}
local dart_materials = { "Bronze", "Iron", "Steel", "Mithril", "Adamant", "Rune", "Dragon" }
local bow_materials = { "Oak", "Willow", "Maple", "Acadia", "Yew", "Magic", "Elder", "Eternal magic" }
local tipped_bolts = {
    { gem = "Opal", metal = "Bronze" },
    { gem = "Jade", metal = "Blurite" },
    { gem = "Pearl", metal = "Iron" },
    { gem = "Topaz", metal = "Steel" },
    { gem = "Sapphire", metal = "Mithril" },
    { gem = "Emerald", metal = "Mithril" },
    { gem = "Ruby", metal = "Adamant" },
    { gem = "Diamond", metal = "Adamant" },
    { gem = "Onyx", metal = "Rune" },
}
local bakriminel_gems = {
    { gem = "Opal", tips = "Opal" },
    { gem = "Sapphire", tips = "Sapphire" },
    { gem = "Jade", tips = "Jade" },
    { gem = "Pearl", tips = "Pearl" },
    { gem = "Emerald", tips = "Emerald" },
    { gem = "Red topaz", tips = "Topaz" },
    { gem = "Ruby", tips = "Ruby" },
    { gem = "Diamond", tips = "Diamond" },
    { gem = "Dragonstone", tips = "Dragonstone" },
    { gem = "Onyx", tips = "Onyx" },
    { gem = "Hydrix", tips = "Hydrix" },
}
local crossbow_stocks = {
    { metal = "Bronze", stock = "Wooden" },
    { metal = "Iron", stock = "Oak" },
    { metal = "Steel", stock = "Willow" },
    { metal = "Blurite", stock = "Oak" },
    { metal = "Mithril", stock = "Teak" },
    { metal = "Adamant", stock = "Maple" },
    { metal = "Rune", stock = "Acadia" },
    { metal = "Orikalkum", stock = "Mahogany" },
    { metal = "Dragon", stock = "Mahogany" },
    { metal = "Necronium", stock = "Yew" },
    { metal = "Bane", stock = "Magic" },
    { metal = "Elder", stock = "Elder" },
    { metal = "Primal", stock = "Eternal magic" },
}
local dungeoneering_woods = {
    "Tangle gum",
    "Seeping elm",
    "Blood spindle",
    "Utuku",
    "Spinebeam",
    "Bovistrangler",
    "Thigat",
    "Corpsethorn",
    "Entgallow",
    "Grave creeper",
}
local dungeoneering_metals = {
    "Novite",
    "Bathus",
    "Marmaros",
    "Kratonite",
    "Fractite",
    "Zephyrium",
    "Argonite",
    "Katagon",
    "Gorgonite",
    "Promethium",
}

--------------------------------------------------------------------------------
-- Training methods
--------------------------------------------------------------------------------

local function arrows_methods()
    local recipe_ids = {
        "Ogre arrow",
        "Fragment arrows",
        "Stalker arrow",
        "Black stone arrows",
        "Deathspore arrows",
        "Splintering arrows",
        "Dinarrow",
        "Bik arrow",
        "Ful arrow",
        "Jas dragonbane arrow",
        "Wen arrow",
        "Primal arrow",
    }
    for _, metal in ipairs(arrowhead_materials) do
        table.insert(recipe_ids, metal .. " arrow")
    end
    for _, metal in ipairs(nail_materials) do
        table.insert(recipe_ids, metal .. " brutal")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

local function arrows_scratch_methods()
    local chains = {
        { name = "Ogre arrow", recipes = { "Ogre arrow", "Flighted ogre arrow", "Wolf bone arrowheads" } },
        { name = "Fragment arrows", recipes = { "Fragment arrows", "Bronze arrow" } },
        { name = "Stalker arrow", recipes = { "Stalker arrow", "Dark arrow", "Headless shaft" } },
        { name = "Black stone arrows", recipes = { "Black stone arrows", "Elder headless shaft" } },
        { name = "Deathspore arrows", recipes = { "Deathspore arrows", "Elder headless shaft" } },
        { name = "Splintering arrows", recipes = { "Splintering arrows", "Elder headless shaft" } },
        { name = "Dinarrow", recipes = { "Dinarrow", "Headless dinarrow" } },
        { name = "Bik arrow", recipes = { "Bik arrow", "Dinarrow", "Headless dinarrow" } },
        { name = "Ful arrow", recipes = { "Ful arrow", "Dinarrow", "Headless dinarrow" } },
        { name = "Jas dragonbane arrow", recipes = { "Jas dragonbane arrow", "Dinarrow", "Headless dinarrow" } },
        { name = "Wen arrow", recipes = { "Wen arrow", "Dinarrow", "Headless dinarrow" } },
        { name = "Primal arrow", recipes = { "Primal arrow", "Eternal magic headless shaft" } },
    }
    for _, metal in ipairs(arrowhead_materials) do
        local arrow = metal .. " arrow"
        table.insert(chains, { name = arrow, recipes = { arrow, "Headless shaft" } })
    end
    for _, metal in ipairs(nail_materials) do
        local brutal = metal .. " brutal"
        table.insert(chains, { name = brutal, recipes = { brutal, "Flighted ogre arrow" } })
    end
    return recipe_utils.recipe_chains("Fletching", chains)
end

local function bolts_methods()
    local recipe_ids = {
        "Kebbit bolts",
        "Long kebbit bolts",
        "Broad-tipped bolts",
        "Ascension bolts",
        "Barbed bolts",
        "Fragment bolts",
        "Dragon bolts",
        "Ascendri bolts",
        "Bakriminel bolts",
    }
    for _, metal in ipairs(bolt_materials) do
        table.insert(recipe_ids, metal .. " bolts")
    end
    for _, bolt in ipairs(tipped_bolts) do
        table.insert(recipe_ids, bolt.gem .. " bolts")
    end
    for _, bolt in ipairs(bakriminel_gems) do
        table.insert(recipe_ids, bolt.gem .. " bakriminel bolts")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

local function bolts_scratch_methods()
    local chains = {
        { name = "Kebbit bolts", recipes = { "Kebbit bolts" } },
        { name = "Long kebbit bolts", recipes = { "Long kebbit bolts" } },
        { name = "Broad-tipped bolts", recipes = { "Broad-tipped bolts" } },
        { name = "Ascension bolts", recipes = { "Ascension bolts" } },
        { name = "Barbed bolts", recipes = { "Barbed bolts", "Bronze bolts" } },
        { name = "Fragment bolts", recipes = { "Fragment bolts", "Bronze bolts" } },
        { name = "Dragon bolts", recipes = { "Dragon bolts", "Rune bolts", "Dragonstone bolt tips" } },
        { name = "Ascendri bolts", recipes = { "Ascendri bolts", "Ascension bolts", "Hydrix bolt tips" } },
        { name = "Bakriminel bolts", recipes = { "Bakriminel bolts", "Bakriminel bolt shafts" } },
    }
    for _, metal in ipairs(bolt_materials) do
        local bolts = metal .. " bolts"
        table.insert(chains, { name = bolts, recipes = { bolts } })
    end
    for _, bolt in ipairs(tipped_bolts) do
        local bolts = bolt.gem .. " bolts"
        table.insert(chains, { name = bolts, recipes = { bolts, bolt.metal .. " bolts", bolt.gem .. " bolt tips" } })
    end
    for _, bolt in ipairs(bakriminel_gems) do
        local bolts = bolt.gem .. " bakriminel bolts"
        local recipes = { bolts, "Bakriminel bolts", "Bakriminel bolt shafts", bolt.tips .. " bolt tips" }
        table.insert(chains, { name = bolts, recipes = recipes })
    end
    return recipe_utils.recipe_chains("Fletching", chains)
end

local function bows_unstrung_methods()
    local recipe_ids = {
        "Shortbow (unstrung)",
        "Longbow (unstrung)",
        "Unstrung ogre composite bow",
        "Primal crossbow (unstrung)",
    }
    for _, wood in ipairs(bow_materials) do
        table.insert(recipe_ids, wood .. " shortbow (unstrung)")
        table.insert(recipe_ids, wood .. " longbow (unstrung)")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

local function bows_stringing_methods()
    local recipe_ids = { "Shortbow", "Longbow", "Ogre composite bow" }
    for _, wood in ipairs(bow_materials) do
        table.insert(recipe_ids, wood .. " shortbow")
        table.insert(recipe_ids, wood .. " longbow")
    end
    for _, crossbow in ipairs(crossbow_stocks) do
        table.insert(recipe_ids, crossbow.metal .. " crossbow")
        table.insert(recipe_ids, "Off-hand " .. string.lower(crossbow.metal) .. " crossbow")
        table.insert(recipe_ids, crossbow.metal .. " 2h crossbow")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

local function bows_scratch_methods()
    local chains = {
        { name = "Shortbow", recipes = { "Shortbow", "Shortbow (unstrung)" } },
        { name = "Longbow", recipes = { "Longbow", "Longbow (unstrung)" } },
        { name = "Ogre composite bow", recipes = { "Ogre composite bow", "Unstrung ogre composite bow" } },
    }
    for _, wood in ipairs(bow_materials) do
        local shortbow = wood .. " shortbow"
        local longbow = wood .. " longbow"
        table.insert(chains, { name = shortbow, recipes = { shortbow, shortbow .. " (unstrung)" } })
        table.insert(chains, { name = longbow, recipes = { longbow, longbow .. " (unstrung)" } })
    end
    for _, crossbow in ipairs(crossbow_stocks) do
        local unstrung = crossbow.metal .. " crossbow (unstrung)"
        local stock = crossbow.stock .. " stock"
        local main_hand = crossbow.metal .. " crossbow"
        local off_hand = "Off-hand " .. string.lower(crossbow.metal) .. " crossbow"
        local two_handed = crossbow.metal .. " 2h crossbow"
        table.insert(chains, { name = main_hand, recipes = { main_hand, unstrung, stock } })
        table.insert(chains, { name = off_hand, recipes = { off_hand, unstrung, stock } })
        table.insert(chains, { name = two_handed, recipes = { two_handed, unstrung, stock } })
    end
    local upgradeable = {
        { "Eternal magic shortbow", "Eternal magic shortbow (unstrung)" },
        { "Primal crossbow", "Primal crossbow (unstrung)", "Eternal magic stock" },
        { "Off-hand primal crossbow", "Primal crossbow (unstrung)", "Eternal magic stock" },
    }
    for _, recipes in ipairs(upgradeable) do
        local base = recipes[1]
        for mark = 1, 5 do
            recipes = recipe_utils.concat({ base .. " Mk. " .. mark }, recipes)
            table.insert(chains, { name = recipes[1], recipes = recipes })
        end
    end
    return recipe_utils.recipe_chains("Fletching", chains)
end

local function bows_martial_methods()
    return recipe_utils.single_recipes("Fletching", {
        "Eternal magic shortbow (martial)#Eternal magic shortbow (martial)_1",
        "Eternal magic shortbow (martial)#Eternal magic shortbow (martial)_2",
        "Eternal magic shortbow (martial)#Eternal magic shortbow (martial)_3",
        "Primal crossbow (martial)#Primal crossbow (martial)_1",
        "Primal crossbow (martial)#Primal crossbow (martial)_2",
        "Primal crossbow (martial)#Primal crossbow (martial)_3",
        "Off-hand primal crossbow (martial)#Off-hand primal crossbow (martial)_1",
        "Off-hand primal crossbow (martial)#Off-hand primal crossbow (martial)_2",
        "Off-hand primal crossbow (martial)#Off-hand primal crossbow (martial)_3",
    })
end

local function darts_methods()
    local recipe_ids = {}
    for _, metal in ipairs(dart_materials) do
        table.insert(recipe_ids, metal .. " dart")
        table.insert(recipe_ids, "Off-hand " .. string.lower(metal) .. " dart")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

-- This method should be deleted: the only step below a dart is smithing the dart tips, and
-- steps from other skills do not belong in this calculator. Without it, it is the same as Darts.
local function darts_scratch_methods()
    return {
        {
            name        = "Bronze dart",
            level       = 1,
            xp          = 18,
            multiplier  = 10,
            material    = {.2, "Bronze bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Off-hand bronze dart",
            level       = 1,
            xp          = 18,
            multiplier  = 10,
            material    = {.2, "Bronze bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Iron dart",
            level       = 22,
            xp          = 38,
            multiplier  = 10,
            material    = {.2, "Iron bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Off-hand iron dart",
            level       = 22,
            xp          = 38,
            multiplier  = 10,
            material    = {.2, "Iron bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Steel dart",
            level       = 37,
            xp          = 75,
            multiplier  = 10,
            material    = {.2, "Steel bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Off-hand steel dart",
            level       = 37,
            xp          = 75,
            multiplier  = 10,
            material    = {.2, "Steel bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Mithril dart",
            level       = 52,
            xp          = 112,
            multiplier  = 10,
            material    = {.2, "Mithril bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Off-hand mithril dart",
            level       = 52,
            xp          = 112,
            multiplier  = 10,
            material    = {.2, "Mithril bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Adamant dart",
            level       = 67,
            xp          = 150,
            multiplier  = 10,
            material    = {.2, "Adamant bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Off-hand adamant dart",
            level       = 67,
            xp          = 150,
            multiplier  = 10,
            material    = {.2, "Adamant bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Rune dart",
            level       = 81,
            xp          = 188,
            multiplier  = 10,
            material    = {.2, "Rune bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Off-hand rune dart",
            level       = 81,
            xp          = 188,
            multiplier  = 10,
            material    = {.2, "Rune bar", 10, "Feather"},
            mcount      = 2,
            members     = false,
        }, {
            name        = "Dragon dart",
            level       = 95,
            xp          = 250,
            multiplier  = 10,
            material    = {1, "Dragon dart tip", 10, "Feather"},
            mcount      = 2,
            members     = true,
        }, {
            name        = "Off-hand dragon dart",
            level       = 95,
            xp          = 250,
            multiplier  = 10,
            material    = {1, "Dragon dart tip", 10, "Feather"},
            mcount      = 2,
            members     = true,
        },
    }
end

local function unfinished_projectiles_methods()
    local recipes = recipe_utils.single_recipes("Fletching", {
        "Headless shaft",
        "Ogre arrow shaft",
        "Flighted ogre arrow",
        "Opal bolt tips",
        "Jade bolt tips",
        "Topaz bolt tips",
        "Sapphire bolt tips",
        "Emerald bolt tips",
        "Ruby bolt tips",
        "Diamond bolt tips",
        "Dragonstone bolt tips",
        "Onyx bolt tips",
        "Hydrix bolt tips",
        "Elder shaft",
        "Elder headless shaft",
        "Headless dinarrow",
        "Eternal magic shaft",
        "Eternal magic headless shaft",
    })
    local by_material = recipe_utils.recipe_chains("Fletching", {
        { name = "Shaft (logs)", recipes = { "Shaft#Shaft_1" } },
        { name = "Shaft (oak logs)", recipes = { "Shaft#Shaft_2" } },
        { name = "Shaft (willow logs)", recipes = { "Shaft#Shaft_3" } },
        { name = "Shaft (teak logs)", recipes = { "Shaft#Shaft_4" } },
        { name = "Shaft (maple logs)", recipes = { "Shaft#Shaft_5" } },
        { name = "Shaft (acadia logs)", recipes = { "Shaft#Shaft_6" } },
        { name = "Shaft (mahogany logs)", recipes = { "Shaft#Shaft_7" } },
        { name = "Shaft (yew logs)", recipes = { "Shaft#Shaft_8" } },
        { name = "Shaft (magic logs)", recipes = { "Shaft#Shaft_9" } },
        { name = "Shaft (elder logs)", recipes = { "Shaft#Shaft_10" } },
        { name = "Pearl bolt tips (oyster pearl)", recipes = { "Pearl bolt tips#Pearl bolt tips_1" } },
        { name = "Pearl bolt tips (oyster pearls)", recipes = { "Pearl bolt tips#Pearl bolt tips_2" } },
    })
    local hardcoded = {
        {
            name = "Headless shaft",
            title = "Headless shaft (grenwall spikes)",
            level = 1,
            xp = 15,
            members = true,
            product_priced = true,
            output_count = 15,
            materials = {
                ["Grenwall spikes"] = { count = 15, priced = true },
                ["Feather"] = { count = 15, priced = true },
            },
        },
    }

    return recipe_utils.concat(recipes, by_material, hardcoded)
end

local function dungeoneering_arrows_methods()
    local chains = {}
    for _, metal in ipairs(dungeoneering_metals) do
        local arrows = metal .. " arrows"
        table.insert(chains, { name = arrows, recipes = { arrows, "Headless arrow (Dungeoneering)" } })
    end
    return recipe_utils.recipe_chains("Fletching", chains)
end

local function dungeoneering_bows_methods()
    local chains = {}
    for _, wood in ipairs(dungeoneering_woods) do
        for _, kind in ipairs({ "shortbow", "longbow" }) do
            local bow = wood .. " " .. kind
            table.insert(chains, { name = bow, recipes = { bow, bow .. " (unstrung)" } })
        end
    end
    return recipe_utils.recipe_chains("Fletching", chains)
end

local function dungeoneering_staves_methods()
    local recipe_ids = {}
    for _, wood in ipairs(dungeoneering_woods) do
        table.insert(recipe_ids, wood .. " staff")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

local function dungeoneering_traps_methods()
    local recipe_ids = {}
    for _, wood in ipairs(dungeoneering_woods) do
        table.insert(recipe_ids, wood .. " trap")
    end
    return recipe_utils.single_recipes("Fletching", recipe_ids)
end

local function miscellaneous_methods()
    local recipes = recipe_utils.single_recipes("Fletching", {
        "Mithril grapple (unf)",
        "Blisterwood staff",
        "Blisterwood polearm",
        "Blisterwood sickle",
        "Off-hand blisterwood sickle",
        "Blisterwood wand",
        "Blisterwood orb",
        "Blisterwood stake",
        "Off-hand blisterwood stake",
        "Fungal bowstring",
        "Sagaie",
        "Bolas",
    })
    local chained_recipes = recipe_utils.recipe_chains("Fletching", {
        {
            name = "Blisterwood stake-thrower crossbow",
            recipes = {
                "Blisterwood stake-thrower crossbow",
                "Blisterwood stake-thrower crossbow (unstrung)",
                "Blisterwood stock",
            },
        },
        { name = "Bundle of bamboo (bamboo)", recipes = { "Bundle of bamboo#Bundle of bamboo_1" } },
        { name = "Bundle of bamboo (golden bamboo)", recipes = { "Bundle of bamboo#Bundle of bamboo_2" } },
        { name = "Tortle trap (bamboo)", recipes = { "Tortle trap#Tortle trap_1" } },
        { name = "Tortle trap (golden bamboo)", recipes = { "Tortle trap#Tortle trap_2" } },
    })
    local hardcoded = {
        {
            name = "Fletching",
            title = "Fletching XP",
            icon = "Fletching-icon",
            level = 80,
            xp = 96,
            members = true,
            product_priced = false,
            materials = {
                ["Corrupted magic logs"] = { count = 1, priced = true },
            },
        },
    }

    return recipe_utils.concat(recipes, chained_recipes, hardcoded)
end

return function(trainMethod)
    if trainMethod == "Arrows" then
        return recipe_utils.format_for_calculator(arrows_methods())
    elseif trainMethod == "Arrows - Scratch" then
        return recipe_utils.format_for_calculator(arrows_scratch_methods())
    elseif trainMethod == "Bolts" then
        return recipe_utils.format_for_calculator(bolts_methods())
    elseif trainMethod == "Bolts - Scratch" then
        return recipe_utils.format_for_calculator(bolts_scratch_methods())
    elseif trainMethod == "Bows - Unstrung" then
        return recipe_utils.format_for_calculator(bows_unstrung_methods())
    elseif trainMethod == "Bows - Stringing" then
        return recipe_utils.format_for_calculator(bows_stringing_methods())
    elseif trainMethod == "Bows - Scratch" then
        return recipe_utils.format_for_calculator(bows_scratch_methods())
    elseif trainMethod == "Bows - Martial" then
        return recipe_utils.format_for_calculator(bows_martial_methods())
    elseif trainMethod == "Darts" then
        return recipe_utils.format_for_calculator(darts_methods())
    elseif trainMethod == "Darts - Scratch" then
        return darts_scratch_methods()
    elseif trainMethod == "Unfinished projectiles" then
        return recipe_utils.format_for_calculator(unfinished_projectiles_methods())
    elseif trainMethod == "Dungeoneering - Arrows" then
        return recipe_utils.format_for_calculator(dungeoneering_arrows_methods())
    elseif trainMethod == "Dungeoneering - Bows" then
        return recipe_utils.format_for_calculator(dungeoneering_bows_methods())
    elseif trainMethod == "Dungeoneering - Staves" then
        return recipe_utils.format_for_calculator(dungeoneering_staves_methods())
    elseif trainMethod == "Dungeoneering - Traps" then
        return recipe_utils.format_for_calculator(dungeoneering_traps_methods())
    elseif trainMethod == "Miscellaneous" then
        return recipe_utils.format_for_calculator(miscellaneous_methods())
    end
end