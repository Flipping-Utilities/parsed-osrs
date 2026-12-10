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
local HIGH_VOLUME_SHARE = 0.15
local HIGH_VOLUME_HOURS = 0.5
local HIGH_VOLUME_LEVEL_SHARE = 0.5

---A production recipe
---@class Recipe
---@field name string
---@field product string
---@field level integer
---@field xp number
---@field ticks number?
---@field product_priced boolean
---@field output_count integer
---@field materials table<string, { count: number, priced: boolean }>
---@field batch_size integer?
---@field overhead_ticks integer?

---A calculator option
---@class Option
---@field name string
---@field label string

---@param recipe Recipe
local function add_banking(recipe)
    local material_count = 0
    for _, material in pairs(recipe.materials) do
        material_count = material_count + material.count
    end
    recipe.batch_size = math.floor(INVENTORY_SLOTS / material_count)
    recipe.overhead_ticks = BANK_TICKS
end

---Skill class
---@class Skill
---@field name string
---@field recipe_names fun(self: Skill): string[], string[]  unbanked, banked
local Skill = {}
Skill.__index = Skill

---@return Recipe[]
function Skill:recipes()
    local unbanked, banked = self:recipe_names()
    local recipes = recipe_utils.single_recipes(self.name, recipe_utils.concat(unbanked, banked))
    for index, recipe in ipairs(recipes) do
        if index > #unbanked then
            add_banking(recipe)
        end
    end
    return recipes
end

---@return Option[]
function Skill:options()
    return {}
end

---@class Crafting: Skill
local Crafting = setmetatable({ name = "Crafting" }, Skill)

---@return string[] unbanked
---@return string[] banked
function Crafting:recipe_names()
    local dragonhides = { "Green dragonhide", "Blue dragonhide", "Red dragonhide", "Black dragonhide", "Royal dragonhide" }
    local dragonhide_pieces = { "body", "boots", "chaps", "coif", "vambraces" }
    local shield_dragonhides = { "Green dragonhide", "Blue dragonhide", "Red dragonhide", "Black dragonhide" }
    local leathers = { "Leather", "Hard leather" }
    local leather_pieces = { "body", "boots", "chaps", "cowl", "gloves", "shield" }

    local banked = {
        "Opal", "Jade", "Red topaz", "Sapphire", "Emerald", "Ruby", "Diamond", "Dragonstone", "Onyx", "Hydrix",
        "Water battlestaff", "Earth battlestaff", "Fire battlestaff", "Air battlestaff",
    }
    for _, hide in ipairs(dragonhides) do
        for _, piece in ipairs(dragonhide_pieces) do
            table.insert(banked, hide .. " " .. piece)
        end
    end
    for _, hide in ipairs(shield_dragonhides) do
        table.insert(banked, hide .. " shield")
    end
    for _, leather in ipairs(leathers) do
        for _, piece in ipairs(leather_pieces) do
            table.insert(banked, leather .. " " .. piece)
        end
    end

    local superglass_make = { "Molten glass#Molten glass_3" }

    return superglass_make, banked
end

---@return Option[]
function Crafting:options()
    return {
        { name = "scroll_of_dexterity", label = "Scroll of dexterity" },
        { name = "brooch_of_the_gods", label = "Brooch of the gods" },
    }
end

---@class Fletching: Skill
local Fletching = setmetatable({ name = "Fletching" }, Skill)

---@return string[] unbanked
---@return string[] banked
function Fletching:recipe_names()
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

---@return Option[]
function Fletching:options()
    return {
        { name = "scroll_of_efficiency", label = "Scroll of efficiency" },
        { name = "rangers_workroom", label = "Ranger's workroom 3" },
    }
end

---@class Herblore: Skill
local Herblore = setmetatable({ name = "Herblore" }, Skill)

---@return string[] unbanked
---@return string[] banked
function Herblore:recipe_names()
    local banked = {
        "Attack potion",
        "Ranging potion",
        "Strength potion",
        "Defence potion",
        "Necromancy potion",
        "Antipoison",
        "Restore potion",
        "Energy potion",
        "Agility potion",
        "Combat potion",
        "Prayer potion",
        "Divination potion",
        "Super attack",
        "Super antipoison",
        "Woodcutting potion",
        "Fishing potion",
        "Mining potion",
        "Super energy",
        "Hunter potion",
        "Cooking potion",
        "Super antisanguine",
        "Super strength",
        "Luck potion",
        "Fletching potion",
        "Weapon poison",
        "Super restore",
        "Super hunter",
        "Camouflage potion",
        "Sanfew serum",
        "Super defence",
        "Antifire",
        "Super divination",
        "Super woodcutting potion",
        "Super ranging potion",
        "Super mining potion",
        "Super fishing potion",
        "Super runecrafting",
        "Super magic potion",
        "Enhanced luck potion",
        "Invention potion",
        "Stamina potion",
        "Zamorak brew",
        "Super cooking potion",
        "Super necromancy",
        "Extreme hunter",
        "Saradomin brew",
        "Aggression potion",
        "Adrenaline potion",
        "Extreme antisanguine",
        "Super invention",
        "Extreme attack",
        "Extreme divination",
        "Extreme strength",
        "Extended super antifire",
        "Extreme defence",
        "Extreme magic",
        "Extreme runecrafting",
        "Extreme ranging",
        "Extreme necromancy",
        "Super Guthix rest",
        "Super Saradomin brew",
        "Super Zamorak brew",
        "Prayer renewal",
        "Extreme invention",
        "Harvest potion",
        "Weapon poison+++",
        "Extreme cooking potion",
        "Extreme prayer",
    }
    local variants = {
        { "Magic potion#Magic potion (3)", 4 },
        { "Summoning potion#Summoning potion (3)", 7 },
        { "Runecrafting potion#Runecrafting potion (3)", 4 },
        { "Archaeology potion#Archaeology potion (3)", 7 },
        { "Overload#Overload (3)", 2 },
        { "Poison bomb#Poison bomb", 3 },
        { "Sticky bomb#Sticky bomb", 3 },
        { "Vulnerability bomb#Vulnerability bomb", 3 },
    }
    for _, variant in ipairs(variants) do
        local recipe_id, count = variant[1], variant[2]
        for index = 1, count do
            table.insert(banked, recipe_id .. "_" .. index)
        end
    end

    return {}, banked
end

---@class Cooking: Skill
local Cooking = setmetatable({ name = "Cooking" }, Skill)

---@return string[] unbanked
---@return string[] banked
function Cooking:recipe_names()
    local banked = {
        "Shrimps",
        "Anchovies",
        "Sardine",
        "Herring",
        "Mackerel",
        "Trout",
        "Cod",
        "Pike",
        "Salmon",
        "Tuna",
        "Cooked karambwan",
        "Rainbow fish",
        "Cave eel",
        "Lobster",
        "Bass",
        "Swordfish",
        "Desert sole",
        "Claret crab",
        "Catfish",
        "Monkfish",
        "Ghostly sole",
        "Hogfish",
        "Beltfish",
        "Green blubber jellyfish",
        "Shark",
        "Sea turtle",
        "Great white shark",
        "Giant crayfish",
        "Cavefish",
        "Manta ray",
        "Rocktail",
        "Blue blubber jellyfish",
        "Sailfish",
        "Jug of wine",
    }
    return {}, banked
end

---@return Recipe[]
function Cooking:recipes()
    local recipes = Skill.recipes(self)
    for _, recipe in ipairs(recipes) do
        if recipe.name == "Jug of wine" then
            recipe.ticks = 2
        end
    end
    return recipes
end

---@type table<string, Skill>
local skills = { Fletching = Fletching, Crafting = Crafting, Herblore = Herblore, Cooking = Cooking }

---@class Method
---@field name string
---@field level integer
---@field xp number
---@field ticks number
---@field gp number             net cost of one action
---@field materials_gp number   material cost of one action
---@field output_count integer
---@field product string
---@field product_priced boolean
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

---@class Step
---@field method Method
---@field first integer
---@field last integer
---@field actions integer

---@param recipe Recipe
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
        product_gp = recipe.output_count * prices[recipe.product]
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
        product = recipe.product,
        product_priced = recipe.product_priced,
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

---@param method Method
---@param level integer
---@return boolean
local function high_volume_filter(method, level)
    local level_xp = experience._xp_at_level(level + 1) - experience._xp_at_level(level)
    local actions = math.min(
        HIGH_VOLUME_LEVEL_SHARE * level_xp / method.xp,
        HIGH_VOLUME_HOURS * actions_per_hour(method)
    )
    for name, material in pairs(method.materials) do
        if actions * material.count > HIGH_VOLUME_SHARE * (volumes[name] or 0) then
            return false
        end
    end
    if method.product_priced then
        return actions * method.output_count <= HIGH_VOLUME_SHARE * (volumes[method.product] or 0)
    end
    return true
end

---@type (fun(method: Method): boolean)[]
local method_filters = { tradeable_filter, buy_limit_filter, capital_filter }

---@param recipes Recipe[]
---@return Method[]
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

---@param methods Method[]
---@param level integer
---@param gp_per_hour number
---@return number
local function money_rate(methods, level, gp_per_hour)
    local rate = gp_per_hour
    for _, method in ipairs(methods) do
        if method.level <= level then
            rate = math.max(rate, -method.gp * actions_per_hour(method))
        end
    end
    return rate
end

---Picks the method with the lowest cost per xp, where the cost of one action is
---    end_rate * (hours_per_action + gp_cost_per_action / current_rate)    if the method costs gp
---    end_rate * hours_per_action - profit_per_action                      if the method makes gp
---This approximates maximising gp held after the plan: it assumes no starting gp, and values profit at
---face value even when it would fund later costs.
---@param methods Method[]
---@param level integer
---@param current_rate number  gp/hour available at this level
---@param end_rate number      gp/hour available once the plan is finished
---@return Method
local function best_method(methods, level, current_rate, end_rate)
    local best, best_cost
    for _, method in ipairs(methods) do
        if method.level <= level then
            local hours = 1 / actions_per_hour(method)
            local cost
            -- If the technique costs money, then that money must first
            -- be made at current_rate, and those hours need to be
            -- taken into account
            if method.gp > 0 then
                cost = end_rate * (hours + method.gp / current_rate) / method.xp
            -- If it doesn't cost money then no money making time is required,
            -- and we can ignore current
            else
                cost = (end_rate * hours + method.gp) / method.xp
            end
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

---@param methods Method[]
---@param start_level integer
---@param end_level integer
---@param gp_per_hour number
---@param high_volume boolean
---@return Step[]
local function plan(methods, start_level, end_level, gp_per_hour, high_volume)
    local function candidates_at(level)
        if not high_volume then
            return methods
        end
        local candidates = {}
        for _, method in ipairs(methods) do
            if high_volume_filter(method, level) then
                table.insert(candidates, method)
            end
        end
        return candidates
    end

    local steps = {}
    local end_rate = money_rate(candidates_at(end_level - 1), end_level, gp_per_hour)
    for level = start_level, end_level - 1 do
        local candidates = candidates_at(level)
        local current_rate = money_rate(candidates, level, gp_per_hour)
        local method = best_method(candidates, level, current_rate, end_rate)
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

---@param steps Step[]
---@return string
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

---@param frame table
---@return string
local function main(frame)
    local args = get_args(frame)
    local recipes = skills[args.skill]:recipes()
    local methods = methods_from_recipes(recipes)
    local steps = plan(
        methods,
        tonumber(args.start),
        tonumber(args["end"]),
        tonumber(args.gp_per_hour),
        args.high_volume == "1"
    )
    return render(steps)
end

---@param frame table
---@return string
local function config(frame)
    local skill_names, toggles, option_lines = {}, {}, {}
    for name, skill in pairs(skills) do
        local names = {}
        for _, option in ipairs(skill:options()) do
            table.insert(names, option.name)
            table.insert(option_lines, string.format("param = %s|%s|false|check|1,0", option.name, option.label))
        end
        table.insert(skill_names, name)
        if #names > 0 then
            table.insert(toggles, name .. "=" .. table.concat(names, ","))
        end
    end
    local lines = {
        "template = User:Tinwerume/Calculator:Optimal Training/template",
        "form = OptimalTrainingForm",
        "result = OptimalTrainingResult",
        string.format(
            "param = skill|Skill|%s|select|%s|%s",
            skill_names[1],
            table.concat(skill_names, ","),
            table.concat(toggles, ";")
        ),
        "param = start|Start level|1|int|1-120",
        "param = end|End level|99|int|1-120",
        "param = gp_per_hour|Value of time (gp/hour)|10000000|int|0-",
        "param = high_volume|High volume methods only|false|check|1,0",
    }
    for _, line in ipairs(option_lines) do
        table.insert(lines, line)
    end
    return frame:extensionTag("pre", table.concat(lines, "\n"), { class = "jcConfig" })
        .. '<div id="OptimalTrainingForm"></div><div id="OptimalTrainingResult"></div>'
end

return {
    main = main,
    config = config,
}