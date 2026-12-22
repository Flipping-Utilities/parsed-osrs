-- <nowiki>
local p = {}
--
-- imports
--
local checkType = require("libraryUtil").checkType;
local infobox = require('Module:Infobox')
local comma = require('Module:Addcommas')._add
local array_map = require('Module:Array').map
local qty = require('Module:Quantity box')._main
local skill_pic = require('Module:Skill clickpic')._main
local yesno = require('Module:Yesno')
local editbutton = require('Module:Edit button')
local edit = editbutton("'''?''' (edit)")

local seed_args, level_disp, patch_disp,
farming_link, protection_disp, regrow_disp,
format_duration, cycle_total_disp, harvest_action_disp,
yield_per_harvest_disp, growth_potion_disp,
ref, get_protection_row;

local REF_GROUP = "f"

local OKAY = "[[File:Yes check.svg|20px|link=]]"
local NOT_OKAY = "[[File:X mark.svg|20px|link=]]"

local growth_potion_names = {
    ["Supreme growth potion (sundry)"] = "Sundry",
    ["Supreme growth potion (leafy)"] = "Leafy",
    ["Supreme growth potion (bushy)"] = "Bushy",
    ["Supreme growth potion (fruity)"] = "Fruity",
    ["Supreme growth potion (woody)"] = "Woody",
}

local protection_item_details = {
    ["Desert amulet 3"] = {
        notes = "Applied on [[cactus patch]] in [[Al Kharid]], [[Menaphos]], and [[Het's Oasis]] only.",
    },
    ["Morytania legs 2"] = {
        notes = "Applied on [[mushroom patch]] in [[Canifis]] only.",
    },
    ["Underworld Grimoire 3"] = {
        notes = "Applied on [[mushroom patch]] in [[City of Um]] only.",
    },
    ["Wilderness sword 3"] = {
        notes = "Applied on [[Herb patch (Wilderness)|Wilderness herb patch]] only.",
    },
    ["Herb protector"] = {},
}

local protection_flower_details = {
    ["Marigold (Farming)"] = { txt = "Marigold" },
    ["Lily (Farming)"] = { txt = "White lily" },
    ["Rosemary (Farming)"] = { txt = "Rosemary" },
    ["Scarecrow (Farming)"] = { txt = "Scarecrow" },
    ["Nasturtium (Farming)"] = { txt = "Nasturtium" },
    ["Starbloom flower plant"] = { txt = "Starbloom flower plant" },
}

local protection_location_details = {
    ["Potato patch"] = {
        txt = "Potato patch in Taverley",
    },
    ["Herb patch (Trollheim)"] = {
        txt = "Herb patch in Trollheim",
    },
};

local function q_mark(text)
    text = text:gsub('"', '&quot;')
    return ' <sup class="hover-text noprint small" title="' .. text .. '">[?]</sup>'
end

local base_value_help_msg = q_mark('Base value, assuming no boosts (e.g. plant power).')

local function plink(name, opts)
    local file = name .. '.png'
    local link = name
    local text = name
    if type(opts) == 'table' then
        if opts.txt then
            text = opts.txt
        end
        if opts.img then
            file = opts.img .. '.png'
        end
        if opts.link then
            link = opts.link
        end
    end
    if text ~= '' then
        text = string.format(' [[%s|%s]]', link, text)
    end
    return string.format('[[File:%s|link=%s|frameless|35px]]%s', file, link, text)
end

local function link_only(name, txt)
    if name == nil then
        return nil
    elseif txt == nil then
        return '[[' .. name .. ']]'
    else
        return '[[' .. name .. '|' .. txt .. ']]'
    end
end

local function json_decode(str)
    if str == nil then
        return nil
    end

    return mw.text.jsonDecode(str)
end

local function ask_for_plant(seed_name)
    local result = bucket('infobox_seed')
        .select(
            'level',
            'seed',
            'seedling',
            'watered_seedling',
            'sapling',
            'grown',
            'patch',
            'plant_experience',
            'check_experience',
            'harvest_experience',
            'max_harvest_action',
            'harvest_life',
            'yield_per_harvest',
            'seed_amount',
            'protection_choice',
            'protections_json',
            'cycle',
            'cycle_length',
            'regrow',
            'regrow_notes',
            'applicable_growth_potion',
            'is_able_rapid_growth',
            'crop_json',
            'tree_root_json'
        )
        .where('page_name', seed_name)
        .limit(1)
        .run()

    if result ~= nil and #result >= 1 then
        local plant = result[1]
        plant.protections = json_decode(plant.protections_json)
        plant.crops = json_decode(plant.crops_json)
        plant.root = json_decode(plant.tree_root_json)
        plant.regrow = plant.regrow_notes or plant.regrow

        local patches = plant.patch
        if #patches == 1 then
            plant.patch = patches[1]
        end

        return plant
    end

    return nil
end

function p.render(ret, plant)
    local header_txt = plant.grown:gsub(" ?%([Ff]arming%)", ''):gsub(' ?%([Pp]lant%)', ''):gsub('#[^#]+$', '')
    ret:addRow {
        { tag = 'th', content = header_txt, colspan = 8, class = 'infobox-header' },
    }
    ret:pad(8)

    ret:addRow {
        { tag = 'th', content = 'Level required', colspan = 3 },
        { tag = 'td', content = skill_pic('Farming', level_disp(plant.level)), colspan = 5 },
    }

    ret:addRow {
        { tag = 'th', content = '[[Farming/Patch locations|Patch]]', colspan = 3 },
        { tag = 'td', content = patch_disp(plant.patch), colspan = 5 },
    }

    ret:addRow {
        { tag = 'th', content = 'Seeds per' .. base_value_help_msg, colspan = 3 },
        { tag = 'td', content = plant.seed_amount, colspan = 5 },
    }

    local harvest_action_disp_title, harvest_action_disp_value = harvest_action_disp(plant)

    if harvest_action_disp_value then
        ret:addRow {
            { tag = 'th', content = harvest_action_disp_title, colspan = 3 },
            { tag = 'td', content = harvest_action_disp_value, colspan = 5 },
        }
    end

    local yield_per_harv = yield_per_harvest_disp(plant)
    if yield_per_harv then
        ret:addRow {
            { tag = 'th', content = 'Yield per harvest', colspan = 3 },
            { tag = 'td', content = yield_per_harv, colspan = 5 },
        }
    end

    ret:pad(8)
    ret:addRow {
        { tag = 'th', content = 'Growth', colspan = 8, class = 'infobox-subheader' },
    }
    ret:pad(8)

    local cycle = plant.cycle
    local cycle_length
    local cycle_total
    if cycle ~= nil then
        cycle_length = plant.cycle_length
        cycle_total = cycle * cycle_length
    end

    if plant.patch == "Harmony pillar" then
        ret:addRow {
            { tag = 'th', content = '[[Farming#Growth cycles|Growth time]]', colspan = 3 },
            { tag = 'td', content = comma(cycle_total) .. ' XP (' .. cycle .. ' x ' .. comma(cycle_length) .. ' XP)', colspan = 5 },
        }
    elseif cycle ~= nil then
        local cycle_length_txt = format_duration(cycle_length)
        local cycle_total_txt = cycle_total_disp(cycle_total)
        local growth_alt_txt = '<span style="cursor: help;" title="' .. cycle .. ' cycle(s) of ' .. cycle_length_txt .. ' each for a total of ' .. cycle_total_txt .. '.">'
        local growth_txt
        if cycle_total <= 0 then
            growth_txt = cycle_total_txt
        else
            growth_txt = growth_alt_txt .. cycle_total_txt .. ' (' .. cycle .. ' x ' .. cycle_length_txt .. ')</span>'
        end
        ret:addRow {
            { tag = 'th', content = '[[Farming#Growth cycles|Growth time]]', colspan = 3 },
            { tag = 'td', content = growth_txt, colspan = 5 },
        }

        ret:addRow {
            { tag = 'th', content = 'Regrow per item', colspan = 3 },
            { tag = 'td', content = regrow_disp(plant.regrow), colspan = 5 },
        }
    else
        ret:addRow {
            { tag = 'th', content = '[[Farming#Growth cycles|Growth time]]', colspan = 3 },
            { tag = 'td', content = 'Unknown', colspan = 5 },
        }

        ret:addRow {
            { tag = 'th', content = 'Regrow per item', colspan = 3 },
            { tag = 'td', content = regrow_disp(plant.regrow), colspan = 5 },
        }
    end

    if plant.applicable_growth_potion then
        ret:addRow {
            { tag = 'th', content = 'Growth potion', colspan = 3 },
            { tag = 'td', content = growth_potion_disp(plant.applicable_growth_potion), colspan = 5 },
        }
    end

    ret:addRow {
        { tag = 'th', content = '[[Rapid Growth]]', colspan = 3 },
        { tag = 'td', content = plant.is_able_rapid_growth and OKAY or NOT_OKAY, colspan = 5 },
    }
    local helpMsg = q_mark('It does not include weak protection (e.g. compost or watering).')

    ret:pad(8)
    ret:addRow {
        { tag = 'th', content = 'Protection of disease' .. helpMsg, colspan = 8, class = 'infobox-subheader' },
    }
    ret:pad(8)

    if plant.protection_choice ~= "never" and plant.protections ~= nil and plant.protection_choice ~= "none" then
        local payment = ""
        local has_payment = false
        for _, protection in ipairs(plant.protections or {}) do
            if protection.type == 'payment' then
                has_payment = true
                local row = get_protection_row(protection)
                if row ~= nil then
                    payment = payment .. row .. '<br />'
                end
            end
        end

        if has_payment then
            ret:addRow {
                { tag = 'th', content = 'Payment', colspan = 3 },
                { tag = 'td', content = payment, colspan = 5 },
            }
        end
    end

    local payment = ""
    for _, protection in ipairs(plant.protections or {}) do
        if protection.type == 'flower' then
            local row = get_protection_row(protection)
            if row ~= nil then
                payment = payment .. '*' .. row .. '\n'
            end
        end
    end

    if payment ~= "" then
        ret:addRow {
            { tag = 'th', content = 'Nearby plant', colspan = 3 },
            { tag = 'td', content = payment, colspan = 5 },
        }
    end

    for _, row in ipairs(protection_disp(plant.protection_choice, plant.protections)) do
        ret:addRow(row)
    end

    ret:pad(8)
    ret:addRow {
        { tag = 'th', content = 'Navigation', colspan = 8, class = 'infobox-subheader' },
    }
    ret:pad(8)

    ret:addRow {
        { tag = 'th', content = 'Seed', colspan = 3 },
        { tag = 'td', content = plink(plant.seed), colspan = 5 },
    }

    if plant.seedling ~= nil then
        local seedling_watered_link = plant.watered_seedling and (' <sup>' .. link_only(plant.watered_seedling, '(w)') .. '</sup>') or ''
        ret:addRow {
            { tag = 'th', content = 'Seedling', colspan = 3 },
            { tag = 'td', content = plink(plant.seedling) .. seedling_watered_link, colspan = 5 },
        }
    end

    if plant.sapling ~= nil then
        ret:addRow {
            { tag = 'th', content = 'Sapling', colspan = 3 },
            { tag = 'td', content = plink(plant.sapling), colspan = 5 },
        }
    end

    if plant.growing ~= nil then
        ret:addRow {
            { tag = 'th', content = 'Growing', colspan = 3 },
            { tag = 'td', content = farming_link(plant.growing), colspan = 5 },
        }
    end

    ret:addRow {
        { tag = 'th', content = 'Plant', colspan = 3 },
        { tag = 'td', content = farming_link(plant.grown), colspan = 5 },
    }

    if plant.crops ~= nil then
        ret:addRow {
            { tag = 'th', content = 'Crop', colspan = 3 },
            { tag = 'td', content = crops_disp(plant.crops), colspan = 5 },
        }
    end

    if plant.root ~= nil then
        ret:addRow {
            { tag = 'th', content = 'Root', colspan = 3 },
            { tag = 'td', content = plink(plant.root.name), colspan = 5 },
        }
    end

    ret:pad(8)
    ret:addRow {
        { tag = 'th', content = 'Experience', colspan = 8, class = 'infobox-subheader' },
    }
    ret:pad(8)

    ret:addRow {
        { tag = 'th', content = 'Planting XP', colspan = 3 },
        { tag = 'td', content = plant.plant_experience and exparg(plant.plant_experience) or 'No', colspan = 5 },
    }

    if plant.check_experience then
        ret:addRow {
            { tag = 'th', content = 'Checking XP', colspan = 3 },
            { tag = 'td', content = exparg(plant.check_experience), colspan = 5 },
        }
    end

    ret:addRow {
        { tag = 'th', content = 'Harvesting XP', colspan = 3 },
        { tag = 'td', content = plant.harvest_experience and exparg(plant.harvest_experience) or 'No', colspan = 5 },
    }
    ret:pad(8)

    local ref_list = mw.getCurrentFrame():extensionTag('references', '', { group = REF_GROUP })
    ret:append(ref_list)
end

function seed_args(seed, name)
    if infobox.isDefined(seed) then
        return seed
    elseif infobox.isDefined(name) then
        return name
    else
        return error('Please provide a seed name')
    end
end

function level_disp(level)
    if type(level) == "table" then
        return table.concat(level, ", ")
    else
        return level
    end
end

--
-- param parsing and cleaning funcs
--
local function link_to_patch(patch)
    if patch == "Herb patch (Wilderness)" then
        return link_only(patch, "Wilderness herb patch")
    elseif patch == "Flower patch (Wilderness)" then
        return link_only(patch, "Wilderness flower patch")
    else
        return link_only(patch)
    end
end

function patch_disp(patch)
    if type(patch) == "string" then
        return link_to_patch(patch)
    elseif type(patch) == "table" then
        return table.concat(array_map(patch, link_to_patch), ", ")
    else
        return nil
    end
end

function farming_link(page)
    if page == nil then
        return nil
    end

    return link_only(page, page:gsub(" ?%([Ff]arming%)", ''):gsub(' ?%([Pp]lant%)', ''):gsub('#[^#]+$', ''))
end

function crops_disp(crops)
    local crop_names = {}

    for _, crop_i in ipairs(crops) do
        local name = crop_i.name
        local name_lc = name:lower()

        if name_lc == 'no' or name_lc == 'none' or name_lc == 'n/a' then
            table.insert(crop_names, 'None')
        elseif name_lc == 'experience' then
            table.insert(crop_names, string.format('%s [[%s]] experience', skill_pic(crop_i.skill), crop_i.skill))
        else
            table.insert(crop_names, plink(name))
        end
    end

    return table.concat(crop_names, ', ')
end

function protection_disp(protection_type, protections)
    if protection_type == "never" then
        return { {
            { tag = 'th', content = 'Payment', colspan = 3 },
            { tag = 'td', content = 'Immune to disease', colspan = 5 },
        } }
    elseif protections == nil or protection_type == "none" then
        return { {
            { tag = 'th', content = 'Payment', colspan = 3 },
            { tag = 'td', content = 'No available protection', colspan = 5 },
        } }
    end

    local rows = ''
    local has_other_protections = false
    local output = { {} }
    for _, protection in ipairs(protections) do
        if protection.type ~= 'flower' and protection.type ~= 'payment' then
            has_other_protections = true
            local row = get_protection_row(protection)
            if row ~= nil then
                rows = rows .. '* ' .. row .. '\n'
            end
        end
    end
    if has_other_protections then
        output = { {
            { tag = 'th', content = 'Other protections', colspan = 3 },
            { tag = 'td', content = rows, colspan = 5 },
        } }
    end
    return output
end

function regrow_disp(regrow)
    if regrow == -1 then
        return OKAY
    elseif type(regrow) == "number" then
        return format_duration(regrow)
    elseif not regrow then
        return NOT_OKAY
    end
    return regrow
end

local function format_plural(value, singular, plural)
    checkType("format_plural", 1, value, "number");
    if value == 0 then
        return
    elseif value == 1 then
        return value .. singular
    else
        return value .. plural
    end
end

function format_duration(minutes)
    local output = {}

    local one_hour = 60
    local one_day = one_hour * 24
    if minutes > one_day then
        --table.insert(output, format_plural(math.floor(minutes / one_day), " day", " days"))
        table.insert(output, format_plural(math.floor(minutes / one_day), "d", "d"))
        minutes = minutes % one_day
    end

    if minutes > one_hour then
        --table.insert(output, format_plural(math.floor(minutes / one_hour), " hour", " hours"))
        table.insert(output, format_plural(math.floor(minutes / one_hour), "h", "h"))
        minutes = minutes % one_hour
    end

    if minutes > 0 then
        --table.insert(output, format_plural(minutes, " minute", " minutes"))
        table.insert(output, format_plural(minutes, "m", "m"))
    end

    return table.concat(output, " ")
end

function cycle_total_disp(minutes)
    if type(minutes) ~= 'number' then
        return nil
    elseif minutes <= 0 then
        return "Immediate"
    end

    return format_duration(minutes)
end

function harvest_action_disp(plant)
    if plant.crops ~= nil or plant.harvest_experience ~= nil then
        if plant.max_harvest_action ~= nil then
            return 'Max harvests', plant.max_harvest_action
        elseif plant.harvest_life ~= nil then
            return 'Harvest lives' .. base_value_help_msg, plant.harvest_life
        end
    end

    return 'Max harvests', nil
end

function yield_per_harvest_disp(plant)
    local yield_per_harvest = plant.yield_per_harvest
    if yield_per_harvest == nil and plant.harvest_experience ~= nil then
        return 1
    elseif yield_per_harvest == "-1" then
        return "Varies"
    else
        return yield_per_harvest
    end
end

function growth_potion_disp(type)
    if type ~= nil then
        return link_only(type, growth_potion_names[type])
    else
        return nil
    end
end

--
-- infobox template funcs
function ref(content, name)
    if content == nil then
        return ""
    end

    return mw.getCurrentFrame():extensionTag('ref', content, { name = name, group = REF_GROUP })
end

function get_protection_row(protection)
    local type = protection.type
    local name = protection.name
    if type == "payment" then
        local amount = protection.amount
        local amount_notes = ''
        if amount > 1 then
            amount_notes = "<br>" .. math.max(amount - 1, 1) .. " with [[tree farmer outfit]]"
                .. "<br>" .. math.max(amount - 2, 1) .. " with [[master farmer outfit]]"
        end
        return amount .. " &times; " .. plink(name) .. amount_notes
    elseif type == "item" then
        local details = protection_item_details[name]
        if details ~= nil then
            return plink(name) .. ref(details.notes)
        end
    elseif type == "relic" then
        if name == "Pharm Ecology" then
            return plink(name)
        end
    elseif type == "flower" then
        local details = protection_flower_details[name]
        if details ~= nil then
            return link_only(name, details.txt) .. " on neighbouring [[Flower Patch]]"
        end
    elseif type == "location" then
        local details = protection_location_details[name];
        if details ~= nil then
            return link_only(name, details.txt)
        end
    end
end

function exparg(xp)
    if xp ~= '' then
        return qty(xp)
    else
        return qty(0) .. edit
    end
end

function p.test()
    local parent = { args = { name = nil } }

    local frame = {}
    function frame.getParent()
        return parent
    end

    local output = {}
    for k, _ in pairs {} do
        parent.args.name = k

        table.insert(output, p.main(frame))
    end

    return table.concat(output, "")
end

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'seed', func = { name = seed_args, params = { 'seed', 'name' }, flag = 'd' } },
    }
    ret:cleanParams()

    local plant = ask_for_plant(ret:param("seed"))
    ret:defineParams {
        { name = 'farminglvl', func = { name = 'hasContent', params = { plant.level }, flag = 'r' } },
    }

    ret:customButtonPlacement(true)
    ret:create()
    ret:cleanParams()

    ret:defineLinks { hide = true }

    ret:defineName('Infobox Farming')
    ret:addClass('infobox-farming left-info')

    if plant ~= nil then
        p.render(ret, plant)
    else
        return error('Failed to find data for given seed name')
    end

    if infobox.isDefined(ret:param('farminglvl')) then
        ret:addDropLevelVars('farming', 'farminglvl')
    end

    ret:finish()
    return ret:tostring()
end

return p
-- </nowiki>