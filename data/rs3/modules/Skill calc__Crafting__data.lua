--[=[
     Each training method loads its recipes from the recipe bucket with
     Module:Skill calc/recipeUtils, which also converts them into the entries
     Module:Skill calc reads. See that module's documentation for how to list recipes.

     Notations for entries written by hand in this Module:
        * name:     Name of product
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * level:    Level required to complete
        * xp:       Experience gained
        * members:  Indicates whether the object can be made by members only
        * product_priced: Indicates whether the product can be found in the GE
        * output_count: Number of products made at a time, if more than one
        * materials: Materials required { ["Item name"] = { count = #, priced = true }, ...}
            - priced indicates whether the material can be found in the GE
--]=]
local skillData = {}

local recipe_utils = require("Module:Skill calc/recipeUtils")

--------------------------------------------------------------------------------
-- Training methods
--------------------------------------------------------------------------------

--[=[ armour_names
-- Builds the recipe ids for <material> <slot> armours (e.g. <Green dragonhide> <vambraces>)
-- Inputs:
--      materials   sequence of material names, e.g. "Green dragonhide"
--      items       sequence of item names, e.g. "body"
-- Returns:
--      sequence of recipe ids, one for every material and item combination, to pass to
--      single_recipes
--]=]
local function armour_names(materials, items)
    local recipe_ids = {}
    for _, material in ipairs(materials) do
        for _, item in ipairs(items) do
            table.insert(recipe_ids, material .. " " .. item)
        end
    end
    return recipe_ids
end

local function armour_methods()
    local dragonhide = armour_names(
        { "Green dragonhide", "Blue dragonhide", "Red dragonhide", "Black dragonhide", "Royal dragonhide", "Undead dragonhide" },
        { "body", "boots", "chaps", "coif", "vambraces" }
    )
    local dragonhide_shields = armour_names(
        { "Green dragonhide", "Blue dragonhide", "Red dragonhide", "Black dragonhide" },
        { "shield" }
    )
    local spiky = armour_names(
        { "Green", "Blue", "Red", "Black", "Royal" },
        { "spiky vambraces" }
    )
    local leather = armour_names(
        { "Leather", "Hard leather" },
        { "body", "boots", "chaps", "cowl", "gloves", "shield" }
    )
    local studded = armour_names(
        { "Studded leather" },
        { "boots", "coif", "gloves", "shield" }
    )
    local carapace = armour_names(
        { "Carapace" },
        { "boots", "gloves", "helm", "legs", "shield", "torso" }
    )
    local snakeskin = armour_names(
        { "Snakeskin" },
        { "bandana", "body", "boots", "chaps", "vambraces" }
    )
    local magic_armour_1 = armour_names(
        { "Wizard", "Black wizard" },
        { "boots", "gloves", "hat", "robe skirt", "robe top", "shield" }
    )
    local magic_armour_2 = armour_names(
        { "Batwing" },
        { "book", "boots", "gloves", "hood", "legs", "shield", "torso", "wand" }
    )
    local magic_armour_3 = armour_names(
        { "Imphide", "Mystic", "Spider silk" },
        { "boots", "gloves", "robe bottom", "robe top", "shield" }
    )
    local fungal = armour_names(
        { "Fungal", "Grifolic", "Ganodermic" },
        { "leggings", "poncho", "visor" }
    )
    local sirenic = armour_names(
        { "Sirenic" },
        { "chaps", "hauberk", "mask" }
    )
    local other = {
        "Fremennik round shield",
        "Imp horn wand",
        "Imphide book",
        "Imphide hood",
        "Leather vambraces",
        "Mystic hat",
        "Mystic orb",
        "Mystic wand",
        "Spider orb",
        "Spider silk hood",
        "Spider wand",
        "Spiky vambraces",
        "Studded body",
        "Studded chaps",
        "Wizard book",
        "Wizard wand",
        "Yakhide armour (legs)",
        "Yakhide armour (top)",
    }

    local recipe_ids = recipe_utils.concat_sequence(
        dragonhide,
        dragonhide_shields,
        spiky,
        leather,
        studded,
        carapace,
        snakeskin,
        magic_armour_2,
        magic_armour_3,
        magic_armour_1,
        fungal,
        sirenic,
        other
    )
    return recipe_utils.single_recipes("Crafting", recipe_ids)
end

local function battlestaves_methods()
    return recipe_utils.recipe_chains("Crafting", recipe_utils.recipe_chains_using("Crafting", {
        "Battlestaff",
    }))
end

local function cutting_gems_methods()
    return recipe_utils.recipe_chains("Crafting", recipe_utils.recipe_chains_using("Crafting", {
        "Uncut diamond",
        "Uncut dragonstone",
        "Uncut emerald",
        "Uncut hydrix",
        "Uncut jade",
        "Uncut lapis lazuli",
        "Uncut moonstone",
        "Uncut onyx",
        "Uncut opal",
        "Uncut red topaz",
        "Uncut ruby",
        "Uncut sapphire",
    }))
end

local function jewellery_methods()
    --[=[ gem_jewellery
    -- Builds the chains for standard jewellery
    -- Inputs:
    --      gems        map from the gem's name to the cut gem's page,
    --      items       sequence of item kinds, e.g. "ring", making "<gem> ring"
    -- Returns:
    --      sequence of chains to pass to recipe_chains. An "amulet" is strung from its
    --      "amulet (unstrung)" form
    --]=]
    local function standard_jewellery(gems, items)
        local chains = {}
        for gem_name, gem in pairs(gems) do
            for _, jewellery_type in ipairs(items) do
                local full_jewellery_name = gem_name .. " " .. jewellery_type
                local recipe_chain = { full_jewellery_name }
                -- For strung amulet, add unstrung amulet to the recipe chain
                if jewellery_type == "amulet" then
                    table.insert(recipe_chain, full_jewellery_name .. " (unstrung)")
                end
                table.insert(chains, { name = full_jewellery_name, recipes = recipe_chain })
                -- Add a version that assumes an uncut gem
                local title = full_jewellery_name .. " (from uncut)"
                if string.sub(full_jewellery_name, -1) == ")" then
                    title = string.sub(full_jewellery_name, 1, -2) .. ", from uncut)"
                end
                table.insert(chains, { name = title, recipes = recipe_utils.concat_sequence(recipe_chain, { gem }) })
            end
        end
        return chains
    end
    local gem_chains = standard_jewellery({
        Opal = "Opal",
        Jade = "Jade",
        Topaz = "Red topaz",
        Sapphire = "Sapphire",
        Emerald = "Emerald",
        Ruby = "Ruby",
        Diamond = "Diamond",
        Dragonstone = "Dragonstone",
        Moonstone = "Moonstone",
        Onyx = "Onyx",
        Hydrix = "Hydrix",
    }, { "ring", "necklace", "bracelet", "amulet (unstrung)", "amulet" })
    local gem_jewellery = recipe_utils.recipe_chains("Crafting", gem_chains)
    local single_recipe_jewellery = recipe_utils.single_recipes("Crafting", {
        "Alchemical onyx necklace",
        "Alchemical onyx ring",
        "Conductor",
        "Gold amulet (unstrung)",
        "Gold bracelet",
        "Gold necklace",
        "Gold ring",
        "Lapis lazuli brooch",
        "Lapis lazuli ring",
        "Platinum anklet",
        "Platinum bracelet",
        "Platinum necklace",
        "Platinum ring",
        "Ring of slaying",
        "Shark's tooth necklace",
        "Silver bolts (unf)",
        "Silver sickle",
        "Tiara",
        "Unstrung emblem",
        "Unstrung symbol",
    })
    local multi_recipe = recipe_utils.recipe_chains("Crafting", {
        { name = "Gold amulet", recipes = { "Gold amulet", "Gold amulet (unstrung)" } },
        { name = "Lapis lazuli brooch (from uncut)", recipes = { "Lapis lazuli brooch", "Lapis lazuli gem" } },
        { name = "Lapis lazuli ring (from uncut)", recipes = { "Lapis lazuli ring", "Lapis lazuli gem" } },
        { name = "Platinum amulet", recipes = { "Platinum amulet", "Platinum amulet (unstrung)" } },
        { name = "Unblessed symbol", recipes = { "Unblessed symbol", "Unstrung symbol" } },
        { name = "Unpowered symbol", recipes = { "Unpowered symbol", "Unstrung emblem" } },
    })

    return recipe_utils.concat_sequence(gem_jewellery, single_recipe_jewellery, multi_recipe)
end

local function pottery_methods()
    --[=[ urn_chains
    -- Builds the chains for every urn in the infobox_urn bucket, from page names of the form
    -- "<urn> (unfired)", "<urn> (no rune)" and, for exquisite urns, "<urn> (no gem)".
    -- Returns:
    --      sequence of chains to pass to recipe_chains: each urn made from clay up to its
    --      (no rune) form, and each exquisite urn also up to its (no gem) form
    --]=]
    local function urn_chains()
        local urns = bucket("infobox_urn")
            .select("page_name", "is_exquisite")
            .limit(5000)
            .run()
        local chains = {}
        for _, urn in ipairs(urns) do
            local unfired = urn.page_name .. " (unfired)"
            local no_rune = urn.page_name .. " (no rune)"
            if urn.is_exquisite then
                local no_gem = urn.page_name .. " (no gem)"
                table.insert(chains, { name = no_gem, recipes = { no_gem, unfired } })
                table.insert(chains, { name = no_rune, recipes = { no_rune, no_gem, unfired } })
            else
                table.insert(chains, { name = no_rune, recipes = { no_rune, unfired } })
            end
        end
        return chains
    end
    local urns = recipe_utils.recipe_chains("Crafting", urn_chains())
    local other_pottery = recipe_utils.recipe_chains("Crafting", {
        { name = "Bowl", recipes = { "Bowl", "Bowl (unfired)" } },
        { name = "Empty pot", recipes = { "Empty pot", "Pot (unfired)" } },
        { name = "Pie dish", recipes = { "Pie dish", "Pie dish (unfired)" } },
        { name = "Plant pot (empty)", recipes = { "Plant pot (empty)", "Unfired plant pot" } },
        { name = "Pot lid", recipes = { "Pot lid", "Unfired pot lid" } },
    })

    return recipe_utils.concat_sequence(urns, other_pottery)
end

local function miscellaneous_methods()
    local recipes = recipe_utils.single_recipes("Crafting", {
        "Ball of black wool",
        "Ball of wool",
        "Basket",
        "Beer glass",
        "Blood'n'tar snelm (pointed)",
        "Blood'n'tar snelm (round)",
        "Bomb vial",
        "Bowstring",
        "Broken bark snelm (round)",
        "Bruise blue snelm (pointed)",
        "Bruise blue snelm (round)",
        "Candle lantern (empty)",
        "Clockwork cat",
        "Clockwork suit",
        "Clockwork",
        "Crab claw",
        "Crab helmet",
        "Crossbow string",
        "Crossbow string#Crossbow string_2",
        "Crossbow string#Crossbow string_3",
        "Crossbow string#Crossbow string_4",
        "Crossbow string#Crossbow string_5",
        "Crystal flask",
        "Death Lotus chaps",
        "Death Lotus chestplate",
        "Death Lotus hood",
        "Empty light orb",
        "Empty sack",
        "Feather headdress (blue)",
        "Feather headdress (orange)",
        "Feather headdress (red)",
        "Feather headdress (stripy)",
        "Feather headdress (yellow)",
        "Fishbowl",
        "Lantern lens",
        "Leviathan ring",
        "Light orb",
        "Magic string",
        "Molten glass",
        "Myre snelm (pointed)",
        "Myre snelm (round)",
        "Ochre snelm (pointed)",
        "Ochre snelm (round)",
        "Oil lamp (empty)",
        "Oil lantern (empty)",
        "Potion flask",
        "Reefwalker's cape",
        "Rope",
        "Sextant",
        "Shiny tortle shell bowl",
        "Strip of black cloth",
        "Strip of cloth",
        "Strung rabbit foot",
        "Superior Death Lotus chaps",
        "Superior Death Lotus chestplate",
        "Superior Death Lotus hood",
        "Superior leviathan ring",
        "Superior reefwalker's cape",
        "Tortle shell bowl",
        "Toy doll",
        "Toy horsey (black)",
        "Toy horsey (brown)",
        "Toy horsey (grey)",
        "Toy horsey (white)",
        "Toy mouse",
        "Toy soldier",
        "Unpowered orb",
        "Vial",
        "Watch",
        "Wooden cat#Wooden cat_2",
    })
    local chained_recipes = recipe_utils.recipe_chains("Crafting", {
        { name = "Light orb (Scratch)", recipes = { "Light orb", "Empty light orb" } },
    })
    local hardcoded = {
        {
            name = "Empty seaweed net",
            title = "Seaweed net",
            level = 52,
            xp = 83,
            members = true,
            product_priced = true,
            materials = {
                ["Flax"] = { count = 5, priced = true },
                ["Bronze wire"] = { count = 1, priced = true },
            },
        },
        {
            name = "Harmonic dust",
            level = 75,
            xp = 80,
            members = true,
            product_priced = false,
            materials = {},
        },
    }

    return recipe_utils.concat_sequence(recipes, chained_recipes, hardcoded)
end

--[=[ upgradeable_armour
-- Build recipe IDs for apex/starbloom armour.
--]=]
local function upgradeable_armour(set, pieces)
    local recipe_ids = {}
    for _, piece in ipairs(pieces) do
        local base = set .. " " .. piece
        table.insert(recipe_ids, base)
        for tier = 1, 5 do
            table.insert(recipe_ids, base .. " + " .. tier)
        end
    end
    return recipe_ids
end

local function starbloom_armour_methods()
    local recipe_ids = upgradeable_armour("Starbloom", { "boots", "gloves", "hat", "robe bottom", "robe top" })
    table.insert(recipe_ids, "Starbloom robes (adorned)")
    return recipe_utils.single_recipes("Crafting", recipe_ids)
end

local function apex_hide_armour_methods()
    local recipe_ids = upgradeable_armour("Apex hide", { "body", "boots", "chaps", "cowl", "vambraces" })
    table.insert(recipe_ids, "Apex hide armour (adorned)")
    return recipe_utils.single_recipes("Crafting", recipe_ids)
end

local function dungeoneering_armour_methods()
    return recipe_utils.recipe_chains("Crafting", recipe_utils.recipe_chains_using("Crafting", {
        "Archaemastyx hide",
        "Dromomastyx hide",
        "Gallimastyx hide",
        "Megamastyx hide",
        "Paramastyx hide",
        "Protomastyx hide",
        "Spinomastyx hide",
        "Stegomastyx hide",
        "Submastyx hide",
        "Tyrannomastyx hide",
    }))
end

return function(trainMethod)
    local methods
    if trainMethod == "Armour" then
        methods = armour_methods()
    elseif trainMethod == "Battlestaves" then
        methods = battlestaves_methods()
    elseif trainMethod == "Cutting gems" then
        methods = cutting_gems_methods()
    elseif trainMethod == "Jewellery" then
        methods = jewellery_methods()
    elseif trainMethod == "Pottery" then
        methods = pottery_methods()
    elseif trainMethod == "Miscellaneous" then
        methods = miscellaneous_methods()
    elseif trainMethod == "Starbloom Armour" then
        methods = starbloom_armour_methods()
    elseif trainMethod == "Apex Hide Armour" then
        methods = apex_hide_armour_methods()
    elseif trainMethod == "Dungeoneering Armour" then
        methods = dungeoneering_armour_methods()
    end
    return recipe_utils.format_for_calculator(methods)
end