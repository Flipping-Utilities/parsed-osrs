-- <nowiki>
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local skillclickpic = require('Module:Skill clickpic')._main
local comma = require('Module:Addcommas')._add

local lang = mw.getContentLanguage()
local isDefined = infobox.isDefined

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'release', func = 'release' },
        { name = 'removal', func = 'removal' },
        { name = 'members', func = membersarg },
        { name = 'level', func = { name = levelarg, params = { 'level', 'archlevel' }, flag = 'p' } },
        { name = 'collector', func = strip_link },
        { name = 'collectordisp', func = { name = add_link, params = { 'collector' }, flag = 'd' } },
        { name = 'achievement', func = { name = achievementarg, params = { 'achievement' }, flag = 'd' } },
        { name = 'achievementdisp', func = { name = achievementdisp, params = { 'achievement' }, flag = 'd' } },
        { name = 'achievementbucket', func = { name = achievementbucket, params = { 'achievement' }, flag = 'd' } },
        { name = 'artefacts', func = to_number },
        { name = 'first1', func = { name = firstarg, params = { 'first', 'first1' }, flag = 'p' } },
        { name = 'first2', func = { name = firstarg, params = { 'first2' }, flag = 'p' } },
        { name = 'first', func = { name = rewardbucket, params = { 'first1', 'first2' }, flag = 'd' } },
        { name = 'firstdisp', func = { name = rewarddisp, params = { 'first' }, flag = 'd' } },
        { name = 'first1qty', func = { name = rewardqtyarg, params = { 'firstqty', 'first1qty' }, flag = 'p' } },
        { name = 'first2qty', func = { name = rewardqtyarg, params = { 'first2qty' }, flag = 'p' } },
        { name = 'firstqty', func = { name = rewardbucket, params = { 'first1qty', 'first2qty' }, flag = 'd' } },
        { name = 'recurring1', func = { name = recurringarg, params = { 'recurring', 'recurring1' }, flag = 'p' } },
        { name = 'recurring2', func = { name = recurringarg, params = { 'recurring2' }, flag = 'p' } },
        { name = 'recurring', func = { name = rewardbucket, params = { 'recurring1', 'recurring2' }, flag = 'd' } },
        { name = 'recurringdisp', func = { name = rewarddisp, params = { 'recurring' }, flag = 'd' } },
        { name = 'recurring1qty', func = { name = rewardqtyarg, params = { 'recurringqty', 'recurring1qty' }, flag = 'p' } },
        { name = 'recurring2qty', func = { name = rewardqtyarg, params = { 'recurring2qty' }, flag = 'p' } },
        { name = 'recurringqty', func = { name = rewardbucket, params = { 'recurring1qty', 'recurring2qty' }, flag = 'd' } },
        { name = 'chronotes', func = to_number },
        { name = 'chronotesdisp', func = { name = chronotesdisp, params = { 'chronotes' }, flag = 'd' } },
        { name = 'value', func = to_number },
        { name = 'valuedisp', func = { name = chronotesdisp, params = { 'value' }, flag = 'd' } },

        { name = 'id', func = { name = iddisp, params = { 'id' }, flag = 'p' } },
        { name = 'structlink', func = { name = structlink, params = { 'id' } } },
    }

    ret:useBucket('infobox_collection', {
        name = 'name',
        level = 'level',
        first = 'first',
        firstqty = 'first_quantity',
        recurring = 'recurring',
        recurringqty = 'recurring_quantity',
        collector = 'collector',
        achievementbucket = 'achievement',
        artefacts = 'artefacts',
        chronotes = 'chronotes',
    })

    ret:setMaxButtons(4)
    ret:create()
    ret:cleanParams()
    ret:customButtonPlacement(true)

    ret:defineLinks()

    ret:defineName('Infobox Collection')
    ret:addClass('infobox-collection')

    ret:addButtonsCaption()

    -- PARAMETER: name
    ret:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
    }

    ret:pad(20)

    -- PARAMETER: release
    -- (update included automatically by infobox)
    ret:addRow {
        { tag = 'th', content = 'Release', colspan = '8' },
        { tag = 'argd', content = 'release', colspan = '12' }
    }

    -- PARAMETER: removal
    if ret:paramDefined('removal') then
        ret:addRow {
            { tag = 'th', content = 'Removal', colspan = '8' },
            { tag = 'argd', content = 'removal', colspan = '12' }
        }
    end

    -- PARAMETER: members
    ret:addRow {
        { tag = 'th', content = '[[Members]]', colspan = '8' },
        { tag = 'argd', content = 'members', colspan = '12' }
    }

    -- PARAMETER: level
    ret:addRow {
        { tag = 'th', content = skillclickpic('Archaeology') .. ' Level', colspan = '8' },
        { tag = 'argd', content = 'level', colspan = '12' }
    }

    -- PARAMETER: collector
    ret:addRow {
        { tag = 'th', content = '[[Collectors|Collector]]', colspan = '8' },
        { tag = 'argd', content = 'collectordisp', colspan = '12' }
    }

    -- PARAMETER: achievement
    if ret:paramDefined('achievement') then
        ret:addRow {
            { tag = 'th', content = '[[Achievements|Achievement]]', colspan = '8' },
            { tag = 'argd', content = 'achievementdisp', colspan = '12' }
        }
    end

    -- PARAMETER: artefacts
    ret:addRow {
        { tag = 'th', content = 'Total artefacts', colspan = '8' },
        { tag = 'argd', content = 'artefacts', colspan = '12' }
    }

    -- PARAMETER: first
    if ret:paramDefined('first') or ret:paramDefined('first1') then
        ret:addRow {
            { tag = 'th', content = 'First time reward', colspan = '8' },
            { tag = 'argd', content = 'firstdisp', colspan = '12' }
        }
    end

    -- PARAMETER: recurring
    local recurring = ret:param('recurring')
    if (ret:paramDefined('recurring') or ret:paramDefined('recurring1')) and recurring ~= 'No' then
        ret:addRow {
            { tag = 'th', content = 'Recurring reward', colspan = '8' },
            { tag = 'argd', content = 'recurringdisp', colspan = '12' }
        }
    end

    ret:addRow {
        { tag = 'th', content = 'Chronotes reward', colspan = '8' },
        { tag = 'argd', content = 'chronotesdisp', colspan = '12' }
    }

    ret:addRow {
        { tag = 'th', content = 'Collection value', colspan = '8' },
        { tag = 'argd', content = 'valuedisp', colspan = '12' }
    }

    if recurring == 'No' then
        ret:addRow {
            { tag = 'th', content = 'Recurring', colspan = '8' },
            { tag = 'td', content = 'No', colspan = '12' }
        }
    end

    ret:pad(20)

    -- Advanced data
    ret:addRow {
        { tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
        meta = { addClass = 'advanced-data' }
    }
    ret:pad(20, 'advanced-data')
    local has_id = ret:paramGrep('id', function(x) return string.lower(x or 'none') ~= 'none' end)
    if has_id then
        ret:addRow {
            { tag = 'th', content = 'DBrow ID', colspan = '8' },
            { tag = 'argd', content = 'id', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }

        ret:addRow {
            { tag = 'th', content = 'Links', colspan = '8' },
            { tag = 'argd', content = 'structlink', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }
    end
    ret:pad(20, 'advanced-data')

	ret:addDropLevelVars('archaeology', 'level')

    ret:finish()
    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end
    return ret:tostring()
end

function to_number(arg, default)
    if not isDefined(arg) then
        return nil
    end

    return lang:parseFormattedNumber(arg) or default
end

function membersarg(arg)
    if not isDefined(arg) then
        return nil
    end

    if yesno(arg) then
        return 'Yes'
    else
        return 'No'
    end
end

function levelarg(arg1, arg2)
    if isDefined(arg1) then
        return to_number(arg1)
    end

    if isDefined(arg2) then
        return to_number(arg2)
    end

    return nil
end

function strip_link(arg)
    if not isDefined(arg) then
        return nil
    end

    return string.gsub(string.gsub(arg, '%]%]', ''), '%[%[', '')
end

function add_link(arg)
    if not isDefined(arg) then
        return nil
    end

    return '[[' .. arg .. ']]'
end

function achievementarg(arg)
    if not isDefined(arg) then
        return nil
    end

    local arg_lower = arg:lower()

    if arg_lower == 'no' or
        arg_lower == 'n' or
        arg_lower == 'false' or
        arg_lower == 'n/a' or
        arg_lower == 'none'
    then
        return 'No'
    end

    return strip_link(arg)
end

function achievementdisp(arg)
    if not isDefined(arg) then
        return nil
    end

    if arg == 'No' then
        return 'No'
    end

    return add_link(arg)
end

function achievementbucket(arg)
    if not isDefined(arg) then
        return nil
    end

    if arg == 'No' then
        return nil
    end

    return arg
end

function recurringno(arg)
    if arg == nil then
        return arg
    end

    local arg_lower = arg:lower()

    if arg_lower == 'no' or
        arg_lower == 'n' or
        arg_lower == 'false' or
        tonumber(arg_lower) == 0
    then
        return 'No'
    end

    return arg
end

function firstarg(arg1, arg2)
    if isDefined(arg1) then
        return arg1
    end

    if isDefined(arg2) then
        return arg2
    end

    return nil
end

function recurringarg(arg1, arg2)
    if isDefined(arg1) then
        return recurringno(arg1)
    end

    if isDefined(arg2) then
        return recurringno(arg2)
    end

    return nil
end

function rewardqtyarg(arg1, arg2)
    if isDefined(arg1) then
        return to_number(arg1)
    end

    if isDefined(arg2) then
        return to_number(arg2)
    end

    return nil
end

function rewardbucket(arg1, arg2)
    if not isDefined(arg1) then
        return nil
    elseif not isDefined(arg2) then
        return arg1
    else
        return { arg1, arg2 }
    end
end

function rewarddisp(arg)
    if not isDefined(arg) then
        return arg
    end

    if type(arg) == "string" then
        return arg
    elseif type(arg) == "table" then
        return mw.text.listToText(arg)
    end
end

function chronotesdisp(value)
    if not isDefined(value) then
        return nil
    end

    return comma(value) .. ' [[chronotes]]'
end

function iddisp(id)
    if isDefined(id) then
        if id:lower() ~= 'no' and id:lower() ~= 'none' then
            local r = string.gsub(id, ', *', ', ')
            return r
        elseif id:lower() == 'no' or id:lower() == 'none' then
            return 'None'
        end
    end
    return nil
end

function structlink(id)
    if tonumber(id) ~= nil then
        return string.format('[https://chisel.weirdgloop.org/structs_rs3/index.html?type=dbrows&id=%s Dbrow%s]', id, id)
    end
    return nil
end

-- Categories
function addcategories(args, catargs)
    local ret = {}
    table.insert(ret, 'Archaeology collections')

    local cat_map = {
        -- Added if the parameter has no content
        notdefined = {
            release = 'Needs release date',
            id = 'Archaeology collections without ID'
        },
    }

    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
        end
    end

    -- combine table and format category wikicode
    for i, v in ipairs(ret) do
        if (v ~= '') then
            ret[i] = string.format('[[Category:%s]]', v)
        end
    end

    return table.concat(ret, '')
end

return p
-- </nowiki>