local p = {}

local paramtest = require('Module:Paramtest')
local yesno = require('Module:Yesno')
local scp = require('Module:Skill clickpic')._main
local editbutton = require('Module:Edit button')
local edit = editbutton("'''?''' (edit)")

-- string.lower which also accepts `nil` values without erroring
local function lc(str)
    return str and string.lower(str)
end

-- multiply num by mul, rounded to 1 decimal
local function times(num, mul)
    return math.floor((tonumber(num) or 0) * mul * 10) / 10
end

--- Rename args per `map`, then fill in defaults.
---@param args table<string, string> Arguments from the template
---@param map table<string, string> Map from friendly arg names -> internal parameter names, e.g. {'level': 'skill1lvl'}
---@param default_values table<string, any> Map from internal parameter names -> default values, e.g. {'skill1name': 'Firemaking'}
---@return table<string, any> Map from internal parameter names -> values
local function apply_preset(args, map, default_values)
    local newargs = {}
    -- by default, translate |version= to |bucketname= for all presets
    if paramtest.has_content(args.version) then
        map.version = 'bucketname'
    end
    -- make a copy to work in
    for prop, val in pairs(args) do
        --mw.logObject({ prop, val })
        local num = string.match(prop, "%d+$") or ''
        local nonum = string.gsub(prop, num .. '$', '')
        local mapped = map[nonum]
        if mapped and not tonumber(mapped[#mapped]) then
            -- only add the number back if the map target doesn't already specify a switch number
            mapped = mapped .. num
        end
        if mapped then
            -- if a map exists, insert the specified value from this parameter.
            -- If the user manually set this parameter already, don't override
            newargs[mapped] = args[mapped] or val
        else
            -- not in the list to copy, so no mapping to do; simply copy it from the original
            newargs[prop] = val
        end
    end
    -- copy default_values array to newargs, if not already set
    for prop, val in pairs(default_values) do
        -- overwrite only if the destination is not already defined
        newargs[prop] = newargs[prop] or val
    end
    return newargs
end

local function clickpicsarg(names, lvls)
    local ret = ''
    for i, lvl in ipairs(lvls) do
        local name = names[i]
        if paramtest.has_content(name) and paramtest.has_content(lvl) then
            ret = ret .. scp(name, lvl)
        end
    end
    if ret ~= '' then
        return ret
    else
        return edit
    end
end

function p.agility(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        course = 'loc',
    }
    local default_values = {
        skill1name = "Agility",
        locname = "[[Agility#Agility courses|Agility course]]",
    }
    local mustargs = {
        'type',
    }

    if paramtest.has_content(args.failxp) then
        default_values.version1 = "Success"
        default_values.skill1lvl1 = args.level
        default_values.skill1exp1 = args.xp
        default_values.skill1note1 = args.xpnote

        default_values.version2 = "Failure"
        default_values.skill1lvl2 = args.level
        default_values.skill1exp2 = args.failxp
        default_values.skill1label2 = "XP on failure"
    end
    return apply_preset(args, map, default_values), mustargs
end

function p.divination(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
    }
    local default_values = {
        skill1name = "Divination",
    }
    local mustargs = {
    }
    return apply_preset(args, map, default_values), mustargs
end

function p.farming(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
    }
    local default_values = {
        skill1name = "Farming",
    }
    local mustargs = {
    }
    return apply_preset(args, map, default_values), mustargs
end

function p.firemaking(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
    }
    local default_values = {
        skill1name = "Firemaking",
        tool = "[[Tinderbox]]",
    }
    local mustargs = {
        'tool', 'type'
    }

    -- Variants
    if lc(args.type) == 'logs' then
        default_values.facility = "N/A"
        default_values.tool = "[[Tinderbox]]"
        default_values.skill1name = "Firemaking"
        default_values.item = "[[" .. args.name .. "]]"

        default_values.version1 = "Light fire"
        default_values.skill1lvl1 = args.level
        default_values.skill1exp1 = tonumber(args.xp)
        default_values.time1 = 'N/A'

        local variant_n = 2

        if (args.bonfirexp) then
            default_values["version" .. variant_n] = "Bonfire"
            default_values["skill1lvl" .. variant_n] = args.level
            default_values["skill1exp" .. variant_n] = tonumber(args.bonfirexp) or -1
            default_values["facility" .. variant_n] = "[[Bonfire]]"
            default_values["time" .. variant_n] = args.bonfireinterval
            default_values["timename"] = 'Bonfire interval'
            variant_n = variant_n + 1
            table.insert(mustargs, 'time')
        end

        if (args.bowlevel) then
            default_values["version" .. variant_n] = "Bow"
            default_values["tool" .. variant_n] = "[[Bow]]"
            default_values["skill1lvl" .. variant_n] = args.bowlevel
            default_values["skill1exp" .. variant_n] = tonumber(args.xp)
            default_values["skill1note" .. variant_n] = "Requires [[Barbarian Firemaking]] training.<br>" ..
                (args.xpnote2 or args.xpnote or '')
            default_values["time" .. variant_n] = 'N/A'
            variant_n = variant_n + 1
        end

        if (args.pyrelevel) then
            default_values["skill2name" .. variant_n] = "Crafting"
            -- Hide Crafting XP for the other buckets
            for i = 1, variant_n - 1 do
                default_values["skill2exp" .. i] = -1
            end
            default_values["version" .. variant_n] = "Pyre ship"
            default_values["tool" .. variant_n] = "[[Tinderbox]] or [[bow]], and a [[hatchets|hatchet]]"
            default_values["skill1note" .. variant_n] = "Requires [[Barbarian Firemaking]] training.<br>" ..
                (args.xpnote2 or args.xpnote or '')
            default_values["skill2lvl" .. variant_n] = args.pyrelevel
            default_values["skill2exp" .. variant_n] = args.craftxp
            default_values["facility" .. variant_n] = "[[Pyre boat#Site|Pyre site]]"
            default_values["time" .. variant_n] = 'N/A'
        end

    elseif lc(args.type) == 'pyre' then
        default_values.facility = "[[Funeral pyre (Mort'ton)|Mort'ton funeral pyre]]"
        default_values.skill2name = "Prayer"
        default_values.skill2lvl = '1'
    elseif lc(args.type) == 'light' then
        default_values.skill1exp = '0'
    end
    local newargs = apply_preset(args, map, default_values)
    -- Pyre pages list only the other item burned (remains on pyre logs pages, pyre logs on remains pages).
    -- Add the page's own item so the recipe has both as materials.
    if lc(args.type) == 'pyre' then
        for prop, val in pairs(newargs) do
            if string.match(prop, "^item%d*$") then
                newargs[prop] = val .. ", [[" .. args.name .. "]]"
            end
        end
    end
    if lc(newargs.tool) == 'no' then newargs.tool = 'N/A' end
    local types = {
        logs = 'Logs',
        pyre = '[[Pyre logs]]',
        light = '[[Light sources|Light source]]',
        other = 'Other',
    }
    newargs.type = types[lc(args.type)]
    return newargs, mustargs
end

function p.fishing(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        spot = 'facility',
        bait = 'item',
    }
    local default_values = {
        skill1name = "Fishing",
        facilityname = "[[Fishing spot]]",
        itemname = 'Bait',
        productname = "Fish",
    }
    local mustargs = {
        'tool',
        'item',
    }
    local newargs = apply_preset(args, map, default_values)
    if lc(newargs.tool) == 'no' then newargs.tool = 'N/A' end
    if lc(newargs.item) == 'no' then newargs.item = 'N/A' end
    return newargs, mustargs
end

function p.hunter(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        retaliation = 'type',
        trap = 'tool',
    }
    local default_values = {
        skill1name = "Hunter",
        typename = "Retaliation",
        toolname = "Trap",
        productname = "Catch",
    }
    local mustargs = {
        'tool',
        'type',
    }
    if paramtest.has_content(args.bait) then
        default_values.itemname = "Bait"
        map.bait = 'item'
    elseif paramtest.has_content(args.container) then
        default_values.itemname = "Container"
        map.container = 'item'
    elseif paramtest.has_content(args.pref_bait) then
        default_values.itemname = "Preferred bait"
        map.pref_bait = 'item'
    end
    if string.find(lc(args.name) or '', 'impling') then
        -- Net catching implings
        default_values.version1 = 'Net (Overworld)'
        default_values.skill1lvl1 = args.level1 or tonumber(args.level)
        default_values.skill1exp1 = args.wildxp
        default_values.skill1label1 = "Overworld XP"
        default_values.type1 = "None"
        default_values.tool1 = "None"
        local variant_index = 2
        if string.lower(args.name) ~= 'snow impling' and string.lower(args.name) ~= 'crystal impling' and string.lower(args.name) ~= 'ghost impling' then
            -- Net catching implings in Puro-Puro
            default_values["version" .. variant_index] = 'Net (Puro-Puro)'
            default_values["skill1lvl" .. variant_index] = default_values.skill1lvl1
            default_values["skill1exp" .. variant_index] = args.xp
            default_values["skill1label" .. variant_index] = '[[Puro-Puro]] XP'
            default_values["type" .. variant_index] = '[[Imp defender]]s in [[Puro-Puro]]'
            default_values["tool" .. variant_index] = args.trap
            variant_index = variant_index + 1
        end

        -- Barehanded catching
        default_values["version" .. variant_index] = "Barehanded"
        default_values["skill1lvl" .. variant_index] = default_values.skill1lvl1
        default_values["skill1exp" .. variant_index] = default_values.skill1exp1
        default_values["skill1label" .. variant_index] = "Overworld XP"
        default_values["type" .. variant_index] = "None"
        default_values["tool" .. variant_index] = "None"
    end
    local newargs = apply_preset(args, map, default_values)
    -- default for barehanded is the same as specified level. Due to not being a direct param value this can't be done through the normal `map` array.
    return newargs, mustargs
end

function p.mining(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        rock = 'facility',
    }
    local default_values = {
        skill1name = "Mining",
        facilityname = "Rock",
    }
    local mustargs = {
        'tool',
        'time',
    }
    --mw.logObject({ map, default_values, mustargs })
    return apply_preset(args, map, default_values), mustargs
end

function p.necromancy(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        spot = 'facility',
    }
    local default_values = {
        skill1name = "Necromancy",
    }
    local mustargs = {}
    local newargs = apply_preset(args, map, default_values)
    if lc(newargs.tool) == 'no' then newargs.tool = 'N/A' end
    if lc(newargs.item) == 'no' then newargs.item = 'N/A' end
    return newargs, mustargs
end

function p.prayer(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
    }
    local default_values = {
        skill1name = "Prayer",
    }
    -- Customisations based on the type of prayer object
    if lc(args.type) == 'bone' or lc(args.type) == 'dragon bone' or lc(args.type) == 'ashes' then
        -- Switch infobox with different ways to offer bones

        local currentSwitch = 1
        -- Default switch
        if lc(args.type) == 'bone' or lc(args.type) == 'dragon bone' then
            default_values.version1 = "Burying"
        else
            default_values.version1 = "Scattering"
        end
        default_values['skill1lvl' .. currentSwitch] = args.level
        default_values['skill2exp' .. currentSwitch] = -1
        default_values['skill3exp' .. currentSwitch] = -1
        default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
        default_values['facility' .. currentSwitch] = "N/A"
        default_values['tool' .. currentSwitch] = "N/A"

        -- Dragon Rider amulet
        if lc(args.type) == 'dragon bone' then
            currentSwitch = currentSwitch + 1

            default_values['version' .. currentSwitch] = "Dragon Rider amulet"
            default_values['skill1lvl' .. currentSwitch] = args.level
            default_values['skill1exp' .. currentSwitch] = times(args.xp, 2)
            default_values['skill2exp' .. currentSwitch] = -1
            default_values['skill3exp' .. currentSwitch] = -1
            default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
            default_values['facility' .. currentSwitch] = "N/A"
            default_values['tool' .. currentSwitch] = "[[Dragon Rider amulet]]"
        end

        -- Auto-sanctifier
        currentSwitch = currentSwitch + 1

        default_values['version' .. currentSwitch] = "Auto-sanctifier"
        default_values['skill1lvl' .. currentSwitch] = args.level
        default_values['skill1exp' .. currentSwitch] = times(args.xp, 3.5)
        default_values['skill2exp' .. currentSwitch] = -1
        default_values['skill3exp' .. currentSwitch] = -1
        default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
        default_values['facility' .. currentSwitch] = "N/A"
        default_values['tool' .. currentSwitch] = "[[Auto-sanctifier]]"

        -- Powder of burials
        if lc(args.type) == 'bone' or lc(args.type) == 'dragon bone' then
            currentSwitch = currentSwitch + 1

            default_values['version' .. currentSwitch] = "Powder of burials"
            default_values['skill1lvl' .. currentSwitch] = args.level
            default_values['skill1exp' .. currentSwitch] = times(args.xp, 3.5)
            default_values['skill2exp' .. currentSwitch] = -1
            default_values['skill3exp' .. currentSwitch] = -1
            default_values['item' .. currentSwitch] = "[[Powder of burials]], [[" .. args.name .. "]]"
            default_values['facility' .. currentSwitch] = "N/A"
            default_values['tool' .. currentSwitch] = "N/A"
        end

        -- regular altar
        currentSwitch = currentSwitch + 1

        default_values['version' .. currentSwitch] = "Regular altar"
        default_values['skill1lvl' .. currentSwitch] = args.level
        default_values['skill1exp' .. currentSwitch] = times(args.xp, 1.5)
        default_values['skill2exp' .. currentSwitch] = -1
        default_values['skill3exp' .. currentSwitch] = -1
        default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
        default_values['facility' .. currentSwitch] = "[[Altar]]"
        default_values['tool' .. currentSwitch] = "N/A"

        -- Gilded altar
        currentSwitch = currentSwitch + 1

        default_values['version' .. currentSwitch] = "Gilded altar"
        default_values['skill1lvl' .. currentSwitch] = args.level
        default_values['skill1label' .. currentSwitch] = "Two [[Chapel#Lamps|burners]]"
        default_values['skill1exp' .. currentSwitch] = times(args.xp, 3.5)
        default_values['skill2name' .. currentSwitch] = "Prayer"
        default_values['skill2lvl' .. currentSwitch] = args.level
        default_values['skill2label' .. currentSwitch] = "No [[Chapel#Lamps|burners]]"
        default_values['skill2exp' .. currentSwitch] = times(args.xp, 2.5)
        default_values['skill3exp' .. currentSwitch] = -1
        default_values['item' .. currentSwitch] = "[[Clean marrentill]], [[" .. args.name .. "]]"
        default_values['facility' .. currentSwitch] = "[[Gilded altar]]"
        default_values['tool' .. currentSwitch] = "N/A"

        -- Chaos altar
        currentSwitch = currentSwitch + 1

        default_values['version' .. currentSwitch] = "Chaos altar"
        default_values['skill1lvl' .. currentSwitch] = args.level
        default_values['skill1exp' .. currentSwitch] = times(args.xp, 3.5)
        default_values['skill2exp' .. currentSwitch] = -1
        default_values['skill3exp' .. currentSwitch] = -1
        default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
        default_values['facility' .. currentSwitch] = "[[Chaos altar (Wilderness)]]"
        default_values['tool' .. currentSwitch] = "N/A"

        -- Fort Forinthry Chapel
        currentSwitch = currentSwitch + 1

        default_values['version' .. currentSwitch] = "Fort Forinthry Chapel"
        default_values['skill1lvl' .. currentSwitch] = args.level
        default_values['skill1label' .. currentSwitch] = "Tier 1"
        default_values['skill1exp' .. currentSwitch] = times(args.xp, 2.0)
        default_values['skill2name' .. currentSwitch] = "Prayer"
        default_values['skill2lvl' .. currentSwitch] = args.level
        default_values['skill2label' .. currentSwitch] = "Tier 2"
        default_values['skill2exp' .. currentSwitch] = times(args.xp, 2.5)
        default_values['skill3name' .. currentSwitch] = "Prayer"
        default_values['skill3lvl' .. currentSwitch] = args.level
        default_values['skill3label' .. currentSwitch] = "Tier 3"
        default_values['skill3exp' .. currentSwitch] = times(args.xp, 3.0)
        default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
        default_values['facility' .. currentSwitch] = "[[Altar (Fort Forinthry)|Fort Forinthry altar]]"
        default_values['tool' .. currentSwitch] = "N/A"

        -- Ectofuntus
        if lc(args.ectofuntus) ~= 'no' then
            currentSwitch = currentSwitch + 1

            default_values['version' .. currentSwitch] = 'Ectofuntus'
            default_values['skill1lvl' .. currentSwitch] = args.level
            default_values['skill1exp' .. currentSwitch] = times(args.xp, 4)
            default_values['skill2exp' .. currentSwitch] = -1
            default_values['skill3exp' .. currentSwitch] = -1
            default_values['item' .. currentSwitch] = "[[Bucket of slime]], [[" .. args.name .. "]]"
            default_values['facility' .. currentSwitch] = "[[Ectofuntus]]"
            default_values['tool' .. currentSwitch] = "N/A"
        end

        -- Cremation
        if lc(args.cremation) ~= 'no' and (lc(args.type) == 'bone' or lc(args.type) == 'dragon bone') then
            currentSwitch = currentSwitch + 1

            default_values['skill4name' .. currentSwitch] = "Firemaking"
            default_values['skill4lvl' .. currentSwitch] = 1
            default_values['version' .. currentSwitch] = 'Cremation'
            default_values['skill1exp' .. currentSwitch] = times(args.xp, 2.5)
            default_values['skill2exp' .. currentSwitch] = -1
            default_values['skill3exp' .. currentSwitch] = -1
            default_values['skill4exp' .. currentSwitch] = times(args.xp, 2)
            default_values['item' .. currentSwitch] = "[[" .. args.name .. "]]"
            default_values['facility' .. currentSwitch] = "[[Bonfire]]"
            default_values['tool' .. currentSwitch] = "N/A"
        end
    elseif lc(args.type) == 'bonemeal' then
        default_values.item = "[[Bucket of slime]]"
        default_values.facility = "[[Ectofuntus]]"
    elseif lc(args.type) == 'monster' then
        default_values.tool = "[[Ectoplasmator]]"
    elseif lc(args.type) == 'guthix balance' then
        default_values.item = "[[Guthix balance]]"
    elseif lc(args.type) == 'dungeoneering' then
        -- Dungeoneering ashes, clears out the other params
    end
    --mw.logObject({ map, default_values, args })
    local mustargs = {
        'type',
    }
    local newargs = apply_preset(args, map, default_values)
    local types = {
        bone = 'Bones',
        ['dragon bone'] = 'Bones',
        bonemeal = '[[Bonemeal]]',
        ashes = 'Ashes',
        dungeoneering = 'Ashes',
        monster = 'Monster',
        ['guthix balance'] = 'Potion',
        ['other'] = 'Other',
    }
    newargs.type = types[lc(args.type)]
    return newargs, mustargs
end

-- Thieving
local function lootlvl(lvl, loot)
    lvl = tonumber(lvl)
    loot = tonumber(loot)
    if lvl and loot then
        local thiev = lvl + loot
        local agil = thiev - 10
        if agil > 105 or thiev > 126 then -- max level + max boost
            -- boosting works for agility but cannot currently be tested for thieving due to the lower agil level cap
            return 'N/A'
        end
        return clickpicsarg({ 'Thieving', 'Agility' }, { thiev, agil })
    else
        return nil
    end
end

function p.thieving(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        stun = 'time',
    }
    local default_values = {
        skill1name = "Thieving",
        toolname = "Tool",
    }
    local mustargs = {
    }
    if lc(args.type) == 'pickpocket' then
        if not yesno(args.hidesticky, false) then
            local stickyXp = args.sticky or times(args.xp, 0.67)

            default_values.version1 = "Normal"
            default_values.skill1lvl1 = args.level
            default_values.skill1exp1 = args.xp
            default_values.skill1note1 = args.xpnote

            default_values.version2 = "Sticky Fingers"
            default_values.skill1lvl2 = args.level
            default_values.skill1exp2 = stickyXp
        end
        default_values.timename = "[[Stun|Stun time]]"
        table.insert(mustargs, 'time')
        table.insert(mustargs, 'damage')
        if yesno(args.multiloot, false) then
            map.multiloot_x2_levels = 'multiloot_x2_levels'
            map.multiloot_x3_levels = 'multiloot_x3_levels'
            map.multiloot_x4_levels = 'multiloot_x4_levels'
            default_values.multiloot_x2_name = 'Double loot'
            default_values.multiloot_x3_name = 'Triple loot'
            default_values.multiloot_x4_name = 'Quadruple loot'
            default_values.multiloot_x2_levels = lootlvl(args.level, 10)
            default_values.multiloot_x3_levels = lootlvl(args.level, 20)
            default_values.multiloot_x4_levels = lootlvl(args.level, 30)
        end
    end
    --mw.logObject({ map, default_values, args, mustargs })
    return apply_preset(args, map, default_values), mustargs
end

function p.woodcutting(args)
    local map = {
        level = 'skill1lvl',
        boostable = 'skill1boostable',
        xp = 'skill1exp',
        xpnote = 'skill1note',
        xpnote_name = 'skill1note_name',
        tree = 'facility',
    }
    local default_values = {
        skill1name = "Woodcutting",
        facilityname = "Tree",
        productname = "Logs",
    }
    local mustargs = {
        'tool',
        'time',
    }
    --mw.logObject({ map, default_values, mustargs })
    return apply_preset(args, map, default_values), mustargs
end

return p