--------------------------------------------------------------------------------
-- Bucket access: load recipes and combine them into chains
--------------------------------------------------------------------------------

--[=[ recipe_chains_using
-- Finds every recipe for the skill that uses at least one of the given materials.
-- Inputs:
--      skill       skill the recipes train, e.g. "Crafting"
--      materials   sequence of item names
-- Returns:
--      sequence of one-recipe chains, in no particular order, to pass to recipe_chains
--]=]
local function recipe_chains_using(skill, materials)
    local conditions = {}
    for _, material in ipairs(materials) do
        table.insert(conditions, { "uses_material", material })
    end
    local rows = bucket("recipe")
        .select("page_name", "page_name_sub")
        .where("uses_skill", skill)
        .where(bucket.Or(unpack(conditions)))
        .limit(5000)
        .run()
    local chains = {}
    for _, row in ipairs(rows) do
        table.insert(chains, { name = row.page_name, recipes = { row.page_name_sub } })
    end
    return chains
end

--[=[ extract_recipe_data
-- Loads recipes from the recipe bucket, using one query for the named recipes.
-- Inputs:
--      skill       skill the recipes train, e.g. "Crafting"
--      names       sequence of recipe names. A page name means the first recipe for the
--                  skill on that page. To pick another, give the recipe's full name from
--                  the bucket's page_name_sub field, e.g. "Crossbow string#Crossbow string_2"
-- Returns:
--      sequence of recipes in the same order as names, each with
--          - name              page name
--          - product           item name of the product
--          - icon              file name of the product's image, without the extension
--          - level             level required in the skill
--          - xp                experience gained in the skill
--          - ticks             game ticks one action takes, nil if the wiki has no value
--          - members           true if the recipe is members only
--          - product_priced    true if the product has a GE price
--          - output_count      number of products one action makes
--          - materials         map from material name to { count, priced }, priced being
--                              true if the material has a GE price
--]=]
local function extract_data_from_bucket(skill, names)
    local conditions = {}
    -- A page can contain multiple recipes. In those
    -- cases we need to pass #sub_page information to disambiguate
    for _, name in ipairs(names) do
        local field = "page_name"
        if string.find(name, "#", 1, true) then
            field = "page_name_sub"
        end
        table.insert(conditions, { field, name })
    end
    local rows = bucket("recipe")
        .select("page_name", "page_name_sub", "production_json")
        .where("uses_skill", skill)
        .where(bucket.Or(unpack(conditions)))
        .limit(5000)
        .run()
    local by_sub_name, first_on_page = {}, {}
    for _, row in ipairs(rows) do
        by_sub_name[row.page_name_sub] = row
        local first = first_on_page[row.page_name]
        if not first or row.page_name_sub < first.page_name_sub then
            first_on_page[row.page_name] = row
        end
    end
    local recipes = {}
    for i, name in ipairs(names) do
        local row = by_sub_name[name] or first_on_page[name]
        if row then
            local production = mw.text.jsonDecode(row.production_json)
            local recipe = {
                name = row.page_name,
                product = production.outputs[1].name,
                icon = string.match(production.outputs[1].image or "", "^(.-)%.png"),
                members = production.members == "Yes",
                product_priced = production.outputs[1].cost_method == "gemw",
                output_count = tonumber(production.outputs[1].quantity),
                ticks = tonumber(production.ticks),
                materials = {},
            }
            for _, requirement in ipairs(production.skills) do
                if string.lower(requirement.name) == string.lower(skill) then
                    recipe.level = tonumber(requirement.level)
                    recipe.xp = tonumber(requirement.experience)
                end
            end
            for _, material in ipairs(production.materials) do
                recipe.materials[material.name] = {
                    count = tonumber(material.quantity),
                    priced = material.cost_method == "gemw",
                }
            end
            recipes[i] = recipe
        end
    end
    return recipes
end

--[=[ add_recipe
-- Adds a recipe's experience and materials to an entry. Any material that is itself made
-- by a recipe of the chain is replaced by that recipe, by calling this function again.
-- Inputs:
--      entry           entry to add to, changed in place
--      recipe_contents map from recipe id, as given in the chain, to its recipe as
--                      returned by extract_recipe_data
--      chain_products  map from the product each of the chain's recipes makes to that
--                      recipe's name
--      name            name of the recipe to add
--      count           number of its product required
--]=]
local function add_recipe(entry, recipe_contents, chain_products, name, count)
    local step = recipe_contents[name]
    -- How many of this recipe are required overall
    local multiplier = count / step.output_count
    entry.level = math.max(entry.level, step.level)
    entry.xp = entry.xp + step.xp * multiplier
    entry.ticks = entry.ticks and step.ticks and entry.ticks + step.ticks * multiplier
    entry.members = entry.members or step.members
    -- Recurse over every material this recipe needs
    for material_name, material in pairs(step.materials) do
        -- If this material is one of the chain's products, add the recipe that makes it
        if chain_products[material_name] then
            add_recipe(entry, recipe_contents, chain_products, chain_products[material_name], material.count * multiplier)
        -- Otherwise it's just a material
        else
            local total = entry.materials[material_name] or { count = 0, priced = material.priced }
            total.count = total.count + material.count * multiplier
            entry.materials[material_name] = total
        end
    end
end

--[=[ recipe_chains
-- Combines several recipes into one table entry each, using one query for every recipe named.
-- Inputs:
--      skill       skill the recipes train, e.g. "Crafting"
--      chains      sequence of { name = "Entry name", recipes = { "Recipe" } }, with recipe
--                  names as extract_recipe_data takes them, and the first one making the
--                  entry's product
-- Returns:
--      sequence of recipes in the same order as chains, shaped as in extract_recipe_data,
--      each for one action of the chain's first recipe, with
--          - name              page name of the first recipe
--          - product           item name of the first recipe's product
--          - icon              icon of the first recipe
--          - title             entry name
--          - level             highest level required in the skill
--          - xp                total experience gained in the skill, other recipes
--                              counted as many times as their products are needed
--          - ticks             total game ticks, other recipes counted the same way,
--                              nil if any recipe has no value
--          - members           true if any recipe is members only
--          - product_priced    true if the first recipe's product has a GE price
--          - output_count      number of products one action of the first recipe makes
--          - materials         every material not made by a recipe of the chain, with
--                              counts scaled the same way and summed across recipes
--]=]
local function recipe_chains(skill, chains)
    -- Accumulate all recipes in all chains into
    -- a single set.
    local recipes_to_load = {}
    for _, chain in ipairs(chains) do
        for _, recipe in ipairs(chain.recipes) do
            recipes_to_load[recipe] = true
        end
    end
    local recipe_ids = {}
    for recipe in pairs(recipes_to_load) do
        table.insert(recipe_ids, recipe)
    end
    local recipe_contents = {}
    local steps = extract_data_from_bucket(skill, recipe_ids)
    for i, recipe_id in ipairs(recipe_ids) do
        recipe_contents[recipe_id] = steps[i]
    end
    local combined = {}
    for _, chain in ipairs(chains) do
        local complete = true
        for _, recipe in ipairs(chain.recipes) do
            complete = complete and recipe_contents[recipe] ~= nil
        end
        if complete then
            local final_product_name = chain.recipes[1]
            local final_recipe = recipe_contents[final_product_name]
            -- Base entry to accumulate over
            local entry = {
                name = final_recipe.name,
                product = final_recipe.product,
                icon = final_recipe.icon,
                title = chain.name,
                level = 0,
                xp = 0,
                ticks = 0,
                members = false,
                product_priced = final_recipe.product_priced,
                output_count = final_recipe.output_count,
                materials = {},
            }
            --
            local chain_products = {}
            for _, recipe in ipairs(chain.recipes) do
                chain_products[recipe_contents[recipe].name] = recipe
            end
            add_recipe(entry, recipe_contents, chain_products, final_product_name, final_recipe.output_count)
            table.insert(combined, entry)
        end
    end
    return combined
end

--[=[ single_recipes
-- Loads recipes that each stand as their own table entry.
-- Inputs:
--      skill       skill the recipes train, e.g. "Crafting"
--      recipe_ids  sequence of recipe ids as extract_recipe_data takes them
-- Returns:
--      sequence of recipes as returned by recipe_chains, each a chain of one recipe named
--      after its page
--]=]
local function single_recipes(skill, recipe_ids)
    local chains = {}
    for _, recipe_id in ipairs(recipe_ids) do
        table.insert(chains, { name = string.match(recipe_id, "^[^#]*"), recipes = { recipe_id } })
    end
    return recipe_chains(skill, chains)
end

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

--[=[ format_for_calculator
-- Converts recipes into the entry format Module:Skill calc reads.
-- This is compatibility code: it can be removed by updating Skill calc
-- to use the bucket based data types.
-- Inputs:
--      recipes     sequence of recipes as returned by extract_recipe_data or recipe_chains
-- Returns:
--      sequence of entries in the same order, each with
--          - name, icon, title, level, xp, members   copied from the recipe
--          - material  { count, "Item name", ... }, materials with a GE price first,
--                      then by name
--          - mcount    number of materials with a GE price, so only those are priced
--          - mtrade    0 if no material has a GE price, otherwise unset
--          - trade     0 if the product has no GE price, otherwise unset
--          - multiplier    number of products one action makes, if more than one
--]=]
local function format_for_calculator(recipes)
    local entries = {}
    for _, recipe in ipairs(recipes) do
        local entry = {
            name = recipe.name,
            icon = recipe.icon,
            title = recipe.title,
            level = recipe.level,
            xp = recipe.xp,
            members = recipe.members,
            material = {},
            mcount = 0,
        }
        if not recipe.product_priced then
            entry.trade = 0
        end
        if recipe.output_count and recipe.output_count > 1 then
            entry.multiplier = recipe.output_count
        end
        local names = {}
        for name in pairs(recipe.materials) do
            table.insert(names, name)
        end
        table.sort(names, function(first, second)
            if recipe.materials[first].priced ~= recipe.materials[second].priced then
                return recipe.materials[first].priced
            end
            return first < second
        end)
        for _, name in ipairs(names) do
            table.insert(entry.material, recipe.materials[name].count)
            table.insert(entry.material, name)
            if recipe.materials[name].priced then
                entry.mcount = entry.mcount + 1
            end
        end
        if entry.mcount == 0 then
            entry.mtrade = 0
        end
        table.insert(entries, entry)
    end
    return entries
end

--[=[ concat
-- Helper: Concatenate a set of sequences.
-- Inputs:
--      ...         sequences
-- Returns:
--      one sequence holding the values of every input, in order
--]=]
local function concat(...)
    local result = {}
    for _, list in ipairs({ ... }) do
        for _, value in ipairs(list) do
            table.insert(result, value)
        end
    end
    return result
end

return {
    recipe_chains_using = recipe_chains_using,
    recipe_chains = recipe_chains,
    single_recipes = single_recipes,
    format_for_calculator = format_for_calculator,
    concat = concat,
}