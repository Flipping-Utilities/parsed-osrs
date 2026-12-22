-- <pre>
local p = {}

local floor, min = math.floor, math.min
local yesno = require("Module:Yesno")

local function plink(itemname)
    return string.format("[[File:%s.png|link=%s]] [[%s]]",itemname,itemname,itemname)
end

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

function p._main(args)
    local mode = args.mode
    local enrage = tonumber(args.enrage) or 0
    local streak = tonumber(args.streak) or 0
    local startingEnrage = tonumber(args.startingEnrage) or 0
    local averageEnrageGained = tonumber(args.averageEnrageGained) or 0
    local useStreak = tonumber(args.useStreak) or 0
    local claimEnrage = tonumber(args.claimEnrage) or 0
    local claimKills = tonumber(args.claimKills) or 0
    local pontifex = yesno(args.pontifex) or false

    if mode == "Drop rate" then
        return calculateDropRate(enrage, streak, pontifex)
    elseif mode == "Streaking expected number of uniques" then
        return calculateExpectedNumberOfUniques(startingEnrage, averageEnrageGained, useStreak, pontifex)
    elseif mode == "Claiming expected number of uniques" then
        return calculateClaimUniques(claimEnrage, claimKills, pontifex)
    end
end

function uniqueChance(enrage, streak, pontifex)
	 -- Apply Hard Mode buffs: base 1500, per-enrage 15
    local numerator = (1500 + 15 * enrage + 25 * streak)
    local denominator = 1000000
    if pontifex then denominator = floor((1 - 0.02) * denominator) end
    return numerator / denominator
end
function p._uniqueChance(enrage, streak, pontifex)
	return uniqueChance(enrage, streak, pontifex)
end

function calculateDropRate(enrage, streak, pontifex)
    if ((streak - 1) > floor(enrage/5)) then
        return tostring(mw.html.create("ul"):addClass("error"):newline()
            :tag("li"):wikitext("It is not possible to have a streak higher than " .. floor(enrage/5)+1 .. " at " .. enrage .. "% enrage."):done():newline()
            :tag("li"):wikitext("The minimum enrage for streak " .. streak .. " is " .. (5 * (streak - 1)) .. "%."):done():newline()
        :done())
    end

    local unique = uniqueChance(enrage, streak, pontifex)
    local uniqueInverse = 1 / unique

    local darknilas = 2 + floor(streak / 5)
    local res = ""

    res = res .. string.format("<div style='font-weight:bold'>The chance of receiving any unique is 1/%.1f</div>", uniqueInverse)
    -- Adjusted weights: Core 24%, Scripture 38%, Artefact 38%
    res = res .. "The chance of receiving a " .. plink("Frozen core of Leng") .. string.format(" is 1/%.1f", uniqueInverse / 0.24) .. "<br/>"
    res = res .. "The chance of receiving a " .. plink("Scripture of Wen") .. string.format(" is 1/%.1f", uniqueInverse / 0.38) .. "<br/>"
    res = res .. "The chance of receiving a " .. plink("Leng artefact") .. string.format(" is 1/%.1f", uniqueInverse / 0.38) .. "<br/><br/>"

    res = res .. "At this streak, the quantity of " .. plink("Dark nilas") .. " received would be " .. darknilas .. "<br/>"
    res = res .. "The chance of receiving Dark nilas is always 1/100 regardless of enrage or streak.<br/>"

    return res
end
function p._calculateDropRate(enrage, streak, pontifex)
	return calculateDropRate(enrage, streak, pontifex)
end

function calculateExpectedNumberOfUniques(startingEnrage, averageEnrageGained, useStreak, pontifex)
    local nUniques = 0
    local nDarkNilas = 0
    local denominator = 1000000
    if pontifex then denominator = floor((1 - 0.02) * denominator) end
    local currentEnrage = startingEnrage

    for currentStreak = 1, useStreak do
        currentEnrage = min(4000, startingEnrage + (currentStreak - 1) * averageEnrageGained)
        local numerator = (1500 + 15 * currentEnrage + 25 * currentStreak)
        local unique = numerator / denominator
        nUniques = nUniques + unique
        nDarkNilas = nDarkNilas + (2 + floor(currentStreak / 5))
    end

    local res = ""
    res = res .. "Expected final enrage: " .. currentEnrage .. "%"
    res = res .. string.format("<div style='font-weight:bold'>The expected number of uniques is %.4f</div>", nUniques)
    res = res .. string.format("The expected number of %s is %.4f<br/>", plink("Frozen core of Leng"), nUniques * 0.24)
    res = res .. string.format("The expected number of %s is %.4f<br/>", plink("Scripture of Wen"), nUniques * 0.38)
    res = res .. string.format("The expected number of %s is %.4f<br/><br/>", plink("Leng artefact"), nUniques * 0.38)
    res = res .. string.format("At this streak, the expected number of %s received is %.2f<br/>", plink("Dark nilas"), nDarkNilas / 100)
    res = res .. "The chance of receiving Dark nilas is always 1/100 regardless of enrage or streak.<br/>"

    return res
end
function p._calculateExpectedNumberOfUniques(startingEnrage, averageEnrageGained, useStreak, pontifex) 
	return calculateExpectedNumberOfUniques(startingEnrage, averageEnrageGained, useStreak, pontifex)
end

function calculateClaimUniques(claimEnrage, claimKills, pontifex)
    local nUniques = 0
    local nDarkNilas = 2 * claimKills
    local denominator = 1000000
    if pontifex then denominator = floor((1 - 0.02) * denominator) end

    for _ = 1, claimKills do
        local numerator = (1500 + 15 * claimEnrage + 25 * 1)
        local unique = numerator / denominator
        nUniques = nUniques + unique
    end

    local res = ""
    res = res .. string.format("<div style='font-weight:bold'>The expected number of uniques is %.4f</div>", nUniques)
    res = res .. string.format("The expected number of %s is %.4f<br/>", plink("Frozen core of Leng"), nUniques * 0.24)
    res = res .. string.format("The expected number of %s is %.4f<br/>", plink("Scripture of Wen"), nUniques * 0.38)
    res = res .. string.format("The expected number of %s is %.4f<br/><br/>", plink("Leng artefact"), nUniques * 0.38)
    res = res .. string.format("At this streak, the expected number of %s received is %.2f<br/>", plink("Dark nilas"), nDarkNilas / 100)
    res = res .. "The chance of receiving Dark nilas is always 1/100 regardless of enrage or streak.<br/>"

    return res
end
p._calculateClaimUniques = calculateClaimUniques

return p