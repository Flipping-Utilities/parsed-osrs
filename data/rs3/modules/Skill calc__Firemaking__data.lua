--[=[
     Notations found in this Module:
        * name:     Name of product
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * mtrade:   Indicates whether the materials needed can be found in the GE
        * trade:    Indicates whether the product can be found in the GE
        * currency: Indicates an alternative currency being used
        * value:    Specifies the products value in alternative currency
--]=]
local skillData = {}
local recipe_utils = require("Module:Skill calc/recipeUtils")
local prices = mw.loadJsonData("Module:GEPrices/data.json")

local all_logs = {
    "Logs",
    "Oak logs",
    "Willow logs",
    "Teak logs",
    "Arctic pine logs",
    "Maple logs",
    "Acadia logs",
    "Mahogany logs",
    "Eucalyptus logs",
    "Yew logs",
    "Magic logs",
    "Blisterwood logs",
    "Elder logs",
    "Eternal magic logs",
    "Corrupted magic logs",
    "Driftwood",
}

local curly_root = {
    name        = "Curly root",
    level       = 83,
    xp          = 378.7,
    material    = {1, "Curly root"},
    mtrade      = 0,
    trade       = 0,
    members     = true
}

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function with_version(logs, version)
    local recipe_ids = {}
    for _, log in ipairs(logs) do
        table.insert(recipe_ids, log .. "#" .. version)
    end
    return recipe_ids
end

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

local function log_recipes(recipe_ids, title_suffix)
    local recipes = recipe_utils.single_recipes("Firemaking", recipe_ids)
    local names = {}
    for _, recipe in ipairs(recipes) do
        table.insert(names, recipe.name)
    end
    local members = check_membership(names)
    for _, recipe in ipairs(recipes) do
        recipe.title = recipe.name .. (title_suffix or "")
        recipe.members = members[recipe.name] or false
        for name, material in pairs(recipe.materials) do
            material.priced = prices[name] ~= nil
        end
    end
    return recipe_utils.format_for_calculator(recipes)
end

--------------------------------------------------------------------------------
-- Methods
--------------------------------------------------------------------------------

local function barbarian()
    local pyre_ships =
    {
        {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Wooden pyre ship",
            icon        = "Logs",
            level       = 11,
            xp          = 40,
            material    = {1, "Logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Achey pyre ship",
            icon        = "Achey tree logs",
            level       = 11.1,
            xp          = 40,
            material    = {1, "Achey tree logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Oak pyre ship",
            icon        = "Oak logs",
            level       = 25,
            xp          = 60,
            material    = {1, "Oak logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Willow pyre ship",
            icon        = "Willow logs",
            level       = 40,
            xp          = 90,
            material    = {1, "Willow logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Teak pyre ship",
            icon        = "Teak logs",
            level       = 45,
            xp          = 105,
            material    = {1, "Teak logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Arctic pine pyre ship",
            icon        = "Arctic pine logs",
            level       = 52,
            xp          = 125,
            material    = {1, "Arctic pine logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Maple pyre ship",
            icon        = "Maple logs",
            level       = 55.1,
            xp          = 135,
            material    = {1, "Maple logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Mahogany pyre ship",
            icon        = "Mahogany logs",
            level       = 60,
            xp          = 157.5,
            material    = {1, "Mahogany logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Eucalyptus pyre ship",
            icon        = "Eucalyptus logs",
            level       = 68,
            xp          = 171,
            material    = {1, "Eucalyptus logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Yew pyre ship",
            icon        = "Yew logs",
            level       = 70.1,
            xp          = 202.5,
            material    = {1, "Yew logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Magic pyre ship",
            icon        = "Magic logs",
            level       = 85,
            xp          = 303.8,
            material    = {1, "Magic logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Barbarian Firemaking#Pyre ships",
            title       = "Elder pyre ship",
            icon        = "Elder logs",
            level       = 99.1,
            xp          = 435,
            material    = {1, "Elder logs", 1, "Chewed bones"},
            mcount      = 2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }
    }
    return pyre_ships
end

-- Char's training cave (once per week)
local function char()
    local methods =
    {
        {
            name        = "Char's training cave#Square",
            title       = "Square",
            --icon        = "Char (Square)",
            icon        = "Firemaking-icon",
            level       = 91,
            xp          = 14770,
            trade       = 0,
            members     = true
        }, {
            name        = "Char's training cave#Concentric Squares",
            title       = "Concentric Squares",
            --icon        = "Char (Concentric Squares)",
            icon        = "Firemaking-icon",
            level       = 91.1,
            xp          = 17730,
            trade       = 0,
            members     = true
        }, {
            name        = "Char's training cave#Cross",
            title       = "Cross",
            --icon        = "Char (Cross)",
            icon        = "Firemaking-icon",
            level       = 91.2,
            xp          = 7387,
            trade       = 0,
            members     = true
        }, {
            name        = "Char's training cave#Spiral",
            title       = "Spiral",
            --icon        = "Char (Spiral)",
            icon        = "Firemaking-icon",
            level       = 91.3,
            xp          = 22145,
            trade       = 0,
            members     = true
        }, {
            name        = "Char's training cave#Symbol of Zaros",
            title       = "Symbol of Zaros",
            --icon        = "Char (Symbol of Zaros)",
            icon        = "Firemaking-icon",
            level       = 91.4,
            xp          = 7387,
            trade       = 0,
            members     = true
        }
    }
    return methods
end

-- Cremating bones on a bonfire/portable brazier
local function cremation()
    return log_recipes(with_version({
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
        "Frost dragon bones",
        "Reinforced dragon bones",
        "Dinosaur bones",
        "Dragonkin bones",
    }, "Cremation"))
end

local function incense_sticks()
    local from_scratch = recipe_utils.recipe_chains("Firemaking", {
        { name = "Impious incense sticks (scratch)", recipes = { "Impious incense sticks", "Wooden incense sticks" } },
        { name = "Impious oak incense sticks (scratch)", recipes = { "Impious oak incense sticks", "Oak incense sticks" } },
        { name = "Impious willow incense sticks (scratch)", recipes = { "Impious willow incense sticks", "Willow incense sticks" } },
        { name = "Accursed maple incense sticks (scratch)", recipes = { "Accursed maple incense sticks", "Maple incense sticks" } },
        { name = "Accursed acadia incense sticks (scratch)", recipes = { "Accursed acadia incense sticks", "Acadia incense sticks" } },
        { name = "Infernal yew incense sticks (scratch)", recipes = { "Infernal yew incense sticks", "Yew incense sticks" } },
        { name = "Infernal magic incense sticks (scratch)", recipes = { "Infernal magic incense sticks", "Magic incense sticks" } },
    })
    local crafting = recipe_utils.single_recipes("Firemaking", {
        "Wooden incense sticks",
        "Oak incense sticks",
        "Willow incense sticks",
        "Maple incense sticks",
        "Acadia incense sticks",
        "Yew incense sticks",
        "Magic incense sticks",
    })
    local ashing = recipe_utils.single_recipes("Firemaking", {
        "Impious incense sticks",
        "Impious oak incense sticks",
        "Impious willow incense sticks",
        "Accursed maple incense sticks",
        "Accursed acadia incense sticks",
        "Infernal yew incense sticks",
        "Infernal magic incense sticks",
    })
    return recipe_utils.format_for_calculator(recipe_utils.concat_sequence(from_scratch, crafting, ashing))
end

local function other()
    local methods =
    {
        {
            name        = "Evil oak tree",
            material    = {1, "Evil tree kindling"},
            iconSize    = 21,
            level       = 15,
            xp          = 300,
            mtrade      = 0,
            trade       = 0
        }, {
            name        = "Evil willow tree",
            material    = {1, "Evil tree kindling"},
            iconSize    = 21,
            level       = 30,
            xp          = 450,
            mtrade      = 0,
            trade       = 0
        }, {
            name        = "All Fired Up (minigame)",
            title       = "River Salve beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 43,
            xp          = 216.2,
            bonus       = 579.4,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Rag & Bone Man beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 43.1,
            xp          = 235.8,
            bonus       = 1545.1,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Evil maple tree",
            material    = {1, "Evil tree kindling"},
            iconSize    = 21,
            xp          = 675,
            level       = 45,
            mtrade      = 0,
            trade       = 0
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Jolly Boar Inn beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 48,
            xp          = 193.8,
            bonus       = 1892.8,
            mtrade      = 0,
            trade       = 0,
            members     = true
			}, {
            sLink       = "Replace Dorgeshuun",
            name        = "Light orb",
            title       = "light orb",
            level       = 52,
            xp          = 1000,
            material    = {1, "Cave goblin wire", 1, "Light orb"},
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Varrock Palace beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 53,
            xp          = 178.5,
            bonus       = 2047.2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Phoenix Lair",
            icon        = "Phoenix chathead",
            iconSize    = 21,
            level       = 55,
            xp          = 3750,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Grand Exchange beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 59,
            xp          = 194.3,
            bonus       = 2047.2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Edgeville beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 62.1,
            xp          = 86.7,
            bonus       = 2394.9,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Edgeville Monastery beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 68,
            xp          = 224.4,
            bonus       = 2433.5,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Goblin Village beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 72,
            xp          = 194.8,
            bonus       = 2626.7,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Evil magic tree",
            material    = {1, "Evil tree kindling"},
            iconSize    = 21,
            level       = 75,
            xp          = 1517,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Burthorpe beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 76,
            xp          = 195.3,
            bonus       = 2703.9,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Death Plateau beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 79.1,
            xp          = 249.9,
            bonus       = 2897,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Trollheim beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 83,
            xp          = 201,
            bonus       = 2974.3,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "God Wars Dungeon beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 87,
            xp          = 255,
            bonus       = 3090.2,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Bad egg",
            level       = 87,
            xp          = 276.4,
            material    = {1, "Bad egg"},
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Good egg",
            level       = 87,
            xp          = 276.4,
            material    = {1, "Good egg"},
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Sharp shell shard",
            level       = 87,
            xp          = 341.9,
            material    = {1, "Sharp shell shard"},
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Chaos Temple beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 89,
            xp          = 198.9,
            bonus       = 3206.1,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Evil elder tree",
            material    = {1, "Evil tree kindling"},
            iconSize    = 21,
            level       = 90,
            xp          = 2600,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "All Fired Up (minigame)",
            title       = "Frozen Waste Plateau beacon",
            icon        = "Fired Up Beacon map icon",
            material    = {20, "Magic logs"},
            level       = 92.1,
            xp          = 147.9,
            bonus       = 4635.3,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }, {
            name        = "Driftwood",
            material    = {1, "Driftwood"},
            level       = 92.2,
            xp          = 454,
            mtrade      = 0,
            trade       = 0,
            members     = true
        }
    }
    return methods
end

local function shades_of_mortton()
    return log_recipes(with_version({
        "Pyre logs",
        "Oak pyre logs",
        "Willow pyre logs",
        "Teak pyre logs",
        "Arctic pyre logs",
        "Maple pyre logs",
        "Mahogany pyre logs",
        "Eucalyptus pyre logs",
        "Yew pyre logs",
        "Magic pyre logs",
        "Elder pyre logs",
    }, "Loar"))
end

local function standard()
    return recipe_utils.concat_sequence(
        log_recipes(with_version(all_logs, "Light fire")),
        log_recipes(with_version(all_logs, "Bonfire"), " (bonfire)"),
        { curly_root }
    )
end

-- Woodcutting w/ Superheat form + Wood spirits
local function wood_spirits()
    local spirits = {}
    local logs = {}
    local no_spirit = {
        ["Arctic pine logs"] = true,
        ["Eucalyptus logs"] = true,
        ["Blisterwood logs"] = true,
        ["Corrupted magic logs"] = true,
        ["Driftwood"] = true,
    }
    for _, log in ipairs(all_logs) do
        if not no_spirit[log] then
            spirits[log] = log == "Logs" and "Wood spirit" or string.gsub(log, "logs$", "wood spirit")
            table.insert(logs, log)
        end
    end
    local entries = log_recipes(with_version(logs, "Light fire"))
    for _, entry in ipairs(entries) do
        entry.xp = entry.xp * 2
        entry.title = entry.title .. " x 2"
        entry.material = { 1, spirits[entry.name] }
    end
    return entries
end

return function(trainMethod)
    if trainMethod == "Barbarian" then
        return barbarian()
    end

    if trainMethod == "Char" then
        return char()
    end

    if trainMethod == "Cremation" then
        return cremation()
    end

    if trainMethod == "Incense sticks" then
        return incense_sticks()
    end

    if trainMethod == "Other" then
        return other()
    end

    if trainMethod == "Shades of Mort'ton" then
        return shades_of_mortton()
    end

    if trainMethod == "Standard" then
        return standard()
    end

    if trainMethod == "Woodcutting w/ Superheat form + Wood spirits" then
        return wood_spirits()
    end
end