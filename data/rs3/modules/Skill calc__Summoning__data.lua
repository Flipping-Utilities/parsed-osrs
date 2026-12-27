--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * familiar: Link to related summoning familiar
        * familiarTitle: Alternative name for summoning familiar
        * familiarIcon: Image location for summoming familiars pouch icon
        * useXp: Experience from using a scroll
        * members:  Indicates whether an item is members-only content
--]=]
local skillData = {}
local recipe_utils = require("Module:Skill calc/recipeUtils")

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

--[=[ format_for_summoning
-- Converts pouch recipes into the entry format Module:Skill calc reads for Summoning.
-- Inputs:
--      recipes     sequence of recipes as returned by recipe_utils.single_recipes
-- Returns:
--      sequence of entries as returned by recipe_utils.format_for_calculator, changed so that
--          - charm     is the name of the charm the pouch is made with, e.g. "Gold", and that
--                      charm is left out of material
--          - title     is the name of the familiar, i.e. the pouch's name without " pouch"
--]=]
local function format_for_summoning(recipes)
    local charms = {}
    for index, recipe in ipairs(recipes) do
        for _, charm in ipairs({ "Gold", "Green", "Crimson", "Blue", "Elder" }) do
            local charm_item = charm .. " charm"
            if recipe.materials[charm_item] then
                charms[index] = charm
                recipe.materials[charm_item] = nil
            end
        end
        recipe.title = string.match(recipe.name, "^(.*) pouch$") or recipe.name
    end
    local entries = recipe_utils.format_for_calculator(recipes)
    for index, entry in ipairs(entries) do
        entry.charm = charms[index]
    end
    return entries
end

--------------------------------------------------------------------------------
-- Training methods
--------------------------------------------------------------------------------

local function gold_charms_methods()
    return recipe_utils.recipe_chains("Summoning", recipe_utils.recipe_chains_using("Summoning", { "Gold charm" }))
end

local function green_charms_methods()
    return recipe_utils.recipe_chains("Summoning", recipe_utils.recipe_chains_using("Summoning", { "Green charm" }))
end

local function crimson_charms_methods()
    return recipe_utils.recipe_chains("Summoning", recipe_utils.recipe_chains_using("Summoning", { "Crimson charm" }))
end

local function blue_charms_methods()
    local recipes = recipe_utils.recipe_chains("Summoning", recipe_utils.recipe_chains_using("Summoning", { "Blue charm" }))
    local pouches = {}
    for _, recipe in ipairs(recipes) do
        if recipe.name ~= "Binding contract" then
            table.insert(pouches, recipe)
        end
    end
    return pouches
end

local function elder_charms_methods()
    return recipe_utils.recipe_chains("Summoning", recipe_utils.recipe_chains_using("Summoning", { "Elder charm" }))
end

local function all_charms_methods()
    return recipe_utils.concat_sequence(
        gold_charms_methods(),
        green_charms_methods(),
        crimson_charms_methods(),
        blue_charms_methods(),
        elder_charms_methods()
    )
end

return function(trainMethod)
    if trainMethod == "Gold charms" then
        return format_for_summoning(gold_charms_methods())
    elseif trainMethod == "Green charms" then
        return format_for_summoning(green_charms_methods())
    elseif trainMethod == "Crimson charms" then
        return format_for_summoning(crimson_charms_methods())
    elseif trainMethod == "Blue charms" then
        return format_for_summoning(blue_charms_methods())
    elseif trainMethod == "Elder charms" then
        return format_for_summoning(elder_charms_methods())
    elseif trainMethod == "All charms" then
        return format_for_summoning(all_charms_methods())
    end
end