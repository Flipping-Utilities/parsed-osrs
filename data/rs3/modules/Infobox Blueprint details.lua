-- <nowiki>
local p = {}

local data = mw.loadData('Module:Infobox Blueprint/data')

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local commas = require('Module:Addcommas')
local scp = require('Module:Skill clickpic')._main
local commas = require('Module:Addcommas')

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'level', func = { name = levelarg, params = { 'level' }, flag = 'd' } },
        { name = 'leveldisp', func = { name = leveldisp, params = { 'level' }, flag = 'd' } },
        { name = 'experience', func = { name = experiencearg, params = { 'experience', 'level' }, flag = 'd' } },
        { name = 'experiencedisp', func = { name = addcomma, params = { 'experience' }, flag = 'd' } },
        { name = 'prerequisite', func = 'has_content' },
        { name = 'quest', func = 'has_content' },
        { name = 'questdisp', func = { name = questdisp, params = { 'quest' } } },
    }

    ret:setMaxButtons(4)
    ret:create()
    ret:cleanParams()
    ret:customButtonPlacement(true)

    ret:defineLinks({ hide = true })

    ret:defineName('Infobox Blueprint details')
    ret:addClass('skill-info infobox-blueprint-details')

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

    -- PARAMETER: experience
    ret:addRow {
        { tag = 'th', content = '[[Experience]]', colspan = '8' },
        { tag = 'argd', content = 'experiencedisp', colspan = '12' }
    }

    -- PARAMETER: prerequisite
    if ret:paramDefined('prerequisite', 'all') then
        ret:addRow {
            { tag = 'th', content = 'Prerequisite', colspan = '8' },
            { tag = 'argd', content = 'prerequisite', colspan = '12' }
        }
    end

    -- PARAMETER: quest
    if ret:paramDefined('quest', 'all') then
        ret:addRow {
            { tag = 'th', content = 'Quest', colspan = '8' },
            { tag = 'argd', content = 'questdisp', colspan = '12' }
        }
    end
    
    ret:pad(20)

    ret:addDropLevelVars("invention", 'level')

    ret:finish()
    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end
    return ret:tostring()
end

function levelarg(arg)
    arg = commas._strip(arg)
    return tonumber(arg) or 40
end

function leveldisp(lvl)
    return scp("Invention", lvl) .. ' <sup title="This requirement is boostable" style="cursor:help; text-decoration:underline dotted;">(b)</sup>'
end

function experiencearg(experience, level)
    if infobox.isDefined(experience) then
        return experience
    else
        return data.exp[level] / 10
    end
end

function addcomma(number)
    if infobox.isDefined(number) then
        return commas._add(number)
    else
        return nil
    end
end

function questdisp(quest)
    if not infobox.isDefined(quest) then
        return nil
    end

    local node = mw.html.create('div')
        :addClass('qc-active')
        :newline()
        :wikitext(quest)
    return tostring(node)
end

-- Categories
function addcategories(args, catargs)
    local ret = {}
    return table.concat(ret, '')
end

return p
-- </nowiki>