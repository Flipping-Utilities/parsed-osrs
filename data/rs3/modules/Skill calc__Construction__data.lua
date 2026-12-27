--[=[
     Notations found in this Module:
        * name:     Name of object
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * icon:     Alternate image location
        * multi:    Used when multiple items are needed in the product icon space
        * level:    Level required to complete
        * xp:       Experience gained
        * material: Materials required { #, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * bench:    Bench required for flatpacks
        * wood:     Type of wood required
--]=]
local skillData = {}
local recipe_utils = require("Module:Skill calc/recipeUtils")

local function supplies_methods()
    return {
        {
            name        = "Plank & Nail",
            multi       = {"Plank", "Iron nails"},
            level       = 1,
            xp          = 29,
            material    = {1, "Plank", 1, "Iron nails"},
            mcount      = 2
        }, {
            name        = "Bolt of cloth",
            level       = 2,
            xp          = 15,
            material    = {1, "Bolt of cloth"}
        }, {
            name        = "Soft clay",
            level       = 3,
            xp          = 10,
            material    = {1, "Soft clay"}
        }, {
            name        = "Iron bar",
            level       = 5,
            xp          = 10,
            material    = {1, "Iron bar"}
        }, {
            name        = "Limestone brick",
            level       = 5.1,
            xp          = 20,
            material    = {1, "Limestone brick"}
        }, {
            name        = "Steel bar",
            level       = 7,
            xp          = 20,
            material    = {1, "Steel bar"}
        }, {
            name        = "Oak plank",
            level       = 15,
            xp          = 60,
            material    = {1, "Oak plank"},
            members     = true
        }, {
            name        = "Teak plank",
            level       = 35,
            xp          = 90,
            material    = {1, "Teak plank"},
            members     = true
        }, {
            name        = "Mahogany plank",
            level       = 40,
            xp          = 140,
            material    = {1, "Mahogany plank"},
            members     = true
        }, {
        	name        = "Eternal plank",
        	level       = 99,
        	xp          = 520,
        	material    = {1, "Eternal plank"},
        	members     = true
        }
    }
end

local function furniture_methods()
    local rows = bucket("recipe")
        .select("page_name_sub")
        .where("uses_skill", "Construction")
        .where("uses_facility", "Furniture workbench")
        .where("page_name", "!=", "Crude wooden chair (There's No Place Like Home...)")
        .limit(5000)
        .run()
    local names = {}
    for _, row in ipairs(rows) do
        table.insert(names, row.page_name_sub)
    end
    return recipe_utils.single_recipes("Construction", names)
end

local function popular_furniture_methods()
    return recipe_utils.single_recipes("Construction", {
        "Crude wooden chair",
        "Wooden shelves 1",
        "Wooden bookcase",
        "Wooden table",
        "Wooden round table",
        "Clockmaker's bench 1",
        "Teak stool",
        "Oak larder",
        "Teak chair",
        "Teak bench",
        "Teak round table",
        "Teak long table",
        "Mahogany round table",
        "Mahogany long table",
        "Basic potion cauldron",
        "Eternal screen",
        "Eternal round table",
        "Eternal long table",
    })
end

local function fort_forinthry_methods()
    local buildings = {
        { name = "Workshop", page = "Workshop" },
        { name = "Town hall", page = "Town Hall (Fort Forinthry)" },
        { name = "Chapel", page = "Chapel" },
        { name = "Command centre", page = "Command Centre" },
        { name = "Kitchen", page = "Kitchen" },
        { name = "Guardhouse", page = "Guardhouse" },
        { name = "Grove cabin", page = "Grove" },
        { name = "Ranger's Workroom", page = "Ranger's Workroom" },
        { name = "Botanist's Workbench", page = "Botanist's Workbench" },
    }
    local chains = {
        { name = "Eternal reinforcement", recipes = { "Eternal reinforcement" } },
    }
    for _, building in ipairs(buildings) do
        for tier = 1, 3 do
            local name = building.name .. " (Tier " .. tier .. ")"
            table.insert(chains, { name = name, recipes = { building.page .. "#" .. name .. "_" .. tier } })
        end
    end
    return recipe_utils.recipe_chains("Construction", chains)
end

local function fort_forinthry_processing_methods()
    local woods = { { plank = "Plank", refined = "Refined planks", frame = "Wooden frame" } }
    for _, wood in ipairs({ "Oak", "Willow", "Teak", "Maple", "Acadia", "Mahogany", "Yew", "Magic", "Elder", "Eternal" }) do
        table.insert(woods, { plank = wood .. " plank", refined = "Refined " .. string.lower(wood) .. " planks", frame = wood .. " frame" })
    end

    local planks = {}
    local refined_planks = {}
    local frames_from_refined = {}
    local frames_from_planks = {}
    local frames_from_logs = {}
    for _, wood in ipairs(woods) do
        table.insert(planks, { name = wood.plank, recipes = { wood.plank } })
        table.insert(refined_planks, { name = wood.refined, recipes = { wood.refined } })
        table.insert(frames_from_refined, { name = wood.frame, recipes = { wood.frame } })
        table.insert(frames_from_planks, { name = wood.frame .. " (from planks)", recipes = { wood.frame, wood.refined } })
        table.insert(frames_from_logs, { name = wood.frame .. " (from logs)", recipes = { wood.frame, wood.refined, wood.plank } })
    end

    return recipe_utils.recipe_chains("Construction", recipe_utils.concat_sequence(
        planks,
        refined_planks,
        frames_from_refined,
        frames_from_planks,
        frames_from_logs
    ))
end

local function construction_contracts_methods()
    return {
		{
			name     = "Plank",
			icon     = "Plank",
			level    = "40",
			xp       = 564.3,
			material = {1, "Plank"},
			members  = true
		},
		{
			name     = "Oak plank",
			icon     = "Oak plank",
			level    = "50",
			xp       = 632.1,
			material = {1, "Oak plank"},
			members  = true
		},
		{
			name     = "Teak plank",
			icon     = "Teak plank",
			level    = "60",
			xp       = 714.3,
			material = {1, "Teak plank"},
			members  = true
		},
		{
			name     = "Mahogany plank",
			icon     = "Mahogany plank",
			level    = "70",
			xp       = 857.1,
			material = {1, "Mahogany plank"},
			members  = true
		},
		{
			name     = "Eternal plank",
			icon     = "Eternal plank",
			level    = "100",
			xp       = 1928.6,
			material = {1, "Eternal plank"},
			members  = true
		}
	}
end

return function(trainMethod)
    if trainMethod == "Supplies" then
        return supplies_methods()
    elseif trainMethod == "Furniture - All" then
        return recipe_utils.format_for_calculator(furniture_methods())
    elseif trainMethod == "Furniture - Popular" then
        return recipe_utils.format_for_calculator(popular_furniture_methods())
    elseif trainMethod == "Fort Forinthry" then
        return recipe_utils.format_for_calculator(fort_forinthry_methods())
    elseif trainMethod == "Fort Forinthry - Processing" then
        return recipe_utils.format_for_calculator(fort_forinthry_processing_methods())
    elseif trainMethod == "Construction Contracts" then
        return construction_contracts_methods()
    end
end