-- <nowiki>
local p = {}

local data = mw.loadData('Module:Infobox Research/data')

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local cleanimg = require('Module:Clean image').clean
local infobox = require('Module:Infobox')
local commas = require('Module:Addcommas')
local array_map = require('Module:Array').map
local scp = require('Module:Skill clickpic')._main

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'type', func = { name = typearg, params = { 'type' }, flag = 'd' }, dupes = true },
        { name = 'level', func = { name = levelarg, params = { 'level' }, flag = 'd' } },
        { name = 'leveldisp', func = { name = leveldisp, params = { 'level' }, flag = 'd' } },
        { name = 'factor', func = { name = factorarg, params = { 'factor' }, flag = 'd' } },
        { name = 'scale', func = { name = scalearg, params = { 'scale' }, flag = 'd' }, dupes = true },
        { name = 'scaledisp', func = { name = scaledisp, params = { 'scale' }, flag = 'd' } },
        { name = 'time', func = { name = 'numbers', params = { 'time' }, flag = 'd' } },
        { name = 'timedisp', func = { name = timedisp, params = { 'time' }, flag = 'd' } },
        { name = 'chronotes', func = { name = chronotesarg, params = { 'chronotes', 'level', 'factor', 'time' }, flag = 'd' } },
        { name = 'chronotesdisp', func = { name = addcomma, params = { 'chronotes' }, flag = 'd' } },
        { name = 'experience', func = { name = experiencearg, params = { 'level', 'factor', 'type', 'time' }, flag = 'd' } },
        { name = 'experiencedisp', func = { name = addcomma, params = { 'experience' }, flag = 'd' } },
        { name = 'requirements', func = 'has_content' },
        { name = 'requirementsdisp', func = { name = requirementsdisp, params = { 'requirements' } } },
        { name = 'rewards', func = 'has_content' },
        { name = 'bucketarg', func = { name = bucketarg, params = {
            'type', 'requirements', 'time', 'chronotes', 'rewards'
        }, flag = 'd' } }
    }
    
     ret:useBucket('infobox_research_details', {
        level = 'level',
        experience = 'experience',
        bucketarg = 'json',
    })

    ret:setMaxButtons(4)
    ret:create()
    ret:cleanParams()
    ret:customButtonPlacement(true)

    ret:defineLinks({ hide = true })

    ret:defineName('Infobox Research details')
    ret:addClass('skill-info infobox-research-details')

    ret:addButtonsCaption()

    ret:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
    }
        :pad(20)

    -- PARAMETER: level
    ret:addRow {
        { tag = 'th', content = 'Level required', colspan = '8' },
        { tag = 'argd', content = 'leveldisp', colspan = '12' }
    }

    if ret:param('type')[2] == "General" then
        ret:pad(20)
            :addRow {
                { tag = 'th', content = "General research", class = 'infobox-subheader', colspan = '20' }
            }
            :addRow {
                {
                    tag = 'td', content = "''Based on required level and minimum time''",
                    css = { ['text-align'] = 'center' }, colspan = '20'
                }
            }
    end

    -- PARAMETER: time
    ret:addRow {
        { tag = 'th', content = 'Time', colspan = '8' },
        { tag = 'argd', content = 'timedisp', colspan = '12' }
    }

    -- PARAMETER: chronotes
    ret:addRow {
        { tag = 'th', content = '[[Chronotes]]', colspan = '8' },
        { tag = 'argd', content = 'chronotes', colspan = '12' }
    }

    -- PARAMETER: experience
    ret:addRow {
        { tag = 'th', content = '[[Experience]]', colspan = '8' },
        { tag = 'argd', content = 'experiencedisp', colspan = '12' }
    }

    if ret:param('type')[2] == "General" then
        ret:pad(20)
            :addRow {
                { tag = 'th', content = "Other info", class = 'infobox-subheader', colspan = '20' }
            }
            :pad(20)
    end

    -- PARAMETER: scale
    if hasParamDefined(ret, 'scale') then
        ret:addRow {
            { tag = 'th', content = 'Options', colspan = '8' },
            { tag = 'argd', content = 'scaledisp', colspan = '12' }
        }
    end

    -- PARAMETER: rewards
    if hasParamDefined(ret, 'rewards') then
        ret:addRow {
            { tag = 'th', content = 'Rewards', colspan = '8' },
            { tag = 'argd', content = 'rewards', colspan = '12' }
        }
    end

    -- PARAMETER: requirements
    if hasParamDefined(ret, 'requirements') then
        ret:addRow {
            { tag = 'th', content = 'Requirements', colspan = '8' },
            { tag = 'argd', content = 'requirementsdisp', colspan = '12' }
        }
    end

    ret:pad(20)

    ret:addDropLevelVars("archaeology", 'level')

    ret:finish()
    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end
    return ret:tostring()
end

function hasParamDefined(ret, name)
    return infobox.isDefined(ret:param(name))
end

local function to_number(value, default)
    if value == "None" or value == nil then return default end
    return tonumber(value) or default
end

function imgarg(arg, digsite)
    if infobox.isDefined(arg) then
        return cleanimg { file = arg, width = 300, height = 300 }
    end
    return '[[File:' .. digsite[7] .. ']]'
end

function imgback(arg)
    if infobox.isDefined(arg) then
        if yesno(arg) then
            return 'infobox-imgbg'
        end
    end
    return ''
end

function typearg(arg)
    arg = arg:lower()
    return data.type[arg] or data.type.general
end

function levelarg(arg)
    arg = commas._strip(arg)
    return tonumber(arg) or 40
end

function leveldisp(lvl)
    return scp("Archaeology", lvl) .. ' <sup title="This requirement is not boostable" style="cursor:help; text-decoration: underline dotted;">(nb)</sup>'
end

function factorarg(factor)
    if infobox.isDefined(factor) then
        return factor
    else
        return 100
    end
end

function scalearg(arg)
    if infobox.isDefined(arg) then
        return array_map(mw.text.split(arg, ","), to_number)
    else
        return nil
    end
end

function scaledisp(scales)
    if not infobox.isDefined(scales) then
        return nil
    end

    local ret = {}
    for _, scale in ipairs(scales) do
        if scale ~= nil then
            local text = "*" .. scale .. " hour" .. (scale > 1 and "s" or "")
            table.insert(ret, text)
        end
    end
    return table.concat(ret, '\n')
end

function timedisp(time)
    if infobox.isDefined(time) then
        return time .. ' mins'
    else
        return nil
    end
end

function chronotesarg(chronotes, level, factor, minutes)
    if infobox.isDefined(chronotes) then
        return chronotes
    end

	local temp = math.floor(level / 2) * 10
	temp = math.floor(temp * factor / 100)
	temp = math.floor(temp * minutes / 60 )
	return temp
end

function experiencearg(level, factor, type, minutes)
    local expBase = data.exp[level]

    return math.floor(expBase * (minutes / 60) * factor * type[3]) / 10.0
end

function addcomma(number)
    if infobox.isDefined(number) then
        return commas._add(number)
    else
        return nil
    end
end

function requirementsdisp(requirements)
    if not infobox.isDefined(requirements) then
        return nil
    end

    local node = mw.html.create('div')
        :addClass('qc-active lighttable checklist')
        :newline()
        :wikitext(requirements)
    return tostring(node)
end

-- bucket JSON
function bucketarg(typearg, requirements, time, chronotes, rewards)
    local toJSON = {
        type = typearg[2],
        requirements = requirements,
        time = time,
        chronotes = chronotes,
        rewards = rewards,
    }

    for k, v in pairs(toJSON) do
        if v == '' or not infobox.isDefined(v) then
            toJSON[k] = nil
        elseif type(v) == "string" then
            toJSON[k] = mw.text.unstrip(v)
        end
    end

    return mw.text.jsonEncode(toJSON)
end

-- Categories
function addcategories(args, catargs)
    local ret = {}
    return table.concat(ret, '')
end

return p
-- </nowiki>