--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:     Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * urns:     Indicates whether the item fills urns
        * maxLevel: Highest level of an item an urn can be filled
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * noBurn:   Indicates when an item can no longer be burned. Not currently used.
        * mtrade:   Indicates whether the materials needed can be found in the GE
        * trade:    Indicates whether the product can be found in the GE
        * currency: Indicates an alternative currency being used
        * value:    Specifies the products value in alternative currency
--]=]
local skillData = {}
local recipe_utils = require("Module:Skill calc/recipeUtils")

local function meat_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Cooked meat",
        "Ugthanki meat",
        "Cooked chicken",
        "Cooked rabbit",
        "Ugthanki kebab",
        "Thin snail meat",
        "Bacon",
        "Spider on stick",
        "Lean snail meat",
        "Fat snail meat",
        "Bacon stack",
        "Arcane apoterrasaur meat",
        "Scimitops meat",
        "Bagrada rex meat",
        "Spicati apoterrasaur meat",
        "Asciatops meat",
        "Corbicula rex meat",
        "Oculi apoterrasaur meat",
        "Malletops meat",
        "Pavosaurus rex meat",
        "Giant chinchompa meat",
        "Giant kebbit meat",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Cooked meat", recipes = { "Cooked meat#Cooked meat_2" } },
        { name = "Cooked meat", recipes = { "Cooked meat#Cooked meat_3" } },
        { name = "Cooked meat", recipes = { "Cooked meat#Cooked meat_4" } },
        { name = "Cooked meat", recipes = { "Cooked meat#Cooked meat_5" } },
        { name = "Roasted bird meat", recipes = { "Roast bird meat" } },
        { name = "Giant crab meat", recipes = { "Cooked crab meat" } },
        { name = "Roasted chompy", recipes = { "Cooked chompy#Cooked chompy_2" } },
        { name = "Cooked fishcake", recipes = { "Cooked fishcake", "Raw fishcake" } },
        { name = "Bacon pile", recipes = { "Bacon pile", "Raw bacon pile", "Raw bacon stack" } },
        { name = "Jubbly", recipes = { "Cooked jubbly" } },
        { name = "Bacon heap", recipes = { "Bacon heap", "Raw bacon heap", "Raw bacon pile", "Raw bacon stack" } },
        { name = "Oomlie wrap", recipes = { "Cooked oomlie wrap" } },
        {
            name = "Bacon mound",
            recipes = {
                "Bacon mound",
                "Raw bacon mound",
                "Raw bacon heap",
                "Raw bacon pile",
                "Raw bacon stack",
            },
        },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))
    local hardcoded = {
        {
            name        = "Ugthanki kebab",
            title       = "Ugthanki kebab (Scratch)",
            level       = 1,
            xp          = 40,
            material    = {1, "Onion", 1, "Tomato", 1, "Ugthanki meat", 1, "Pitta bread"},
            mcount      = 4,
            members     = true
        },
        {
            name        = "Roast rabbit",
            title       = "Roasted rabbit",
            level       = 16,
            xp          = 72,
            material    = {1, "Raw rabbit"},
            members     = true
        },
        {
            name        = "Roast beast meat",
            title       = "Roasted beast meat",
            level       = 21,
            xp          = 82,
            material    = {1, "Raw beast meat"},
            members     = true
        },
        {
            name        = "Cooked oomlie wrap",
            title       = "Oomlie wrap (Scratch)",
            level       = 50,
            xp          = 110,
            material    = {1, "Raw oomlie"},
            members     = true
        },
        {
            name        = "Cooked pekin",
            title       = "Pekin chicken",
            level       = 91,
            xp          = 30,
            material    = {9, 1, "Raw pekin"},
            currency    = "chimes",
            value       = 9,
            mtrade      = 0,
            trade       = 0,
            members     = true
        },
    }

    return recipe_utils.concat_sequence(entries, hardcoded)
end

local function fish_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Shrimps",
        "Crayfish",
        "Anchovies",
        "Sardine",
        "Karambwanji",
        "Cooked karambwan",
        "Minnow",
        "Herring",
        "Mackerel",
        "Trout",
        "Cod",
        "Pike",
        "Salmon",
        "Cooked slimy eel",
        "Tuna",
        "Rainbow fish",
        "Cave eel",
        "Lobster",
        "Bass",
        "Swordfish",
        "Desert sole",
        "Ghostly sole",
        "Lava eel",
        "Claret crab",
        "Catfish",
        "Monkfish",
        "Hogfish",
        "Beltfish",
        "Green blubber jellyfish",
        "Bog 'n' Hog stew",
        "Shark",
        "Sea turtle",
        "Great white shark",
        "Giant crayfish",
        "Cavefish",
        "Manta ray",
        "Rocktail",
        "Tiger shark",
        "Blue blubber jellyfish",
        "Sailfish",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        {
            name = "Bog 'n' Hog stew (from cooked fish)",
            recipes = {
                "Bog 'n' Hog stew",
                "Uncooked Bog 'n' Hog stew",
                "Incomplete Bog 'n' Hog stew",
            },
        },
        {
            name = "Bog 'n' Hog stew (from raw fish)",
            recipes = {
                "Bog 'n' Hog stew",
                "Uncooked Bog 'n' Hog stew",
                "Incomplete Bog 'n' Hog stew",
                "Claret crab",
                "Hogfish",
            },
        },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))
    local hardcoded = {
        {
            name        = "Great maki",
            level       = 84,
            xp          = 150,
            urns        = false,
            material    = {1, "Raw great white shark", 1, "Seaweed"},
            mcount      = 2,
            members     = true
        },
        {
            name        = "Fish oil",
            icon        = "Fish oil 20",
            level       = 91,
            xp          = 120,
            material    = {9, 1, "Raw tarpon"},
            currency    = "chimes",
            value       = 9,
            mtrade      = 0,
            trade       = 0,
            members     = true
        },
        {
            name        = "Fish oil",
            icon        = "Fish oil 20",
            level       = 91,
            xp          = 120,
            material    = {6, 1, "Raw seerfish"},
            currency    = "chimes",
            value       = 9,
            mtrade      = 0,
            trade       = 0,
            members     = true
        },
        {
            name        = "Fish oil",
            icon        = "Fish oil 20",
            level       = 91,
            xp          = 120,
            material    = {3, 2, "Raw sillago"},
            currency    = "chimes",
            value       = 9,
            mtrade      = 0,
            trade       = 0,
            members     = true
        },
        {
            name        = "Great gunkan",
            level       = 91,
            xp          = 180,
            urns        = false,
            material    = {1, "Raw great white shark", 1, "Kelp"},
            mcount      = 2,
            members     = true
        },
        {
            name        = "Rocktail soup",
            level       = 93,
            xp          = 500,
            urns        = false,
            material    = {1, "Rocktail", 1, "Spices"},
            members     = true
        },
        {
            name        = "Rocktail soup",
            title       = "Rocktail soup (Scratch)",
            level       = 93,
            xp          = 725,
            urns        = false,
            material    = {1, "Raw rocktail", 1, "Spices"},
            members     = true
        },
        {
            name        = "Arc gumbo",
            level       = 94,
            xp          = 130,
            material    = {1, 9, "Fish oil 1,Fish oil", 1, 4, "Sea salt", 1, 11, "Bundle of bamboo", 1, 2, "Rumberry", 1, 9, "Tortle shell bowl"},
            mcount      = 5,
            currency    = "chimes",
            value       = 65,
            trade       = 0,
            mtrade      = 0,
            members     = true
        },
        {
            name        = "Wobbegong oil",
            icon        = "Wobbegong oil 20",
            level       = 96,
            xp          = 240,
            material    = {2, 3, "Raw wobbegong"},
            currency    = "chimes",
            value       = 12,
            mtrade      = 0,
            trade       = 0,
            members     = true
        },
        {
            name        = "Shark soup",
            title       = "Shark soup",
            level       = 96,
            xp          = 240,
            material    = {1, 12, "Wobbegong oil 1,Wobbegong oil", 1, 5, "Alaea sea salt", 1, 11, "Bundle of bamboo", 1, 11, "Sliced mushrooms (The Arc)", 1, 12, "Shiny tortle shell bowl"},
            mcount      = 5,
            trade       = 0,
            mtrade      = 0,
            currency    = "chimes",
            value       = 85,
            members     = true
        },
        {
            name        = "Sailfish soup",
            level       = 99,
            xp          = 600,
            urns        = false,
            material    = {1, "Sailfish", 1, "Spices"},
            members     = true
        },
        {
            name        = "Sailfish soup",
            title       = "Sailfish soup (Scratch)",
            level       = 99,
            xp          = 870,
            urns        = false,
            material    = {1, "Raw sailfish", 1, "Spices"},
            members     = true
        },
    }

    return recipe_utils.concat_sequence(entries, hardcoded)
end

local function pie_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Redberry pie",
        "Meat pie",
        "Mud pie",
        "Apple pie",
        "Garden pie",
        "Fish pie",
        "Admiral pie",
        "Pork pie",
        "Wild pie",
        "Summer pie",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Redberry pie (Scratch)", recipes = { "Redberry pie", "Uncooked berry pie" } },
        { name = "Meat pie (Scratch)", recipes = { "Meat pie", "Uncooked meat pie#Uncooked meat pie_2" } },
        { name = "Apple pie (Scratch)", recipes = { "Apple pie", "Uncooked apple pie" } },
        {
            name = "Mud pie (Scratch)",
            recipes = {
                "Mud pie",
                "Raw mud pie",
                "Part mud pie (water)",
                "Part mud pie (compost)",
            },
        },
        {
            name = "Garden pie (Scratch)",
            recipes = {
                "Garden pie",
                "Raw garden pie",
                "Part garden pie (onion)",
                "Part garden pie (tomato)",
            },
        },
        {
            name = "Fish pie (Scratch)",
            recipes = {
                "Fish pie",
                "Raw fish pie",
                "Part fish pie (cod)",
                "Part fish pie (trout)",
            },
        },
        {
            name = "Admiral pie (Scratch)",
            recipes = {
                "Admiral pie",
                "Raw admiral pie",
                "Part admiral pie (tuna)",
                "Part admiral pie (salmon)",
            },
        },
        { name = "Pork pie (Semi-Scratch)", recipes = { "Pork pie", "Uncooked pork pie" } },
        { name = "Pork pie (Scratch)", recipes = { "Pork pie", "Uncooked pork pie", "Bacon" } },
        {
            name = "Wild pie (Scratch)",
            recipes = {
                "Wild pie",
                "Raw wild pie",
                "Part wild pie (raw chompy)",
                "Part wild pie (raw bear meat)",
            },
        },
        { name = "Wilder pie", recipes = { "Wilder pie", "Raw wilder pie" } },
        {
            name = "Wilder pie (Scratch)",
            recipes = {
                "Wilder pie",
                "Raw wilder pie",
                "Raw wild pie",
                "Part wild pie (raw chompy)",
                "Part wild pie (raw bear meat)",
            },
        },
        {
            name = "Summer pie (Scratch)",
            recipes = {
                "Summer pie",
                "Raw summer pie",
                "Part summer pie (watermelon)",
                "Part summer pie (strawberry)",
            },
        },
    })

    return recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))
end

local function cheesecake_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Cheesecake",
        "Vanilla cheesecake",
        "Chocolate cheesecake",
        "Strawberry cheesecake",
        "Lemon cheesecake",
        "Bacon cheesecake",
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes))

    return entries
end

local function pizza_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Plain pizza",
        "Anchovy pizza",
        "Pineapple pizza",
        "Banana pizza",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Plain pizza (Scratch)", recipes = { "Plain pizza", "Uncooked pizza", "Incomplete pizza" } },
        { name = "Meat pizza", recipes = { "Meat pizza#Meat pizza_2" } },
        {
            name = "Meat pizza (Scratch)",
            recipes = {
                "Meat pizza#Meat pizza_2",
                "Plain pizza",
                "Uncooked pizza",
                "Incomplete pizza",
            },
        },
        {
            name = "Anchovy pizza (Scratch)",
            recipes = {
                "Anchovy pizza",
                "Plain pizza",
                "Uncooked pizza",
                "Incomplete pizza",
            },
        },
        {
            name = "Pineapple pizza (Scratch)",
            recipes = {
                "Pineapple pizza",
                "Plain pizza",
                "Uncooked pizza",
                "Incomplete pizza",
            },
        },
        {
            name = "Banana pizza (Scratch)",
            recipes = {
                "Banana pizza",
                "Plain pizza",
                "Sliced banana",
                "Uncooked pizza",
                "Incomplete pizza",
            },
        },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))

    return entries
end

local function potatoes_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Baked potato",
        "Chilli potato",
        "Potato with cheese",
        "Egg potato",
        "Mushroom potato",
        "Tuna potato",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Potato with butter", recipes = { "Potato with butter", "Baked potato" } },
        { name = "Potato with butter (Scratch)", recipes = { "Potato with butter", "Baked potato" } },
        {
            name = "Potato with cheese (Scratch)",
            recipes = {
                "Potato with cheese",
                "Potato with butter",
                "Baked potato",
            },
        },
        {
            name = "Chilli potato (Scratch)",
            recipes = {
                "Chilli potato",
                "Potato with butter",
                "Baked potato",
                "Chilli con carne",
                "Spicy sauce",
                "Chopped garlic",
            },
        },
        {
            name = "Egg potato (Scratch)",
            recipes = {
                "Egg potato",
                "Potato with butter",
                "Baked potato",
                "Egg and tomato",
                "Scrambled egg",
                "Uncooked egg",
            },
        },
        {
            name = "Mushroom potato (Scratch)",
            recipes = {
                "Mushroom potato",
                "Potato with butter",
                "Baked potato",
                "Mushroom and onion",
                "Fried mushrooms",
                "Sliced mushrooms",
                "Fried onions",
                "Chopped onion",
            },
        },
        {
            name = "Tuna potato (Semi-Scratch)",
            recipes = {
                "Tuna potato",
                "Tuna and corn",
                "Chopped tuna",
                "Cooked sweetcorn",
            },
        },
        {
            name = "Tuna potato (Scratch)",
            recipes = {
                "Tuna potato",
                "Potato with butter",
                "Baked potato",
                "Tuna and corn",
                "Chopped tuna",
                "Tuna",
                "Cooked sweetcorn",
            },
        },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))

    return entries
end

local function brewing_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Dwarven stout (keg)#Dwarven stout (4)_1",
        "Asgarnian ale (keg)#Asgarnian ale (4)_1",
        "Greenman's ale (keg)#Greenman's ale (4)_1",
        "Mind bomb#Mind bomb (4)_1",
        "Dragon bitter (keg)#Dragon bitter (4)_1",
        "Moonlight mead (keg)#Moonlight mead (4)_1",
        "Axeman's folly (keg)#Axeman's folly (4)_1",
        "Chef's delight (keg)#Chef's delight (4)_1",
        "Slayer's respite (keg)#Slayer's respite (4)_1",
    })
	-- The page name and GE name for kegs differ, have to remap manually.
	-- Correct fix is an optional map from page name -> GE name
	for _, recipe in ipairs(recipes) do
        recipe.name = recipe.products[1].name
        recipe.title = recipe.products[1].name
    end
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Jug of wine", recipes = { "Jug of wine#Jug of wine_2", "Unfermented wine" } },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))
    for _, entry in ipairs(entries) do
        entry.urns = false
    end
    local hardcoded = {
        {
            name        = "Cider (4)",
            level       = 14,
            xp          = 182,
            urns        = false,
            material    = {16, "Cooking apple", 1, "Ale yeast", 2, "Calquat keg"},
            mcount      = 3,
            members     = true
        },
        {
            name        = "Pigswill (4)",
            level       = 64,
            xp          = 380,
            urns        = false,
            material    = { 2, "Bucket of water", 2, "Barley malt", 1, "Ale yeast", 2, "Calquat keg"},
            mcount      = 5,
            members     = true
        },
    }

    return recipe_utils.concat_sequence(entries, hardcoded)
end

local function churning_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Pot of cream",
        "Cream cheese",
        "Chocolate cream cheese",
        "Vanilla cream cheese",
        "Strawberry cream cheese",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Pat of butter", recipes = { "Pat of butter#Pat of butter_2" } },
        { name = "Pat of butter (Scratch)", recipes = { "Pat of butter" } },
        { name = "Cheese", recipes = { "Cheese", "Cheese wheel#Cheese wheel_3" } },
        { name = "Cheese (Semi-Scratch)", recipes = { "Cheese", "Cheese wheel#Cheese wheel_2" } },
        { name = "Cheese (Scratch)", recipes = { "Cheese", "Cheese wheel" } },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))

    return entries
end

local function other_methods()
    local recipes = recipe_utils.single_recipes("Cooking", {
        "Bread",
        "Cooked sweetcorn",
        "Biscuits",
        "Chocolate cake",
        "Pitta bread",
    })
    local chained_recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Chilli con carne", recipes = { "Chilli con carne", "Spicy sauce", "Chopped garlic" } },
        { name = "Scrambled egg", recipes = { "Scrambled egg", "Uncooked egg" } },
        { name = "Egg and tomato", recipes = { "Egg and tomato", "Scrambled egg", "Uncooked egg" } },
        { name = "Stew", recipes = { "Stew", "Uncooked stew", "Incomplete stew (potato)" } },
        { name = "Spicy sauce", recipes = { "Spicy sauce", "Chopped garlic" } },
        { name = "Biscuits (Scratch)", recipes = { "Biscuits", "Biscuit dough" } },
        { name = "Fried onions", recipes = { "Fried onions", "Chopped onion" } },
        { name = "Fried mushrooms", recipes = { "Fried mushrooms", "Sliced mushrooms" } },
        {
            name = "Curry",
            recipes = {
                "Curry",
                "Uncooked curry#Uncooked curry_2",
                "Uncooked stew",
                "Incomplete stew (potato)",
                "Bowl of water",
            },
        },
        {
            name = "Curry",
            recipes = {
                "Curry",
                "Uncooked curry",
                "Uncooked stew",
                "Incomplete stew (potato)",
                "Bowl of water",
            },
        },
        { name = "Tuna and corn", recipes = { "Tuna and corn", "Chopped tuna", "Cooked sweetcorn", "Tuna" } },
    })
    local entries = recipe_utils.format_for_calculator(recipe_utils.concat_sequence(recipes, chained_recipes))
    local hardcoded = {
        {
            name        = "Cake",
            level       = 40,
            xp          = 180,
            material    = {1, "Egg", 1, "Pot of flour", 1, "Bucket of milk"},
            mcount      = 3
        },
        {
            name        = "Chocolate cake",
            title       = "Chocolate cake (Scratch)",
            level       = 50,
            xp          = 210,
            material    = {1, "Egg", 1, "Pot of flour", 1, "Bucket of milk", 1, "Chocolate bar"},
            mcount      = 4
        },
        {
            name        = "Mushroom and onion",
            level       = 57,
            xp          = 120,
            material    = {1, "Bittercap mushroom", 1, "Onion", 1, "Bowl"},
            mcount      = 3,
            members     = true
        },
    }

    return recipe_utils.concat_sequence(entries, hardcoded)
end

local function gnome_drinks_methods()
    return {
        {
            name        = "Fruit Blast",
            level       = 6,
            xp          = 50,
            material    = {2, "Lemon", 1, "Pineapple", 1, "Orange"},
            mcount      = 3,
            members     = true
        }, {
            name        = "Pineapple Punch",
            level       = 8,
            xp          = 70,
            material    = {1, "Lemon", 2, "Orange", 3, "Pineapple", 1, "Lime"},
            mcount      = 4
        }, {
            name        = "Wizard Blizzard",
            level       = 18,
            xp          = 110,
            material    = {2, "Vodka", 1, "Gin", 1, "Orange", 2, "Lime", 1, "Lemon", 2, "Pineapple"},
            mcount      = 6,
            members     = true
        }, {
            name        = "Short Green Guy",
            level       = 20,
            xp          = 120,
            material    = {1, "Vodka", 4, "Lime", 1, "Equa leaves"},
            mcount      = 3,
            members     = true
        }, {
            name        = "Drunk Dragon",
            level       = 32,
            xp          = 160,
            material    = {1, "Vodka", 1, "Gin", 1, "Dwellberries", 1, "Pineapple", 1, "Pot of cream"},
            mcount      = 5,
            members     = true
        }, {
            name        = "Chocolate Saturday",
            level       = 33,
            xp          = 170,
            material    = {1, "Whisky", 1, "Equa leaves", 1, "Bucket of milk", 1, "Chocolate dust", 1, "Pot of cream", 1, "Chocolate bar"},
            mcount      = 6,
            members     = true
        }, {
            name        = "Blurberry Special",
            level       = 37,
            xp          = 180,
            material    = {1, "Vodka", 1, "Brandy", 1, "Gin", 1, "Equa leaves", 2, "Orange", 3, "Lemon", 1, "Lime"},
            mcount      = 7,
            members     = true
        }
    }
end

local function gnome_baking_methods()
    local recipes = recipe_utils.recipe_chains("Cooking", {
        {
            name = "Toad crunchies",
            cancel_returned = true,
            recipes = {
                "Toad crunchies",
                "Unfinished toad crunchy",
                "Half made toad crunchy",
                "Half baked crunchy",
                "Raw crunchies",
            },
        },
        {
            name = "Spicy crunchies",
            cancel_returned = true,
            recipes = {
                "Spicy crunchies",
                "Unfinished spicy crunchy",
                "Half made spicy crunchy",
                "Half baked crunchy",
                "Raw crunchies",
            },
        },
        {
            name = "Worm crunchies",
            cancel_returned = true,
            recipes = {
                "Worm crunchies",
                "Unfinished worm crunchy",
                "Half made worm crunchy",
                "Half baked crunchy",
                "Raw crunchies",
            },
        },
        {
            name = "Chocolate chip crunchies",
            cancel_returned = true,
            recipes = {
                "Chocchip crunchies",
                "Unfinished choc chip crunchy",
                "Half made choc chip crunchy",
                "Half baked crunchy",
                "Raw crunchies",
            },
        },
        {
            name = "Fruit batta",
            cancel_returned = true,
            recipes = {
                "Fruit batta",
                "Unfinished fruit batta",
                "Half made fruit batta",
                "Half baked batta",
                "Raw batta",
            },
        },
        {
            name = "Toad batta",
            cancel_returned = true,
            recipes = {
                "Toad batta",
                "Half made toad batta",
                "Half baked batta",
                "Raw batta",
            },
        },
        {
            name = "Worm batta",
            cancel_returned = true,
            recipes = {
                "Worm batta",
                "Unfinished worm batta",
                "Half made worm batta",
                "Half baked batta",
                "Raw batta",
            },
        },
        {
            name = "Vegetable batta",
            cancel_returned = true,
            recipes = {
                "Vegetable batta",
                "Unfinished veg batta",
                "Half made veg batta",
                "Half baked batta",
                "Raw batta",
            },
        },
        {
            name = "Cheese and tomato batta",
            cancel_returned = true,
            recipes = {
                "Cheese+tom batta",
                "Unfinished cheese and tom batta",
                "Half made cheese and tom batta",
                "Half baked batta",
                "Raw batta",
            },
        },
        {
            name = "Worm hole",
            cancel_returned = true,
            recipes = {
                "Worm hole",
                "Unfinished worm bowl",
                "Half made worm bowl",
                "Half baked bowl",
                "Raw gnomebowl",
            },
        },
        {
            name = "Veg ball",
            cancel_returned = true,
            recipes = {
                "Veg ball",
                "Unfinished veg bowl",
                "Half made veg bowl",
                "Half baked bowl",
                "Raw gnomebowl",
            },
        },
        {
            name = "Tangled toads' legs",
            cancel_returned = true,
            recipes = {
                "Tangled toads' legs",
                "Half made toad bowl",
                "Half baked bowl",
                "Raw gnomebowl",
            },
        },
        {
            name = "Chocolate bomb",
            cancel_returned = true,
            recipes = {
                "Chocolate bomb",
                "Unfinished choc bowl",
                "Half made choc bowl",
                "Half baked bowl",
                "Raw gnomebowl",
            },
        },
    })
    return recipe_utils.format_for_calculator(recipes)
end

local function primal_feast_methods()
    return {
        {
            name        = "Primal dessert",
            level       = 99,
            xp          = 800,
            material    = {1, "Dragonfruit", 1, "Golden watermelon", 1, "Mango", 1, "White strawberry"},
            mcount      = 4,
            members     = true
        }, {
            name        = "Primal feast",
            level       = 115,
            xp          = 1000,
            material    = {1, "Primal dessert", 1, "Primal main course", 1, "Primal starter"},
            mcount      = 3,
            trade       = 0,
            members     = true
        }, {
            name        = "Primal starter",
            level       = 99,
            xp          = 800,
            material    = {1, "Cannonball cabbage", 1, "Sweet potato", 1, "Rainbow sweetcorn", 1, "Raw oculi apoterrasaur meat"},
            mcount      = 4,
            members     = true
        }, {
            name        = "Primal main course",
            level       = 99,
            xp          = 800,
            material    = {1, "Heirloom tomato", 1, "Raw malletops meat", 1, "Raw pavosaurus rex meat", 1, "Red onion"},
            mcount      = 4,
            members     = true
        }, {
            name        = "Primal feast",
            title       = "Primal feast (Scratch)",
            level       = 115,
            xp          = 3400,
            material    = {1, "Cannonball cabbage", 1, "Sweet potato", 1, "Rainbow sweetcorn", 1, "Raw oculi apoterrasaur meat", 1, "Heirloom tomato", 1, "Raw malletops meat", 1, "Raw pavosaurus rex meat", 1, "Red onion", 1, "Dragonfruit", 1, "Golden watermelon", 1, "Mango", 1, "White strawberry"},
            mcount      = 12,
            trade       = 0,
            members     = true
        }
    }
end

local function dungeoneering_methods()
    local recipes = recipe_utils.recipe_chains("Cooking", {
        { name = "Cave potato", recipes = { "Baked cave potato" } },
        { name = "Gissel potato", recipes = { "Gissel potato", "Baked cave potato" } },
        { name = "Edicap potato", recipes = { "Edicap potato", "Baked cave potato" } },
        { name = "Heim crab", recipes = { "Heim crab" } },
        { name = "Heim crab potato", recipes = { "Heim crab potato", "Baked cave potato", "Heim crab" } },
        { name = "Heim crab and gissel potato", recipes = { "Heim crab and gissel potato", "Heim crab potato", "Baked cave potato", "Heim crab" } },
        { name = "Heim crab and edicap potato", recipes = { "Heim crab and edicap potato", "Heim crab potato", "Baked cave potato", "Heim crab" } },
        { name = "Red-eye", recipes = { "Red-eye" } },
        { name = "Red-eye potato", recipes = { "Red-eye potato", "Baked cave potato", "Red-eye" } },
        { name = "Red-eye and gissel potato", recipes = { "Red-eye and gissel potato", "Red-eye potato", "Baked cave potato", "Red-eye" } },
        { name = "Red-eye and edicap potato", recipes = { "Red-eye and edicap potato", "Red-eye potato", "Baked cave potato", "Red-eye" } },
        { name = "Dusk eel", recipes = { "Dusk eel" } },
        { name = "Dusk eel potato", recipes = { "Dusk eel potato", "Baked cave potato", "Dusk eel" } },
        { name = "Dusk eel and gissel potato", recipes = { "Dusk eel and gissel potato", "Dusk eel potato", "Baked cave potato", "Dusk eel" } },
        { name = "Dusk eel and edicap potato", recipes = { "Dusk eel and edicap potato", "Dusk eel potato", "Baked cave potato", "Dusk eel" } },
        { name = "Giant flatfish", recipes = { "Giant flatfish" } },
        { name = "Flatfish potato", recipes = { "Giant flatfish potato", "Baked cave potato", "Giant flatfish" } },
        { name = "Flatfish and gissel potato", recipes = { "Flatfish and gissel potato", "Giant flatfish potato", "Baked cave potato", "Giant flatfish" } },
        { name = "Flatfish and edicap potato", recipes = { "Flatfish and edicap potato", "Giant flatfish potato", "Baked cave potato", "Giant flatfish" } },
        { name = "Short-finned eel", recipes = { "Short-finned eel" } },
        { name = "Short-fin potato", recipes = { "Short-fin eel potato", "Baked cave potato", "Short-finned eel" } },
        { name = "Short-fin and gissel potato", recipes = { "Short-fin and gissel potato", "Short-fin eel potato", "Baked cave potato", "Short-finned eel" } },
        { name = "Short-fin and edicap potato", recipes = { "Short-fin and edicap potato", "Short-fin eel potato", "Baked cave potato", "Short-finned eel" } },
        { name = "Web snipper", recipes = { "Web snipper" } },
        { name = "Snipper potato", recipes = { "Snipper potato", "Baked cave potato", "Web snipper" } },
        { name = "Snipper and gissel potato", recipes = { "Snipper and gissel potato", "Snipper potato", "Baked cave potato", "Web snipper" } },
        { name = "Snipper and edicap potato", recipes = { "Snipper and edicap potato", "Snipper potato", "Baked cave potato", "Web snipper" } },
        { name = "Bouldabass", recipes = { "Bouldabass" } },
        { name = "Bouldabass potato", recipes = { "Bouldabass potato", "Baked cave potato", "Bouldabass" } },
        { name = "Bouldabass and gissel potato", recipes = { "Bouldabass and gissel potato", "Gissel potato", "Baked cave potato", "Bouldabass" } },
        { name = "Bouldabass and edicap potato", recipes = { "Bouldabass and edicap potato", "Bouldabass potato", "Baked cave potato", "Bouldabass" } },
        { name = "Salve eel", recipes = { "Salve eel" } },
        { name = "Salve eel potato", recipes = { "Salve eel potato", "Baked cave potato", "Salve eel" } },
        { name = "Salve eel and gissel potato", recipes = { "Salve eel and gissel potato", "Salve eel potato", "Baked cave potato", "Salve eel" } },
        { name = "Salve eel and edicap potato", recipes = { "Salve eel and edicap potato", "Salve eel potato", "Baked cave potato", "Salve eel" } },
        { name = "Blue crab", recipes = { "Blue crab" } },
        { name = "Blue crab potato", recipes = { "Blue crab potato", "Baked cave potato", "Blue crab" } },
        { name = "Blue crab and gissel potato", recipes = { "Blue crab and gissel potato", "Blue crab potato", "Baked cave potato", "Blue crab" } },
        { name = "Blue crab and edicap potato", recipes = { "Blue crab and edicap potato", "Blue crab potato", "Baked cave potato", "Blue crab" } },
        { name = "Cave moray", recipes = { "Cave moray" } },
        { name = "Moray potato", recipes = { "Cave moray potato", "Baked cave potato", "Cave moray" } },
        { name = "Moray and gissel potato", recipes = { "Moray and gissel potato", "Cave moray potato", "Baked cave potato", "Cave moray" } },
        { name = "Moray and edicap potato", recipes = { "Moray and edicap potato", "Cave moray potato", "Baked cave potato", "Cave moray" } },
    })
    local entries = recipe_utils.format_for_calculator(recipes)
    -- Food cooked in Daemonheim does not fill urns
    for _, entry in ipairs(entries) do
        entry.urns = false
    end

    return entries
end

local function urns_methods()
    return {
        {
            name        = "Cracked cooking urn",
            xp          = 2400,
            urns        = false,
            maxLevel    = 10,
            material    = {1, "Cracked cooking urn (no rune)", 1, "Fire rune"},
            mcount      = 2,
            trade       = 0,
            mtrade      = 0
        }, {
            name        = "Cracked cooking urn",
            title       = "Cracked cooking urn (Urn Enhancer)",
            xp          = 2500,
            urns        = false,
            maxLevel    = 10,
            material    = {1, "Cracked cooking urn (no rune)", 1, "Fire rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Fragile cooking urn",
            xp          = 3300,
            urns        = false,
            maxLevel    = 25,
            material    = {1, "Fragile cooking urn (no rune)", 1, "Fire rune"},
            mcount      = 2,
            trade       = 0,
            mtrade      = 0
        }, {
            name        = "Fragile cooking urn",
            title       = "Fragile cooking urn (Urn Enhancer)",
            xp          = 3437.5,
            urns        = false,
            maxLevel    = 25,
            material    = {1, "Fragile cooking urn (no rune)", 1, "Fire rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Plain cooking urn",
            xp          = 5700,
            urns        = false,
            maxLevel    = 40,
            material    = {1, "Plain cooking urn (no rune)", 1, "Fire rune"},
            mcount      = 2,
            trade       = 0,
            mtrade      = 0
        }, {
            name        = "Plain cooking urn",
            title       = "Plain cooking urn (Urn Enhancer)",
            xp          = 5937.5,
            urns        = false,
            maxLevel    = 40,
            material    = {1, "Plain cooking urn (no rune)", 1, "Fire rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Strong cooking urn",
            xp          = 6300,
            urns        = false,
            maxLevel    = 55,
            material    = {1, "Strong cooking urn (no rune)", 1, "Fire rune"},
            mcount      = 2,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Strong cooking urn",
            title       = "Strong cooking urn (Urn Enhancer)",
            xp          = 6562.5,
            urns        = false,
            maxLevel    = 55,
            material    = {1, "Strong cooking urn (no rune)", 1, "Fire rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Decorated cooking urn",
            xp          = 9285,
            urns        = false,
            maxLevel    = -1,
            material    = {1, "Decorated cooking urn (no rune)", 1, "Fire rune"},
            mcount      = 2,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Decorated cooking urn",
            title       = "Decorated cooking urn (Urn Enhancer)",
            xp          = 9671.875,
            urns        = false,
            maxLevel    = -1,
            material    = {1, "Decorated cooking urn (no rune)", 1, "Fire rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Exquisite cooking urn",
            xp          = 14037.5,
            urns        = false,
            maxLevel    = -1,
            material    = {1, "Exquisite cooking urn (no rune)", 1, "Fire rune"},
            mcount      = 2,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }, {
            name        = "Exquisite cooking urn",
            title       = "Exquisite cooking urn (Urn Enhancer)",
            xp          = 14739.375,
            urns        = false,
            maxLevel    = -1,
            material    = {1, "Exquisite cooking urn (no rune)", 1, "Fire rune", 1/150, "Divine charge"},
            mcount      = 3,
            trade       = 0,
            mtrade      = 0,
            members     = true
        }
    }
end

return function(trainMethod)
    if trainMethod == "Meat" then
        return meat_methods()
    elseif trainMethod == "Fish" then
        return fish_methods()
    elseif trainMethod == "Pie" then
        return pie_methods()
    elseif trainMethod == "Cheesecake" then
        return cheesecake_methods()
    elseif trainMethod == "Pizza" then
        return pizza_methods()
    elseif trainMethod == "Potatoes" then
        return potatoes_methods()
    elseif trainMethod == "Brewing" then
        return brewing_methods()
    elseif trainMethod == "Churning" then
        return churning_methods()
    elseif trainMethod == "Other" then
        return other_methods()
    elseif trainMethod == "Gnome Drinks" then
        return gnome_drinks_methods()
    elseif trainMethod == "Gnome Baking" then
        return gnome_baking_methods()
    elseif trainMethod == "Primal Feast" then
        return primal_feast_methods()
    elseif trainMethod == "Dungeoneering" then
        return dungeoneering_methods()
    elseif trainMethod == "Urns" then
        return urns_methods()
    elseif trainMethod == "All" then
        return recipe_utils.concat_sequence(
            meat_methods(),
            fish_methods(),
            pie_methods(),
            cheesecake_methods(),
            pizza_methods(),
            potatoes_methods(),
            brewing_methods(),
            churning_methods(),
            other_methods(),
            gnome_drinks_methods(),
            gnome_baking_methods(),
            primal_feast_methods(),
            dungeoneering_methods()
        )
    end
end