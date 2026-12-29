--[=[
     Notations found in this Module:
        * name:     Name of target
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * Product:  Main reward from capturing target
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * trade:    Indicates whether the product can be found in the GE
        * currency: Indicates an alternative currency being used
        * value:    Specifies the product's value in alternative currency
        * members:  Indicates whether an item is members-only content
--]=]

local recipe_utils = require("Module:Skill calc/recipeUtils")
local prices = mw.loadJsonData("Module:GEPrices/data.json")

local bones = {
    "Bones",
    "Wolf bones",
    "Monkey bones",
    "Bat bones",
    "Big bones",
    "Baby dragon bones",
    "Wyvern bones",
    "Dragon bones",
    "Dagannoth bones",
    "Airut bones",
    "Ourg bones (General Graardor)",
    "Hardened dragon bones",
    "Dragonkin bones",
    "Dinosaur bones",
    "Frost dragon bones",
    "Reinforced dragon bones",
}

local ashes = {
    "Impious ashes",
    "Accursed ashes",
    "Infernal ashes",
    "Tortured ashes",
    "Searing ashes",
}

local function with_version(items, version)
    local recipe_ids = {}
    for _, item in ipairs(items) do
        table.insert(recipe_ids, item .. "#" .. version)
    end
    return recipe_ids
end

local function offering_recipes(recipe_ids)
    local recipes = recipe_utils.single_recipes("Prayer", recipe_ids)
    local names = {}
    for _, recipe in ipairs(recipes) do
        table.insert(names, recipe.name)
    end
    local members = recipe_utils.check_membership(names)
    for _, recipe in ipairs(recipes) do
        recipe.members = members[recipe.name] or false
        for name, material in pairs(recipe.materials) do
            material.priced = prices[name] ~= nil
        end
    end
    return recipe_utils.format_for_calculator(recipes)
end

local function bones_and_ashes()
    return recipe_utils.concat_sequence(
        offering_recipes(with_version(bones, "Burying")),
        offering_recipes(with_version(ashes, "Scattering")),
        {
            {
                name         = "Colossal bone",
                xp           = 400,
                currency     = "Coins",
                value        = 0,
                trade        = 0
            }, {
                name         = "Cleansing crystal",
                xp           = 9800,
                currency     = "Coins",
                value        = 110000,
                trade        = 0,
                members      = true
            }
        }
    )
end

local function urns()
    return {
        {
            name         = "Impious urn",
            xp           = 120,
            material     = {1, "Impious urn (no rune)", 1, "Air rune"},
            mcount       = 2,
            trade        = 0
        }, {
            name        = "Impious urn",
            title		= "Impious urn (Urn Enhancer)",
            xp          = 150,
            material    = {1, "Impious urn (no rune)", 1, "Air rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            members     = true
        }, {
            name         = "Accursed urn",
            xp           = 375,
            material     = {1, "Accursed urn (no rune)", 1, "Air rune"},
            mcount       = 2,
            trade        = 0
        }, {
            name        = "Accursed urn",
            title		= "Accursed urn (Urn Enhancer)",
            xp          = 468.75,
            material    = {1, "Accursed urn (no rune)", 1, "Air rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            members     = true
        }, {
            name        = "Infernal urn",
            xp          = 1875,
            material    = {1, "Infernal urn (no rune)", 1, "Air rune"},
            mcount      = 2,
            trade       = 0,
            members     = true
        }, {
            name        = "Infernal urn",
            title		= "Infernal urn (Urn Enhancer)",
            xp          = 2343.75,
            material    = {1, "Infernal urn (no rune)", 1, "Air rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            members     = true
        }
    }
end

local function incense_sticks()
    return recipe_utils.format_for_calculator(recipe_utils.single_recipes("Prayer", {
        "Impious incense sticks",
        "Impious oak incense sticks",
        "Impious willow incense sticks",
        "Accursed maple incense sticks",
        "Accursed acadia incense sticks",
        "Infernal yew incense sticks",
        "Infernal magic incense sticks",
    }))
end

return function(trainMethod)
    if trainMethod == "Bones and Ashes" then
        return bones_and_ashes()
    end

    if trainMethod == "Urns" then
        return urns()
    end

    if trainMethod == "Incense sticks" then
        return incense_sticks()
    end
end