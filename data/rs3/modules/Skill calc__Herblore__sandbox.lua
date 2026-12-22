-- <nowiki>
local p = {}

local data = mw.loadData('Module:Skill calc/Herblore/data')

local commas_strip = require('Module:Addcommas')._strip
local has_value = require('Module:Array').contains

local currency_amount = require('Module:Currency')._amount
local xp_at_level = require('Module:Experience')._xp_at_level
local level_at_xp = require('Module:Experience')._level_at_xp

local geprice = require('Module:Exchange')._price

local lang = mw.getContentLanguage()

local item_category_table = data.item_category_table
local potion_to_flask_conversion = data.potion_to_flask.conversion
local potion_to_flask_container = data.potion_to_flask.container
local containers = data.containers
local mix_potion_rate_base = data.mix_potion_rate_base
local incense_torstol = data.incense_torstol
local bik_scripture = data.bik_scripture
local herb_potion_replacement_category_table = data.herb_potion_replacement_category_table
local material_sorting_table = data.material_sorting_table
local material_max_sorting_weighting = data.material_max_sorting_weighting
local product_sorting_table = data.product_sorting_table
local product_max_sorting_weighting = data.product_max_sorting_weighting
local step_sorting_table = data.step_sorting_table
local step_max_sorting_weighting = data.step_max_sorting_weighting

local INGREDIENT_SET_IGNORE = 0
local INGREDIENT_SET_REPLACE = 1
local INGREDIENT_SET_ADD = 2

local DISP_HIDDEN_MODE = 0
local DISP_TOTAL_MODE = 1
local DISP_ITEM_MODE = 2
local DISP_QTY_MODE = 3
local DISP_PRICE_MODE = 4

local ITEM_ICON_COLUMN = 1
local QTY_COLUMN = 2
local PRICE_COLUMN = 3

local ITEM_ICON_WIDTH = '50px'
local QTY_DP = 2
local PRICE_DP = 0
local XP_DP = 1

local format_duration_table = { 'days', 'hours', 'minutes', 'seconds' }

local profitable_dose_restriction = {
    -- {min, max}
    ["Any"] = { 1, 4 },
    ["Max. 2"] = { 1, 2 },
    ["Max. 3"] = { 1, 3 },
    ["Min. 2"] = { 2, 4 },
    ["Min. 3"] = { 3, 4 },
    ["2 or 3"] = { 2, 3 },
}

local category_choice_groups = {
    ["Outside Daemonheim"] = data.all_categories_outside_daemonheim,
    ["Dungeoneering"] = data.all_categories_in_daemonheim,
    ["Common potions"] = data.common_potions,
}

local function commas(number)
    return lang:formatNum(number)
end

local function currency(amount, show_currency_image, is_rusty)
    local type
    if not show_currency_image then
        type = "nocoins"
    elseif is_rusty then
        type = "rusty"
    else
        type = "coins"
    end
    return currency_amount(amount, type)
end

local function item_value(item, selection)
    local item_obj = string.gsub(item, ' %((%d+)%)$', '#(%1)')
    -- I converted this to use bucket but I cannot test it because I don't think this code is actually used.
    local data = bucket('infobox_item')
    	.select(selection)
    	.where('page_name_sub', item)
    local item_val
    if #data > 0 then
        item_val = data[1][selection]
    end
    if not item_val then
        error('No ' .. selection .. ' could be found for: ' .. item)
    end

    local price
    if tonumber(item_val) then
        price = tonumber(item_val)
    else
        price = mw.getCurrentFrame():preprocess("{{#expr: " .. item_val .. " }}")
        if tonumber(price) then
            price = math.floor(price * 100 + 0.5) / 100
        else
            error('Error preprocessing ' .. selection .. ': ' .. item_val)
        end
    end

    return price
end

local function high_alch(item)
    return item_value(item, "high_alchemy_value")
end

local function item_static_value(item)
    return item_value(item, "value")
end

local compcost, calcval, dungprice
local function calprice(item, price_txt)
    price_txt = price_txt or 'gemw'
    local method = price_txt:lower()

    if method == "no" then
        -- no = no price provided
        return 0

    elseif method == 'gemw' then
        -- gemw = use exchange price
        local found, price = pcall(geprice, item)
        if found then
            return price
        else
            return 0
        end

    elseif method == 'mat' or method == 'comp' then
        -- use (invention) material costs
        if not compcost then
            compcost = require('Module:Component costs')._main
        end
        local temp_cost = compcost(item)
        if temp_cost and temp_cost.price ~= nil then
            return math.floor(temp_cost.price + 0.5)
        else
            return 0
        end

    elseif method == 'calcvalue' then
        -- use calcvalue from infobox
        if not calcval then
            calcval = require('Module:Calcvalue')._get
        end
        local found, temp_cost = pcall(calcval, item, false)
        if found then
            return temp_cost
        else
            return 0
        end

    elseif method == 'dung' or method == 'dungeoneering' or method == 'daemonheim' then
        -- use value from smuggler
        if not dungprice then
            dungprice = require('Module:Smuggler price')._price
        end
        return tonumber(dungprice(item))

    elseif method == 'highalch' then
        -- use value sold to store
        local found, temp_cost = pcall(high_alch, item)
        if found then
            return math.floor(temp_cost)
        else
            return 0
        end

    elseif method == 'store' then
        -- use value sold to store
        local found, temp_cost = pcall(item_static_value, item)
        if found then
            return math.floor(temp_cost * 0.3)
        else
            return 0
        end
    end

    -- parseable as number = use that
    local price_num = tonumber(commas_strip(price_txt), 10)
    if price_num then
        return price_num
    end

    -- Some untradables have a distinct market price
    -- because of their materials
    -- The template {{GETotal}} will help here
    -- Look for template call
    if price_txt:find('{{.*}}') then
        return mw.getCurrentFrame():preprocess(price_txt)
    else
        -- everything else
        -- use N/A for display and 0 for calculations
        return 0
    end
end

--[[
Modified version of GETotal.
Will add together the price of a * 4 and b / 4
Can recognize and parse vulgar fractions
All fractions and decimals will be truncated off the final price
Technically unlimited

To use:
variable 'a' = array of {quantity, "item name", etc...}
variable 'c' = price source/calculation method
--]]
local function price_cal(item, qty, method)
    local price = calprice(item, method)
    return price * qty
end

local function is_enabled(value, default)
    if value == nil then
        if default == nil then
            return false
        else
            return default
        end
    end

    value = tostring(value):lower()
    return value == "true" or value == "yes" or (value ~= "false" and value ~= "none" and value ~= "no")
end

local function to_number(value, default)
    if value == nil then
        return default
    end
    value = tostring(value):lower()
    if value == "none" then
        return default
    end
    return tonumber(value) or default
end

local function clamp(number, min, max)
    return math.min(math.max(number, min), max)
end

local function positive_number(value, max_level)
    return clamp(to_number(value, 0), 0, max_level)
end

local function estimate_digit(value, dp)
    local len = math.log10(value)
    local comma = len / 3
    local decimal = dp and (dp + 1) or 0

    return math.floor(len) + math.floor(comma) + decimal
end

local function max_digit(value1, value2, dp)
    if estimate_digit(value1, dp) > estimate_digit(value2, dp) then
        return value1
    else
        return value2
    end
end

-- Calculate the size of table from "data"
local function table_size(t)
    if t == nil then
        return 0
    end

    local i = 0
    for _ in pairs(t) do i = i + 1 end
    return i
end

local function round(num, dp)
    local mult = 10 ^ (dp or 0)
    if num >= 0 then return math.floor(num * mult + 0.5) / mult
    else return math.ceil(num * mult - 0.5) / mult end
end

local function ceil(num, dp)
    local mult = 10 ^ (dp or 0)
    return math.ceil(num * mult) / mult
end

local function shallow_copy(from, to)
    local orig_type = type(from)
    if orig_type == 'table' then
        local copy = to or {}
        for orig_key, orig_value in pairs(from) do
            copy[orig_key] = orig_value
        end
        return copy
    else -- number, string, boolean, etc
        return from
    end
end

local function deep_copy(obj, seen)
    if type(obj) ~= 'table' then return obj end
    if seen and seen[obj] then return seen[obj] end
    local s = seen or {}
    local res = setmetatable({}, getmetatable(obj))
    s[obj] = res
    for k, v in pairs(obj) do res[deep_copy(k, s)] = deep_copy(v, s) end
    return res
end

local function is_item_tradable(item)
    local price = item.price
    return price == nil or price == "gemw"
end

local function is_item_untradable(item)
    local price = item.price
    return price ~= nil and price ~= "gemw"
end

local function is_not_any_recipe()
    return false
end

local function is_herbs_level_restricted(cat)
    return cat == "juju_herb" or cat == "herb" or cat == "daemonheim_herb"
end

local function is_unfinished_level_restricted(cat)
    return cat == "juju_unfinished" or cat == "unfinished" or is_herbs_level_restricted(cat)
end

local function is_standard_potions_level_restricted(cat)
    return cat == "standard" or is_unfinished_level_restricted(cat)
end

local function is_tradable_level_restricted(cat, recipe)
    return is_item_tradable(recipe) or is_standard_potions_level_restricted(cat)
end

local function is_untradable_level_restricted(cat, recipe)
    return is_item_untradable(recipe) or is_tradable_level_restricted(cat, recipe)
end

local function is_every_recipe()
    return true
end

local function is_level_restricted(level, level_from, level_to)
    return level < level_from or level > level_to
end

local level_restrict_options = {
    ["None"] = is_not_any_recipe,
    ["Herbs"] = is_unfinished_level_restricted,
    ["Unfinished"] = is_unfinished_level_restricted,
    ["Standard potions"] = is_standard_potions_level_restricted,
    ["Tradable"] = is_tradable_level_restricted,
    ["Untradable"] = is_untradable_level_restricted,
    ["Every recipe"] = is_every_recipe,
}

local function is_recipe_level_restricted(recipe, category, level_restriction_opts)
    -- compare with numbers should be faster
    return is_level_restricted(recipe.level, level_restriction_opts.from, level_restriction_opts.to) and
        level_restriction_opts.option(category, recipe)
end

local function parse_level_restriction(args, is_raw_materials)
    local recipe_level_filter = args.recipe_level_filter or 'Original recipe'
    local ingredient_level_filter = args.ingredient_level_filter or 'None'
    local from = to_number(args.recipe_level_start, 1)
    local to = to_number(args.recipe_level_end, 120)

    if is_raw_materials then
        if recipe_level_filter == 'Ingredients' or recipe_level_filter == 'Both' then
            return {
                option = level_restrict_options[ingredient_level_filter],
                from = from,
                to = to,
            }
        end
    else
        if recipe_level_filter == 'Original recipe' or recipe_level_filter == 'Both' then
            return {
                option = level_restrict_options['Every recipe'],
                from = from,
                to = to,
            }
        end
    end

    return {
        option = level_restrict_options['None'],
        from = from,
        to = to,
    }
end

local function parse_product_tradability(category, args)
    if category == "daemonheim" or category == "daemonheim_herb" then
        return is_every_recipe
    end

    local tradability = args.recipe_product_tradability
    if tradability == nil or tradability == 'All' then
        return is_every_recipe
    elseif tradability == "Tradable" then
        return is_item_tradable
    elseif tradability == "Untradable" then
        return is_item_untradable
    else
        return is_every_recipe
    end
end

local function array_bind_all_filter(filter)
    return function(mats)
        for _, mat in ipairs(mats) do
            if not filter(mat) then
                return false
            end
        end
        return true
    end
end

local function array_bind_some_filter(filter)
    return function(mats)
        for _, mat in ipairs(mats) do
            if filter(mat) then
                return true
            end
        end
        return false
    end
end

local function parse_material_tradability(category, args)
    if category == "daemonheim" or category == "daemonheim_herb" then
        return is_every_recipe
    end

    local tradability = args.recipe_material_tradability
    if tradability == nil or tradability == 'All' then
        return is_every_recipe
    elseif tradability == "All tradable" then
        return array_bind_all_filter(is_item_tradable)
    elseif tradability == "Some tradable" then
        return array_bind_some_filter(is_item_tradable)
    elseif tradability == "All untradable" then
        return array_bind_all_filter(is_item_untradable)
    else
        return is_every_recipe
    end
end

local function parse_use_ingredient_set(args)
    local use_ingredient_set = args.use_ingredient_set
    if use_ingredient_set == "Replace" then
        return INGREDIENT_SET_REPLACE
    elseif use_ingredient_set == "Add" then
        return INGREDIENT_SET_ADD
    else
        return INGREDIENT_SET_IGNORE
    end
end

local function get_vials(qty, category)
    category = category or "standard"
    local container = containers[category]
    local abs_qty = math.abs(qty)
    return {
        name = container, alias = container, qty = abs_qty,
        price_name = container, price = "gemw",
    }
end

local function replace_dose_name(name, from, to)
    if from == nil then from = "%d+" end
    return mw.ustring.gsub(name, "%(" .. from .. "%)$", "(" .. to .. ")")
end

local function strip_potion_suffix(name)
    return string.gsub(name, ' potion', '')
end

local function larger(a, b)
    return a > b
end

local function smaller(a, b)
    return a < b
end

local function get_profitable_dose(recipe, min_dose, max_dose, price_direction)
    local price_method = recipe.price
    if price_method == "no" then return nil end

    local chosen_price, chosen_comp
    if price_direction == "highest" then
        chosen_price = 0
        chosen_comp = larger
    else
        -- "lowest"
        chosen_price = math.huge
        chosen_comp = smaller
    end

    local chosen_dose = 0

    -- query price of flasks
    if recipe.flaskable and max_dose == 6 then
        local conversion = potion_to_flask_conversion[recipe.alias]
        local flask_price = calprice(conversion.name, conversion.price)
        if flask_price > 0 then
            chosen_price = flask_price / 6
            chosen_dose = 6
        end
    end

    -- query price of vials of potions
    if min_dose < 1 then
        min_dose = 1
    end
    if max_dose > 4 then
        max_dose = 4
    end

    local recipe_price_name = recipe.price_name ~= nil and recipe.price_name or recipe.name
    local recipe_dose = recipe.dose

    for dose = min_dose, max_dose, 1 do
        local price_name
        if recipe.four_dose ~= nil and dose == 4 then
            price_name = recipe.four_dose
        else
            price_name = replace_dose_name(recipe_price_name, recipe_dose, dose)
        end

        local price = calprice(price_name, price_method)
        if price > 0 then
            local price_per_dose = price / dose
            if chosen_comp(price_per_dose, chosen_price) then
                chosen_price = price_per_dose
                chosen_dose = dose
            end
        end
    end

    return chosen_dose
end

local function decant_potion(recipe, category, quantities, decant_opts, materials, products)
    if not recipe.decantable or not decant_opts then
        return nil
    end

    local decant_dose
    local decant_type = decant_opts.type
    if decant_type == "fixed" then
        decant_dose = decant_opts.dose
    elseif decant_type == "highest" or decant_type == "lowest" then
        decant_dose = get_profitable_dose(recipe, decant_opts.min, decant_opts.max, decant_type)
    end

    if decant_dose == nil then
        return nil
    end

    if recipe.flaskable and decant_dose == 6 then
        local conversion = potion_to_flask_conversion[recipe.alias]
        if conversion == nil then
            return nil
        end

        local product_qty = quantities.total_dose / 6
        local vials = get_vials(quantities.total_vial, category)
        if decant_opts.direction == "to" then
            -- Add potion flasks to material list
            local container = potion_to_flask_container
            table.insert(materials, {
                name = container.name, alias = container.alias, qty = product_qty,
                price_name = container.name, price = container.price
            })

            -- Add remaining vials to product list
            table.insert(products, vials)
        else
            -- Decanting potion from flask does not need or produce extra flask
            -- Add required vials to material list
            table.insert(materials, vials)
        end

        return {
            name = conversion.name,
            alias = conversion.alias,
            qty = product_qty,
            price_name = conversion.name,
            price = conversion.price,
        }
    end

    -- Decant only 1-, 2-, 3- or 4-dose potion
    if decant_dose > 4 or decant_dose < 1 then
        return nil
    end

    local product_qty = quantities.total_dose / decant_dose

    local main_product = {
        price = recipe.price,
        qty = product_qty,
        alias = recipe.alias,
    }

    if recipe.four_dose ~= nil and decant_dose == 4 then
        main_product.name = recipe.four_dose
        main_product.price_name = recipe.four_dose
    else
        local product_name = recipe.name
        local product_price_name = recipe.price_name ~= nil and recipe.price_name or recipe.name
        local product_dose = recipe.dose
        if decant_dose ~= product_dose then
            main_product.name = replace_dose_name(product_name, product_dose, decant_dose)
            main_product.price_name = replace_dose_name(product_price_name, product_dose, decant_dose)
        else
            main_product.name = product_name
            main_product.price_name = product_price_name
        end
    end

    local vial_qty_diff = quantities.total_vial - product_qty
    local vials = get_vials(vial_qty_diff, category)

    -- Add vial to material or product list
    if decant_opts.direction == "to" then
        -- 4 x (3)  to  3 x (4)
        if vial_qty_diff > 0 then
            table.insert(products, vials)
        elseif vial_qty_diff < 0 then
            table.insert(materials, vials)
        end
    else
        -- 4 x (3) from 3 x (4)
        if vial_qty_diff > 0 then
            table.insert(materials, vials)
        elseif vial_qty_diff < 0 then
            table.insert(products, vials)
        end
    end

    return main_product
end

local function decant_potion_per_material(mat, decant_opts, materials, products)
    local alias = mat.alias
    if alias == nil then
        return nil
    end

    local category = item_category_table[alias]
    if category == nil then
        return nil
    end

    local category_data = data[category]
    if category_data == nil then
        return nil
    end

    local recipe = category_data[mat.alias]
    if recipe == nil then
        return nil
    end

    local dose = recipe.dose
    if dose == nil then
        return nil
    end

    recipe = shallow_copy(recipe)
    -- override price method from setting in mats
    recipe.price = mat.price

    return decant_potion(recipe, category, {
        total_dose = mat.qty * dose,
        total_vial = mat.qty,
    }, decant_opts, materials, products)
end

local function decant_potion_in_materials(material_decant, materials, products)
    if not material_decant then
        return
    end

    for i, mat in ipairs(materials) do
        local replacement = decant_potion_per_material(mat, material_decant, materials, products)
        if replacement ~= nil then
            materials[i] = replacement
        end
    end
end

local function process_each_recipe(recipe, opts, recipe_idx)
    -- If the recipe is restricted to cape 120 perk
    local cape120_required = recipe.cape120_required
    if cape120_required and not opts.cape120_enabled then
        return nil
    end

    -- Check if the recipe includes ingredient set
    local is_ingredient_set = recipe.ingredient_set
    if is_ingredient_set ~= nil then
        local use_ingredient_set = opts.use_ingredient_set
        if (is_ingredient_set and use_ingredient_set == INGREDIENT_SET_IGNORE) or
            (not is_ingredient_set and use_ingredient_set == INGREDIENT_SET_REPLACE) then
            return nil
        end
    end

    local alias = recipe.alias
    local category = item_category_table[alias]

    -- Check if the recipe is restricted
    if is_recipe_level_restricted(recipe, category, opts.level_restriction) then
        return nil
    end

    -- Check if the product is filtered
    if not opts.product_filter(recipe) then
        return nil
    end

    -- Skip the recipe requires no materials
    local mats = recipe.mats
    if mats == nil then
        return nil
    end

    -- Check if any materials are filtered
    if not opts.material_filter(mats) then
        return nil
    end

    local xp_base = recipe.xp
    -- Skip the receipe if it does not have XP configured
    if xp_base == nil then
        return nil
    end

    local name = recipe.name
    local multiplier = recipe.multiplier or 1

    -- Calculate the tick the recipe takes
    local tick = recipe.tick
    if recipe.soc_quicker == nil or recipe.soc_quicker then
        tick = tick - opts.save_tick
    end

    -- Calculate base XP
    local unfinished_xp_bonus = opts.unfinished_xp_bonus
    if unfinished_xp_bonus.enabled then
        local bonus_xp = unfinished_xp_bonus.potions[name]
        if bonus_xp ~= nil then
            xp_base = xp_base + bonus_xp
        end
    end
    local xp_boost = opts.xp_boost

    -- Herblore cape perk prevents all experience gained
    -- It cleans 28 grimy herbs in one tick
    local instant_clean_herb = opts.instant_clean_herb
    if instant_clean_herb then
        xp_base = 0
        tick = 1
        multiplier = 28
    end

    -- Saving secondary ingredient effect
    local saved_multiplier = 1
    local save_ingredient = opts.save_ingredient
    if save_ingredient > 0 then
        -- It must use customized function, but not built-in #
        local sec_count = table_size(mats) - 1
        if sec_count > 0 then
            saved_multiplier = 1 - (save_ingredient / sec_count)
        end
    end

    -- Calculate all quantities of materials
    local materials = {}
    for i, mat in ipairs(mats) do
        local total_qty
        if instant_clean_herb then
            total_qty = 28
        elseif i > 1 and mat.soc ~= 'no' then
            -- The first ingredient won't be saved
            total_qty = mat.qty * saved_multiplier
        else
            total_qty = mat.qty
        end
        local mat_price_name = mat.price_name ~= nil and mat.price_name or mat.name
        table.insert(materials, {
            name = mat.name, alias = mat.alias, qty = total_qty,
            price_name = mat_price_name, price = mat.price,
        })
    end

    local rate_multiplier = mix_potion_rate_base / tick

    -- Calculate consumption rate of Torstol incense sticks
    if xp_boost.torsol_enabled then
        local incense = incense_torstol.consumable
        table.insert(materials, {
            name = incense.name, alias = incense.alias,
            qty = incense.rate / rate_multiplier,
            price_name = incense.name, price = incense.price,
        })
    end

    -- Calculate consumption rate of Juju potion
    local perfect_juju = xp_boost.perfect_juju_consumable
    if perfect_juju ~= nil then
        table.insert(materials, {
            name = perfect_juju.name, alias = perfect_juju.alias,
            qty = perfect_juju.rate / rate_multiplier,
            price_name = perfect_juju.name, price = perfect_juju.price,
        })
    end

    -- Calculate consumption rate of Manuscripts of Bik
    local consumption_rate = xp_boost.bik_manuscript_consumption_rate
    if consumption_rate > 0 then
        local bik_manuscript = bik_scripture.consumable
        table.insert(materials, {
            name = bik_manuscript.name, alias = bik_manuscript.alias,
            qty = consumption_rate / rate_multiplier,
            price_name = bik_manuscript.name, price = bik_manuscript.price,
        })
    end

    -- Prepare the content of the recipe
    local content = {
        item_name = name,
        item_alias = alias,
        item_multi = multiplier,
        improved = recipe.improved,
        method = recipe.method,
        level = recipe.level,
        rusty = recipe.rusty,
        xp_base = xp_base,
        xp_boost = xp_boost.stack,
        recipe_idx = recipe_idx,
        category = category,
        material_decant = opts.material_decant,
        tick = tick,
        mats = materials,
        products = {},
    }

    -- Not proceed the recipe that has no products
    if recipe.has_product ~= nil and not recipe.has_product then
        return content
    end

    -- Three to four dose
    local product_dose = recipe.dose or 0
    local extra_dose = opts.extra_dose
    local extra_dose_base = extra_dose.base
    -- Only three dose potions recipes without Herblore master cape can activate extra dose boosts
    if product_dose == 3 and not cape120_required then
        local extra_dose_specific = extra_dose.has_specific
        if extra_dose_specific then
            local specific_p = extra_dose.potions[name]
            if specific_p ~= nil then
                extra_dose_base = extra_dose_base + specific_p
            end
        end

        if extra_dose.botanist_amulet_enabled then
            local consumable = data.botanist_amulet.consumable
            table.insert(materials, {
                name = consumable.name, alias = consumable.alias, qty = consumable.rate,
                price_name = consumable.name, price = consumable.price,
            })
        end
    else
        extra_dose_base = 0
    end

    -- Calculate the chance to duplicate the products
    local duplicate_product = opts.duplicate_product
    local duplicate_p = duplicate_product.base
    local brooch_probability = duplicate_product.brooch_probability
    if brooch_probability ~= nil then
        duplicate_p = duplicate_p + brooch_probability(tick)
    end
    -- If a multiplier is set, it is applied to the product's value for profit calculations
    -- Batch making of 5 potions with Herblore master cape generates one free potion every doubling boost activation
    if cape120_required then
        duplicate_p = duplicate_p / multiplier
    end
    local curr_product_p = (1 - extra_dose_base) * (1 + duplicate_p)
    local curr_product_qty = curr_product_p * multiplier

    -- Calculate the portion of four dose potions
    local four_dose_p = (extra_dose_base) * (1 + duplicate_p)
    local four_dose_available = four_dose_p > 0
    local four_dose_qty = four_dose_available and (four_dose_p * multiplier) or 0

    -- Some recipes may remain empty vials
    local remaining_vial = recipe.remaining_vial or {}
    local remaining_vial_qty = remaining_vial.qty or 0

    -- Calculate all quantities of three dose and four dose products to decant
    local products = content.products

    local main_product = decant_potion(recipe, category, {
        total_dose = curr_product_qty * product_dose + four_dose_qty * 4,
        total_vial = curr_product_qty + four_dose_qty + remaining_vial_qty,
    }, opts.product_decant, materials, products)

    if main_product == nil then
        -- No potions are decanted
        main_product = {
            name = name, alias = alias,
            qty = curr_product_qty,
            price_name = recipe.price_name ~= nil and recipe.price_name or name,
            price = recipe.price,
        }

        -- Currently only "Vial" from standard potions or primal extract will remain
        -- Add remaining vials to product list
        if remaining_vial_qty > 0 then
            local vials = get_vials(remaining_vial_qty, remaining_vial.category)
            table.insert(products, vials)
        end
    else
        -- All extra dose decanted
        four_dose_available = false
    end

    -- Add the three dose potions to the first place
    table.insert(products, 1, main_product)

    if four_dose_available then
        local product_name, product_price_name
        local four_dose = recipe.four_dose
        if four_dose ~= nil then
            product_name = four_dose
            product_price_name = four_dose
        else
            product_name = replace_dose_name(main_product.name, 3, 4)
            product_price_name = replace_dose_name(main_product.price_name, 3, 4)
        end

        -- Add the four dose potions to the second place
        table.insert(products, 2, {
            name = product_name, alias = alias, qty = four_dose_qty,
            price_name = product_price_name, price = recipe.price,
        })
    end

    return content
end

local function process_each_item(out, item, opts)
    out = out or {}

    if item.recipes ~= nil then
        for idx, r in ipairs(item.recipes) do
            local recipe = shallow_copy(r, shallow_copy(item))
            local content = process_each_recipe(recipe, opts, idx)
            if content ~= nil then
                table.insert(out, content)
            end
        end
    else
        local content = process_each_recipe(item, opts, 0)
        if content ~= nil then
            table.insert(out, content)
        end
    end

    return out
end

local function calculate_xp_and_bxp_used(xp_base, xp_boost, bxp_burn)
    --[[
        XP boost stacking, and dxp weekend effect

        Total exp gained (without Bonus Exp in skill) = 
        (BaseExp) * (1 + Category1) * ((1 + Category2) * (1 + Category3) + Category4)

        Total exp gained (with Bonus Exp in skill) = 
        (BaseExp) * (1 + Category1) * ((1 + Category2) * (1 + Category3) * (1 + (1 + Category5)) + Category4)
    --]]
    local boosted_xp_base = ceil(xp_base * xp_boost[1], XP_DP)

    local boosted_xp = ceil(boosted_xp_base * xp_boost[2], XP_DP)
    boosted_xp = ceil(boosted_xp * xp_boost[3], XP_DP)

    --[[
        BXP burned = 
        (BaseExp) * (1 + Category1) * (1 + Category2) * (1 + Category3) * (1 + Category5)
    --]]
    local bxp_used = ceil(boosted_xp * bxp_burn, XP_DP)

    boosted_xp = boosted_xp + ceil(boosted_xp_base * xp_boost[4], XP_DP)

    return boosted_xp, bxp_used
end

local function assign_no_xp_to_content(content)
    content.xp_per_iter = 0
    content.xp_with_bxp_per_iter = 0
    content.needed_iterations = 0
    content.total_xp = 0
end

local function assign_xp_to_content(content, xp_remaining, xp_per_iter, bxp_amount, bxp_per_iter)
    local xp_with_bxp_per_iter = xp_per_iter + bxp_per_iter
    content.xp_per_iter = xp_per_iter
    content.xp_with_bxp_per_iter = xp_with_bxp_per_iter

    if xp_remaining > 0 then
        local bxp_iterations = 0

        if bxp_per_iter > 0 then
            bxp_iterations = math.floor(bxp_amount / bxp_per_iter)
        end
        local total_xp_with_bxp = bxp_iterations * xp_with_bxp_per_iter

        -- Check if BXP amount exceeds required XP
        if total_xp_with_bxp >= xp_remaining then
            bxp_iterations = math.ceil(xp_remaining/xp_with_bxp_per_iter)
            content.needed_iterations = bxp_iterations
            content.total_xp = bxp_iterations * xp_with_bxp_per_iter
        else
            local no_bxp_iterations = math.ceil(math.max(xp_remaining - total_xp_with_bxp, 0) / xp_per_iter) -- number to make
            content.needed_iterations = no_bxp_iterations + bxp_iterations
            content.total_xp = no_bxp_iterations * xp_per_iter + total_xp_with_bxp
        end
    else
        content.needed_iterations = 0
        content.total_xp = 0
    end
end

local function calculate_needed_iterations(content, xp_remaining, bxp_burn, bxp_amount)
    local xp_base = content.xp_base
    if xp_base == 0 then
        assign_no_xp_to_content(content)
    else
        local xp_per_iter, bxp_per_iter = calculate_xp_and_bxp_used(xp_base, content.xp_boost, bxp_burn)
        assign_xp_to_content(content, xp_remaining, xp_per_iter, bxp_amount, bxp_per_iter)
    end
end

local function calculate_needed_iterations_with_raw_materials(content, xp_remaining, bxp_burn, bxp_amount)
    local xp_per_iter = 0
    local bxp_per_iter = 0
    for _, base_and_boost in ipairs(content.xp_base_boost) do
        local boosted_xp, bxp_used = calculate_xp_and_bxp_used(base_and_boost[1], base_and_boost[2], bxp_burn)
        xp_per_iter = xp_per_iter + boosted_xp
        bxp_per_iter = bxp_per_iter + bxp_used
    end

    if xp_per_iter == 0 then
        assign_no_xp_to_content(content)
    else
        assign_xp_to_content(content, xp_remaining, xp_per_iter, bxp_amount, bxp_per_iter)
    end
end

local function multiply_each_quantity(items, needed_iterations)
    local max_qty = 0
    for _, item in ipairs(items) do
        local qty = round(item.qty * needed_iterations, QTY_DP)
        item.qty = qty
        max_qty = max_digit(max_qty, qty, QTY_DP)
    end
    return max_qty
end

local function calculate_final_qty(content)
    local needed_iterations = content.needed_iterations
    -- Display cost and profit if there is no iterations
    if needed_iterations == 0 then
        needed_iterations = 1
    end

    local max_mat_qty = multiply_each_quantity(content.mats, needed_iterations)

    local max_product_qty = 0
    local products = content.products
    if products ~= nil then
        max_product_qty = multiply_each_quantity(products, needed_iterations)
    end

    return max_mat_qty, max_product_qty
end

local function calculate_total_cost(items)
    local total_cost = 0
    local max_unit_cost = 0
    for _, item in ipairs(items) do
        local item_cost = math.ceil(price_cal(item.price_name, item.qty, item.price))
        item.cost = item_cost
        total_cost = total_cost + item_cost
        max_unit_cost = max_digit(max_unit_cost, item_cost, PRICE_DP)
    end
    return math.ceil(total_cost), math.ceil(max_unit_cost)
end

local function calculate_cost_and_profit(content)
    local mat_total_cost, max_mat_cost = calculate_total_cost(content.mats)
    content.mat_total_cost = mat_total_cost

    local total_xp = content.total_xp
    -- Display coins per XP if there is no iterations
    if total_xp == 0 then
        total_xp = content.xp_per_iter
    end

    if total_xp > 0 then
        content.mat_cost_xp = round(mat_total_cost / total_xp, QTY_DP)
    end

    local max_product_value = 0
    local products = content.products
    if #products > 0 then
        local prod_total_cost
        prod_total_cost, max_product_value = calculate_total_cost(products)
        content.prod_total_cost = prod_total_cost

        local profit = prod_total_cost - mat_total_cost
        content.profit = profit

        if total_xp > 0 then
            content.profit_xp = round(profit / total_xp, QTY_DP)
        end
    end

    return max_mat_cost, max_product_value
end

local function calculate_steps_aux(content)
    local needed_iterations = content.needed_iterations
    -- Display ticks per actions if there is no iterations
    if needed_iterations == 0 then
        needed_iterations = 1
    end

    local total_tick = math.ceil(content.tick * needed_iterations)

    local max_qty = 0
    local steps = content.steps
    if steps ~= nil then
        for _, item in ipairs(steps) do
            local qty = round(item.qty * needed_iterations, QTY_DP)
            item.qty = qty
            max_qty = max_digit(max_qty, qty, QTY_DP)

            local tick = math.ceil(item.tick * needed_iterations)
            item.tick = tick
            total_tick = total_tick + tick
        end
    end

    content.tick = total_tick
    return max_qty
end

local function calculate_qty_and_price(content, col_max_values)
    local content_max_mat_qty, content_max_product_qty = calculate_final_qty(content)
    local content_max_mat_cost, content_max_product_value = calculate_cost_and_profit(content)
    local content_max_step_qty = calculate_steps_aux(content)

    col_max_values.step_qty = max_digit(col_max_values.step_qty, content_max_step_qty, QTY_DP)
    col_max_values.mat_qty = max_digit(col_max_values.mat_qty, content_max_mat_qty, QTY_DP)
    col_max_values.mat_cost = max_digit(col_max_values.mat_cost, content_max_mat_cost, PRICE_DP)
    col_max_values.product_qty = max_digit(col_max_values.product_qty, content_max_product_qty, QTY_DP)
    col_max_values.product_value = max_digit(col_max_values.product_value, content_max_product_value, PRICE_DP)
end

local function is_category_hide_product(categories)
    return #categories == 1 and categories[1] == "burner"
end

local function parse_show_profit(categories, show_profit, default)
    if is_category_hide_product(categories) then
        return false
    else
        return is_enabled(show_profit, default)
    end
end

local function parse_step_mode(mode, default)
    if mode == "Hidden" then
        return DISP_HIDDEN_MODE
    elseif mode == "Total" then
        return DISP_TOTAL_MODE
    elseif mode == "Item" then
        return DISP_ITEM_MODE
    elseif mode == "Quantity" then
        return DISP_QTY_MODE
    else
        return default
    end
end

local function parse_mat_mode(mode, default)
    if mode == "Item" then
        return DISP_ITEM_MODE
    elseif mode == "Quantity" then
        return DISP_QTY_MODE
    elseif mode == "Price" then
        return DISP_PRICE_MODE
    else
        return default
    end
end

local function parse_product_mode(categories, mode, default)
    if is_category_hide_product(categories) then
        return DISP_HIDDEN_MODE
    end

    if mode == "Hidden" then
        return DISP_HIDDEN_MODE
    elseif mode == "Item" then
        return DISP_ITEM_MODE
    elseif mode == "Quantity" then
        return DISP_QTY_MODE
    elseif mode == "Price" then
        return DISP_PRICE_MODE
    else
        return default
    end
end

local function get_col_length(mode, show_item_image)
    if mode == DISP_HIDDEN_MODE then
        return nil
    elseif mode == DISP_TOTAL_MODE then
        return 1
    end

    local cols = 1
    if show_item_image then
        cols = cols + 1
    end
    if mode == DISP_QTY_MODE then
        cols = cols + 1
    elseif mode == DISP_PRICE_MODE then
        cols = cols + 2
    end
    return cols
end

-- minimum 72px because of column title
local function get_col_width(max_number, dp, has_icon)
    -- number width + (padding + border width)
    local col_size = estimate_digit(max_number, dp) * 8.64 + 15
    if has_icon then
        col_size = col_size + 35
    end
    return math.max(72, col_size) .. 'px'
end

local function render_item_group_header(row, mode, show_item_image, title)
    if mode == DISP_HIDDEN_MODE then
        return
    end

    local cell = row:tag('th'):attr('colspan', get_col_length(mode, show_item_image)):wikitext(title)
    if mode == DISP_TOTAL_MODE then
        cell:attr('rowspan', 2)
    end
end

local function render_item_individual_header(row, disp, show_item_image, col_widths, price_title)
    local mode = disp.mode
    if mode == DISP_HIDDEN_MODE then
        return
    end

    if mode >= DISP_ITEM_MODE then
        row
            :tag('th'):wikitext('Item'):addClass('unsortable'):
            attr('colspan', show_item_image and 2 or 1)
    end

    if mode >= DISP_QTY_MODE then
        local width = disp.qty_width
        row
            :tag('th'):wikitext('Quantity'):addClass('unsortable')
            :css('min-width', width)
            :css('width', width)
    end

    if mode >= DISP_PRICE_MODE then
        local width = disp.price_width
        row
            :tag('th'):wikitext(price_title):addClass('unsortable')
            :css('min-width', width)
            :css('width', width)
    end
end

local function render_header(tbl, show_opts)
    local row_1 = tbl:tag('tr')
        :tag('th'):attr('rowspan', '2'):wikitext('Lvl')

    local show_item_image = show_opts.show_item_image

    row_1
        :tag('th'):attr({ rowspan = 2, colspan = show_item_image and 2 or nil }):wikitext('Recipe')

    row_1
        :tag('th'):attr('rowspan', '2'):wikitext('XP')
        :tag('th'):attr('rowspan', '2'):wikitext('Number')

    if show_opts.show_production_time then
        row_1
            :tag('th'):attr('rowspan', '2'):wikitext('Time')
    end

    local step_disp = show_opts.step_disp
    local step_mode = step_disp.mode
    render_item_group_header(row_1, step_mode, show_item_image, 'Steps')

    local mat_disp = show_opts.mat_disp
    render_item_group_header(row_1, mat_disp.mode, show_item_image, 'Materials')

    if show_opts.show_cost then
        row_1
            :tag('th'):attr('rowspan', '2'):wikitext('Total cost')
            :tag('th'):attr('rowspan', '2'):wikitext('Cost/XP')
    end

    local product_disp = show_opts.product_disp
    render_item_group_header(row_1, product_disp.mode, show_item_image, 'Products')

    if show_opts.show_profit then
        row_1
            :tag('th'):attr('rowspan', '2'):wikitext('Total value')
            :tag('th'):attr('rowspan', '2'):wikitext('Profit/Loss')
            :tag('th'):attr('rowspan', '2'):wikitext('Profit/XP')
    end

    local show_currency_image = show_opts.show_currency_image
    local row_2 = tbl:tag('tr')

    render_item_individual_header(row_2, step_disp, show_item_image)
    render_item_individual_header(row_2, mat_disp, show_item_image, show_opts.mat_col_widths, 'Cost')
    render_item_individual_header(row_2, product_disp, show_item_image, show_opts.product_col_widths, 'Value')
end

local function item_img(name)
    return string.format('[[File:%s.png|link=%s]]', name, name)
end

local function item_link(name)
    return string.format('[[%s]]', name)
end

local function format_method(method)
    if method ~= nil and method ~= '' then
        return string.format('<br /><i>(%s)</i>', method)
    else
        return ''
    end
end

local function render_na_cell(row, colspan)
    return row:tag('td')
        :attr('data-sort-value', 0)
        :attr('colspan', colspan)
        :wikitext('-')
end

local function render_cell(row, value, sort_value)
    return row:tag('td')
        :attr('data-sort-value', sort_value)
        :wikitext(value)
end

local function get_level_colour(level_required, show_opts)
    if level_required > show_opts.target_level then
        return 'table-bg-red'
    elseif level_required <= show_opts.curr_level then
        return 'table-bg-green'
    else
        return 'table-bg-yellow'
    end
end

local function render_item_name(row, content, show_item_image)
    local name = content.item_name
    local sort_name = content.item_alias .. content.recipe_idx
    if show_item_image then
        render_cell(row, item_img(name), sort_name):addClass('text-align-center')
    end

    local item_name = item_link(name)

    local content_multi = content.item_multi
    local item_multi = (content_multi and content_multi > 1) and (' × ' .. tostring(content_multi)) or ''
    item_name = item_name .. item_multi

    -- If it is improved recipe, append remarks of recipe
    if to_number(content.improved, 0) > 0 then
        item_name = item_name .. string.format('<br /><i>(Improved +%s recipe)</i>', content.improved)
    end

    -- If method specified, append remarks of method
    item_name = item_name .. format_method(content.method)

    -- If steps specified in raw materials, append remarks of steps
    if content.steps ~= nil then
        for _, step in ipairs(content.steps) do
            item_name = item_name .. format_method(step.method)
        end
    end

    render_cell(row, item_name, sort_name)
end

local function render_needed_iterations(row, needed_iterations)
    local number = round(needed_iterations)
    if number > 0 then
        render_cell(row, commas(number), number)
    else
        render_na_cell(row)
    end
end

local function first_row_css(i, type, disp)
    if i == 1 then
        local width = nil
        if type == QTY_COLUMN then
            width = disp.qty_width
        elseif type == PRICE_COLUMN then
            width = disp.price_width
        elseif type == ITEM_ICON_COLUMN then
            width = ITEM_ICON_WIDTH
        end

        return {
            ['min-width'] = width,
            width = width,
            ['box-sizing'] = 'border-box'
        }
    elseif i == 0 and type == ITEM_ICON_COLUMN then
        return {
            ['min-width'] = ITEM_ICON_WIDTH,
            width = ITEM_ICON_WIDTH,
            ['box-sizing'] = 'border-box'
        }
    else
        return {}
    end
end

local function render_item_row(row, item, i, disp, show_item_image, show_currency_image, is_rusty)
    if show_item_image then
        row:tag('td')
            :wikitext(item_img(item.name))
            :addClass("text-align-center")
            :css(first_row_css(i, ITEM_ICON_COLUMN, disp))
    end

    row:tag('td')
        :wikitext(item_link(item.name))

    local mode = disp.mode
    if mode >= DISP_QTY_MODE then
        row:tag('td')
            :wikitext(commas(item.qty))
            :css(first_row_css(i, QTY_COLUMN, disp))
    end

    if mode == DISP_PRICE_MODE then
        row:tag('td')
            :wikitext(item.cost > 0 and currency(item.cost, show_currency_image, is_rusty) or '-')
            :css(first_row_css(i, PRICE_COLUMN, disp))
    end
end

local function render_item_cell(row, contents, disp, show_item_image, show_currency_image, is_rusty)
    local mode = disp.mode
    if mode == DISP_HIDDEN_MODE then
        return
    end

    local content_length = #contents
    if content_length == 1 then
        render_item_row(row, contents[1], 0, disp, show_item_image, show_currency_image, is_rusty)
        return
    end

    local cols = get_col_length(mode, show_item_image)
    if content_length == 0 then
        render_na_cell(row, cols)
        return
    end

    local tbl = row
        :tag('td'):attr('colspan', cols):css('padding', 0)
        :tag('table'):addClass('wikitable')
        :css({ margin = 0, ['box-shadow'] = 'none', width = '100%', background = 'transparent' })

    for i, item in ipairs(contents) do
        local inner_row = tbl:tag('tr'):css('background', 'transparent')
        render_item_row(inner_row, item, i, disp, show_item_image, show_currency_image, is_rusty)
    end
end

local function render_time_cell(row, tick, show_production_time)
    if not show_production_time then
        return
    elseif tick ~= 0 then
        render_cell(row, lang:formatDuration(math.ceil(tick * 0.6), format_duration_table), tick)
    else
        render_na_cell(row)
    end
end

local function render_steps_cell(row, contents, disp, show_item_image)
    local mode = disp.mode
    if contents == nil then
        if mode == DISP_TOTAL_MODE then
            render_cell(row, 1):attr('colspan', get_col_length(mode, show_item_image))
        elseif mode ~= DISP_HIDDEN_MODE then
            render_na_cell(row, get_col_length(mode, show_item_image))
        end
    elseif mode == DISP_TOTAL_MODE then
        local number = #contents + 1
        render_cell(row, number):attr('colspan', get_col_length(mode, show_item_image))
    else
        render_item_cell(row, contents, disp, show_item_image)
    end
end

local function render_each_row(tbl, content, show_opts)
    local row = tbl:tag('tr')

    -- Allow for items with no level requirement
    render_cell(row, content.level):addClass(get_level_colour(content.level, show_opts))

    local show_item_image = show_opts.show_item_image
    render_item_name(row, content, show_item_image)

    render_cell(row, commas(round(content.xp_per_iter, 2)), content.xp_per_iter)

    render_needed_iterations(row, content.needed_iterations)

    render_time_cell(row, content.tick, show_opts.show_production_time)

    render_steps_cell(row, content.steps, show_opts.step_disp, show_item_image)

    local show_currency_image = show_opts.show_currency_image
    local rusty_icon = content.rusty

    render_item_cell(row, content.mats, show_opts.mat_disp, show_item_image, show_currency_image, rusty_icon)

    if show_opts.show_cost then
        local mat_total_cost = content.mat_total_cost
        if mat_total_cost > 0 then
            render_cell(row, currency(mat_total_cost, show_currency_image, rusty_icon), mat_total_cost)
        else
            render_na_cell(row)
        end

        local mat_cost_xp = content.mat_cost_xp
        if mat_cost_xp then
            render_cell(row, currency(mat_cost_xp, show_currency_image, rusty_icon), mat_cost_xp)
        else
            render_na_cell(row)
        end
    end

    render_item_cell(row, content.products, show_opts.product_disp, show_item_image, show_currency_image, rusty_icon)

    if show_opts.show_profit then
        local prod_total_cost = content.prod_total_cost
        if prod_total_cost ~= nil and prod_total_cost > 0 then
            render_cell(row, currency(prod_total_cost, show_currency_image, rusty_icon), prod_total_cost)
        else
            render_na_cell(row)
        end

        local profit = content.profit
        if profit ~= nil then
            render_cell(row, currency(profit, show_currency_image, rusty_icon), profit)
        else
            render_na_cell(row)
        end

        local profit_xp = content.profit_xp
        if profit_xp ~= nil then
            render_cell(row, currency(profit_xp, show_currency_image, rusty_icon), profit_xp)
        else
            render_na_cell(row)
        end
    end
end

local function parse_category_choices(args)
    local categories = {}
    local args_category_choice = args.category_choice
    if args_category_choice == "Single" and args.category ~= nil then
        local category = data.categories[args.category]
        if category ~= nil then
            categories = { category }
        end
    elseif args_category_choice == "Multiple" then
        for _, category in pairs(data.categories) do
            if is_enabled(args["categories_" .. category]) then
                table.insert(categories, category)
            end
        end
    elseif args_category_choice == "All" then
        for _, cat in pairs(data.all_categories_outside_daemonheim) do
            table.insert(categories, cat)
        end
        for _, cat in pairs(data.all_categories_in_daemonheim) do
            table.insert(categories, cat)
        end
    else
        local predefined_category_group = category_choice_groups[args_category_choice]
        if predefined_category_group ~= nil then
            categories = predefined_category_group
        end
    end
    return categories
end

local function parse_level_and_xp(level, xp, toggle, default_level)
    local parsed_level, parsed_xp
    if toggle == "Level" then
        parsed_level = to_number(level, default_level) -- Herblore level
        parsed_xp = xp_at_level(parsed_level, false)
    elseif toggle == "Experience" then
        parsed_xp = to_number(xp, 1) -- Herblore xp
        parsed_level = level_at_xp(parsed_xp, false)
    end

    return parsed_level, parsed_xp
end

local function calculate_remaining_xp(args)
    -- Translate goals into experience comparisons
    local curr_level, curr_xp = parse_level_and_xp(args.curr_level, args.curr_xp, args.curr_toggle, 1)
    local target_level, target_xp = parse_level_and_xp(args.target_level, args.target_xp, args.target_toggle, 1)

    local remaining = target_xp - curr_xp
    -- Set to 0 if current > target
    if remaining < 0 then
        remaining = 0
    end

    return remaining, curr_level, curr_xp, target_level, target_xp
end

local function is_affected(benefit, category)
    if benefit.affects == "all" then
        return true
    elseif benefit.affects == "specific" then
        return has_value(benefit.affected_category, category)
    elseif has_value(benefit.affects, category) then
        return true
    end

    return false
end

local function parse_xp_boost(category, args)
    --[[ 
        Category 1: Base exp boosts
        Examples: Perfect Juju Potions, Portables, Voice of Seren, Sprite Focus, Archaeologists Tea

        These boost base exp, meaning the boosts will not show up in the brackets after your exp drops.
        For example say excavating gave 100 base exp,
        and you gained Sprite Focus which gives +20% and drank Archaeologists Tea which gives another +50%,
        the exp drop will simply show '170 xp',
        it will NOT show '170 xp (70 bonus xp)'.

        These exp boosts stack multiplicatively with every other category of exp boost including Double Exp Live,
        mainly because those all act on base exp and Category 1 boosts boost base exp.
        So from the example above, during DXP Live,
        you would get 170 base exp plus 170 more exp from the Double Exp Live event and 
        this would show up as '340 xp (170 bonus xp)'.
    --]]
    local cat_1 = 1

    if is_enabled(args.portable) and is_affected(data.portable_xp, category) then
        cat_1 = cat_1 * (1 + data.portable_xp.b)
    end

    local perfect_juju_consumable
    local perfect_juju_type = args.perfect_juju
    if perfect_juju_type ~= nil and perfect_juju_type ~= "None" then
        local perfect_juju_herblore = data.perfect_juju_herblore
        if is_affected(perfect_juju_herblore, category) then
            cat_1 = cat_1 * (1 + perfect_juju_herblore.b)
            perfect_juju_consumable = perfect_juju_herblore.consumable[perfect_juju_type]
        end
    end

    if is_enabled(args.meilyr_hour) and is_affected(data.meilyr_hour, category) then
        cat_1 = cat_1 * (1 + data.meilyr_hour.b)
    end

    --[[ 
        Category 2: Exp boosts stack additively within category and multiplicatively with bonus exp
        Examples: Most ingame exp boosts fit in this category, including Skilling Outfits, 
        Pulse Core, Wisdom Aura, Wise Invention Perk,
        Battle of Monolith Exp Boost, Stone of Meditation.

        I haven't personally checked the following, 
        but I would think these also fit in this category: 
        Summoning Focus, Refer a Friend

        These exp boosts stack additively with others in this category, 
        and this total is then multiplicative with the base exp 
        that's already been modified by the Category 1 exp boosts 
        (meaning Category 1 and Category 2 are multiplicative with each other). 
        These exp boosts DO show up in the brackets after each exp drop, 
        and if you have Bonus Exp then the game applies all of these exp boosts and 
        then doubles that to find final exp value. 
        The amount of Bonus Exp that gets consumed will be the total final amount of exp gained, 
        minus the base exp after it's been modified by Category 1 boosts.
        
        For example say you had all of the following: 
        * Skilling Outfit (6%)
        * Pulse Core (10%)
        * Wisdom Aura (2.5%)
        * Wise perk (3%)
        * Battle of Monolith Bonus (10%)

        This adds together to give 6%+10%+2.5%+3%+10% = +31.5% bonus exp. 
        Let's say we do something that gives 1000 base exp. With the above bonus exp congifuration we'd get:
        
        1000x131.5% = 1315 exp and it will show up as '1315 xp (315 bonus xp)'
        If you had Bonus Exp in the skill, this entire 1315 amount gets doubled:
        1315x2 = 2630 exp and it will show up as '2630 xp (1630 bonus xp)'

        This will also consume 2630 - 1315 = 1315 Bonus Exp.
    --]]
    local cat_2 = 1

    if is_enabled(args.premier_artefact) and is_affected(data.premier_artefact, category) then
        cat_2 = cat_2 + data.premier_artefact.b
    end

    if is_affected(data.wise, category) then
        local wise_lvl = args.wise or "None"
        cat_2 = cat_2 + data.wise.b[wise_lvl]
    end

    local outfit_pcs = positive_number(args.outfit, 5) -- Number of outfit pieces
    if outfit_pcs > 0 and is_affected(data.outfit, category) then
        cat_2 = cat_2 + data.outfit.b[outfit_pcs]
    end

    local bik_manuscript_consumption_rate = 0
    local bik_strategy = args.bik_scripture
    if bik_strategy ~= nil and bik_strategy ~= "None" then
        if is_affected(bik_scripture, category) and
            (bik_strategy == "Flicking and switching every minute" or
                bik_strategy == "Always activated" and
                (not is_enabled(args.brooch) or
                    (is_enabled(args.brooch) and not is_affected(data.brooch, category)))) then
            cat_2 = cat_2 + bik_scripture.b[bik_strategy]
            bik_manuscript_consumption_rate = bik_scripture.consumable.rate[bik_strategy]
        end
    end

    if is_enabled(args.inspire) and is_affected(data.inspire, category) then
        cat_2 = cat_2 + data.inspire.b
    end

    if is_enabled(args.wisdom) and is_affected(data.wisdom, category) then
        cat_2 = cat_2 * (1 + data.wisdom.b)
    end

    if is_enabled(args.raf) and is_affected(data.raf, category) then
        cat_2 = cat_2 * (1 + data.raf.b)
    end

    local pulse_core = args.pulse_core or "None"
    if pulse_core ~= "None" and is_affected(data.pulse_core, category) then
        local pulse_bonus = data.pulse_core.b[pulse_core] or 0
        cat_2 = cat_2 * (1 + pulse_bonus)
    end

    local add_xp_boost = positive_number(args.add_xp_boost, math.huge) / 100 -- Additional XP boost
    if add_xp_boost > 0 then
        cat_2 = cat_2 + add_xp_boost
    end

    --[[ 
        Category 3: Exp boosts that stack multiplicatively within category and with bonus exp
        Example: Clan avatar, Torstol Incense Sticks

        You would think that the Clan Avatar boost would be in Category 2, 
        but for some reason the Clan Avatar is on a category on it's own 
        where it stacks multiplicatively with Category 2 boosts. 
        Otherwise it works the same as Category 2 boosts, where it does appear in the brackets, 
        gets doubled by Bonus Exp and stacks multiplicatively with Category 1 boosts. 
        In other words, Category 1, Category 2 and Category 3 all stack multiplicatively with each other and 
        these all stack multiplicatively with the +100% from Bonus Exp.
    --]]
    local cat_3 = 1

    if is_affected(data.avatar, category) then
        local avatar_percent = args.avatar or "None"
        cat_3 = cat_3 + data.avatar.b[avatar_percent]
    end

    local torsol_lvl = positive_number(args.torsol, 4)
    if torsol_lvl > 0 and is_affected(incense_torstol, category) then
        cat_3 = cat_3 * (1 + incense_torstol.b[torsol_lvl])
    else
        torsol_lvl = 0
    end

    --[[ 
        Category 4: Exp boosts that do not increase bonus Exp used
        Examples: Desert Pantheon Aura, Double Exp Live (or DXP), 
        the Mobile Preregistration +50% Exp Bonus, Skilling Week Exp Bonus (+50%)
        
        These exp boosts do not stack multiplicatively with Category 2 and 3 nor with Bonus Exp,
        they stack additively with these boosts. 
        However, Category 4 boosts do stack multiplicatively with Category 1 boosts 
        because those boosts increase base exp.
    --]]
    local cat_4 = 0

    if is_enabled(args.dxp) and is_affected(data.dxp, category) then
        cat_4 = data.dxp.b
    else
        -- They are all disabled during Double XP live
        if is_enabled(args.desert_pantheon) and is_affected(data.desert_pantheon, category) then
            cat_4 = cat_4 + data.desert_pantheon.b
        end

        local knowledge_bomb = args.knowledge_bomb or "None"
        if knowledge_bomb ~= "None" and is_affected(data.knowledge_bomb, category) then
            local bomb_bonus = data.knowledge_bomb.b[knowledge_bomb] or 0
            cat_4 = cat_4 + bomb_bonus
        end
    end

    return {
        stack = { cat_1, cat_2, cat_3, cat_4 },
        bik_manuscript_consumption_rate = bik_manuscript_consumption_rate,
        perfect_juju_consumable = perfect_juju_consumable,
        torsol_enabled = torsol_lvl > 0
    }
end

local function parse_bxp(category, args)
    if not is_enabled(args.bxp) or not is_affected(data.bxp, category) then
        return 0, 0
    end

    local bxp_amount = positive_number(args.bxp_amount, 200000000)
    if bxp_amount <= 0 then
        return 0, 0
    end

    local bxp_burn = data.bxp.b

    -- Establish any bonus XP burn rate
    --[[
        Category 5: Increase bonus exp burn rate
        Example: Cinder Core
        
        Cinder Cores increase the amount of bonus exp that gets consumed, which increases the exp that you'll get.
    --]]
    local cinder_core = args.cinder_core or "None"
    if cinder_core ~= "None" and is_affected(data.cinder_core, category) then
        local cinder_bonus = data.cinder_core.b[cinder_core] or 0
        bxp_burn = bxp_burn + cinder_bonus
    end

    -- Bonus XP boost% (burn rate), Bonus XP amount
    return bxp_burn, bxp_amount
end

local function no_pocket_switch_brooch()
    return data.brooch.p
end

local function pocket_switch_bik_and_brooch(tick)
    local potion_per_minute = 60 / tick
    return data.brooch.p * (potion_per_minute - 1) / potion_per_minute
end

local function parse_duplicate_product(category, args)
    -- duplicate product
    local duplicate_p = 0
    local brooch_probability = nil
    if is_enabled(args.portable) and is_affected(data.portable_extra, category) then
        duplicate_p = duplicate_p + data.portable_extra.p

        if is_enabled(args.brooch) then
            local bik_strategy = args.bik_scripture
            if bik_strategy == "Flicking and switching every minute" then
                brooch_probability = pocket_switch_bik_and_brooch
            elseif bik_strategy == "None" then
                brooch_probability = no_pocket_switch_brooch
            end
        end
    end

    if is_enabled(args.modified_mask) and is_affected(data.modified_mask, category) then
        duplicate_p = duplicate_p + data.modified_mask.p
    end

    return {
        base = duplicate_p,
        brooch_probability = brooch_probability
    }
end

local function parse_3_dose_to_4_dose(category, args)
    -- 3 doses to 4 doses
    local base_p = 0

    local factory_pcs = positive_number(args.factory, 5) -- Number of factory outfit pieces
    if factory_pcs >= 3 and is_affected(data.factory_3, category) then
        base_p = base_p + data.factory_3.p
    end

    local botanist_amulet_enabled = is_enabled(args.botanist_amulet)
    local botanist_amulet = data.botanist_amulet
    if botanist_amulet_enabled and is_affected(botanist_amulet, category) then
        base_p = base_p + botanist_amulet.p
    end

    local has_specific = false
    local specific_potions = {}
    if is_enabled(args.desert_4) and is_affected(data.desert_4, category) then
        has_specific = true
        local specific_p = data.desert_4.p
        -- desert 4 amulet and botanist's amulet are both in the same slot and they are both additive bonus
        if botanist_amulet_enabled and is_affected(botanist_amulet, category) then
            specific_p = specific_p - botanist_amulet.p
        end

        for _, potion in ipairs(data.desert_4.potions) do
            specific_potions[potion] = specific_p
        end
    end

    if is_enabled(args.morytania_4) and is_affected(data.morytania_4, category) then
        has_specific = true
        local specific_p = data.morytania_4.p
        for _, potion in ipairs(data.morytania_4.potions) do
            specific_potions[potion] = specific_p
        end
    end

    if is_enabled(args.envenomed) and is_affected(data.envenomed, category) then
        has_specific = true
        local specific_p = data.envenomed.p
        for _, potion in ipairs(data.envenomed.potions) do
            specific_potions[potion] = specific_p
        end
    end

    return {
        base = base_p,
        has_specific = has_specific,
        potions = specific_potions,
        botanist_amulet_enabled = botanist_amulet_enabled,
    }
end

-- Currently it considers scroll of cleansing only
-- and shares the probability of saving time
-- 10% saving one ingredient and one tick
local function parse_save_ingredient(category, args)
    -- save ingredient
    local save_ingredient = 0

    if is_enabled(args.soc) and is_affected(data.soc, category) then
        save_ingredient = data.soc.p
    end

    return save_ingredient
end

local function parse_clean_herb_xp_bonus(category, args)
    -- cleaning herb XP bonus
    local unfinished_xp_bonus = { enabled = false }

    local factory_pcs = positive_number(args.factory, 5)
    if factory_pcs >= 5 and is_affected(data.factory_5, category) then
        unfinished_xp_bonus.enabled = true
        unfinished_xp_bonus.potions = data.factory_5.b
    end

    return unfinished_xp_bonus
end

local function parse_decant_dose(amount)
    local decanting = positive_number(amount, 6)

    --[[
        only accepts decanting 1-dose to 4-dose potions
        1 => 1 dose decanting,
        2 => 2 dose decanting
        3 => 3 dose decanting,
        4 => 4 dose decanting,
        6 => 6 dose potion flask decanting
    --]]
    if decanting == 0 or decanting == 5 then
        return nil
    else
        return decanting
    end
end

local function parse_decant_potion_opts(type, dose_fixed, dose_restriction, profitable_type, direction)
    if type == nil then
        return false
    end

    type = type:lower()

    if type == "fixed" then
        dose_fixed = parse_decant_dose(dose_fixed)
        if dose_fixed ~= nil then
            return { type = "fixed", dose = dose_fixed, direction = direction }
        end
    elseif type == "profitable" then
        local restriction = profitable_dose_restriction[dose_restriction]
        if restriction ~= nil then
            return { type = profitable_type, min = restriction[1], max = restriction[2], direction = direction }
        else
            return { type = profitable_type, min = 1, max = 4, direction = direction }
        end
    end

    return false
end

local function parse_decant_potion_product(args)
    return parse_decant_potion_opts(args.product_decant_type, args.product_decant_dose_fixed,
        args.product_decant_dose_restriction, "highest", "to")
end

local function parse_decant_potion_material(args)
    return parse_decant_potion_opts(args.material_decant_type, args.material_decant_dose_fixed,
        args.material_decant_dose_restriction, "lowest", "from")
end

local function parse_opts_by_category(category, args, is_raw_materials)
    return {
        -- independent of category
        product_decant = parse_decant_potion_product(args),
        material_decant = parse_decant_potion_material(args),
        cape120_enabled = is_enabled(args.cape120),
        level_restriction = parse_level_restriction(args, is_raw_materials),
        use_ingredient_set = parse_use_ingredient_set(args),
        -- determined by category
        xp_boost = parse_xp_boost(category, args),
        duplicate_product = parse_duplicate_product(category, args),
        extra_dose = parse_3_dose_to_4_dose(category, args),
        save_ingredient = parse_save_ingredient(category, args),
        save_tick = parse_save_ingredient(category, args),
        unfinished_xp_bonus = parse_clean_herb_xp_bonus(category, args),
        instant_clean_herb = is_enabled(args.cape99) and is_affected(data.cape99, category),
        product_filter = parse_product_tradability(category, args),
        material_filter = parse_material_tradability(category, args),
    }
end

local function process_items_per_category_choices(category_choices, args)
    local contents = {}

    local opts_by_category = {}
    for _, category_choice in ipairs(category_choices) do
        for _, item in pairs(data[category_choice]) do
            local category = item_category_table[item.alias]
            local opts = opts_by_category[category]
            if opts == nil then
                opts = parse_opts_by_category(category, args, false)
                opts_by_category[category] = opts
            end

            process_each_item(contents, item, opts)
        end
    end

    return contents
end

local function replace_raw_material_mats(content_mats, start_idx, raw_item_mats, ratio)
    local item_count = #raw_item_mats
    for i = #content_mats, start_idx + 1, -1 do
        content_mats[i + item_count - 1] = content_mats[i]
    end

    for i = 1, item_count do
        local mat = raw_item_mats[i]
        mat.qty = mat.qty * ratio
        content_mats[start_idx + i - 1] = mat
    end
end

local function add_raw_material_products(content_products, raw_item_products, ratio)
    for i = 2, #raw_item_products do
        local prod = raw_item_products[i]
        prod.qty = prod.qty * ratio
        table.insert(content_products, prod)
    end
end

local function add_raw_material_xp(content_xp_base_boost, raw_xp_base, raw_xp_boost, ratio)
    table.insert(content_xp_base_boost, { raw_xp_base * ratio, raw_xp_boost })
end

local function add_raw_material_step(steps, content, qty)
    table.insert(steps, {
        name = content.item_name,
        alias = content.item_alias,
        level = content.level,
        method = content.method,
        tick = content.tick,
        qty = qty,
    })
end

local function replace_content_with_raw_materials(contents, content, raw_material_items_func, get_raw_material_opts_func)
    local content_mats = content.mats
    local content_products = content.products
    local content_xp_base_boost = content.xp_base_boost
    local content_steps = content.steps
    local content_recipe_idx = content.recipe_idx

    local content_mat_idx = 1
    while content_mat_idx <= #content_mats do
        local curr_mat = content_mats[content_mat_idx]
        local raw_material_item = raw_material_items_func(curr_mat.alias)
        if raw_material_item == nil then -- or curr_mat.category == "consumable" then
            -- Not found appropriate materials
            content_mat_idx = content_mat_idx + 1
        else
            local opts = get_raw_material_opts_func(raw_material_item)
            local raw_material_contents = process_each_item({}, raw_material_item, opts)

            local raw_material_count = #raw_material_contents

            local content_clone
            if raw_material_count > 1 then
                content_clone = deep_copy(content)
            elseif raw_material_count == 0 then
                -- Being filtered
                content_mat_idx = content_mat_idx + 1
            end

            local curr_mat_qty = curr_mat.qty
            for raw_material_idx, raw_content in ipairs(raw_material_contents) do
                local raw_products = raw_content.products
                -- Main product is put in the first position
                local curr_ratio = curr_mat_qty / raw_products[1].qty

                if raw_material_idx == 1 then
                    replace_raw_material_mats(content_mats, content_mat_idx, raw_content.mats, curr_ratio)
                    add_raw_material_products(content_products, raw_products, curr_ratio)
                    add_raw_material_xp(content_xp_base_boost, raw_content.xp_base, raw_content.xp_boost, curr_ratio)
                    add_raw_material_step(content_steps, raw_content, curr_mat_qty)
                    content.recipe_idx = content_recipe_idx + raw_content.recipe_idx
                elseif raw_material_count > 1 then
                    local content_branch = (raw_material_idx == raw_material_count) and
                        content_clone or deep_copy(content_clone)

                    replace_raw_material_mats(content_branch.mats, content_mat_idx, raw_content.mats, curr_ratio)
                    add_raw_material_products(content_branch.products, raw_products, curr_ratio)
                    add_raw_material_xp(content_branch.xp_base_boost,
                        raw_content.xp_base, raw_content.xp_boost, curr_ratio
                    )
                    add_raw_material_step(content_branch.steps, raw_content, curr_mat_qty)
                    content_branch.recipe_idx = content_recipe_idx + raw_content.recipe_idx

                    table.insert(contents, content_branch)
                end
            end
        end
    end
end

local function is_keep_original_material(arg)
    return arg ~= nil and arg ~= "Keep original"
end

local function is_enabled_raw_material_replacement(args)
    local herb_potion_from = args.herb_potion_from
    if herb_potion_from ~= nil and herb_potion_replacement_category_table[herb_potion_from] ~= nil then
        return true
    end

    if is_keep_original_material(args.primal_extract_from) or
        is_keep_original_material(args.primal_pulp_from) or
        is_keep_original_material(args.adrenaline_from) or
        is_keep_original_material(args.ground_from) or
        is_keep_original_material(args.water_from) or
        is_keep_original_material(args.coconut_from) then
        return true
    end

    return false
end

local function parse_raw_material_source(args)
    local raw_material_source = {}

    local primal_extract_from = args.primal_extract_from
    if is_keep_original_material(primal_extract_from) then
        local primal = data.primal[primal_extract_from]
        raw_material_source[primal.alias] = primal
    end

    local primal_pulp_from = args.primal_pulp_from
    if is_keep_original_material(primal_pulp_from) then
        local primal_pulp = data.primal_pulp
        if primal_pulp_from == "Most yield per primal fruit" then
            local pulp = primal_pulp["Golden dragonfruit"]
            raw_material_source[pulp.alias] = pulp
        elseif primal_pulp_from == "Most profitable primal fruit" then
            local lowest_cost = math.huge
            local lowest_pulp
            for _, pulp in pairs(primal_pulp) do
                local fruit = pulp.mats[1]
                local cost = price_cal(fruit.name, fruit.qty, fruit.price) / pulp.multiplier
                if cost < lowest_cost then
                    lowest_cost = cost
                    lowest_pulp = pulp
                end
            end
            raw_material_source[lowest_pulp.alias] = lowest_pulp
        else
            local pulp = primal_pulp[primal_pulp_from]
            raw_material_source[pulp.alias] = pulp
        end
    end

    if is_keep_original_material(args.adrenaline_from) then
        local adrenaline = data.adrenaline["Adrenaline crystal"]
        raw_material_source[adrenaline.alias] = adrenaline
    end

    local ground_from = args.ground_from
    if is_keep_original_material(ground_from) then
        local recipes
        if ground_from == "Manual grinding" then
            recipes = data.grinding
        elseif ground_from == "Telekinetic Grind" then
            recipes = data.telekinetic_grind
        end

        for _, recipe in pairs(recipes) do
            raw_material_source[recipe.alias] = recipe
        end
    end

    local water_from = args.water_from
    if is_keep_original_material(water_from) then
        local recipes
        if water_from == "Manual filling" then
            recipes = data.manual_filling
        elseif water_from == "Humidify" then
            recipes = data.humidify
        end

        for _, recipe in pairs(recipes) do
            raw_material_source[recipe.alias] = recipe
        end
    end

    local coconut_from = args.coconut_from
    if is_keep_original_material(args.coconut_from) then
        local coconut = data.coconut[coconut_from]
        raw_material_source[coconut.alias] = coconut
    end

    return raw_material_source
end

local raw_material_includes = {
    ["Tradable potions"] = is_item_untradable,
}

local function parse_herb_potion_replacement_source(herb_potion_from, category)
    local sources_selection = {}

    if herb_potion_from == nil then
        return sources_selection
    end

    local herb_potion_replacement_sources = herb_potion_replacement_category_table[herb_potion_from]
    if herb_potion_replacement_sources == nil then
        return sources_selection
    end

    local herb_potion_replacement_categories = herb_potion_replacement_sources[category]
    if herb_potion_replacement_categories == nil then
        return sources_selection
    end

    local includes = raw_material_includes[herb_potion_from]
    for _, source_cat in pairs(herb_potion_replacement_categories) do
        for _, item in pairs(data[source_cat]) do
            if includes == nil or includes(item) then
                sources_selection[item.alias] = item
            end
        end
    end

    return sources_selection
end

local function replace_raw_materials_in_contents(contents, args)
    local raw_material_opts = {}
    local function get_raw_materials_opts(raw_material_item)
        local mat_category = item_category_table[raw_material_item.alias]
        local mat_opts = raw_material_opts[mat_category]
        if mat_opts == nil then
            mat_opts = parse_opts_by_category(mat_category, args, true)
            raw_material_opts[mat_category] = mat_opts
        end

        local opts = shallow_copy(mat_opts)
        -- override decanting if it is a potion
        opts.product_decant = parse_decant_potion_opts("fixed", raw_material_item.dose, "to")

        return opts
    end

    local herb_potion_replacement_sources = {}
    local raw_material_source = parse_raw_material_source(args)
    local herb_potion_from = args.herb_potion_from
    local function get_raw_material_source(category)
        local herb_potion_source = herb_potion_replacement_sources[category]
        if herb_potion_source == nil then
            herb_potion_source = parse_herb_potion_replacement_source(herb_potion_from, category)
            herb_potion_replacement_sources[category] = herb_potion_source
        end

        return function(item_name)
            return herb_potion_source[item_name] or raw_material_source[item_name]
        end
    end

    for _, content in ipairs(contents) do
        local get_raw_material_items = get_raw_material_source(content.category)
        if content.xp_base_boost == nil then
            content.xp_base_boost = { { content.xp_base, content.xp_boost } }
        end
        if content.steps == nil then
            content.steps = {}
        end

        replace_content_with_raw_materials(contents, content, get_raw_material_items, get_raw_materials_opts)
    end
end

local function get_sorting_weighting(alias, sorting_table, default)
    if alias ~= nil then
        local weighting = sorting_table[alias]
        if weighting ~= nil then
            return weighting
        end
    end

    local category = item_category_table[alias]
    if category ~= nil then
        local weighting = sorting_table[category]
        if weighting ~= nil then
            return weighting
        end
    end
    return default
end

local function item_sorter(left, right, sorting_table, max_sorting_weighting)
    local l_alias = left.alias
    local r_alias = right.alias
    local l_weighting = get_sorting_weighting(l_alias, sorting_table, max_sorting_weighting)
    local r_weighting = get_sorting_weighting(r_alias, sorting_table, max_sorting_weighting)

    if l_weighting == r_weighting then
        local l_dose = left.dose or 0
        local r_dose = right.dose or 0
        if l_dose == r_dose then
            return strip_potion_suffix(l_alias) < strip_potion_suffix(r_alias)
        else
            return l_dose < r_dose
        end
    else
        return l_weighting < r_weighting
    end
end

local function material_sorter(left, right)
    return item_sorter(left, right, material_sorting_table, material_max_sorting_weighting)
end

local function product_sorter(left, right)
    return item_sorter(left, right, product_sorting_table, product_max_sorting_weighting)
end

local function step_sorter(left, right)
    local l_alias = left.alias
    local r_alias = right.alias
    local l_weighting = get_sorting_weighting(l_alias, step_sorting_table, step_max_sorting_weighting)
    local r_weighting = get_sorting_weighting(r_alias, step_sorting_table, step_max_sorting_weighting)

    if l_weighting == r_weighting then
        local l_level = left.level
        local r_level = right.level
        if l_level == r_level then
            return l_alias < r_alias
        else
            return l_level < r_level
        end
    else
        return l_weighting < r_weighting
    end
end

local function merge_and_sort_items(items, sorter)
    local merged = {}
    for _, item in ipairs(items) do
        local name = item.name
        local merged_item = merged[name]
        if merged_item then
            merged_item.qty = merged_item.qty + item.qty
        else
            merged[name] = item
        end
    end

    local sorted = {}
    for _, v in pairs(merged) do
        table.insert(sorted, v)
    end

    table.sort(sorted, sorter)

    return sorted
end

local function sort_content(left, right)
    if left.level ~= right.level then
        return left.level < right.level
    end

    if left.item_alias ~= right.item_alias then
        return left.item_alias < right.item_alias
    end

    return left.recipe_idx < right.recipe_idx
end

--[=[ display_xp
-- Creates a text string output for the goal calculations
-- Inputs:
--      params           Incoming parameters to generate string
--        - remaining    Experience needed for goal
--        - target_xp    Expected experience
--        - target_lv    Expected level
--        - curr_xp      Current experience
--        - curr_lv      Current level
-- Returns:
--      msg     String created from params
--          -   this may be appended with a warning specifically for flatpacks
--]=]
local function display_xp(params)
    local remaining = params.remaining
    local target_xp = params.target_xp
    local target_lv = params.target_lv
    local curr_xp   = params.curr_xp
    local curr_lv   = params.curr_lv

    local msgtxt = "To train Herblore from " ..
        commas(curr_xp) .. " experience (level " .. curr_lv .. ") to " ..
        commas(target_xp) .. " experience (level " .. target_lv .. "), " ..
        commas(remaining) .. " experience is required."

    local msg = mw.html.create('p')
        :css({ ['font-size'] = "1.1em", ['font-weight'] = "bold" })
        :wikitext(msgtxt)

    return tostring(msg)
end

function p.main(frame)
    local args = frame:getParent().args

    local xp_remaining, curr_level, curr_xp, target_level, target_xp = calculate_remaining_xp(args)

    local category_choices = parse_category_choices(args)
    local contents = process_items_per_category_choices(category_choices, args)

    local col_max_values = { step_qty = 0, mat_qty = 0, mat_cost = 0, product_qty = 0, product_value = 0 }
    local enabled_raw_material_replacement = is_enabled_raw_material_replacement(args)
    if not enabled_raw_material_replacement then
        for _, content in ipairs(contents) do
            local bxp_burn, bxp_amount = parse_bxp(content.category, args)
            decant_potion_in_materials(content.material_decant, content.mats, content.products)
            calculate_needed_iterations(content, xp_remaining, bxp_burn, bxp_amount)

            content.mats = merge_and_sort_items(content.mats, material_sorter)
            content.products = merge_and_sort_items(content.products, product_sorter)

            calculate_qty_and_price(content, col_max_values)
        end
    else
        replace_raw_materials_in_contents(contents, args)

        for _, content in ipairs(contents) do
            local bxp_burn, bxp_amount = parse_bxp(content.category, args)
            decant_potion_in_materials(content.material_decant, content.mats, content.products)
            calculate_needed_iterations_with_raw_materials(content, xp_remaining, bxp_burn, bxp_amount)

            content.mats = merge_and_sort_items(content.mats, material_sorter)
            content.products = merge_and_sort_items(content.products, product_sorter)
            content.steps = merge_and_sort_items(content.steps, step_sorter)

            calculate_qty_and_price(content, col_max_values)
        end
    end

    table.sort(contents, sort_content)

    local show_currency_image = is_enabled(args.show_currency_image, true)
    local show_opts = {
        curr_level = curr_level,
        target_level = target_level,
        show_currency_image = show_currency_image,
        show_item_image = is_enabled(args.show_item_image, true),
        show_production_time = is_enabled(args.show_production_time, false),
        show_cost = is_enabled(args.show_cost, true),
        show_profit = parse_show_profit(category_choices, args.show_profit, true),
        step_disp = {
            mode = parse_step_mode(args.step_mode, DISP_HIDDEN_MODE),
            qty_width = get_col_width(col_max_values.step_qty, QTY_DP)
        },
        mat_disp = {
            mode = parse_mat_mode(args.mat_mode, DISP_QTY_MODE),
            qty_width = get_col_width(col_max_values.mat_qty, QTY_DP),
            price_width = get_col_width(col_max_values.mat_cost, PRICE_DP, show_currency_image)
        },
        product_disp = {
            mode = parse_product_mode(category_choices, args.product_mode, DISP_HIDDEN_MODE),
            qty_width = get_col_width(col_max_values.product_qty, QTY_DP),
            price_width = get_col_width(col_max_values.product_value, PRICE_DP, show_currency_image)
        },
    }

    local tbl = mw.html.create('table'):addClass('wikitable sortable alternating-rows sticky-header')
    render_header(tbl, show_opts)

    for _, content in ipairs(contents) do
        render_each_row(tbl, content, show_opts)
    end

    local message = display_xp {
        remaining = xp_remaining,
        target_lv = target_level, target_xp = target_xp,
        curr_lv = curr_level, curr_xp = curr_xp
    }

    return tostring(message) .. tostring(tbl)
end

return p