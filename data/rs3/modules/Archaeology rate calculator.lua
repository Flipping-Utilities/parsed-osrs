local p     = {}
local data  = mw.loadData('Module:Archaeology Data')
local xp    = require('Module:Experience').xp_at_level
local level = require('Module:Experience').level_at_xp

local lang  = mw.getContentLanguage()

-- Number format helper function.
local function fnum(x)
    if type(x) == 'number' then
        return lang:formatNum( x )
    end
    return x
end

local function cnotes(chrons)
    local amounts = {10000, 1000, 250, 100, 25, 5, 4, 3, 2, 1}
    local ret
	local j
    for i = 1, #amounts do
        j = amounts[i]

        if chrons >= j then
            break
        end
    end

    ret = "[[File:Chronotes "..j..".png]]  "..fnum(chrons)
    return ret
end

--[=[ remainingExp
-- Finds and returns experiences and levels based on inputs
-- Inputs:
--      curLvl        The current level or 1
--      curXP         The current xp or 1
--      tgtLvl        The target level or 0
--      tgtXP         The target xp or 0
-- Returns:
--      current level,
--      current experience,
--      goal level,
--      goal experience,
--      experience remaining
--]=]
local function remainingExp(curLvl, curXP, tgtLvl, tgtXP)
    if curLvl > 120 and curXP == 1 then
        curXP = curLvl
    elseif curXP <= 120 and curLvl == 1 then
        curLvl = curXP
        curXP = 1
    end
    if tgtLvl > 120 and tgtXP == 0 then
        tgtXP = tgtLvl
    elseif tgtXP <= 120 and tgtLvl == 0 then
        tgtLvl = tgtXP
        tgtXP = 0
    end

    if curXP == 1 then
        curXP = xp({args = {curLvl, elite = 0}})
    else
        curLvl = level({args = {curXP, elite = 0}})
    end

    if tgtLvl > 0 or tgtXP > 0 then
        if tgtXP == 0 then
            tgtXP = xp({args = {tgtLvl, elite = 0}})
        else
            tgtLvl = level({args = {tgtXP, elite = 0}})
        end
    end

    -- Prevent negative values
    local remaining = math.ceil(tgtXP - curXP)
    if remaining < 0 then
        remaining = 0
    end
    return curLvl, curXP, tgtLvl, tgtXP, remaining
end

local function levelMultiplier(item, level)
    local ret = 0

    if item == "Senntisten soil" then ret = 1
    elseif item == "Ancient gravel" then
        if     level >= 111      then ret = 20
        elseif level >= 93       then ret = 12
        elseif level >= 71       then ret = 5
        elseif level >= 38       then ret = 3
        elseif level >= 5        then ret = 1 end
    elseif item == "Fiery brimstone" then
        if     level >= 111      then ret = 20
        elseif level >= 93       then ret = 12
        elseif level >= 71       then ret = 5
        elseif level >= 38       then ret = 3
        elseif level >= 20       then ret = 1 end
    elseif item == "Saltwater mud" then
        if     level >= 111      then ret = 20
        elseif level >= 93       then ret = 12
        elseif level >= 71       then ret = 5
        elseif level >= 42       then ret = 3 end
    elseif item == "Aerated sediment" then
        if     level >= 111      then ret = 20
        elseif level >= 93       then ret = 12
        elseif level >= 71       then ret = 5 end
    elseif item == "Earthen clay" then
        if     level >= 111      then ret = 20
        elseif level >= 93       then ret = 12
        elseif level >= 76       then ret = 5 end
    elseif item == "Volcanic ash" then
        if     level >= 111      then ret = 20
        elseif level >= 90       then ret = 12 end
    end

    return ret
end -- levelMultiplier

local function createList(i, amount, arch_scratch, museum_guard)
    local ret          = ""
    local rel          = "-"
    local rew          = ""
    local soil         = ""
    local baseChron    = 0
    local bonusChron   = 0
    local totalChron   = 0
    local relic        = i.relic
    local reward       = i.reward
    local chronotes    = i.chronotes
    local noIconRel    = i.noIconRel
    local noIconRew    = i.noIconRew
    local source       = i.source
    local mats

    if arch_scratch == "No" then
        mats           = i.mats
    else
        mats           = i.matsrc
    end

    --Materials column
    if mats ~= nil then
        for i, mat in ipairs(mats) do
            if (i%2) > 0 then
                if type(mat) == "number" then
                    ret = ret.." "..fnum(mat * amount)
                else
                    ret = ret.." "..mat
                end
            else
                if i == table.getn(mats) then
                    ret = ret.." [[File:"..mat..".png|link="..mat.."]] [["..mat.."]]"
                else
                    ret = ret.." [[File:"..mat..".png|link="..mat.."]] [["..mat.."]]<br>"
                end
            end
        end
    else
        ret = "-"
    end

    --Chronotes columns
    if chronotes ~= nil then
        for i, chron in ipairs(chronotes) do
            if (i%2) > 0 then
                if museum_guard == "Yes" then
                    baseChron  = math.floor((chron * amount) * 0.4)
                else
                    baseChron  = (chron * amount)
                end
            else
                bonusChron = (chron * amount)
            end
        end
    end
    totalChron = cnotes(baseChron + bonusChron)

    --Relic column
    if relic ~= nil then
        if noIconRel == 0 then
            rel = "[["..relic.."]]"
        else
            rel = "[[File:"..relic..".png|link="..relic.."]] [["..relic.."]]"
        end
    end

    if source ~= nil then
        for i, src in ipairs(source) do
			soil = soil .. '[['..src..']]<br>'
		end
	end

    -- Reward column
    if reward ~= nil then
        for i, rwd in ipairs(reward) do
            if (i%2) > 0 then
                if type(rwd) == "number" then
                    rew = rew.." "..fnum(rwd * amount)
                else
                    rew = rew.." "..rwd
                end
            else
                if i == table.getn(reward) then
                    if noIconRew == 0 then  rew = rew.." [["..rwd.."]]"
                    else                    rew = rew.." [[File:"..rwd..".png|link="..rwd.."]] [["..rwd.."]]" end
                else
                    if noIconRew == 0 then  rew = rew.." [["..rwd.."]]"
                    else                    rew = rew.." [[File:"..rwd..".png|link="..rwd.."]] [["..rwd.."]]<br>" end
                end
            end
        end
    else
        rew = "-"
    end

    return {display = ret, relic = rel, reward = rew, baseChron = cnotes(baseChron), source = soil, bonusChron = cnotes(bonusChron), totalChron = totalChron}
end -- createList


function p.main(frame)
    local args            = frame:getParent().args
    local arch_level      = tonumber(args.arch_level) or 1
    local arch_xp         = tonumber(args.arch_xp) or 1
    local target_lvl      = tonumber(args.target_level) or 0
    local target_xp       = tonumber(args.target_xp) or 0
	-- Method chosen to display (Items, Collections, Screening)
    local arch_method     = args.arch_method or 'Items'
	-- Item type chosen (Armadylean, Bandosian, Saradominist, Zamorakian, Zarosian, Miscellaneous)
    local arch_item       = args.arch_item or 'Armadylean'
	-- Collection type chosen (Armadylean, Bandosian, Saradominist, Zamorakian, Zarosian)
    local arch_collection = args.arch_collection or 'Armadylean'
	-- Set how the collection materials are to be displayed
    local arch_scratch    = args.arch_scratch or 'No'
	-- Determines if items are given to the Museum Guard or not
    local museum_guard    = args.museum_guard or 'No'
    --local urntmp          = args.urns or 'None'
    --local urns            = data.urns[urntmp] or 0                -- Urns
    local outfittmp       = args.outfit or 'None'
    local outfit          = data.outfit[outfittmp]                -- Archaeology outfit
    --local avatmp          = args.avatar or 'None'
    --local avatar          = data.avatar[avatmp]                   -- Avatar buff
    --local pcore           = tonumber(args.pulsecore) or 0         -- Advanced pulse core (only xp boost)
    --local dxp             = tonumber(args.dxp) or 0               -- Double XP Weekend
    --local customtmp       = tonumber(args.custom) or 0
    --local custom          = customtmp / 100                       -- Custom XP boost
    --local custom_arch     = tonumber(args.customarch) or 0        -- Custom Arch level boost (flat #)
    --local bxp             = tonumber(args.bxp) or 0               -- Bonus XP
    local membersIcon     = '[[File:P2P-F2P icon.png|30px|alt=Members]]'
    local isIcon          = true
    local itemcat--, ref3
    --local ref1            = '<ref>Only given once</ref>'
    --local ref2            = '<ref>Given everytime unless stated</ref>'

    --if museum_guard == 'Yes' then
        --ref3              = '<ref>40% of items value (rounded down)</ref>'
    --end

    if     arch_method == 'Items'       then itemcat = arch_item
    elseif arch_method == 'Collections' then itemcat = arch_collection end

    if arch_method == 'Collections'     then isIcon  = false end

    -- Levels and targets
    local remaining
    arch_level, arch_xp, target_lvl, target_xp, remaining = remainingExp(arch_level, arch_xp, target_lvl, target_xp)

    local has_target = false                                    -- Has a target
    if remaining > 0 then has_target = true end                 -- Has target true if remaining xp > 0

    local t = mw.html.create('table')
    t:addClass('wikitable sortable')
    if not has_target then
        -- Target goal equals or less than current level
        local r = t:tag('tr')
        if isIcon == true then
            r:tag('th')        :wikitext('')                    :addClass('unsortable')     :done()
        end
        r:tag('th')        :wikitext('Name')                                                :done()
         :tag('th')        :wikitext('Level')                                               :done()
         :tag('th')        :wikitext('XP')                                                  :done()
         :tag('th')        :wikitext(membersIcon)                                           :done()
         :done()
    else -- Default
        local r = t:tag('tr')

        if arch_method == "Screening" then
            r:tag('th')    :wikitext('')                        :addClass('unsortable')     :done()
             :tag('th')    :wikitext('Name')                                                :done()
             :tag('th')    :wikitext('Level')                                               :done()
             :tag('th')    :wikitext('XP')                                                  :done()
             :tag('th')    :wikitext('# needed')                                            :done()
             :tag('th')    :wikitext('Materials')                                           :done()
             :tag('th')    :wikitext('Location')                                            :done()
             :tag('th')    :wikitext(membersIcon)                                           :done()
             :done()
        elseif arch_method == "Collections" then
            r:tag('th')    :wikitext('Name')                    :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('Level')                   :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('XP')                      :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('# needed')                :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('Materials')               :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('Collector')               :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('Chronotes')               :attr('colspan', 3)         :done()
             :tag('th')    :wikitext('Relic')                   :attr('rowspan', 2)         :done()
             :tag('th')    :wikitext('Reward')                  :attr('rowspan', 2)         :done()
--             :tag('th')    :wikitext('Total cost')                                          :done()
--             :tag('th')    :wikitext('Profit/loss')                                         :done()
             :tag('th')    :wikitext(membersIcon)               :attr('rowspan', 2)         :done()
             :done()
            t:tag('tr')
             :tag('th')    :wikitext('Base')                                                :done()
             :tag('th')    :wikitext('Bonus')                                               :done()
             :tag('th')    :wikitext('Total')                                               :done()
             :done()
        else
            r:tag('th')    :wikitext('')                        :addClass('unsortable')     :done()
             :tag('th')    :wikitext('Name')                                                :done()
             :tag('th')    :wikitext('Level')                                               :done()
             :tag('th')    :wikitext('XP')                                                  :done()
             :tag('th')    :wikitext('# needed')                                            :done()
             :tag('th')    :wikitext('Materials')                                           :done()
             :tag('th')    :wikitext('Source')                                              :done()
             :tag('th')    :wikitext('Chronotes')                                           :done()
--             :tag('th')    :wikitext('Total cost')                                          :done()
--             :tag('th')    :wikitext('Profit/loss')                                         :done()
             :tag('th')    :wikitext(membersIcon)                                           :done()
             :done()
        end
    end

    for _, i in ipairs(data.arch) do
        local isplot = false
        local itemtype = i.itemtype or 'Items' -- Item, Collections, Screening

        if itemcat == 'All' or (arch_method == i.itemtype and itemcat == i.cat) then
            isplot = true
        end

        if arch_level >= i.level and isplot or has_target and isplot and i.level <= target_lvl then
            local icon     = i.icon
            --local imgSize  = i.imgSize
            --local title    = i.title
            local name     = i.name
            local level    = i.level
            local xp       = i.xp
            local mats     = i.mats
            local source   = i.source
            local npc      = i.collector
            local location = i.location
            local members  = i.members

            if itemtype == "Screening" then
                xp         = levelMultiplier(name, arch_level) * (1 + outfit)
            else
                xp         = xp * (1 + outfit)
            end

            -- Set icon
            if isIcon == true then
                if icon then    icon = '[[File:'..icon..'.png|link='..name
                else            icon = '[[File:'..name..'.png|link='..name end
                if imgSize then icon = icon..'|'..imgSize..'px' end
                icon = icon..']]'
            end

            -- Set link
            local link = '[['..name
            if title then   link = link..'|'..title end
            link = link..']]'

            local membersOnly
            if members == 0 then        membersOnly     = '[[File:P2P icon.png|25px|link=Members]]'
            else                        membersOnly     = '[[File:F2P icon.png|25px|link=Free-to-play]]' end

            local actionsRequired = math.ceil(remaining / xp)
            local rawCost         = 1

            mats                  = createList(i, actionsRequired, arch_scratch, museum_guard)

            if not has_target then
                local r = t:tag('tr'):addClass(tr_class)
                if isIcon == true then
                    r:tag('td')      :wikitext(icon)                                                                :done()
                end
                r:tag('td')      :wikitext(link)                                :css('text-align', 'center')        :done()
                 :tag('td')      :wikitext(level)                               :css('text-align', 'center')        :done()
                 :tag('td')      :wikitext(fnum(math.ceil(xp*10)/10))           :attr('data-sort-value', xp)        :done()
                 :tag('td')      :wikitext(membersOnly)                         :css('text-align', 'center')        :done()
                 :done()
            else
                -- Row colors
                local tr_class = 'table-bg-yellow sortbottom'
                if i.level > target_lvl then
                    tr_class   = 'table-bg-red sortbottom'
                elseif i.level <= arch_level then
                    tr_class   = 'table-bg-green'
                end

                if itemtype == 'Screening' then
                    local r = t:tag('tr'):addClass(tr_class)
                    r:tag('td')      :wikitext(icon)                                                                :done()
                     :tag('td')      :wikitext(link)                            :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(level)                           :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(fnum(math.ceil(xp*10)/10))       :attr('data-sort-value', xp)        :done()
                     :tag('td')      :wikitext(fnum(actionsRequired))           :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(mats.display)                    :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext('[['..location..']]')            :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(membersOnly)                     :css('text-align', 'center')        :done()
                     :done()
                elseif itemtype == 'Collections' then
                    --if note == 0 then mats.reward = mats.reward..'<ref>Not on first completion</ref>' end

                    local r = t:tag('tr'):addClass(tr_class)
                    r:tag('td')      :wikitext(link)                            :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(level)                           :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(fnum(math.ceil(xp*10)/10))       :attr('data-sort-value', xp)        :done()
                     :tag('td')      :wikitext(fnum(actionsRequired))           :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(mats.display)                    :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext('[['..npc..']]')                 :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(mats.baseChron)                  :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(mats.bonusChron)                 :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(mats.totalChron)                 :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(mats.relic)                      :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(mats.reward)                     :css('text-align', 'center')        :done()
--                     :tag('td')      :wikitext(mats.rawCost)                    :css('text-align', 'center')        :done()
--                     :tag('td')      :wikitext(mats.cost)                       :css('text-align', 'center')        :done()
--                     :tag('td')      :wikitext(mats.profit)                     :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(membersOnly)                     :css('text-align', 'center')        :done()
                     :done()

                else -- Items
                    local r = t:tag('tr'):addClass(tr_class)
                    r:tag('td')      :wikitext(icon)                                                                :done()
                     :tag('td')      :wikitext(link)                            :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(level)                           :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(fnum(math.ceil(xp*10)/10))       :attr('data-sort-value', xp)        :done()
                     :tag('td')      :wikitext(fnum(actionsRequired))           :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(mats.display)                    :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(mats.source)                     :css('text-align', 'left')          :done()
                     :tag('td')      :wikitext(mats.baseChron)                  :css('text-align', 'left')          :done()
--                     :tag('td')      :wikitext(mats.rawCost)                    :css('text-align', 'center')        :done()
--                     :tag('td')      :wikitext(mats.cost)                       :css('text-align', 'center')        :done()
--                     :tag('td')      :wikitext(mats.profit)                     :css('text-align', 'center')        :done()
                     :tag('td')      :wikitext(membersOnly)                     :css('text-align', 'center')        :done()
                     :done()
                end
            end
        end
    end

    table.sort(t, function(a,b)
        return a > b
    end)

    local msg = mw.html.create('div')

    -- Add message of xp needed to reach target
    if has_target then
        local msgtxt = 'To train Archaeology from '..fnum(arch_xp)..' experience (level '..arch_level..') to '..fnum(target_xp)..' experience (level '..target_lvl..'), '..fnum(remaining)..' experience is required.'
        msg:tag('p'):css({['font-size'] = "1.1em", ['font-weight'] = "bold"}):wikitext(msgtxt):done()
    end

    return tostring(msg)..tostring(t)
end

return p