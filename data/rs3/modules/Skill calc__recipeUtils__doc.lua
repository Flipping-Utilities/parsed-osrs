{{Documentation}}
Loads recipes from the [[Bucket:Recipe|recipe bucket]] and converts them into the entries [[Module:Skill calc]] reads, so that skill data modules do not need hand-written tables.

==Usage==
Example for Fletching:
<syntaxhighlight lang="lua">
local recipeUtils = require("Module:Skill calc/recipeUtils")

-- Example: build table entries from a single recipe
-- Internally this calls recipe_chains with a single recipe.
local function bolts_methods()
    return recipeUtils.single_recipes("Fletching", { "Bronze bolts", "Iron bolts" })
end

-- Example: build table entries from chains of recipes
local function bolts_scratch_methods()
    return recipeUtils.recipe_chains("Fletching", {
        { name = "Opal bolts", recipes = { "Opal bolts", "Bronze bolts", "Opal bolt tips" } },
    })
end

-- Example: pick a specific recipe on a page that has several, using its full name
-- from the bucket's page_name_sub field
local function shafts_methods()
    return recipeUtils.recipe_chains("Fletching", {
        { name = "Shaft (oak logs)", recipes = { "Shaft#Shaft_2" } },
    })
end


return function(trainMethod)
    local methods
    -- Module: Skill calc always passes a trainMethod argument
    if trainMethod == "Bolts" then
        methods = bolts_methods()
    elseif trainMethod == "Bolts - Scratch" then
        methods = bolts_scratch_methods()
    elseif trainMethod == "Shafts" then
        methods = shafts_methods()
    end
    -- Converts the recipes into the entries Module:Skill calc reads
    return recipeUtils.format_for_calculator(methods)
end
</syntaxhighlight>