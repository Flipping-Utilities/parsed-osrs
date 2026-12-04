local p = {}

local plink = require('Module:Plink')
local utils = require('Module:SkillUtils')
local yn = require('Module:Yesno')
local pt = require('Module:Paramtest')
local adv = require('Module:Average drop value').totalval

require('Module:Mw.html extension')

local data = mw.loadData('Module:Thieving chance calculator/data')
local geprices = mw.loadJsonData('Module:GEPrices/data.json')
local lang = mw.getContentLanguage()

-- Helpers
local function formatTime(seconds)
    if seconds == math.huge or seconds > 360000 then return "100h+" end
    local mins = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%d:%02d", mins, secs)
end

function plink(link, image, text)
    text = text or link
    image = image or link
    local pic = 30
    return string.format('[[File:%s.png|link=%s|%spx]] [[%s|%s]]', image, link, pic, link, text)
end

function plinkT(x)
    return plink(x.link, x.image, x.text, x.name)
end

local function gep(x)
    return geprices[x] or 0
end

local function fnum(num, dp)
    local ret = math.floor(num * 10 ^ dp + 0.5) / (10 ^ dp)
    return lang:formatNum(ret)
end

local function perc(x)
    return fnum(x * 100, 1) .. '%'
end

-- Multipliers
local multipliers_list = {
    gloves = { ['gloves of silence'] = 5 },
    soul = { ['soul-in-a-box'] = 2 },
    ardougne_achievements = { ['ardougne achievements'] = 10 },
    aura = { one = 2, two = 4, three = 6, four = 8, five = 10 },
    ring = { ['vitur'] = 5 },
    familiar = { ['magpie'] = 3 },
    -- These are no longer shown due to having split column saving for later: spell   = {['crystal mask']=15, ['crystal mask + light form']=30},
}

local function expected_time_until_failure(baseChance, bufferSize, decayRate, attemptTime, maxAFKSeconds)
    if baseChance <= 0 then return attemptTime end
    if baseChance >= 1 then return maxAFKSeconds end
    local time, surviveProb, n = 0, 1, 1
    while surviveProb > 1e-12 and n < 500 do
        local p = (n <= bufferSize) and baseChance or (baseChance - decayRate * (n - bufferSize))
        p = math.max(0, math.min(1, p))
        local failProb = surviveProb * (1 - p)
        time = time + n * failProb * attemptTime
        surviveProb = surviveProb * p
        n = n + 1
    end
    return math.min(time, maxAFKSeconds)
end

local function guaranteed_afk_time(baseChance, bufferSize, decayRate, attemptTime)
    if baseChance <= 1 then return bufferSize * attemptTime end
    local extraAttempts = math.floor((baseChance - 1) / decayRate)
    return (bufferSize + extraAttempts) * attemptTime
end

-- Calculator entry points
function p.calculator(frame)
    return p._calculator(frame:getParent().args)
end

function p.calculator_notemplate(frame)
    return p._calculator(frame.args)
end

-- Main calculator
function p._calculator(args)
    local level = tonumber(args.level) or 99
    local targets, targets_order = {}, {}

    -- Additive boosts
    local additiveBoost = 0
    if yn(args.gloves) then additiveBoost = additiveBoost + multipliers_list.gloves['gloves of silence'] end
    if yn(args.soul) then additiveBoost = additiveBoost + multipliers_list.soul['soul-in-a-box'] end
    if yn(args.ardougne_achievements) then additiveBoost = additiveBoost + multipliers_list.ardougne_achievements['ardougne achievements'] end
    if pt.has_content(args.aura) then additiveBoost = additiveBoost + (multipliers_list.aura[string.lower(args.aura)] or 0) end
    --No longer used saving for future: if pt.has_content(args.spell) then additiveBoost = additiveBoost + (multipliers_list.spell[string.lower(args.spell)] or 0) end
    if yn(args.ring) then additiveBoost = additiveBoost + multipliers_list.ring['vitur'] end
    if yn(args.familiar) then additiveBoost = additiveBoost + multipliers_list.familiar['magpie'] end

    -- Filter targets by level & validate
    for _, v in ipairs(data) do
        if v.name and type(v.level) == "number" and level >= math.floor(v.level) then
            local name = v.name
            targets[name] = targets[name] or {}
            table.insert(targets[name], v)
            table.insert(targets_order, name)
        end
    end

    local AFKCap = 15 * 60
    --Saving for future if pt.has_content(args.spell) and string.find(string.lower(args.spell), "crystal mask") then
    --    AFKCap = math.min(AFKCap, 5 * 60)
    --end
    if yn(args.soul) then
        AFKCap = math.min(AFKCap, 1 * 60)
    end

    local attemptTime = 1.8
    if yn(args.sticky_fingers) then
        attemptTime = 1.2
    end
    local secondsPerHour = 3600
    local failPenalty = 3
    local crystalMaskBoost = 15
    local lightFormBoost = 30

    -- Build table
    local ret = mw.html.create('table')
    ret:addClass('wikitable sortable sticky-header align-right-4 align-right-5 align-right-6 align-right-7 align-right-8')
        :tr()
        :th('NPC')
        :th('Level')
        :th('XP')
        :th('Max success chance')
        :th('Guaranteed AFK')
        :th('Crystal Mask AFK')
        :th('Light Form AFK')
        :th('Pickpockets/hr')
        :th('XP/hr')
        :th('GP/hr')

    for _, order in ipairs(targets_order) do
        local tr = ret:tag('tr')
        local info = { levels = {}, xps = {}, schance = {}, links = {}, afk = {}, cm_benefit = {}, lf_benefit = {}, pph = {} }
        local totalXPH, totalGPH = 0, 0

        for _, u in ipairs(targets[order]) do
            local req, xp = math.floor(u.level or 0), u.xp or 0
            if req <= 0 then req = 1 end

            -- Req modifier
            local reqModifier = 0
            if req <= 30 then
                reqModifier = 15
            elseif req <= 50 then
                reqModifier = 20
            elseif req <= 99 then
                reqModifier = 25
            else
                reqModifier = 25
            end

            local bufferSize
            if u.buffersize then
                bufferSize = u.buffersize
            else
                if req <= 30 then
                    bufferSize = 10
                elseif req <= 50 then
                    bufferSize = 10
                elseif req <= 99 then
                    bufferSize = 15
                else
                    bufferSize = 25
                end
            end

            if yn(args.oblivious) then bufferSize = bufferSize + 5 end

            local effectiveLevel = level + reqModifier + additiveBoost
            local baseChanceExp = math.max(0.75 + 0.01 * (effectiveLevel - req), 0)
            local baseChancePPH = math.min(baseChanceExp, 1)

            local decayRate = yn(args.sticky_fingers) and 0.0017 or 0.0025


            local guaranteedTime = guaranteed_afk_time(baseChanceExp, bufferSize, decayRate, attemptTime)
            local AFKCap = 15 * 60
            local maskAFKCap = 5 * 60

            -- Add the success boost to calculate more guaranteed attempts
            local guaranteedCM = guaranteed_afk_time(baseChanceExp + crystalMaskBoost * 0.01, bufferSize, decayRate, attemptTime)
            local guaranteedLF = guaranteed_afk_time(baseChanceExp + lightFormBoost * 0.01, bufferSize, decayRate, attemptTime)

            local guaranteedNoMask = math.min(guaranteedTime, AFKCap)
            local guaranteedCM = math.min(guaranteedCM, maskAFKCap)
            local guaranteedLF = math.min(guaranteedLF, maskAFKCap)

            local effectiveDelay = attemptTime + (1 - baseChancePPH) * failPenalty
            local pph = secondsPerHour / effectiveDelay
            --GP/h calc
            local avgDrop = adv(u.link .. "#Pickpocketing", _, _, {}, _, {}, false, true)
            currencyPlink = u.currency and plink(u.currency, u.currency, u.currency, 10) or ""
            local gpPerHour = (avgDrop or 0) * pph
            totalGPH = totalGPH + gpPerHour
            --Sticky fingers
            local xpModifier = yn(args.sticky_fingers) and 2 / 3 or 1
            totalXPH = totalXPH + u.xp * xpModifier * pph

            --Insert and format table
            table.insert(info.links, plinkT(u))
            table.insert(info.levels, req)
            table.insert(info.xps, xp)
            table.insert(info.schance, baseChanceExp >= 1 and string.format('<span style="color:green;font-weight:bold;">%s</span>', perc(baseChanceExp)) or perc(baseChanceExp))
            table.insert(info.afk, guaranteedNoMask >= guaranteedCM and string.format('<span style="color:green;font-weight:bold;">%s</span>', formatTime(guaranteedNoMask)) or formatTime(guaranteedNoMask))
            table.insert(info.cm_benefit, guaranteedCM > guaranteedNoMask and string.format('<span style="color:green;font-weight:bold;">%s</span>', formatTime(guaranteedCM)) or guaranteedCM == guaranteedLF and string.format('<span style="color:green;font-weight:bold;">%s</span>', formatTime(guaranteedCM)) or formatTime(guaranteedCM))
            table.insert(info.lf_benefit, guaranteedLF > guaranteedCM and string.format('<span style="color:green;font-weight:bold;">%s</span>', formatTime(guaranteedLF)) or formatTime(guaranteedLF))
            table.insert(info.pph, fnum(pph, 0))
        end

        tr:td(table.concat(info.links, '<br>'))
            :td(table.concat(info.levels, '<br>'))
            :td(table.concat(info.xps, '<br>'))
            :td(table.concat(info.schance, '<br>'))
            :td(table.concat(info.afk, '<br>'))
            :td(table.concat(info.cm_benefit, '<br>'))
            :td(table.concat(info.lf_benefit, '<br>'))
            :td(table.concat(info.pph, '<br>'))
            :td(fnum(totalXPH, 1))
        if currencyPlink and currencyPlink ~= "" then
            tr:td(fnum(totalGPH, 0) .. " " .. currencyPlink)
        else
            tr:td(fnum(totalGPH, 0))
        end
        ret:newline()
    end

    return ret
end

return p