-- <nowiki>

local coins = require('Module:Currency')._coins
local prices = mw.loadJsonData('Module:GEPrices/data.json')
local rsrand = require('Module:Rotations/RsRandom')
local purge = require('Module:Purge')._purge
require('Module:Mw.html extension')
local lang = mw.language.getContentLanguage()

local p = {}

local slot3 = '<span class="fact-text" title="The third slot is random for every player every day. The Runecrafting cape perk can tell you what rune to use.">Random</span>'

-- lookup tables
local order = {'Air', 'Water', 'Earth', 'Fire', 'Dust', 'Lava', 'Mist', 'Mud', 'Smoke', 'Steam', 'Mind', 'Body', 'Cosmic', 'Chaos', 'Nature', 'Law', 'Death', 'Astral', 'Blood', 'Soul'}
local amounts = {1000, 1000, 1000, 1000, 500, 500, 500, 300, 500, 500, 2000, 2000, 400, 500, 350, 300, 400, 300, 350, 300}
local slot2_params = { { 2, -2 }, { 3, -1 }, { 4, 2 } } -- (multiplier, final_offset)
local max_score = 30

local function plink(item)
	return string.format('[[File:%s rune.png|link=%s rune]] [[%s rune|%s]]', item, item, item, item)
end

local function computeForRunedate(runedate, computeAlts)
	-- one is subtracted from the rune table length to exclude initially picking soul rune
	-- add one to nextInt() values since Lua indices start at 1
	local n = #order - 1
	local slot1best = rsrand.nextInt(runedate * 2^32, n) + 1
    local slot2best = {}
    for i = 1, 3 do
    	slot2best[i] = ((rsrand.nextInt(runedate * 2^32 * slot2_params[i][1], n) + slot2_params[i][2]) % n) + 1

		-- de-duplicate slot 2 with slot 1 (allow soul rune to be selected here)
    	if slot2best[i] == slot1best then
    		slot2best[i] = slot2best[i] + 1
		end
    end

	if not computeAlts then
		return slot1best, slot2best
	end
	
	local num_alts = #order - 1 -- don't try to calc an alt score for the best rune
	local max_alt_score = 29 -- 30 is 'best' rune, best alt can only be 29
	
	-- slot 1 alts
	local slot1scores = {}
	slot1scores[slot1best] = max_score
	
	local scores_used = {}
	local slot1rand = rsrand.new(2^32 * runedate + 1)
	slot1rand:nextInt(max_alt_score) -- throw away first result; this is best rune
	for i = 1, num_alts do
		local score = slot1rand:nextInt(max_alt_score) + 1
		while scores_used[score] do
			score = (score + 1) % max_alt_score
		end

		slot1scores[((slot1best - 1 + i) % #order) + 1] = score
		scores_used[score] = true
	end

	-- slot 2 alts
	local slot2scores = {}

	for j = 1, 3 do
		slot2scores[j] = { [slot2best[j]] = max_score }

		scores_used = {}
		local slot2rand = rsrand.new(2^32 * runedate * slot2_params[j][1] + slot2_params[j][1])
		slot2rand:nextInt(max_alt_score) -- throw away first result; this is best rune
		for i = 1, num_alts do
			local score = slot2rand:nextInt(max_alt_score) + 1
			while scores_used[score] do
				score = (score + 1) % max_alt_score
			end
			
			slot2scores[j][((slot2best[j] - 1 + i) % #order) + 1] = score
			scores_used[score] = true
		end
	end
	
	return slot1best, slot2best, slot1scores, slot2scores
end

local function getRuneProfit(runeSlot, numWax)
	local rune = order[runeSlot]
	return prices["Vis wax"] * numWax - prices[rune .. " rune"] * amounts[runeSlot]
end

local profitSort = function(a, b)
	return a.profit > b.profit
end

local function getAltsProfit(slot1scores, slot2scores, excludeBest)

	local function getRuneProfits(scores)
		local profits = {}
		for rune, score in ipairs(scores) do
			if (score ~= max_score) or (not excludeBest) then
				table.insert(profits, {
					rune = order[rune],
					numRunes = amounts[rune],
					numWax = score,
					profit = getRuneProfit(rune, score),
				})
			end
		end
		table.sort(profits, profitSort)
		
		return profits
	end

	local slot1profits = getRuneProfits(slot1scores)
	local slot2profits = {
		getRuneProfits(slot2scores[1]),
		getRuneProfits(slot2scores[2]),
		getRuneProfits(slot2scores[3])
	}
	
	return slot1profits, slot2profits
end

function p.altsFull(frame)
	local runedate = tonumber(frame.args[1]) or rsrand.runeDate_today()
	local slot1best, slot2best, slot1scores, slot2scores = computeForRunedate(runedate, true)
	local slot1profits, slot2profits = getAltsProfit(slot1scores, slot2scores, false)
	
	local slot1 = mw.html.create("table")
		:addClass("wikitable sortable")
		:css("margin-top", "0")
		:tr()
			:th{"Slot 1", attr = {"colspan", 4}}
		:tr()
			:th{"Rune"}
			:th{"Base amt."}
			:th{"[[File:Vis wax.png|link=Vis wax]]"}
			:th{"Profit"}
	for i = 1, #slot1profits do
		slot1:tr()
			:td(plink(slot1profits[i].rune))
			:td(slot1profits[i].numRunes)
			:td(slot1profits[i].numWax)
			:td(coins(slot1profits[i].profit))
	end
	
	local slot2 = {}
	local slot2_labels = { "a", "b", "c" }
	for j = 1, 3 do
		local tbl = mw.html.create("table")
			:addClass("wikitable sortable")
			:css("margin-top", "0")
			:tr()
				:th{"Slot 2" .. slot2_labels[j], attr = {"colspan", 4}}
			:tr()
				:th{"Rune"}
				:th{"Base amt."}
				:th{"[[File:Vis wax.png|link=Vis wax]]"}
				:th{"Profit"}
		for i = 1, #slot2profits[j] do
			tbl:tr()
				:td(plink(slot2profits[j][i].rune))
				:td(slot2profits[j][i].numRunes)
				:td(slot2profits[j][i].numWax)
				:td(coins(slot2profits[j][i].profit))
		end
		table.insert(slot2, tbl)
	end

	local wrapper = mw.html.create("div")
		:css{
			display = "flex",
			["flex-wrap"] = "wrap",
			["white-space"] = "nowrap"
		}
			:wikitext(tostring(slot1:allDone()).."&nbsp;")
			:wikitext(tostring(slot2[1]:allDone()).."&nbsp;")
			:wikitext(tostring(slot2[2]:allDone()).."&nbsp;")
			:wikitext(tostring(slot2[3]:allDone()))
		
	local dateString = lang:formatDate("j M Y", "27 February 2002 + " .. runedate .. " days")
	
	
	return "Showing rune scores for " .. dateString .. " " .. purge{text = "(wrong runes?)"} .. tostring(wrapper:allDone())
end

local function key2Info(nkey)
	local name = order[nkey]
	local amt = amounts[nkey]
	local cost = prices[name .. ' rune'] * amt
	
	return { name=name, amt=amt, cost=cost }
end

function p.daily(frame)
	local args = frame:getParent().args
	local mode = args["mode"]
	local runedate = tonumber(args[1]) or rsrand.runeDate_today()
	local slot1best, slot2best, slot1scores, slot2scores = computeForRunedate(runedate, true)
	local slot1profits, slot2profits = getAltsProfit(slot1scores, slot2scores, true)

	local dateString = lang:formatDate("j M Y", "27 February 2002 + " .. runedate .. " days")

	local runeInfo = { 
		key2Info(slot1best),
		{ key2Info(slot2best[1]), key2Info(slot2best[2]), key2Info(slot2best[3])}
	}
	local bestTable = mw.html.create('table')
	bestTable:addClass('wikitable')
		:tag("caption")
			:wikitext("Best Runes for " .. dateString .. ' ' .. purge{text = "(wrong runes?)"})
			:done()
		if mode == "bare" then
			bestTable:tag('tr'):attr('style', 'text-align: center;')
				:tag('th'):wikitext('Slot 1'):done()
				:tag('th'):wikitext('Slot 2'):done()
			:tag('tr'):attr('style', 'text-align: center;')
				:tag('td'):wikitext( plink(runeInfo[1].name) ):attr('rowspan', 3):done()
				:tag('td'):wikitext( plink(runeInfo[2][1].name) ):done()
			:tag('tr'):attr('style', 'text-align: center;')
				:tag('td'):wikitext( plink(runeInfo[2][2].name) ):done()
			:tag('tr'):attr('style', 'text-align: center;')
				:tag('td'):wikitext( plink(runeInfo[2][3].name) ):done()
		:tag('tr')
			:tag('td'):attr({ colspan = 2, style = 'font-style:italic; text-align:center;' })
				:wikitext('Please be aware that the use of vis wax will be drastically changed in March 2026, as many uses are being removed. As a result, the market value of vis wax and calculated profit will not be accurate. For more information, read the 6 February Developer blog [[Update:Road to Restoration – Early Game Rebalance & DailyScape Overhaul#Content being Removed|Road to Restoration - DailyScape]]. Combinations in collaboration with<br>Vis Wax FC [https://discord.gg/wv9Ecs4 Discord server]'):done()
		else
			bestTable:tag('tr')
				:tag('th'):wikitext('Slot 1'):attr('colspan', 3):done()
				:tag('th'):wikitext('Slot 2'):attr('colspan', 2):done()
				:tag('th'):wikitext('Slot 3'):attr('rowspan', 2):done()
				:tag('th'):wikitext('Total cost'):attr('rowspan', 2):done()
			:tag('tr')
				:tag('th'):wikitext('Rune'):done()
				:tag('th'):wikitext('Cost'):done()
				:tag('th'):wikitext('Amount'):done()
				:tag('th'):wikitext('Rune'):done()
				:tag('th'):wikitext('Cost'):done()
			:tag('tr')
				:tag('td'):wikitext( plink(runeInfo[1].name) ):attr('rowspan', 3):done()
				:tag('td'):wikitext( coins(runeInfo[1].cost) ):attr('rowspan', 3):done()
				:tag('td'):wikitext(runeInfo[1].amt):attr('rowspan', 3):done()
				:tag('td'):wikitext( plink(runeInfo[2][1].name) ):done()
				:tag('td'):wikitext( coins(runeInfo[2][1].cost) ):done()
				:tag('td'):wikitext( slot3 ):attr('rowspan', 3):done()
				:tag('td'):wikitext( coins(runeInfo[2][1].cost + runeInfo[1].cost) ):done()
			:tag('tr')
				:tag('td'):wikitext( plink(runeInfo[2][2].name) ):done()
				:tag('td'):wikitext( coins(runeInfo[2][2].cost) ):done()
				:tag('td'):wikitext( coins(runeInfo[2][2].cost + runeInfo[1].cost) ):done()
			:tag('tr')
				:tag('td'):wikitext( plink(runeInfo[2][3].name) ):done()
				:tag('td'):wikitext( coins(runeInfo[2][3].cost) ):done()
				:tag('td'):wikitext( coins(runeInfo[2][3].cost + runeInfo[1].cost) ):done()
		:tag('tr')
			:tag('td'):attr({ colspan = 8, style = 'font-style:italic; text-align:center;' })
				:wikitext('Combinations in collaboration with Vis Wax FC [https://discord.gg/wv9Ecs4 Discord server]'):done()
		end
			
    local altsTable
    if mode ~= "bestOnly" and mode ~= "bare" then
	altsTable = mw.html.create("table")
		:addClass("wikitable")
		:tag("caption"):wikitext("Alternate Runes for " .. dateString .. " <sup>[[Rune Goldberg Machine/Rune scores|(See full list)]]</sup>"):done()
		:tr()
			:th{'Original rune', attr = {'colspan', 3}}
			:th{'Alternate runes', attr = {'colspan', 6}}
		:tr()
			:th{"Rune"}
			:th{"[[File:Vis wax.png|link=Vis wax]]"}
			:th{"Profit"}
			:th{"Rune"}
			:th{"[[File:Vis wax.png|link=Vis wax]]"}
			:th{"Profit"}
			:th{"Rune"}
			:th{"[[File:Vis wax.png|link=Vis wax]]"}
			:th{"Profit"}
		:tr()
			:th{"Slot 1", attr = {"colspan", 9}}
	-- slot 1
	altsTable = altsTable:tr()
		:td(plink(order[slot1best]))
		:td("30")
		:td(coins(getRuneProfit(slot1best, 30)))
		:IF(getRuneProfit(slot1best, 30) > slot1profits[1].profit)
			:addClass('table-bg-green')
		:END()
	-- alts
	for i = 1, 2 do
		altsTable
			:td(plink(slot1profits[i].rune))
			:td(slot1profits[i].numWax)
			:td(coins(slot1profits[i].profit))
			:IF(i==1 and slot1profits[1].profit > getRuneProfit(slot1best, 30))
				:addClass('table-bg-green')
			:END()
	end
	-- slot 2
	altsTable = altsTable:tr()
		:th{'Slot 2', attr = {'colspan', 9}}
	for j = 1, 3 do
		altsTable = altsTable:tr()
			:td(plink(order[slot2best[j]]))
			:td("30")
			:td(coins(getRuneProfit(slot2best[j], 30)))
			:IF(getRuneProfit(slot2best[j], 30) > slot2profits[j][1].profit)
				:addClass('table-bg-green')
			:END()
		-- alts
		for i = 1, 2 do
			altsTable
				:td(plink(slot2profits[j][i].rune))
				:td(slot2profits[j][i].numWax)
				:td(coins(slot2profits[j][i].profit))
				:IF(i==1 and slot2profits[j][1].profit > getRuneProfit(slot2best[j], 30))
					:addClass('table-bg-green')
				:END()
		end
	end
    end

    local outputTable = tostring(bestTable:allDone())
    
    if mode ~= "bestOnly" and mode ~= "bare" then
    	outputTable = outputTable .. tostring(altsTable:allDone())
    end

	return outputTable
	end

function p.upcoming(frame)
	local args = frame:getParent().args
	local future = args.future or 5
	
	local tbl = mw.html.create('table')
	tbl:addClass('wikitable')
		:tag('tr')
			:tag('th'):wikitext('Date'):attr('rowspan', 2):done()
			:tag('th'):wikitext('Slot 1'):attr('rowspan', 2):done()
			:tag('th'):wikitext('Slot 2'):attr('colspan', 3):done()
		:tag('tr')
			:tag('th'):wikitext('Opt 1'):done()
			:tag('th'):wikitext('Opt 2'):done()
			:tag('th'):wikitext('Opt 3'):done()
	
	local runedate = tonumber(frame.args[1]) or rsrand.runeDate_today()
	for i = 0, future do
		local slot1best, slot2best = computeForRunedate(runedate + i)
		local runeInfo = { 
			key2Info(slot1best),
			{ key2Info(slot2best[1]), key2Info(slot2best[2]), key2Info(slot2best[3])}
		}
		
		local dateString = lang:formatDate("j M y", "27 February 2002 + " .. (runedate + i) .. " days")
		tbl:tag('tr')
			:tag('td'):wikitext(dateString):done()
			:tag('td'):wikitext( plink(runeInfo[1].name) ):done()
			:tag('td'):wikitext( plink(runeInfo[2][1].name) ):done()
			:tag('td'):wikitext( plink(runeInfo[2][2].name) ):done()
			:tag('td'):wikitext( plink(runeInfo[2][3].name) ):done()
	end
	
	return tbl
		
end

function p.upcomingAltsFull(frame)
	local args = frame.args
	local future = tonumber(args[1]) or 1
	local runedate = rsrand.runeDate_today()
	return p.altsFull({['args'] = {runedate + future}})
end

return p