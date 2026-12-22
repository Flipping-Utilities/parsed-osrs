local buffs = {}

-- Define all patch types for reference and validation
local PATCH_TYPES = {
    "allotment", "flower", "farmer_flower", "limpwurt", "herb", "hops",
    "bush", "grapevine", "tree", "fruit_tree", "cactus", "mushroom",
    "stinkshroom", "evil_turnip", "jade_vine", "cave_nightshade",
    "spirit", "elder", "crystal_blossom", "money", "moss",
    "vine_flower", "vine_herb", "vine_bush"
}

-- Create lookup table for quick validation
local VALID_PATCHES = {}
for _, patch_type in ipairs(PATCH_TYPES) do
    VALID_PATCHES[patch_type] = true
end

-- Categories of buffs to simplify application logic
local BUFF_CATEGORIES = {
    ADDITIVE = "additive",
    CATEGORY_A = "category_a_multiplicative",
    CATEGORY_B = "category_b_multiplicative"
}

-- Helper function to define a new buff
local function define_buff(name, boost, category, applicable_patches)
    if not buffs[name] then
        buffs[name] = {
            name = name,
            boost = boost,
            category = category or BUFF_CATEGORIES.CATEGORY_A,
            applicable_patches = applicable_patches or {}
        }
    end
    return buffs[name]
end

-- Helper to check if a buff applies to a patch type
function buffs.applies_to_patch(buff, patch_type)
    if not buff then return false end

    -- Check patch in applicable_patches table
    for _, applicable_patch in ipairs(buff.applicable_patches) do
        if applicable_patch == patch_type then
            return true
        end
    end
    return false
end

-- Helper to get all buffs applicable to a patch type
function buffs.get_for_patch(patch_type)
    local applicable_buffs = {}
    for name, buff in pairs(buffs) do
        if type(buff) == "table" and buffs.applies_to_patch(buff, patch_type) then
            applicable_buffs[name] = buff
        end
    end
    return applicable_buffs
end

-- Define buffs with their applicable patches

-- Buffs that apply to specific patch types
define_buff("Wolpertinger", 1, BUFF_CATEGORIES.CATEGORY_A, {"bush", "vine_bush"})

define_buff("Juju farming potion", 1/3, BUFF_CATEGORIES.CATEGORY_A, {"herb", "vine_herb"})

define_buff("Tirannwn quiver 3/4", 0.1, BUFF_CATEGORIES.CATEGORY_A, {"moss"})

define_buff("Tirannwn quiver 4", 1, BUFF_CATEGORIES.CATEGORY_A, {"crystal_blossom"})

define_buff("Perfect juju farming/Perfect plus", 0.25, BUFF_CATEGORIES.CATEGORY_A, {"moss"})

define_buff("Elite Morytania tasks", 1, BUFF_CATEGORIES.CATEGORY_A, {"mushroom", "stinkshroom"})

define_buff("Master farmer outfit", 0.1, BUFF_CATEGORIES.ADDITIVE, {"fruit_tree", "bush", "vine_bush"})

define_buff("Tree farmer outfit", 0.05, BUFF_CATEGORIES.ADDITIVE, {"fruit_tree", "bush", "vine_bush"})

define_buff("Crop farmer outfit", 0, BUFF_CATEGORIES.CATEGORY_A, {})

define_buff("Practiced Farmer rank", 1, BUFF_CATEGORIES.CATEGORY_A, {"limpwurt"})

define_buff("Competent flower harvester (35)", 1, BUFF_CATEGORIES.CATEGORY_A, {"farmer_flower"})
define_buff("Expert flower harvester (55)", 2, BUFF_CATEGORIES.CATEGORY_A, {"farmer_flower"})
define_buff("Master flower harvester (65)", 3, BUFF_CATEGORIES.CATEGORY_A, {"farmer_flower"})

define_buff("Uncapped Potential perk (tier 1)", 0.07, BUFF_CATEGORIES.ADDITIVE, {"mushroom", "stinkshroom"})
define_buff("Uncapped Potential perk (tier 2)", 0.1, BUFF_CATEGORIES.ADDITIVE, {"mushroom", "stinkshroom"})

define_buff("Flycatcher perk", 1, BUFF_CATEGORIES.CATEGORY_B, {"stinkshroom"})

define_buff("Bountiful Harvest upgrade", 0.5, BUFF_CATEGORIES.ADDITIVE, {"bush", "grapevine", "fruit_tree", "cactus", "vine_bush"})
define_buff("Giant ent", 0.5, BUFF_CATEGORIES.ADDITIVE, {"bush", "fruit_tree", "cactus", "cave_nightshade", "vine_bush"})

-- Define auras (applies to most patches)
local aura_excluded = {special = true, experience = true}
local aura_patches = {}
for _, patch in ipairs(PATCH_TYPES) do
    if not aura_excluded[patch] then
        table.insert(aura_patches, patch)
    end
end

define_buff("Bountiful Harvest 2", 0.07, BUFF_CATEGORIES.CATEGORY_A, {"allotment", "herb", "hops", "mushroom", "stinkshroom", "cave_nightshade", "vine_herb"})

-- Define Boon of Crondis (applies to most patches)
define_buff("Boon of Crondis", 0.02, BUFF_CATEGORIES.CATEGORY_A, aura_patches)

-- Dwarven harvester - applies to almost everything
local harvester_excluded = {special = true, experience = true}
local harvester_patches = {}
for _, patch in ipairs(PATCH_TYPES) do
    if not harvester_excluded[patch] then
        table.insert(harvester_patches, patch)
    end
end
define_buff("Dwarven harvester", 1, BUFF_CATEGORIES.CATEGORY_A, harvester_patches)

-- Define buff lookup maps for selectable parameters
buffs.SELECTION_PARAMS = {
    familiar = {
        ["None"] = nil,
        ["Giant ent"] = "Giant ent",
        ["Wolpertinger"] = "Wolpertinger"
    },
    zygomite = {
        ["None"] = nil,
        ["Tier 1"] = "Uncapped Potential perk (tier 1)",
        ["Tier 2"] = "Uncapped Potential perk (tier 2)"
    },
    outfit = {
        ["None"] = nil,
        ["Tree farmer"] = "Tree farmer outfit",
        ["Crop farmer"] = "Crop farmer outfit",
        ["Master farmer"] = "Master farmer outfit"
    }
}

-- Map toggleable parameters to buffs
buffs.TOGGLE_INPUTS = {
    bountiful = "Bountiful Harvest upgrade",
    bountiful_2 = "Bountiful Harvest 2",
    practiced = "Practiced Farmer rank",
    quiver_moss = "Tirannwn quiver 3/4",
    quiver_blossom = "Tirannwn quiver 4",
    elite_morytania = "Elite Morytania tasks",
    frog = "Flycatcher perk",
    juju = "Juju farming potion",
    pjuju = "Perfect juju farming/Perfect plus",
    harvester = "Dwarven harvester",
    boon_of_crondis = "Boon of Crondis"
}

return buffs