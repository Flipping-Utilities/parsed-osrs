local recipe_utils = require("Module:Skill calc/recipeUtils")
local experience = require("Module:Experience")
local get_args = require("Module:Arguments").getArgs
local prices = mw.loadJsonData("Module:GEPrices/data.json")
local volumes = mw.loadJsonData("Module:GEVolumes/data.json")
local limits = mw.loadJsonData("Module:GELimits/data.json")

local TICKS_PER_HOUR = 6000
local INVENTORY_SLOTS = 28
local BANK_TICKS = 1
local DAILY_BUY_WINDOWS = 6
local VOLUME_SHARE = 0.5
local MAX_MATERIALS_GP_PER_HOUR = 100000000

local function fletching_recipe_names()
    local arrowhead_materials = {
        "Bronze", "Iron", "Steel", "Mithril", "Adamant", "Rune", "Broad",
        "Orikalkum", "Dragon", "Necronium", "Bane", "Elder rune", "Dark",
    }
    local bolt_materials = {
        "Bronze", "Iron", "Steel", "Mithril", "Adamant", "Rune",
        "Orikalkum", "Necronium", "Bane", "Elder rune", "Primal",
    }
    local tipped_bolt_gems = { "Opal", "Jade", "Pearl", "Topaz", "Sapphire", "Emerald", "Ruby", "Diamond", "Onyx" }
    local dart_materials = { "Bronze", "Iron", "Steel", "Mithril", "Adamant", "Rune", "Dragon" }
    local bow_materials = { "Oak", "Willow", "Maple", "Acadia", "Yew", "Magic", "Elder", "Eternal magic" }

    local stackable = {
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
        "Broad-tipped bolts",
        "Ascension bolts",
        "Fragment bolts",
        "Dragon bolts",
        "Ascendri bolts",
    }
    for _, metal in ipairs(arrowhead_materials) do
        table.insert(stackable, metal .. " arrow")
    end
    for _, metal in ipairs(bolt_materials) do
        table.insert(stackable, metal .. " bolts")
    end
    for _, gem in ipairs(tipped_bolt_gems) do
        table.insert(stackable, gem .. " bolts")
    end
    for _, metal in ipairs(dart_materials) do
        table.insert(stackable, metal .. " dart")
        table.insert(stackable, "Off-hand " .. string.lower(metal) .. " dart")
    end

    local banked = { "Shortbow", "Longbow" }
    for _, wood in ipairs(bow_materials) do
        table.insert(banked, wood .. " shortbow")
        table.insert(banked, wood .. " longbow")
    end

    return stackable, banked
end

local function fletching_recipes()
    local stackable, banked = fletching_recipe_names()
    local recipes = recipe_utils.single_recipes("Fletching", recipe_utils.concat(stackable, banked))
    for index, recipe in ipairs(recipes) do
        if index > #stackable then
            local material_count = 0
            for _, material in pairs(recipe.materials) do
                material_count = material_count + material.count
            end
            recipe.batch_size = math.floor(INVENTORY_SLOTS / material_count)
            recipe.overhead_ticks = BANK_TICKS
        end
    end
    return recipes
end

local skill_recipes = {
    Fletching = fletching_recipes,
}

---@class Method
---@field name string
---@field level integer
---@field xp number
---@field ticks number
---@field gp number             net cost of one action
---@field materials_gp number   material cost of one action
---@field output_count integer
---@field materials table<string, { count: number, priced: boolean }>
---@field batch_size integer?   actions between banking, nil if none
---@field overhead_ticks integer?

---@param method Method
---@return number
local function xp_per_hour(method)
    if method.batch_size then
        local batch_ticks = method.batch_size * method.ticks + method.overhead_ticks
        return method.xp * method.batch_size * TICKS_PER_HOUR / batch_ticks
    end
    return method.xp * TICKS_PER_HOUR / method.ticks
end

---@param method Method
---@return number
local function actions_per_hour(method)
    return xp_per_hour(method) / method.xp
end

---@return Method
local function method_from_recipe(recipe)
    if not recipe.ticks then
        error("No tick data for " .. recipe.name)
    end
    local materials_gp = 0
    for name, material in pairs(recipe.materials) do
        if material.priced then
            materials_gp = materials_gp + material.count * prices[name]
        end
    end
    local product_gp = 0
    if recipe.product_priced then
        product_gp = recipe.output_count * prices[recipe.name]
    end
    return {
        name = recipe.name,
        level = recipe.level,
        xp = recipe.xp,
        ticks = recipe.ticks,
        batch_size = recipe.batch_size,
        overhead_ticks = recipe.overhead_ticks,
        gp = materials_gp - product_gp,
        materials_gp = materials_gp,
        output_count = recipe.output_count,
        materials = recipe.materials,
    }
end

---@param method Method
---@return boolean
local function tradeable_filter(method)
    for _, material in pairs(method.materials) do
        if not material.priced then
            return false
        end
    end
    return true
end

---@param method Method
---@return boolean
local function buy_limit_filter(method)
    local actions = actions_per_hour(method)
    for name, material in pairs(method.materials) do
        local available = math.min(DAILY_BUY_WINDOWS * (limits[name] or 0), VOLUME_SHARE * (volumes[name] or 0))
        if actions * material.count > available then
            return false
        end
    end
    return true
end

---@param method Method
---@return boolean
local function capital_filter(method)
    return actions_per_hour(method) * method.materials_gp <= MAX_MATERIALS_GP_PER_HOUR
end

local method_filters = { tradeable_filter, buy_limit_filter, capital_filter }

local function methods_from_recipes(recipes)
    local methods = {}
    for _, recipe in ipairs(recipes) do
        table.insert(methods, method_from_recipe(recipe))
    end
    for _, filter in ipairs(method_filters) do
        local kept = {}
        for _, method in ipairs(methods) do
            if filter(method) then
                table.insert(kept, method)
            end
        end
        methods = kept
    end
    return methods
end

local function best_method(methods, level, gp_per_hour)
    local best, best_cost
    for _, method in ipairs(methods) do
        if method.level <= level then
            local cost = method.gp / method.xp + gp_per_hour / xp_per_hour(method)
            if not best_cost or cost < best_cost then
                best, best_cost = method, cost
            end
        end
    end
    if not best then
        error("No method available at level " .. level)
    end
    return best
end

local function plan(methods, start_level, end_level, gp_per_hour)
    local steps = {}
    for level = start_level, end_level - 1 do
        local method = best_method(methods, level, gp_per_hour)
        local step = steps[#steps]
        if step and step.method == method then
            step.last = level + 1
        else
            table.insert(steps, { method = method, first = level, last = level + 1 })
        end
    end
    for _, step in ipairs(steps) do
        local xp = experience._xp_at_level(step.last) - experience._xp_at_level(step.first)
        step.actions = math.ceil(xp / step.method.xp)
    end
    return steps
end

local function render(steps)
    local result = mw.html.create("table"):addClass("wikitable")
    local header = result:tag("tr")
    for _, title in ipairs({ "Method", "Levels", "Produced", "Cost (gp)", "gp/xp", "xp/hour", "Hours" }) do
        header:tag("th"):wikitext(title)
    end
    for _, step in ipairs(steps) do
        local method = step.method
        local rate = xp_per_hour(method)
        local cells = {
            "[[" .. method.name .. "]]",
            step.first .. "–" .. step.last,
            step.actions * method.output_count,
            step.actions * method.gp,
            string.format("%.1f", method.gp / method.xp),
            math.floor(rate),
            string.format("%.1f", step.actions * method.xp / rate),
        }
        local row = result:tag("tr")
        for _, cell in ipairs(cells) do
            row:tag("td"):wikitext(cell)
        end
    end
    return tostring(result)
end

local function main(frame)
    local args = get_args(frame)
    local recipes = skill_recipes[args.skill]()
    local methods = methods_from_recipes(recipes)
    local steps = plan(methods, tonumber(args.start), tonumber(args["end"]), tonumber(args.gp_per_hour))
    return render(steps)
end

return {
    main = main,
}