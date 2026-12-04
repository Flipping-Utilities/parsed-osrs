--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * familiar: Link to related summoning familiar
        * familiarTitle: Alternative name for summoning familiar
        * familiarIcon: Image location for summoming familiars pouch icon
        * useXp: Experience from using a scroll
        * members:  Indicates whether an item is members-only content
--]=]
local skillData = {}
local recipe_utils = require("Module:Sandbox/User:Tinwerume/Skill calc/recipe_utils")

--------------------------------------------------------------------------------
-- Familiars: each pouch with the scroll it makes, by the charm the pouch is made with
--------------------------------------------------------------------------------

local gold_familiars = {
    { pouch = "Spirit wolf pouch", scroll = "Spirit Wolf scroll (Howl)" },
    { pouch = "Dreadfowl pouch", scroll = "Dreadfowl scroll (Dreadfowl Strike)" },
    { pouch = "Spirit spider pouch", scroll = "Spirit Spider scroll (Egg Spawn)" },
    { pouch = "Thorny snail pouch", scroll = "Thorny Snail scroll (Slime Spray)" },
    { pouch = "Granite crab pouch", scroll = "Granite Crab scroll (Stony Shell)" },
    { pouch = "Spirit mosquito pouch", scroll = "Spirit Mosquito scroll (Pester)" },
    { pouch = "Jackalope pouch", scroll = "Jackalope scroll (Dig for Soil)" },
    { pouch = "Bull ant pouch", scroll = "Bull Ant scroll (Unburden)" },
    { pouch = "Spirit terrorbird pouch", scroll = "Spirit Terrorbird scroll (Tireless Run)" },
    { pouch = "Barker toad pouch", scroll = "Barker Toad scroll (Toad Bark)" },
    { pouch = "War tortoise pouch", scroll = "War Tortoise scroll (Testudo)" },
    { pouch = "Arctic bear pouch", scroll = "Arctic Bear scroll (Arctic Blast)" },
}

local green_familiars = {
    { pouch = "Desert wyrm pouch", scroll = "Desert Wyrm scroll (Electric Lash)" },
    { pouch = "Compost mound pouch", scroll = "Compost Mound scroll (Generate Compost)" },
    { pouch = "Beaver pouch", scroll = "Beaver scroll (Multichop)" },
    { pouch = "Void ravager pouch", scroll = "Void scroll (Call to Arms)#Void scroll (Call to Arms)_1" },
    { pouch = "Macaw pouch", scroll = "Macaw scroll (Herbcall)" },
    { pouch = "Spirit cockatrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_1" },
    { pouch = "Spirit guthatrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_3" },
    { pouch = "Spirit saratrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_5" },
    { pouch = "Spirit zamatrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_7" },
    { pouch = "Spirit pengatrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_4" },
    { pouch = "Spirit coraxatrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_2" },
    { pouch = "Spirit vulatrice pouch", scroll = "Spirit Cockatrice scroll (Petrifying Gaze)#Spirit Cockatrice scroll (Petrifying Gaze)_6" },
    { pouch = "Magpie pouch", scroll = "Magpie scroll (Thieving Fingers)" },
    { pouch = "Abyssal parasite pouch", scroll = "Abyssal Parasite scroll (Abyssal Drain)" },
    { pouch = "Ibis pouch", scroll = "Ibis scroll (Fish Rain)" },
    { pouch = "Abyssal lurker pouch", scroll = "Abyssal Lurker scroll (Abyssal Stealth)" },
    { pouch = "Bunyip pouch", scroll = "Bunyip scroll (Swallow Whole)" },
    { pouch = "Fruit bat pouch", scroll = "Fruit Bat scroll (Fruitfall)" },
    { pouch = "Forge regent pouch", scroll = "Forge Regent scroll (Inferno)" },
    { pouch = "Giant ent pouch", scroll = "Giant Ent scroll (Acorn Missile)" },
    { pouch = "Holy scarab pouch", scroll = "Holy scarab scroll (Bone Conjure)" },
    { pouch = "Hydra pouch", scroll = "Hydra scroll (Regrowth)" },
    { pouch = "Unicorn stallion pouch", scroll = "Unicorn Stallion scroll (Healing Aura)" },
    { pouch = "Abyssal titan pouch", scroll = "Abyssal Titan scroll (Essence Shipment)" },
}

local crimson_familiars = {
    { pouch = "Spirit scorpion pouch", scroll = "Spirit Scorpion scroll (Venom Shot)" },
    { pouch = "Spirit tz-kih pouch", scroll = "Spirit Tz-Kih scroll (Fireball Assault)" },
    { pouch = "Vampyre bat pouch", scroll = "Vampyre Bat scroll (Vampyre Touch)" },
    { pouch = "Honey badger pouch", scroll = "Honey Badger scroll (Insane Ferocity)" },
    { pouch = "Evil turnip pouch", scroll = "Evil Turnip scroll (Evil Flames)" },
    { pouch = "Pyrelord pouch", scroll = "Pyrelord scroll (Immense Heat)" },
    { pouch = "Bloated leech pouch", scroll = "Bloated Leech scroll (Blood Drain)" },
    { pouch = "Smoke devil pouch", scroll = "Smoke Devil scroll (Dust Cloud)" },
    { pouch = "Spirit cobra pouch", scroll = "Spirit Cobra scroll (Ophidian Incubation)" },
    { pouch = "Stranger plant pouch", scroll = "Stranger Plant scroll (Poisonous Blast)" },
    { pouch = "Ravenous locust pouch", scroll = "Ravenous Locust scroll (Famine)" },
    { pouch = "Phoenix pouch", scroll = "Phoenix scroll (Rise From the Ashes)" },
    { pouch = "Granite lobster pouch", scroll = "Granite Lobster scroll (Crushing Claw)" },
    { pouch = "Praying mantis pouch", scroll = "Praying Mantis scroll (Mantis Strike)" },
    { pouch = "Talon beast pouch", scroll = "Talon Beast scroll (Deadly Claw)" },
    { pouch = "Brawler demon pouch", scroll = "Lesser Demon scroll (Ring of Fire)#Lesser Demon scroll (Ring of Fire)_1" },
    { pouch = "Deacon demon pouch", scroll = "Lesser Demon scroll (Ring of Fire)#Lesser Demon scroll (Ring of Fire)_2" },
    { pouch = "Executioner demon pouch", scroll = "Lesser Demon scroll (Ring of Fire)#Lesser Demon scroll (Ring of Fire)_3" },
    { pouch = "Spirit dagannoth pouch", scroll = "Spirit Dagannoth scroll (Spike Shot)" },
    { pouch = "Swamp titan pouch", scroll = "Swamp Titan scroll (Swamp Plague)" },
    { pouch = "Wolpertinger pouch", scroll = "Wolpertinger scroll (Magic Focus)" },
    { pouch = "Iron titan pouch", scroll = "Iron Titan scroll (Iron Within)" },
    { pouch = "Pack yak pouch", scroll = "Pack Yak scroll (Winter Storage)" },
    { pouch = "Pack mammoth pouch", scroll = "Pack Mammoth scroll (Mammoth Feast)" },
    { pouch = "Steel titan pouch", scroll = "Steel Titan scroll (Steel of Legends)" },
}

local blue_familiars = {
    { pouch = "Albino rat pouch", scroll = "Albino Rat scroll (Cheese Feast)" },
    { pouch = "Spirit kalphite pouch", scroll = "Spirit Kalphite scroll (Sandstorm)" },
    { pouch = "Giant chinchompa pouch", scroll = "Giant Chinchompa scroll (Explode)" },
    { pouch = "Void shifter pouch", scroll = "Void scroll (Call to Arms)#Void scroll (Call to Arms)_2" },
    { pouch = "Void spinner pouch", scroll = "Void scroll (Call to Arms)#Void scroll (Call to Arms)_3" },
    { pouch = "Void torcher pouch", scroll = "Void scroll (Call to Arms)#Void scroll (Call to Arms)_4" },
    { pouch = "Bronze minotaur pouch", scroll = "Bronze Minotaur scroll (Bronze Bull Rush)" },
    { pouch = "Iron minotaur pouch", scroll = "Iron Minotaur scroll (Iron Bull Rush)" },
    { pouch = "Spirit jelly pouch", scroll = "Spirit Jelly scroll (Dissolve)" },
    { pouch = "Steel minotaur pouch", scroll = "Steel Minotaur scroll (Steel Bull Rush)" },
    { pouch = "Spirit graahk pouch", scroll = "Spirit Graahk scroll (Goad)" },
    { pouch = "Spirit kyatt pouch", scroll = "Spirit Kyatt scroll (Ambush)" },
    { pouch = "Spirit larupia pouch", scroll = "Spirit Larupia scroll (Rending)" },
    { pouch = "Karam. overlord pouch", scroll = "Karamthulu Overlord scroll (Doomsphere)" },
    { pouch = "Mithril minotaur pouch", scroll = "Mithril Minotaur scroll (Mithril Bull Rush)" },
    { pouch = "Obsidian golem pouch", scroll = "Obsidian Golem scroll (Volcanic Strength)" },
    { pouch = "Adamant minotaur pouch", scroll = "Adamant Minotaur scroll (Adamant Bull Rush)" },
    { pouch = "Fire titan pouch", scroll = "Elemental Titan scroll (Titan's Constitution)#Elemental Titan scroll (Titan's Constitution)_1" },
    { pouch = "Ice titan pouch", scroll = "Elemental Titan scroll (Titan's Constitution)#Elemental Titan scroll (Titan's Constitution)_3" },
    { pouch = "Moss titan pouch", scroll = "Elemental Titan scroll (Titan's Constitution)#Elemental Titan scroll (Titan's Constitution)_2" },
    { pouch = "Lava titan pouch", scroll = "Lava Titan scroll (Ebon Thunder)" },
    { pouch = "Rune minotaur pouch", scroll = "Rune Minotaur scroll (Rune Bull Rush)" },
    { pouch = "Light creature pouch", scroll = "Light Creature scroll (Enlightenment)" },
    { pouch = "Geyser titan pouch", scroll = "Geyser Titan scroll (Boil)" },
}

local elder_familiars = {
    { pouch = "Nightmare muspah pouch", scroll = "Muspah scroll (Siphon Self)" },
    { pouch = "Blood nihil pouch", scroll = "Nihil scroll (Annihilate)#Nihil scroll (Annihilate)_1" },
    { pouch = "Ice nihil pouch", scroll = "Nihil scroll (Annihilate)#Nihil scroll (Annihilate)_4" },
    { pouch = "Shadow nihil pouch", scroll = "Nihil scroll (Annihilate)#Nihil scroll (Annihilate)_2" },
    { pouch = "Smoke nihil pouch", scroll = "Nihil scroll (Annihilate)#Nihil scroll (Annihilate)_3" },
}

local dungeoneering_tiers = { "Cub", "Little", "Naïve", "Keen", "Brave", "Brah", "Naabe", "Wise", "Adept", "Sachem" }
local dungeoneering_familiars = {
    { familiar = "bloodrager", scroll = "Sundering strike" },
    { familiar = "deathslinger", scroll = "Poisonous shot" },
    { familiar = "stormbringer", scroll = "Snaring wave" },
    { familiar = "hoardstalker", scroll = "Aptitude" },
    { familiar = "worldbearer", scroll = "Second wind" },
    { familiar = "skinweaver", scroll = "Glimmer of light" },
}

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

--[=[ pouches_of
-- Inputs:
--      familiars   sequence of { pouch = "Pouch", scroll = "Scroll" }
-- Returns:
--      sequence of the pouch names, to pass to recipe_utils.single_recipes
--]=]
local function extract_pouches(familiars)
    local recipe_ids = {}
    for _, familiar in ipairs(familiars) do
        table.insert(recipe_ids, familiar.pouch)
    end
    return recipe_ids
end

--[=[ format_for_summoning
-- Converts pouch recipes into the entry format Module:Skill calc reads for Summoning.
-- Inputs:
--      recipes     sequence of recipes as returned by recipe_utils.single_recipes
-- Returns:
--      sequence of entries as returned by recipe_utils.format_for_calculator, changed so that
--          - charm     is the name of the charm the pouch is made with, e.g. "Gold", and that
--                      charm is left out of material
--          - title     is the name of the familiar, i.e. the pouch's name without " pouch"
--]=]
local function format_for_summoning(recipes)
    local charms = {}
    for index, recipe in ipairs(recipes) do
        for _, charm in ipairs({ "Gold", "Green", "Crimson", "Blue", "Elder" }) do
            -- Dungeoneering recipes name the charm either way
            for _, charm_item in ipairs({ charm .. " charm", charm .. " charm (Dungeoneering)" }) do
                if recipe.materials[charm_item] then
                    charms[index] = charm
                    recipe.materials[charm_item] = nil
                end
            end
        end
        recipe.title = string.match(recipe.name, "^(.*) pouch$") or recipe.name
    end
    local entries = recipe_utils.format_for_calculator(recipes)
    for index, entry in ipairs(entries) do
        entry.charm = charms[index]
    end
    return entries
end

--------------------------------------------------------------------------------
-- Training methods
--------------------------------------------------------------------------------

local function gold_charms_methods()
    return recipe_utils.single_recipes("Summoning", extract_pouches(gold_familiars))
end

local function green_charms_methods()
    return recipe_utils.single_recipes("Summoning", extract_pouches(green_familiars))
end

local function crimson_charms_methods()
    return recipe_utils.single_recipes("Summoning", extract_pouches(crimson_familiars))
end

local function blue_charms_methods()
    return recipe_utils.single_recipes("Summoning", extract_pouches(blue_familiars))
end

local function elder_charms_methods()
    return recipe_utils.single_recipes("Summoning", extract_pouches(elder_familiars))
end

local function all_charms_methods()
    local familiars = recipe_utils.concat(
        gold_familiars,
        green_familiars,
        crimson_familiars,
        blue_familiars,
        elder_familiars
    )
    return recipe_utils.single_recipes("Summoning", extract_pouches(familiars))
end

local function scrolls_methods()
    local familiars = recipe_utils.concat(
        gold_familiars,
        green_familiars,
        crimson_familiars,
        blue_familiars,
        elder_familiars
    )
    local chains = {}
    for _, familiar in ipairs(familiars) do
        local name = string.match(familiar.scroll, "^[^#]*")
        -- A scroll made from several pouches is listed once for each, named with its pouch
        if string.find(familiar.scroll, "#", 1, true) then
            name = string.sub(name, 1, -2) .. ", " .. familiar.pouch .. ")"
        end
        table.insert(chains, { name = name, recipes = { familiar.scroll } })
    end
    return recipe_utils.recipe_chains("Summoning", chains)
end

local function dungeoneering_pouches_methods()
    local recipe_ids = {}
    for _, tier in ipairs(dungeoneering_tiers) do
        for _, kind in ipairs(dungeoneering_familiars) do
            table.insert(recipe_ids, tier .. " " .. kind.familiar .. " pouch")
        end
    end
    return recipe_utils.single_recipes("Summoning", recipe_ids)
end

local function dungeoneering_scrolls_methods()
    local recipe_ids = {}
    for _, tier in ipairs(dungeoneering_tiers) do
        for _, kind in ipairs(dungeoneering_familiars) do
            table.insert(recipe_ids, kind.scroll .. " (" .. string.lower(tier) .. " " .. kind.familiar .. ")")
        end
    end
    return recipe_utils.single_recipes("Summoning", recipe_ids)
end

return function(trainMethod)
    if trainMethod == "Gold charms" then
        return format_for_summoning(gold_charms_methods())
    elseif trainMethod == "Green charms" then
        return format_for_summoning(green_charms_methods())
    elseif trainMethod == "Crimson charms" then
        return format_for_summoning(crimson_charms_methods())
    elseif trainMethod == "Blue charms" then
        return format_for_summoning(blue_charms_methods())
    elseif trainMethod == "Elder charms" then
        return format_for_summoning(elder_charms_methods())
    elseif trainMethod == "All charms" then
        return format_for_summoning(all_charms_methods())
    elseif trainMethod == "Scrolls" then
        return recipe_utils.format_for_calculator(scrolls_methods())
    elseif trainMethod == "Dungeoneering - Pouches" then
        return format_for_summoning(dungeoneering_pouches_methods())
    elseif trainMethod == "Dungeoneering - Scrolls" then
        return recipe_utils.format_for_calculator(dungeoneering_scrolls_methods())
    end
end