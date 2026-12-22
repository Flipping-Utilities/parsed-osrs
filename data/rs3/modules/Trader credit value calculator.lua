-- <pre>
-- Calculation of costs to convert between XP and credits.
--

local p = {}

local mAddcommas = require('Module:Addcommas')

-- taken from 2019 trading values
local creditprice = {Agility=2362.8,Attack=1625.8,Cooking=1637.9,Constitution=1625.8,Construction=1650,Crafting=1647.8,Defence=1625.8,Divination=1628,Dungeoneering=1645.6,Farming=1633.5,Firemaking=2714.8,Fishing=1641.2,Fletching=1656.6,Herblore=1662.1,Hunter=1661,Invention=1156.1,Magic=1659.9,Mining=2204.4,Prayer=1916.2,Ranged=1659.9,Runecrafting=1670.9,Slayer=1656.6,Smithing=1656.6,Strength=1653.3,Summoning=1665.4,Thieving=1661,Woodcutting=1647.8}

-- assumed based on xp lamp scaling
local xpscale = {[1]=0.007,[2]=0.008,[3]=0.009,[4]=0.01,[5]=0.011,[6]=0.012,[7]=0.014,[8]=0.015,[9]=0.023,[10]=0.018,[11]=0.02,[12]=0.022,[13]=0.024,[14]=0.027,[15]=0.029,[16]=0.03,[17]=0.032,[18]=0.033,[19]=0.035,[20]=0.036,[21]=0.038,[22]=0.039,[23]=0.041,[24]=0.043,[25]=0.045,[26]=0.046,[27]=0.047,[28]=0.048,[29]=0.053,[30]=0.055,[31]=0.057,[32]=0.06,[33]=0.062,[34]=0.065,[35]=0.068,[36]=0.071,[37]=0.074,[38]=0.077,[39]=0.08,[40]=0.084,[41]=0.087,[42]=0.091,[43]=0.095,[44]=0.099,[45]=0.103,[46]=0.108,[47]=0.113,[48]=0.118,[49]=0.123,[50]=0.128,[51]=0.133,[52]=0.14,[53]=0.145,[54]=0.152,[55]=0.158,[56]=0.165,[57]=0.173,[58]=0.18,[59]=0.188,[60]=0.196,[61]=0.204,[62]=0.213,[63]=0.222,[64]=0.233,[65]=0.245,[66]=0.252,[67]=0.264,[68]=0.277,[69]=0.287,[70]=0.301,[71]=0.313,[72]=0.327,[73]=0.342,[74]=0.358,[75]=0.374,[76]=0.388,[77]=0.406,[78]=0.424,[79]=0.441,[80]=0.463,[81]=0.484,[82]=0.505,[83]=0.526,[84]=0.554,[85]=0.572,[86]=0.585,[87]=0.625,[88]=0.65,[89]=0.688,[90]=0.712,[91]=0.75,[92]=0.769,[93]=0.805,[94]=0.841,[95]=0.876,[96]=0.937,[97]=0.97}


-- Calculates the number of base price units for the given amount and interval
-- eg. If the price doubles every 2 units and 5 units are purchased; calcMultiplierWithDoublingBasePrice(5,2) returns 10 (meaning the cost is 10 times the base price).
-- offset is used when units have been bought previously

local function calcMultiplierWithDoublingBasePrice(amount, interval, offset)
    local math = math -- cache ref
    local sum = 0
    offset = offset or 0
    for i=1,amount do
        sum = sum + 2^(math.floor((i + offset - 1) / interval))
    end
    return sum
end

-- Calculates the number of units that can be purchased for the given number of base price units interval
-- eg. If an item price of 100gp doubles every 2 units purchased and you have 1000gp on hand; calcAmountDoublingBasePrice(1000/100,2) returns 5 (you can buy 5 items).
-- offset is used when units have been bought previously

local function calcBuyableAmountWithDoublingBasePrice(budget, interval, offset)
    local math = math -- cache ref
    budget = math.floor(budget)
    if (budget < 1) then
        return 0 -- quick exit, can't afford anything
    end
    
    local i, count = 0, 0
    offset = offset or 0
    
    repeat
        budget = budget - 2^(math.floor((i + offset) / interval))
        if (budget > -1) then
            i = i + 1  -- inc only if successful
        end
    until (budget < 1)
    return i
end

-- [[User:4madness/Calculators/Trader credit value calculator]]

-- Calculates xp cost for given number of credits

function p.main(frame)
    local args = frame:getParent().args
    local math = math -- cache ref
    
    local skillName = args.skill or 'Agility'
    local skillLevel = args.skillLevel or '99'
    local buyCount = args.buyCount or '1'
    local boughtCount = args.boughtCount or '0'
    skillLevel = math.floor(tonumber(skillLevel))
    buyCount = math.floor(tonumber(buyCount))
    boughtCount = math.floor(tonumber(boughtCount))
    
    if (buyCount < 1) then
        buyCount = 1
    end
    
    local price = creditprice[skillName]
    if (skillLevel < 1) then
        skillLevel = 99 -- default to Lvl 99
    elseif (skillLevel < 98) then
        price = price * xpscale[skillLevel]
    end
    
    local priceMultiplier = calcMultiplierWithDoublingBasePrice(buyCount, 200, boughtCount)
    
    local cost = priceMultiplier * price
    cost = math.floor(cost * 10 + 0.5) / 10
    
    return "To buy " .. buyCount .. " credit(s) at level " .. skillLevel .. ", you will need '''" .. mAddcommas._add(cost) .. "''' bonus " .. skillName .. " experience."
end

-- Calculates credits purchaseable for given amount of xp

function p.reverse(frame)
    local args = frame:getParent().args
    local math = math -- cache ref
    
    local skillName = args.skill or 'Agility'
    local skillLevel = args.skillLevel or '99'
    local xpToSpend = args.xpToSpend or '0'
    local boughtCount = args.boughtCount or '0'
    skillLevel = math.floor(tonumber(skillLevel))
    xpToSpend = tonumber(xpToSpend)
    boughtCount = math.floor(tonumber(boughtCount))
    
    local price = creditprice[skillName]
    if (skillLevel < 1) then
        skillLevel = 99 -- default to Lvl 99
    elseif (skillLevel < 98) then
        price = price * xpscale[skillLevel]
    end
    
    local buyableCount = calcBuyableAmountWithDoublingBasePrice(xpToSpend / price, 200, boughtCount)
    
    if (buyableCount == 0) then
        local nextCreditCost = calcMultiplierWithDoublingBasePrice(1, 200, boughtCount) * price
        return "You cannot afford any credits with that amount. To buy 1 credit at level " .. skillLevel .. ", you will need '''" .. mAddcommas._add(nextCreditCost) .. "''' bonus " .. skillName .. " experience."
    else
        local totalCreditCost = calcMultiplierWithDoublingBasePrice(buyableCount, 200, boughtCount) * price
        return "With " .. mAddcommas._add(xpToSpend) .. " bonus " .. skillName .. " experience, you can afford to buy '''" .. buyableCount .. " credit(s)''' at level " .. skillLevel .. " (using " .. mAddcommas._add(totalCreditCost) .. " bonus xp)."
    end
end

-- External module entry point

function p._calcMultiplierWithDoublingBasePrice(amount, interval, offset)
    return calcMultiplierWithDoublingBasePrice(amount, interval, offset)
end

-- External module entry point

function p._calcBuyableAmountWithDoublingBasePrice(budget, interval, offset)
    return calcBuyableAmountWithDoublingBasePrice(budget, interval, offset)
end

return p