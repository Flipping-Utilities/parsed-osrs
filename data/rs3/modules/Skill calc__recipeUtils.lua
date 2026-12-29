---@class Chain
---@field name string entry name
---@field recipes string[] recipe names, the first one making the entry's product. A page name means the first recipe for the skill on that page. To pick another, give the recipe's full name from the bucket's page_name_sub field, e.g. "Crossbow string#Crossbow string_2"
---@field cancel_returned? boolean subtract products from materials, for tools that are used in one recipe and returned by another, e.g. "Cake tin"

---@class RecipeMaterial
---@field name string Name of the material (almost always an item name)
---@field count number Number of materials used or produced
---@field priced boolean true if the item has a GE price

---@class Recipe
---@field name string page name
---@field products RecipeMaterial[] every output, the main product first, empty if the recipe makes nothing
---@field icon? string file name of the product's image, without the extension
---@field title? string entry name, only set by recipe_chains
---@field level number level required in the skill
---@field xp number experience gained in the skill
---@field ticks? number game ticks one action takes, nil if the wiki has no value
---@field members boolean true if the recipe is members only
---@field product_priced boolean true if the product has a GE price
---@field output_count number number of the main product one action makes, 1 if the recipe makes nothing
---@field materials table<string, RecipeMaterial> map from material name to material

---@class CalculatorEntry
---@field name string
---@field icon? string
---@field title? string
---@field level number
---@field xp number
---@field members boolean
---@field material (number|string)[] { count, "Item name", ... }, materials with a GE price first, then by name
---@field mcount number number of materials with a GE price, so only those are priced
---@field mtrade? number 0 if no material has a GE price, otherwise unset
---@field trade? number 0 if the product has no GE price, otherwise unset
---@field multiplier? number number of products one action makes, if more than one

--------------------------------------------------------------------------------
-- Bucket access: load recipes and combine them into chains
--------------------------------------------------------------------------------

---Finds every recipe for the skill that uses at least one of the given materials.
---@param skill string skill the recipes train, e.g. "Crafting"
---@param materials string[] item names
---@return Chain[] # one-recipe chains, in no particular order, to pass to recipe_chains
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

---Loads recipes from the recipe bucket, using one query for the named recipes.
---@param skill string skill the recipes train, e.g. "Crafting"
---@param names string[] recipe names, as in Chain.recipes
---@return table<integer, Recipe> # recipes at the same index as their name, nil where none was found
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
            local main_output = production.outputs[1] or {}
            local recipe = {
                name = row.page_name,
                products = {},
                icon = string.match(main_output.image or "", "^(.-)%.png"),
                members = production.members == "Yes",
                product_priced = main_output.cost_method == "gemw",
                output_count = tonumber(main_output.quantity or 1),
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
                    name = material.name,
                    count = tonumber(material.quantity),
                    priced = material.cost_method == "gemw",
                }
            end
            for _, output in ipairs(production.outputs) do
                table.insert(recipe.products, {
                    name = output.name,
                    count = tonumber(output.quantity),
                    priced = output.cost_method == "gemw",
                })
            end
            recipes[i] = recipe
        end
    end
    return recipes
end

---Adds a product to a list, or to its count if the list already has it.
---@param products RecipeMaterial[] list to add to, changed in place
---@param item RecipeMaterial
---@param multiplier number how many times to add it
local function add_product(products, item, multiplier)
    for _, product in ipairs(products) do
        if product.name == item.name then
            product.count = product.count + item.count * multiplier
            return
        end
    end
    table.insert(products, { name = item.name, count = item.count * multiplier, priced = item.priced })
end

---Adds a recipe's experience, materials and products after the first to an entry. Any material that is
---itself made by a recipe of the chain is replaced by that recipe, by calling this function again.
---@param entry Recipe entry to add to, changed in place
---@param recipe_contents table<string, Recipe> map from recipe name, as given in the chain, to its recipe
---@param recipes_with_products table<string, string> map from the page name of each of the chain's recipes that has products to its recipe name, as given in the chain
---@param name string name of the recipe to add
---@param count number number of its product required
local function add_recipe(entry, recipe_contents, recipes_with_products, name, count)
    local step = recipe_contents[name]
    -- How many of this recipe are required overall
    local multiplier = count / step.output_count
    entry.level = math.max(entry.level, step.level)
    entry.xp = entry.xp + step.xp * multiplier
    entry.ticks = entry.ticks and step.ticks and entry.ticks + step.ticks * multiplier
    entry.members = entry.members or step.members
    for index = 2, #step.products do
        add_product(entry.products, step.products[index], multiplier)
    end
    -- Recurse over every material this recipe needs
    for material_name, material in pairs(step.materials) do
        -- If this material is one of the chain's products, add the recipe that makes it
        if recipes_with_products[material_name] then
            add_recipe(entry, recipe_contents, recipes_with_products, recipes_with_products[material_name], material.count * multiplier)
        -- Otherwise it's just a material
        else
            local total = entry.materials[material_name] or { name = material_name, count = 0, priced = material.priced }
            total.count = total.count + material.count * multiplier
            entry.materials[material_name] = total
        end
    end
end

---Combines several recipes into one table entry each, using one query for every recipe named.
---Each entry is for one action of the chain's first recipe. Experience, ticks, materials and
---products after the first are summed over the chain, with other recipes counted as many times as their
---products are needed. Materials made by a recipe of the chain are left out.
---level is the highest of any recipe, members is true if any recipe is members only, and
---ticks is nil if any recipe has no value.
---@param skill string skill the recipes train, e.g. "Crafting"
---@param chains Chain[]
---@return Recipe[] # in the same order as chains, leaving out chains with a recipe that was not found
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
            complete = complete and recipe_contents[recipe] ~= nil and recipe_contents[recipe].xp ~= nil
        end
        if complete then
            local final_product_name = chain.recipes[1]
            local final_recipe = recipe_contents[final_product_name]
            -- Base entry to accumulate over
            local entry = {
                name = final_recipe.name,
                products = {},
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
            local main_product = final_recipe.products[1]
            if main_product then
                add_product(entry.products, main_product, 1)
            end
            --
            local recipes_with_products = {}
            for _, recipe in ipairs(chain.recipes) do
                -- add_recipe can't handle recipes with no products
                -- The correct solution is to build the DAG of recipes
                -- and determine material flows from that, which can handle
                -- any number of outputs. But this is annoying to implement
                -- and doesn't actually provide any new functionality, since
                -- almost all recipes are 0 or 1 output.
                if #recipe_contents[recipe].products > 0 then
                    recipes_with_products[recipe_contents[recipe].name] = recipe
                end
            end
            add_recipe(entry, recipe_contents, recipes_with_products, final_product_name, final_recipe.output_count)
            if chain.cancel_returned then
                for _, product in ipairs(entry.products) do
                    local material = entry.materials[product.name]
                    if material then
                        material.count = material.count - product.count
                        if material.count < 1e-9 then
                            entry.materials[product.name] = nil
                        end
                    end
                end
            end
            table.insert(combined, entry)
        end
    end
    return combined
end

---Loads recipes that each stand as their own table entry, titled with their page name.
---@param skill string skill the recipes train, e.g. "Crafting"
---@param recipe_ids string[] recipe names, as in Chain.recipes
---@param cancel_returned? boolean as in Chain.cancel_returned, applied to every recipe
---@return Recipe[]
local function single_recipes(skill, recipe_ids, cancel_returned)
    local chains = {}
    for _, recipe_id in ipairs(recipe_ids) do
        table.insert(chains, {
            name = string.match(recipe_id, "^[^#]*"),
            recipes = { recipe_id },
            cancel_returned = cancel_returned,
        })
    end
    return recipe_chains(skill, chains)
end

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

---Converts recipes into the entry format Module:Skill calc reads.
---This is compatibility code: it can be removed by updating Skill calc
---to use the bucket based data types.
---@param recipes Recipe[]
---@return CalculatorEntry[] # in the same order as recipes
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

---Finds which of the given items are members only.
---Some recipes (particularly those produced by Module:Skill info) don't carry
---membership information and it has to be loaded separately.
---Should be refactored.
---@param names string[] item page names
---@return table<string, boolean> # map from page name to true, for members only items
local function check_membership(names)
    local conditions = {}
    for _, name in ipairs(names) do
        table.insert(conditions, { "page_name", name })
    end
    local rows = bucket("infobox_item")
        .select("page_name", "is_members_only")
        .where(bucket.Or(unpack(conditions)))
        .limit(5000)
        .run()
    local members = {}
    for _, row in ipairs(rows) do
        if row.is_members_only then
            members[row.page_name] = true
        end
    end
    return members
end

---Concatenates a set of sequences.
---@generic T
---@param ... T[] A sequence of T[]
---@return T[] # the values of every input, in order
local function concat_sequence(...)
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
    check_membership = check_membership,
    concat_sequence = concat_sequence,
}