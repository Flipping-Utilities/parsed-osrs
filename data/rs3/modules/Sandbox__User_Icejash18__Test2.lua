-- <nowiki>
-- {{Quest details}}
--
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local skill_pics = require('Module:Skill clickpic')._main
local quest_req = require('Module:Questreq')._main
local has_quest_req = require('Module:Questreq').has_reqs

local currentTitle = mw.title.getCurrentTitle()
local pagename = currentTitle.fullText

p.difficulties = {
    ["novice"] = { 0, "Novice", '[[File:Novice.svg|7px|Novice|link=]] Novice' },
    ["intermediate"] = { 1, "Intermediate", '[[File:Intermediate.svg|7px|Intermediate|link=]] Intermediate' },
    ["experienced"] = { 2, "Experienced", '[[File:Experienced.svg|7px|Experienced|link=]] Experienced' },
    ["master"] = { 3, "Master", '[[File:Master.svg|7px|Master|link=]] Master' },
    ["grandmaster"] = { 4, "Grandmaster", '[[File:Grandmaster.svg|7px|Grandmaster|link=]] Grandmaster' },
    ["special"] = { 250, "Special", '[[File:Special.svg|7px|Special|link=]] Special' },
    ["none"] = { 251, "N/A", "N/A" } -- special values for non-quest items
}

p.lengths = {
    ["very short"] = { 0, "Very Short" },
    ["short"] = { 1, "Short" },
    ["short to medium"] = { 2, "Short to Medium" },
    ["medium"] = { 3, "Medium" },
    ["medium to long"] = { 4, "Medium to Long" },
    ["long"] = { 5, "Long" },
    ["long to very long"] = { 6, "Long to Very Long" },
    ["very long"] = { 7, "Very Long" },
    ["very, very long"] = { 8, "Very, Very Long" },
    ["none"] = { 251, "N/A" } -- special values for non-quest items
}

-- Skill name, parameter name, SMW property level
p.skills = {
    { "agility", "require_agility", "Agility level", "Agility" },
    { "archaeology", "require_archaeology", "Archaeology level", "Archaeology" },
    { "attack", "require_attack", "Attack level", "Attack" },
    { "constitution", "require_constitution", "Constitution level", "Constitution" },
    { "construction", "require_construction", "Construction level", "Construction" },
    { "cooking", "require_cooking", "Cooking level", "Cooking" },
    { "crafting", "require_crafting", "Crafting level", "Crafting" },
    { "defence", "require_defence", "Defence level", "Defence" },
    { "divination", "require_divination", "Divination level", "Divination" },
    { "dungeoneering", "require_dungeoneering", "Dungeoneering level", "Dungeoneering" },
    { "farming", "require_farming", "Farming level", "Farming" },
    { "firemaking", "require_firemaking", "Firemaking level", "Firemaking" },
    { "fishing", "require_fishing", "Fishing level", "Fishing" },
    { "fletching", "require_fletching", "Fletching level", "Fletching" },
    { "herblore", "require_herblore", "Herblore level", "Herblore" },
    { "hunter", "require_hunter", "Hunter level", "Hunter" },
    { "invention", "require_invention", "Invention level", "Invention" },
    { "magic", "require_magic", "Magic level", "Magic" },
    { "mining", "require_mining", "Mining level", "Mining" },
    { "prayer", "require_prayer", "Prayer level", "Prayer" },
    { "ranged", "require_ranged", "Ranged level", "Ranged" },
    { "runecrafting", "require_runecrafting", "Runecrafting level", "Runecrafting" },
    { "slayer", "require_slayer", "Slayer level", "Slayer" },
    { "smithing", "require_smithing", "Smithing level", "Smithing" },
    { "strength", "require_strength", "Strength level", "Strength" },
    { "summoning", "require_summoning", "Summoning level", "Summoning" },
    { "thieving", "require_thieving", "Thieving level", "Thieving" },
    { "woodcutting", "require_woodcutting", "Woodcutting level", "Woodcutting" },
}

function p.details(frame)
    local _args = frame:getParent().args
    local ret = infobox.new(_args)

    ret:defineParams {
        { name = 'name', func = subjectName },
        { name = 'icon', func = iconParam },
        { name = 'release_year', func = yearParam },
        { name = 'release_year_nth', func = 'numbers' },
        { name = 'iconDisp', func = { name = iconDisp, params = { 'icon', 'release_year', 'release_year_nth' } } },
        { name = 'start', func = 'has_content' },
        { name = 'start_path', func = 'has_content' },
        { name = 'startDisp', func = { name = startDisp, params = { 'start', 'start_path' } } },
        { name = 'members', func = yesnoParam },
        { name = 'membersDisp', func = { name = membersDisp, params = { 'members' } } },
        { name = 'length', func = lengthParam },
        { name = 'quest_requirement', func = yesnoParam },
        { name = 'quest_requirement_limit', func = 'numbers' },
        { name = 'quest_requirement_collapsed', func = yesnoParam },
        { name = 'requirements', func = 'has_content' },
        { name = 'ironman', func = 'has_content' },
        { name = 'full', func = 'has_content' },
        { name = 'fullDisp', func = { name = fullCompletionDisp, params = { 'full' } } },
        { name = 'follows', func = 'has_content' },
        { name = 'followsDisp', func = {
            name = followsEventsDisp,
            params = { 'follows', 'name', 'quest_requirement_limit' }
        } },
        { name = 'items', func = 'has_content' },
        { name = 'itemsDisp', func = { name = itemsDisp, params = { 'items' } } },
        { name = 'recommended', func = 'has_content' },
        { name = 'recommendedDisp', func = { name = recommendedDisp, params = { 'recommended' } } },
        { name = 'kills', func = emptyToNone },
        { name = 'quest_smw', func = {
            name = questSmw,
            params = { 'start', 'length', 'requirements', 'items', 'kills', 'members' }
        } },
    }

    for _, skill in ipairs(p.skills) do
        local param_name = skill[2]
        -- Params
        ret:defineParams {
            { name = param_name, func = skillParam },
        }
        --SMW
        -- ret:useSMWOne({
        --     [param_name] = skill[3],
        -- })
    end

    ret:customButtonPlacement(true)
    ret:setAddRSWInfoboxClass(false)
    ret:create()
    ret:cleanParams()

    -- ret:useSMWOne({
    --     length = 'Official length',
    --     release_year = 'Official release year',
    --     release_year_nth = 'Official nth in release year',
    --     requirements = 'Quest requirements',
    --     quest_smw = 'Quest JSON',
    -- })

    ret:addClass('questdetails plainlinks')
    ret:attr { cellspacing = '3' }

    local auto_width = { ["max-width"] = "85%", ["width"] = "auto" }
    ret:addRow {
        { tag = 'th', class = "questdetails-header", content = 'Start point' },
        { tag = 'argd', class = "questdetails-info", content = 'startDisp', css = auto_width },
        { tag = 'argd', class = "text-align-center", content = 'iconDisp', rowspan = 3,
            css = { ["vertical-align"] = "top" }
        }
    }

    ret:addRow {
        { tag = 'th', class = "questdetails-header", content = 'Member requirement' },
        { tag = 'argd', class = "questdetails-info", content = 'membersDisp', css = auto_width }
    }

    ret:addRow {
        { tag = 'th', class = "questdetails-header", content = 'Official length' },
        { tag = 'argd', class = "questdetails-info", content = 'length', colspan = 2 }
    }

    ret:addRow {
        { tag = 'th', class = "questdetails-header", content = 'Requirements' },
        { tag = 'td', class = "questdetails-info qc-active", content = requirementDisp(ret), colspan = 2 }
    }

    if hasParamDefined(ret, 'follows') then
        ret:addRow {
            { tag = 'th', class = "questdetails-header", content = 'Follows events' },
            { tag = 'argd', class = "questdetails-info qc-active", content = 'followsDisp', colspan = 2 },
        }
    end

    ret:addRow {
        { tag = 'th', class = "questdetails-header", content = 'Items required' },
        { tag = 'argd', class = "questdetails-info", content = 'itemsDisp', colspan = 2 }
    }

    if hasParamDefined(ret, 'recommended') then
        ret:addRow {
            { tag = 'th', class = "questdetails-header", content = 'Recommended' },
            { tag = 'argd', class = "questdetails-info", content = 'recommendedDisp', colspan = 2 },
        }
    end

    ret:addRow {
        { tag = 'th', class = "questdetails-header", content = 'Enemies to defeat' },
        { tag = 'argd', class = "questdetails-info", content = 'kills', colspan = 2 }
    }

    if hasParamDefined(ret, 'full') then
        ret:addRow {
            { tag = 'th', class = "questdetails-header", content = 'Full completion' },
            { tag = 'argd', class = "questdetails-info qc-active", content = 'fullDisp', colspan = 2 }
        }
    end

    ret:finish()
    if onmain() and not onQuickGuide() then
        local allargs = ret:param('all')
        local catargs = ret:categoryData()
        ret:wikitext(addcategories(allargs, catargs))
    end
    return ret:tostring()
end

function subjectName(arg)
    if infobox.isDefined(arg) then
        return arg
    end

    return pagename:gsub("/Quick guide", "")
end

function iconParam(icon)
    if infobox.isDefined(icon) then
        return icon
    else
        return nil
    end
end

function iconDisp(icon, year, year_nth)
    local node = mw.html.create('div')
        :addClass('floatright')

    if infobox.isDefined(icon) then
        node:wikitext('[[File:' .. icon .. '|50px]]')
    else
        node:tag('div')
            :css({ width = '50px', height = '50px' })
    end

    node
        :tag('br'):done()
        :tag('span')
        :wikitext(year)

    if infobox.isDefined(year_nth) then
        node:tag('sup')
            :css('display', 'none')
            :wikitext('#' .. year_nth)
            :done()
    end

    node:done()

    return tostring(node)
end

function yearParam(y)
    if not infobox.isDefined(y) then
        return nil
    end

    local yr = tonumber(y)
    -- Keep the lower bound check only
    -- if yr >= 2001 and yr <= tonumber(os.date("%Y")) + 1 then
    if yr >= 2001 then
        return yr
    else
        return nil
    end
end

function startDisp(start, startPath)
    if infobox.isDefined(startPath) then
        return '[[File:Quest start map icon.png|17px|link=]] ' .. start .. " " .. startPath
    else
        return '[[File:Quest start map icon.png|17px|link=]] ' .. start
    end
end

function membersDisp(members)
    if not infobox.isDefined(members) then
        return nil
    end

    return members == 'Yes' and '[[File:P2P icon.png|30px|link=]] Members only' or
        '[[File:F2P icon.png|30px|link=]] Free to play'
end

function lengthParam(length)
    if not infobox.isDefined(length) then
        return nil
    end

    local len = length:lower()
    if len == "no" or len == "none" or len == "n/a" then
        return p.lengths.none[2]
    end

    return p.lengths[len][2]
end

function skillParam(skill_level)
    if not infobox.isDefined(skill_level) then
        return nil
    end

    local level = tonumber(skill_level)
    if level >= 1 then
        return level
    else
        return nil
    end
end

function requirementDisp(ret)
    local name = ret:param('name')
    if not infobox.isDefined(name) then
        return nil
    end

    local quest_req_limit = ret:param('quest_requirement_limit')
    if not infobox.isDefined(quest_req_limit) then
        quest_req_limit = 5
    end

    local quest_req_collapsed = ret:param('quest_requirement_collapsed')
    if not infobox.isDefined(quest_req_collapsed) then
        quest_req_collapsed = false
    end

    local req = mw.html.create()

    local must_show_quest_req = ret:param('quest_requirement')
    if not infobox.isDefined(must_show_quest_req) then
        must_show_quest_req = nil
    end

    local extra = ret:param('requirements')
    if must_show_quest_req == 'Yes' or (must_show_quest_req ~= 'No' and not string.find(extra, "questreq")) then
        req:node(quest_req(name, quest_req_limit, quest_req_collapsed)):newline()
    else -- Skip adding questreq if it does
        req = req:newline()
    end

    local has_requirement = has_quest_req(name)
    for _, skill in ipairs(p.skills) do
        local skill_level = ret:param(skill[2])
        if infobox.isDefined(skill_level) then
            req:wikitext('* ' .. skill_pics(skill[1], skill_level) .. ' [[' .. skill[4] .. ']]'):newline()
            has_requirement = true
        end
    end

    if infobox.isDefined(extra) then
        req:wikitext(extra):newline()
        has_requirement = true
    end

    local ironman_conerns = ret:param('ironman')
    if infobox.isDefined(ironman_conerns) then
        req:node(ironmanConcernsDisp(ironman_conerns)):newline()
        has_requirement = true
    end

    if not has_requirement then
        req:wikitext('* None')
    end

    return tostring(req)
end

function ironmanConcernsDisp(concerns)
    return mw.html.create()
        :tag('table')
        :addClass('mw-collapsible mw-collapsed')
        :attr { background = 'none' }
        :tag('tr'):tag('th')
        :addClass('inventory-image'):wikitext("[[File:Ironman badge.png|link=]] [[File:Hardcore Ironman badge.png|link=]] '''Ironmen:'''")
        :tag('tr'):tag('td')
        :newline()
        :wikitext(concerns)
        :allDone()
end

function itemsDisp(items)
    local node = mw.html.create()
        :tag('i')
        :wikitext('Items from the [[tool belt]] are not listed unless they do not work or are not automatically added.')
        :done()

    if not infobox.isDefined(items) then
        node:newline():wikitext("* None")
        return tostring(node)
    end

    node
        :tag('div')
        :addClass('lighttable checklist')
        :newline()
        :wikitext(items)
    return tostring(node)
end

function followsEventsDisp(recommended, name, quest_req_limit)
    if not infobox.isDefined(recommended) then
        return nil
    end

    local b = yesno(recommended)
    if b == false then
        return nil
    end

    local remark
    if b == true then
        remark = "''For full storyline comprehension, completion of the following quests is recommended but not required.''"
    else
        remark = recommended
    end

    if not infobox.isDefined(quest_req_limit) then
        quest_req_limit = 3
    end

    local node = mw.html.create()
        :wikitext(remark)
        :newline()
        :node(quest_req('Full:' .. name, quest_req_limit, true))
    return tostring(node)
end

function recommendedDisp(recommended)
    if not infobox.isDefined(recommended) then
        return nil
    end

    local node = mw.html.create('div')
        :addClass('qc-active lighttable checklist')
        :newline()
        :wikitext(recommended)
    return tostring(node)
end

function fullCompletionDisp(requirements)
    if not infobox.isDefined(requirements) then
        return nil
    end

    local node = mw.html.create()
        :tag('i')
        :wikitext('For full completion and unlocking additional rewards, the followings are required.')
        :done()

    node:newline():wikitext(requirements)
    return tostring(node)
end

function emptyToNone(value)
    if not infobox.isDefined(value) then
        return "* None"
    end

    return value
end

function yesnoParam(p)
    if infobox.isDefined(p) then
        local b = yesno(p)
        if b then
            return 'Yes'
        elseif not b then
            return 'No'
        else
            return nil
        end
    end
    return nil
end

function hasParamDefined(ret, name)
    return infobox.isDefined(ret:param(name))
end

function emptyToNil(value)
    if not infobox.isDefined(value) then
        return nil
    end

    return value
end

function questSmw(start, length, requirements, items, kills, members)
    local smwJSON = {
        name = currentTitle.text,
        start = emptyToNil(start),
        length = emptyToNil(length),
        requirements = emptyToNil(requirements),
        items = emptyToNil(items),
        kills = emptyToNil(kills),
        members = emptyToNil(members)
    }

    return mw.text.jsonEncode(smwJSON)
end

function onQuickGuide()
    return currentTitle.subpageText == "Quick guide"
end

function addcategories(args, catargs)
    local ret = {}

    local cat_map = {
        -- Added if the parameter has content
        defined = {
        },
        -- Added if the parameter has no content
        notdefined = {
            length = 'Needs official length added',
            release_year = 'Needs official release year added',
        },
    }

    local length = args.length.d
    if infobox.isDefined(length) and length ~= "N/A" then
        local cat = string.format("%s quests", length)
        table.insert(ret, cat)
    end

    local release_year = args.release_year.d
    if infobox.isDefined(release_year) then
        local cat = string.format("Quests released in %s", release_year)
        table.insert(ret, cat)
    end

    -- Run and add mapped categories
    for n, v in pairs(cat_map.defined) do
        if catargs[n] and catargs[n].one_defined then
            table.insert(ret, v)
        end
    end
    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
        end
    end

    -- combine table and format category wikicode
    for i, v in ipairs(ret) do
        if v ~= '' then
            ret[i] = string.format('[[Category:%s]]', v)
        end
    end

    return table.concat(ret, '')
end

return p
-- </nowiki>