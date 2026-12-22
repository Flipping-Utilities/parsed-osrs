local p = {}
local data = mw.loadData('Module:MS Data')
local gemw = require('Module:ExchangeLite')
local coins = require('Module:Coins')

local lang = mw.getContentLanguage() -- Number format helper function.
function fnum(x)
	if type(x) == 'number' then return lang:formatNum(x) end
return x end

function plink(name, opts)
	local file = name.. '.png'
	local link = name
	local text = name
	if type(opts) == 'table' then
		if opts.txt then
			text = opts.txt
		end
		if opts.img then
			file = opts.img
		end
	end
	if text ~= '' then
		text = string.format(' [[%s|%s]]', link,text)
	end

	return string.format('[[File:%s|link=%s]]%s', file, link, text)
end
function plinkp(name, img)
	return plink(name, {img = img, txt = ''})
end

function clock(x)	-- Convert time into HH:MM string
	local x = tonumber(x) * 0.6
	if x <= 0 then
		return "00:00"
	else
		hours = string.format("%02.f", math.floor(x/3600))
		mins = string.format("%02.f", math.floor(x/60 - (hours*60)))
		secs = string.format("%02.f", math.floor(x - hours*3600 - mins *60));
		return hours..":"..mins..":"..secs
	end
end

function p.main(frame)
	local args = frame:getParent().args
	local mining_level = tonumber(args.mining_level) or 1		-- Mining level
	local str_level = tonumber(args.str_level) or 1				-- Strength level
	local smith_level = tonumber(args.smith_level) or 1 		-- Smithing level
	local fm_level = tonumber(args.fm_level) or 1				-- Firemaking level

	local mw_bbc = tonumber(args.mw_helm) + tonumber(args.mw_body) + tonumber(args.mw_legs) + tonumber(args.mw_gloves) + tonumber(args.mw_boots)	-- How many masterwork items are being made (base bar cost)
	local unlock = tonumber(args.unlock)						-- Masterwork unlock
	local tmw = tonumber(args.tmw)								-- Trimmed Masterwork Armour

	local buyores = args.buyores								-- Buying ores?
	local ores_list = {											-- Specific ores to purchase
		['Copper ore'] = tonumber(args.buyOcop) or 0,
		['Tin ore'] = tonumber(args.buyOtin) or 0,
		['Iron ore'] = tonumber(args.buyOiro) or 0,
		['Coal'] = tonumber(args.buyOcoa) or 0,
		['Mithril ore'] = tonumber(args.buyOmit) or 0,
		['Adamantite ore'] = tonumber(args.buyOada) or 0,
		['Luminite'] = tonumber(args.buyOlum) or 0,
		['Runite ore'] = tonumber(args.buyOrun) or 0,
		['Orichalcite ore'] = tonumber(args.buyOori) or 0,
		['Drakolith'] = tonumber(args.buyOdra) or 0,
		['Necrite ore'] = tonumber(args.buyOnec) or 0,
		['Phasmatite'] = tonumber(args.buyOpha) or 0,
		['Banite ore'] = tonumber(args.buyOban) or 0,
		['Light animica'] = tonumber(args.buyOlig) or 0,
		['Dark animica'] = tonumber(args.buyOdar) or 0,
	}
	if buyores == 'All' then
		for ore,_ in pairs(ores_list) do
			ores_list[ore] = 1
		end
	elseif buyores == 'No' then
		for ore,_ in pairs(ores_list) do
			ores_list[ore] = 0
		end
	end

	local buybars = args.buybars								-- Which bars are being bought vs made
	local bars_list = {											-- Specific bars to purchase
		['Bronze'] = tonumber(args.buybro) or 0,
		['Iron'] = tonumber(args.buyiro) or 0,
		['Steel'] = tonumber(args.buyste) or 0,
		['Mithril'] = tonumber(args.buymit) or 0,
		['Adamant'] = tonumber(args.buyada) or 0,
		['Rune'] = tonumber(args.buyrun) or 0,
		['Orikalkum'] = tonumber(args.buyori) or 0,
		['Necronium'] = tonumber(args.buynec) or 0,
		['Bane'] = tonumber(args.buyban) or 0,
		['Elder rune'] = tonumber(args.buyeld) or 0,
	}
	if buybars == 'All Base (includes Elder Rune)' or buybars == 'Glorious and other bars' then
		for metal,_ in pairs(bars_list) do
			bars_list[metal] = 1
		end
	elseif buybars == 'No' then
		for metal,_ in pairs(bars_list) do
			bars_list[metal] = 0
		end
	end

	local buyesstmp = args.buyess or 'Armour'
	local buyess = false										-- Whether to buy praesulic/malevolent essence or armour pieces to make it
	if buyesstmp == 'Essence' then
		buyess = true
	end

	local have_ores = {											-- Number of ores owned
		['Copper ore'] = tonumber(args.havOcop) or 0,
		['Tin ore'] = tonumber(args.havOtin) or 0,
		['Iron ore'] = tonumber(args.havOiro) or 0,
		['Coal'] = tonumber(args.havOcoa) or 0,
		['Mithril ore'] = tonumber(args.havOmit) or 0,
		['Adamantite ore'] = tonumber(args.havOada) or 0,
		['Luminite'] = tonumber(args.havOlum) or 0,
		['Runite ore'] = tonumber(args.havOrun) or 0,
		['Orichalcite ore'] = tonumber(args.havOori) or 0,
		['Drakolith'] = tonumber(args.havOdra) or 0,
		['Necrite ore'] = tonumber(args.havOnec) or 0,
		['Phasmatite'] = tonumber(args.havOpha) or 0,
		['Banite ore'] = tonumber(args.havOban) or 0,
		['Light animica'] = tonumber(args.havOlig) or 0,
		['Dark animica'] = tonumber(args.havOdar) or 0,
	}
	if tonumber(args.haveores) and tonumber(args.haveores) == 0 then
		for ore,_ in pairs(have_ores) do
			have_ores[ore] = 0
		end
	end

	local have_bars = {											-- Number of bars owned
		['Bronze'] = tonumber(args.havbro) or 0,
		['Iron'] = tonumber(args.haviro) or 0,
		['Steel'] = tonumber(args.havste) or 0,
		['Mithril'] = tonumber(args.havmit) or 0,
		['Adamant'] = tonumber(args.havada) or 0,
		['Rune'] = tonumber(args.havrun) or 0,
		['Orikalkum'] = tonumber(args.havori) or 0,
		['Necronium'] = tonumber(args.havnec) or 0,
		['Bane'] = tonumber(args.havban) or 0,
		['Elder rune'] = tonumber(args.haveld) or 0,
		['Concentrated alloy bar'] = tonumber(args.havcon) or 0,
		['Enriched alloy bar'] = tonumber(args.havenr) or 0,
		['Immaculate alloy bar'] = tonumber(args.havimm) or 0,
		['Glorious bar'] = tonumber(args.havglo) or 0,
	}
	if tonumber(args.havebars) and tonumber(args.havebars) == 0 then
		for bar,_ in pairs(have_bars) do
			have_bars[bar] = 0
		end
	end

	local have_other = {
		['Leather'] = tonumber(args.havlea) or 0,
		['Praesulic essence (melee)'] = tonumber(args.havpra) or 0,
		['Malevolent essence'] = tonumber(args.havmal) or 0,
	}
	if tonumber(args.havemats) and tonumber(args.havemats) == 0 then
		for other,_ in pairs(have_other) do
			have_other[other] = 0
		end
	end

	local method_m = data.method_m[args.method_m] or 'Active'	-- Method chosen (mining)
	local pick = data.picks[args.pickaxe]						-- Pickaxe
	local method_s = data.method_s[args.method_s]				-- Smithing method selected
	local method_refill = method_s.refill 						-- table from mw.loadData is read-only but we need to change it if shi is active
	local ignoredoublesmelt = tonumber(args.ignoredoublesmelt) or 0	-- Ignore double smelting chance

	local tinkertmp = args.tinker or 'None'
	local tinker = data.tinker[tinkertmp]						-- Tinker perk
	local rapidtmp = args.rapid or 'None'
	local rapid = data.rapid[rapidtmp]							-- Rapid perk
	local honedtmp = args.honed or 'None'
	local honed = data.honed[honedtmp]							-- Honed perk

	local hammer = tonumber(args.hammer) or 0					-- Crystal hammer
	local ramtmp = args.ramhammer or 'None'
	local ramhammer = data.ramhammer[ramtmp]					-- Dwarven Ramhammer
	local outfittmp = args.outfit or 'None'
	local outfit = data.outfit_m[outfittmp]						-- Outfit selected
	local addon = tonumber(args.addon) or 0						-- Modified Blacksmith's Helmet
	local varrocktmp = args.varrock or 'None'
	local varrock = data.varrock[varrocktmp]					-- Varrock armour
	local newvartmp = args.newvar or 'None'
	local newvar = data.newvar[newvartmp]						-- New varrock tasks
	local ringtmp = args.ring or 'None'
	local ring = data.rings[ringtmp]							-- Ring
	local ironring = tonumber(args.ironring) or 1				-- Ring of Forging
	local capem = tonumber(args.capem) or 0						-- Mining skillcape
	local capes = tonumber(args.capes) or 0						-- Mining skillcape
	local shf = tonumber(args.shf) or 0							-- Superheat Form
	local shi = tonumber(args.shi) or 0							-- Superheat item

	local familtmp = args.familiar or 'None'
	local familiar = data.familiar_m[familtmp]					-- Familiar
	local pockettmp = args.pocket or 'None'
	local pocket = data.pocket[pockettmp]					-- Pocket
	local trah = tonumber(args.trah) or 0						-- Trahaearn Hour
	local blast = tonumber(args.blast) or 0						-- Blast furnace
	local spirits = tonumber(args.spirits) or 0					-- Stone spirits
	local skillctmp = args.skillchompa or 'None'
	local skillchompa = data.skillchompa[skillctmp]				-- Skillchompas
	local injector = tonumber(args.injector) or 0				-- Luminite Injector
	local juju = tonumber(args.juju) or 0						-- Perfect juju smithing potion
	local pottmp = args.potion or 'None'
	local potion = data.potion[pottmp]							-- Strength bonus potions

	local smith_boost = tonumber(customsmith) or 0				-- Custom smithing level boost
	local fm_boost = tonumber(customfire) or 0					-- Custom firemaking level boost
	local mine_boost = tonumber(custommine) or 0				-- Custom mining level boost
	local str_boost = tonumber(customstr) or 0					-- Custom strength level boost

	-- Adjust levels
	mining_level = mining_level + mine_boost
	str_level = str_level + str_boost
	smith_level = smith_level + smith_boost
	fm_level = fm_level + fm_boost

	if smith_level < 99 then
		local msg = mw.html.create('div')
		msg:tag('p')
			:css({['text-align'] = "center", ['font-size'] = "1.1em", ['font-weight'] = "bold", ['color'] = "#d33"})
			:wikitext('Smithing masterwork equipment requires [[Smithing|smithing level]] 99')
			:done()
		return tostring(msg)
	end

	-- Variables for totals
	local total_mining = 0
	local total_smelting = 0
	local total_cost = 0
	local total_unlock = 0
	local unlock_bars = data.mw_unlock
	local tmw_bars = 1
	if unlock == 0 then unlock_bars = 0 end
	if tmw == 0 then tmw_bars = 0 end
	
	-- Critical hit bonus for Mining
	local crit_bonus = 0
	for i = 1,20,1 do
		if mining_level >= data.crit_bonus_level[i] 
		then crit_bonus = data.crit_bonus[i]
		else break end
	end
	crit_bonus = crit_bonus + skillchompa.bonus	-- Skillchompas critical hit bonus

	-- Mining boosts
	if mining_level < 99 then capem = 0 end			-- Turn off skillcape if selected without 99 mining
	if capem > 0 then
		mining_level = mining_level + 1
	end
	local damage_bonus = familiar + ring.damage		-- Damage bonus
	-- Strength level boosts
	str_level = str_level * potion.per + potion.flat

	-- Smithing boosts
	if capes > 0 then
		smith_level = smith_level + 1
	end

	-- Heat values
	local max_heat = 300 + (smith_level * 3) + (fm_level * 3)	-- Maximum heat pool (using the old formula temporarily)
	local heat_range = data.high_heat
	if shf == 1 then heat_range = data.low_heat end				-- If superheat form is active, high heat players can drop to 33% heat without penalty
	local high_heat = math.floor(max_heat * heat_range)
	local heat_loss = data.heat_loss * rapid.heat -- Heat lost per strike
	-- TODO: Move this to the individual bars?
	local heat_diff = max_heat - high_heat -- How much heat will give the high heat bonus
	
	-- Table headers for Mining
	local mt = mw.html.create('table')
	mt:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Mining')	:attr('colspan', 8)	:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Rock')						:done()
		:tag('th')	:wikitext('Ore Needed')					:done()
		:tag('th')	:wikitext('Net Hardness')				:done()
		:tag('th')	:wikitext('Crit Chance')				:done()
		:tag('th')	:wikitext('Double Ore Chance')			:done()
		:tag('th')	:wikitext('Ore Per Hour')				:done()
		:tag('th')	:wikitext('Time Spent')					:done()
	:done()

	-- Table headers for Smelting
	local st = mw.html.create('table')
	st:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Smelting')	:attr('colspan', 3)	:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Metal')							:done()
		:tag('th')	:wikitext('Bars Needed')					:done()
		:tag('th')	:wikitext('Time Spent')						:done()
	:done()

	-- Table headers for Smithing (unlocking masterwork)
	local ut = mw.html.create('table')
	ut:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Unlocking Masterwork')	:attr('colspan', 2)	:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Item')										:done()
		:tag('th')	:wikitext('Time Spent')									:done()
	:done()

	-- TODO Show from new selector version!!
	local unlock_loop = {
		{name = plink('Elder rune full helm + 5'),			bbc = 2,	show = tonumber(args.mw_helm),		mw = plinkp('Masterwork melee helm'),			tmw = plinkp('Trimmed masterwork melee helm')},
		{name = plink('Elder rune platebody + 5'),			bbc = 5,	show = tonumber(args.mw_body),		mw = plinkp('Masterwork melee platebody'),	tmw = plinkp('Trimmed masterwork melee platebody')},
		{name = plink('Elder rune platelegs + 5'),			bbc = 3,	show = tonumber(args.mw_legs),		mw = plinkp('Masterwork melee platelegs'),	tmw = plinkp('Trimmed masterwork melee platelegs')},
		{name = plink('Elder rune gauntlets + 5'),			bbc = 1,	show = tonumber(args.mw_gloves),	mw = plinkp('Masterwork melee gloves'),		tmw = plinkp('Trimmed masterwork melee gloves')},
		{name = plink('Elder rune armoured boots + 5'),		bbc = 1,	show = tonumber(args.mw_boots),		mw = plinkp('Masterwork melee boots'),		tmw = plinkp('Trimmed masterwork melee boots')},
	}
	local mw_img = ""
	local tmw_img = ""

	-- Table headers for Grand Total
	local tt = mw.html.create('table')
	tt:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Total Time')	:attr('colspan', 2)	:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Action')		:done()
		:tag('th')	:wikitext('Time Spent')	:done()
	:done()

	-- Table headers for Total Cost
	local tc = mw.html.create('table')
	tc:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Total Cost')	:attr('colspan', 3)	:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Item')		:done()
		:tag('th')	:wikitext('Quantity')	:done()
		:tag('th')	:wikitext('Cost')		:done()
	:done()

	-- Calculate needed materials
	local glorious_bars = mw_bbc - have_bars['Glorious bar']
	if glorious_bars < 0 then glorious_bars = 0 end
	local immaculate_bars = 0
	if glorious_bars and buybars == 'Glorious bars' or glorious_bars and buybars == 'Glorious and other bars' then
		local name = 'Glorious bar'
		local price = gemw.price(name) * glorious_bars
		tc:tag('tr')
			:tag('td')	:wikitext(plink(name))											:done()
			:tag('td')	:wikitext(fnum(glorious_bars))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(coins._amount(price))									:done()
		:done()
		total_cost = total_cost + price
	elseif glorious_bars then
		immaculate_bars = glorious_bars - have_bars['Immaculate alloy bar']
		if immaculate_bars < 0 then immaculate_bars = 0 end
	end
	local enriched_bars = 0
	if immaculate_bars and buybars == 'Immaculate alloy bars' then
		local name = 'Immaculate alloy bar'
		local price = gemw.price(name) * immaculate_bars
		tc:tag('tr')
			:tag('td')	:wikitext(plink(name))												:done()
			:tag('td')	:wikitext(fnum(immaculate_bars))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(coins._amount(price))										:done()
		:done()
		total_cost = total_cost + price
	elseif immaculate_bars then
		enriched_bars = immaculate_bars * data.mw_bar_imm_ing - have_bars['Enriched alloy bar']
		if enriched_bars < 0 then enriched_bars = 0 end
	end
	local concentrated_bars = 0
	if enriched_bars and buybars == 'Enriched alloy bars' then
		local name = 'Enriched alloy bar'
		local price = gemw.price(name) * enriched_bars
		tc:tag('tr')
			:tag('td')	:wikitext(plink(name))											:done()
			:tag('td')	:wikitext(fnum(enriched_bars))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(coins._amount(price))									:done()
		:done()
		total_cost = total_cost + price
	elseif enriched_bars then
		concentrated_bars = enriched_bars * data.mw_bar_enr_ing - have_bars['Concentrated alloy bar']
		if concentrated_bars < 0 then concentrated_bars = 0 end
	end
	-- Concentrated bars that need to be made
	local make_concentrated_bars = 0
	if concentrated_bars and buybars == 'Concentrated alloy bars' then
		local name = 'Concentrated alloy bar'
		local price = gemw.price(name) * concentrated_bars
		tc:tag('tr')
			:tag('td')	:wikitext(plink(name))												:done()
			:tag('td')	:wikitext(fnum(concentrated_bars))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(coins._amount(price))										:done()
		:done()
		total_cost = total_cost + price
	elseif concentrated_bars then
		make_concentrated_bars = concentrated_bars
	end

	--  Other bars to be made
	local base_bars = { 'Elder rune', 'Bronze', 'Iron', 'Steel', 'Mithril', 'Adamant', 'Rune', 'Orikalkum', 'Necronium', 'Bane' } -- Elder rune must be first
	local buy_bars = {}
	local make_bars = {}
	for _,metal in ipairs(base_bars) do
		local num = 0
		if metal == 'Elder rune' and tmw then
			-- Extra for trimmed masterwork and unlocking (unlocking each piece)
			num = make_concentrated_bars - have_bars[metal]
			if unlock == 1 then num = num + (unlock_bars * mw_bbc) end
			if tmw == 1 then num = num + (tmw_bars * mw_bbc) end
		elseif metal == 'Steel' then
			-- Extra for masterwork rivets
			num = make_concentrated_bars + mw_bbc - have_bars[metal]
		elseif metal == 'Rune' then
			-- Include bars for Elder rune
			if make_bars['Elder rune'] then
				local elder = make_bars['Elder rune']
				if ignoredoublesmelt == 0 then
					local double_chance = 0
					-- Double chance for elder rune happens at lvl 92
					if smith_level >= 92 then double_chance = data.double_bars + addon end
					if varrock.no == 4 then
						double_chance = double_chance + (data.varrock['Varrock armour 4']['effect'] * newvar[2])
					end
					local effective_chance = 1 + double_chance + (2*(double_chance)^2) + (4*(double_chance)^3) + (8*(double_chance)^4) + (16*(double_chance)^5) -- Chance for elder bars
					elder = math.ceil(elder / effective_chance)
				end 
				num = make_concentrated_bars + elder - have_bars[metal]
			else
				num = make_concentrated_bars - have_bars[metal]
			end
		else
			num = make_concentrated_bars - have_bars[metal]
		end
		if num > 0 then
			if bars_list[metal] == 1 then
				buy_bars[metal] = num
			else
				make_bars[metal] = num
			end
		end
	end

	-- Actual bars from ore
	local bars_ore = {}

	-- Smelting bars, unlocking masterwork
	for index,i in ipairs(data.metals) do
		if not i.smelting_only and make_bars[i.metal] then
			-- Extra smelting chance (free bars smelted)
			local double_chance = data.double_bars + addon
			local effective_chance = 0
			local bars_needed = 0
			-- Varrock armour
			if varrock.no > 0 then
				if i.varrock[varrock.no] == 1 then
					double_chance = double_chance + (data.varrock[i.varrock_no]['effect'] * newvar[2])
				end
			end
			effective_chance = 1 + double_chance + (2*(double_chance)^2) + (4*(double_chance)^3) + (8*(double_chance)^4) + (16*(double_chance)^5)
			if ignoredoublesmelt == 1 then 
				bars_needed = make_bars[i.metal]
			else
				bars_needed = math.ceil(make_bars[i.metal] / effective_chance)
			end

			-- Unlocking masterwork (creating +5s)
			if i.metal == 'Elder rune' then	
				for l,x in ipairs(unlock_loop) do
					if x.show > 0 then
						local item_total = 0
						-- Double progress chance
						local double_progress = tinker + hammer + juju
						-- Varrock armour
						if varrock.no == 4 then double_progress = double_progress + (data.varrock[i.varrock_no]['effect'] * newvar[3]) end	-- Only varrock armour 4 applies to Elder rune
						-- Progress per strike (PPS)
						local pps_base = data.base_progress + injector + 1
						if args.method == '2-Ticking' then pps_base = pps_base + (data.smithing_cape / 2) end
						local pps = 0
						if shf == 1 then pps = pps_base * method_s.superheat else pps = pps_base * method_s.progress end
						pps = (pps + (pps * double_progress)) * rapid.progress
						-- Reheat rate (the amount of ticks it take to reheat an item from 0 to full)
						if shi == 1 then method_refill = 0 end	-- Turn off reheating if using Superheat item
						local reheat_rate = data.reheats[2]
						-- Ticks wasted creating each item
						local tw = 0
						if method_refill == 0 then tw = data.tickwaste_afk
						else tw = data.tickwaste_max end
						
						-- Reheats past the initial creation (this section only applies to high heat smithing without superheat item)
						local reheat_strikes = (math.ceil(heat_diff / heat_loss)) * data.strike -- Number of ticks spent on strikes per reheat
						local reheat_progress = reheat_strikes * pps							-- Amount of progress made per reheat
						local reheat_rate_repeat = math.ceil(reheat_rate * heat_range)			-- Reheats past the initial creation aren't done from 0 so will use a % of reheat_rate
						if reheat_rate_repeat < 1 then reheat_rate_repeat = 1 end				-- Minimum 1 tick to reheat
						local tw_reheat = (data.tw_turn * 2) + data.tw_delay + reheat_rate_repeat -- Total ticks wasted per reheat (excluding the initial creation)
						if method_refill == 0 then tw_reheat = 0 end
						
						-- Base calculations
						local progress_base = i.progress * x.bbc
						local reheats_base = math.ceil((progress_base - reheat_progress) / reheat_progress) * tw_reheat	-- Ticks wasted on further reheats past the initial creation phase
						if reheats_base < 0 then reheats_base = 0 end													-- Can't have negative number of ticks wasted due to reheats
						local ticks_item_base = (math.ceil(progress_base / pps) * data.strike) + reheats_base + tw		-- Ticks per item = strikes per item + reheat ticks wasted + tickwaste for initial item
						
						-- +X Calculations
						local progress = {}
						local reheats = {}
						local ticks_item = {}
						for z = 1,5,1 do
							progress[z] = progress_base * data.progress_mult[z]
							reheats[z] = math.ceil((progress[z] - reheat_progress) / reheat_progress) * tw_reheat
							if reheats[z] < 0 then reheats[z] = 0 end
							ticks_item[z] = (math.ceil(progress[z] / pps) * data.strike) + reheats[z] + tw
						end
						-- Totals and table
						mw_img = mw_img..x.mw
						tmw_img = tmw_img..x.tmw
						item_total = ticks_item_base + ticks_item[1] + ticks_item[2] + ticks_item[3] + ticks_item[4] + ticks_item[5]
						total_unlock = total_unlock + item_total
						ut:tag('tr')
							:tag('td')	:wikitext(x.name)												:done()
							:tag('td')	:wikitext(clock(item_total))	:css('text-align', 'center')	:done()
						:done()
					end
				end
			end

			-- Smelt Rate
			local smelt_rate = data.smelt_rate[2] - shf
			local smelt_ticks = bars_needed * smelt_rate

			if bars_needed > 0 then
				total_smelting = total_smelting + smelt_ticks
				bars_ore[i.metal .. ' bar'] = bars_needed
				st:tag('tr')
					:tag('td')	:wikitext(i.img..' '..i.name)										:done()
					:tag('td')	:wikitext(fnum(bars_needed))		:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(clock(smelt_ticks))		:css('text-align', 'center')	:done()
				:done()
			end
		end

		-- Prices for buying bars
		if not i.smelting_only and buy_bars[i.metal] then
			local price = gemw.price(i.metal..' bar') * buy_bars[i.metal]
			tc:tag('tr')
				:tag('td')	:wikitext(i.img..' '..i.name)											:done()
				:tag('td')	:wikitext(fnum( buy_bars[i.metal] ))	:css('text-align', 'center')	:done()
				:tag('td')	:wikitext(coins._amount(price))											:done()
			:done()
			total_cost = total_cost + price
		end
	end

	st:tag('tr')
		:tag('th')	:wikitext('Total Time Spent')			:attr('colspan', 2)	:done()
		:tag('th')	:wikitext(clock(total_smelting))							:done()
	:done()

	-- Rocks purchased due to mining level
	local lowmining = false
	local buy_ores = ''

	-- Mining rocks
	for index,i in ipairs(data.rocks) do
		-- If using blast furnace, some ores do not need to be mined
		local notblast = true
		if i.blast_furnace == 1 and blast == 1 then
			notblast = false
		end

		if i.mw_req == 1 and notblast then
			-- Ore needed
			local ore_needed = 0
			for bar,amt in pairs(i.bars) do
				if bars_ore[bar] then
					ore_needed = ore_needed + bars_ore[bar] * amt
				end
			end
			ore_needed = ore_needed - have_ores[i.name_GrandExchange[1]]

			if ore_needed > 0 and ores_list[i.name_GrandExchange[1]] == 0 and mining_level >= i.level then
				-- Net Hardness
				local net_hardness = pick.pen - i.hardness
				if net_hardness > 0 then net_hardness = 0 end
			
				-- Critical hit chance
				local crit_chance = 0
				if		i.len_crit_chance_level == 2 then
					if		mining_level >= i.crit_chance_level[2] then crit_chance = data.crit_chances[2]
					elseif	mining_level >= i.crit_chance_level[1] then crit_chance = data.crit_chances[1]
					else												crit_chance = data.crit_chance_base end 
				elseif	i.len_crit_chance_level == 1 then
					if		mining_level >= i.crit_chance_level[1] then crit_chance = data.crit_chances[1]
					else												crit_chance = data.crit_chance_base end
				else													crit_chance = data.crit_chance_base end
				crit_chance = crit_chance + pocket.crit + outfit.crit
			
				-- Base damage calculations
				local net_crit_bonus = crit_bonus + net_hardness
				if net_crit_bonus < 1 then net_crit_bonus = 1 end
				local net_crit = net_crit_bonus * crit_chance
				local damage = mining_level + math.floor(str_level/10) + net_hardness + net_crit + damage_bonus + pick.avg + ramhammer.damage
				if damage < 1 then damage = 1 end	-- If negative damage due to hardness then swings deal 1 damage.

				-- Base ore calculations
				local swings_ore = i.diff / damage							-- Average swings per ore
				if swings_ore < 1 then swings_ore = 1 end					-- Apply damage hard cap
				local ore_swing = 1 / swings_ore							-- Average ore per swing
				local base_ore = ore_swing * data.swing_hr * method_m.xp	-- Average ore per hour
				-- Double ore chance
				local double_ore_chance = 0
				if		i.len_double_ore == 2 then
					if		mining_level >= i.double_ore_chance[2] then double_ore_chance = data.double_ore_chances[2]
					elseif	mining_level >= i.double_ore_chance[1] then double_ore_chance = data.double_ore_chances[1]
					else												double_ore_chance = data.double_ore_chance_base end
				elseif	i.len_double_ore == 1 then
					if		mining_level >= i.double_ore_chance[1] then double_ore_chance = data.double_ore_chances[1]
					else												double_ore_chance = data.double_ore_chance_base end
				else													double_ore_chance = data.double_ore_chance_base
				end
				double_ore_chance = double_ore_chance + honed + capem			-- Apply honed perk and mining skillcape if applicable
				-- Double ore chance (Varrock armour)
				if varrock.no > 0 then											-- Skips if no varrock armour is selected	
					if i.core == 1 then											-- Skips if the rock is not a core rock
						if i.varrock[varrock.no] == 1 then						-- Checks if the armour selected applies to the rock
							double_ore_chance = double_ore_chance + (data.varrock[i.varrock_no]['effect'] * newvar[1])
						end
					end
				end
				-- Double ore chance (Trah hour)
				if trah == 1 then
					if i.trah == 1 then double_ore_chance = double_ore_chance + data.trah_bonus end
				end
			   local ore_boosts = i.ore + double_ore_chance	-- Ore multiplier
			   if spirits == 1 and i.spirits ~= nil then ore_boosts = ore_boosts + i.spirits end		-- Stone spirits (checks if the rock can use a spirit)
			   local total_ore = base_ore * ore_boosts
		 
				-- Rockertunities
				-- Rockertunity multiplier
				local rck_mult = 0
				 if i.len_rockertunity_level == 2 then
					if mining_level >= i.rockertunity_level[2] then rck_mult = data.rockertunity_mult[2]
					elseif mining_level >= i.rockertunity_level[1] then rck_mult = data.rockertunity_mult[1]
					else rck_mult = data.rockertunity_mult_base end
				elseif i.len_rockertunity_level == 1 then
					if mining_level >= i.rockertunity_level[1] then rck_mult = data.rockertunity_mult[1]
					else rck_mult = data.rockertunity_mult_base end
				else rck_mult = data.rockertunity_mult_base end
				rck_mult = rck_mult + outfit.rck + pocket.rck								-- Add the magic golem and pocket rockertunity multiplier
				-- Rockertunity Ore
				local rck_ore_loss = (rck_mult * ore_swing) - (data.rck_loss * ore_swing)
				if rck_ore_loss > 1 then rck_ore_loss = 1 end
				local rck_ore = data.rck_hr * rck_ore_loss
				if method_m.rck == 1 then total_ore = total_ore + rck_ore end
			  
				-- Ore time calculations
				local ore_tick = 6000 / total_ore
				local mining_ticks = math.ceil(ore_needed * ore_tick)
			
				total_mining = total_mining + mining_ticks
				mt:tag('tr')
					:tag('td')	:wikitext(i.img..' '..i.name)														:done()
					:tag('td')	:wikitext(fnum(ore_needed))							:css('text-align', 'center')	:done()
					:tag('td')  :wikitext(net_hardness)             				:css('text-align', 'center')    :done()
					:tag('td')  :wikitext((crit_chance*100)..'%')   				:css('text-align', 'center')    :done()
					:tag('td')  :wikitext((double_ore_chance*100)..'%') 			:css('text-align', 'center')    :done()
					:tag('td')  :wikitext(fnum(math.floor(10 * total_ore)/10))      :css('text-align', 'center')    :done()
					:tag('td')  :wikitext(clock(mining_ticks))    					:css('text-align', 'center')    :done()
				:done()

			elseif ore_needed > 0 then
				-- Add ores to cost
				local ore = i.name_GrandExchange[1]
				local cost = gemw.price(ore) * ore_needed
				tc:tag('tr')
					:tag('td')	:wikitext(plink(ore))										:done()
					:tag('td')	:wikitext(fnum(ore_needed))	:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(coins._amount(cost))								:done()
				:done()
				
				total_cost = total_cost + cost

				if ores_list[i.name_GrandExchange[1]] == 0 then
					lowmining = true
					buy_ores = buy_ores..' '..i.name..','
				end
			end
		end
	end
	
	-- Total mining 
	mt:tag('tr')
		:tag('th')	:wikitext('Total Time Spent')			:attr('colspan', 6) :done()
		:tag('th')	:wikitext(clock(total_mining))								:done()
	:done()
	
	-- Total unlock
	ut:tag('tr')
		:tag('th')	:wikitext('Total Time Spent')	:done()
		:tag('th')	:wikitext(clock(total_unlock))	:done()
	:done()
	
	-- Untempered and Rivets
	-- Double progress chance
	local double_progress = tinker + hammer + juju
	-- Progress per strike (PPS)
	local pps_base = data.base_progress + injector
	if args.method == '2-Ticking' then pps_base = pps_base + (data.smithing_cape / 2) end
	local pps = 0
	if shf == 1 then pps = pps_base * method_s.superheat else pps = pps_base * method_s.progress end
	pps = (pps + (pps * double_progress)) * rapid.progress
	-- Reheat rate (the amount of ticks it takes to reheat an item from 0 to full)
	if shi == 1 then method_refill = 0 end -- Turn off reheating if using Superheat item
	local reheat_rate = data.reheat_base
	-- Ticks wasted creating each item
	local tw = 0
	if method_refill == 0 then tw = data.tickwaste_afk
	else tw = data.tickwaste + reheat_rate end
	-- Reheats past the initial creation (this section only applies to high heat smithing without superheat ietm)
	local reheat_strikes = (math.ceil(heat_diff / heat_loss)) * data.strike -- Number of ticks spent on strikes per reheat
	local reheat_progress = reheat_strikes * pps							-- Amount of progress made per reheat
	local reheat_rate_repeat = math.ceil(reheat_rate * heat_range)			-- Reheats past the initial creation aren't done from 0 so will use a % of reheat_rate
	if reheat_rate_repeat < 1 then reheat_rate_repeat = 1 end				-- Minimum 1 tick to reheat
	local tw_reheat = (data.tw_turn * 2) + data.tw_delay + reheat_rate_repeat -- Total ticks wasted per reheat (excluding the initial creation)
	if method_refill == 0 then tw_reheat = 0 end
	
	local progress = {data.mw_rivets, data.mw_mw_plate, data.mw_curved_plate, data.mw_untempered, data.tmw_inlay, data.tmw_complete}
	local untempered = 0
	local rivets = 0
	local inlays = 0
	local complete = 0
	for i = 1,6,1 do
		local progress_base = progress[i]
		local reheats_base = math.ceil((progress_base - reheat_progress) / reheat_progress) * tw_reheat	-- Ticks wasted on further reheats past the initial creation phase
		if reheats_base < 0 then reheats_base = 0 end													-- Can't have negative number of ticks wasted due to reheats
		local ticks_item_base = (math.ceil(progress_base / pps) * data.strike) + reheats_base + tw		-- Ticks per item = strikes per item + reheat ticks wasted + tickwaste for initial item
		local ticks_item_bbc = ticks_item_base * mw_bbc
		if i == 1 then rivets = ticks_item_bbc
		elseif i == 5 then inlays = ticks_item_bbc
		elseif i == 6 then complete = ticks_item_bbc
		else untempered = untempered + ticks_item_bbc end
	end

	-- Table for Masterwork
	local mwt = mw.html.create('table')
	mwt:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Masterwork')							:attr('colspan', 2)		:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Action')		:done()
		:tag('th')	:wikitext('Time Spent')	:done()
	:done()

	local total = 0		-- Total time to make bars
	if glorious_bars and buybars ~= 'Glorious bars' then
		local glorious = data.mw_bar_glorious * glorious_bars
		total = total + glorious
		if immaculate_bars and buybars ~= 'Immaculate alloy bars' then
			local immaculate = data.mw_bar_imm_total * immaculate_bars
			total = total + immaculate

			if enriched_bars and buybars ~= 'Enriched alloy bars' then
				local enriched = data.mw_bar_enr * enriched_bars
				total = total + enriched

				if make_concentrated_bars then
					local concentrated = data.mw_bar_conc * make_concentrated_bars
					total = total + concentrated

					mwt:tag('tr')
						:tag('td')	:wikitext(plink('Concentrated alloy bar')..'s')							:done()
						:tag('td')	:wikitext(clock(concentrated))		:css('text-align', 'center')    	:done()
					:done()
				end

				mwt:tag('tr')
					:tag('td')	:wikitext(plink('Enriched alloy bar')..'s')							:done()
					:tag('td')	:wikitext(clock(enriched))		:css('text-align', 'center')    	:done()
				:done()
			end

			mwt:tag('tr')
				:tag('td')	:wikitext(plink('Immaculate alloy bar')..'s')							:done()
				:tag('td')	:wikitext(clock(immaculate))		:css('text-align', 'center')    	:done()
			:done()
		end

		mwt:tag('tr')
			:tag('td')	:wikitext(plink('Glorious bar')..'s')									:done()
			:tag('td')	:wikitext(clock(glorious))			:css('text-align', 'center')    	:done()
		:done()
	end
	
	local lined = (data.mw_armour_piece + data.mw_lined) * mw_bbc
	local completed = data.mw_unf_total * mw_bbc
	local total_mw = total + rivets + untempered + lined + completed

	mwt:tag('tr')
		:tag('td')	:wikitext(plink('Masterwork rivets'))									:done()
		:tag('td')	:wikitext(clock(rivets))			:css('text-align', 'center')		:done()
	:tag('tr')
		:tag('td')	:wikitext(plink('Untempered masterwork melee armour piece')..'s')				:done()
		:tag('td')	:wikitext(clock(untempered))			:css('text-align', 'center')    :done()
	:tag('tr')
		:tag('td')	:wikitext(plink('Lined masterwork melee armour piece')..'s')					:done()
		:tag('td')	:wikitext(clock(lined))				:css('text-align', 'center')		:done()	
	:tag('tr')
		:tag('td')	:wikitext(mw_img..' [[Masterwork equipment|Completed Armour]]')			:done()
		:tag('td')	:wikitext(clock(completed))			:css('text-align', 'center')		:done()	
	:tag('tr')
		:tag('th')	:wikitext('Total Time Spent')	:done()
		:tag('th')	:wikitext(clock(total_mw))		:done()
	:done()

	-- Add leather to costs
	local leather_amount = mw_bbc - have_other['Leather']
	if leather_amount > 0 then
		local leather_cost = gemw.price('Leather') * leather_amount
		total_cost = total_cost + leather_cost
		tc:tag('tr')
			:tag('td')	:wikitext('[[File:Leather.png|link=]] [[Soft leather]]')	:done()
			:tag('td')	:wikitext(leather_amount)	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(coins._amount(leather_cost))						:done()
		:done()
	end
	
	-- Table for trimmed masterwork
	local malevolent = mw_bbc - have_other['Malevolent essence']
	if malevolent < 0 then malevolent = 0 end
	local malev_time = data.tmw_essence * malevolent
	local malev_price = math.ceil(data.malevolent_min * malevolent)
	local praesulic = mw_bbc - have_other['Praesulic essence (melee)']
	if praesulic < 0 then praesulic = 0 end
	local prae_time = data.tmw_essence * praesulic
	local prae_price = math.ceil(data.torva_min * praesulic)

	if buyess then
		malev_time = 0
		malev_price = gemw.price('Malevolent essence')
		prae_time = 0
		prae_price = gemw.price('Praesulic essence (melee)')
	end

	local total_tmw = inlays + malev_time + prae_time + completed
	local tmwt = mw.html.create('table')
	tmwt:addClass('wikitable')
	:cssText('margin: 1em;')
	:tag('tr')
		:tag('th')	:wikitext('Trimmed Masterwork')		:attr('colspan', 2)		:done()
	:tag('tr')
		:tag('th')	:wikitext('Action')		:done()
		:tag('th')	:wikitext('Time Spent')	:done()
	if prae_time > 0 then
		tmwt:tag('tr')
			:tag('td')	:wikitext(plink('Praesulic essence (melee)'))					:done()
			:tag('td')	:wikitext(clock(prae_time))		:css('text-align', 'center')    :done()
	end
	if malev_time > 0 then
		tmwt:tag('tr')
			:tag('td')	:wikitext(plink('Malevolent essence'))							:done()
			:tag('td')	:wikitext(clock(malev_time))	:css('text-align', 'center')    :done()
	end
	tmwt:tag('tr')
		:tag('td')	:wikitext(plink('Masterwork melee armour trim')..'s')						:done()
		:tag('td')	:wikitext(clock(inlays))		:css('text-align', 'center')    :done()	
	:tag('tr')
		:tag('td')	:wikitext(tmw_img..' [[Trimmed masterwork equipment|Completed Armour]]')									:done()
		:tag('td')	:wikitext(clock(complete))		:css('text-align', 'center')    :done()	
	:tag('tr')
		:tag('th')	:wikitext('Total Time Spent')	:done()
		:tag('th')	:wikitext(clock(total_tmw))		:done()
	:done()

	-- Add prices for essence
	if tmw == 1 then
		if praesulic > 0 then
			total_cost = total_cost + prae_price
			tc:tag('tr')
				:tag('td')	:wikitext(plink('Praesulic essence (melee)'))			:done()
				:tag('td')	:wikitext(praesulic)	:css('text-align', 'center')	:done()
				:tag('td')	:wikitext(coins._amount(prae_price))					:done()
			:done()
		end
		if malevolent > 0 then
			total_cost = total_cost + malev_price
			tc:tag('tr')
				:tag('td')	:wikitext(plink('Malevolent essence'))					:done()
				:tag('td')	:wikitext(malevolent)	:css('text-align', 'center')	:done()
				:tag('td')	:wikitext(coins._amount(malev_price))					:done()
			:done()
		end
	end
	
	-- Total for cost
	tc:tag('tr')
		:tag('th')	:wikitext('Total Spent')	:attr('colspan', 2)	:done()
		:tag('th')	:wikitext(coins._amount(total_cost))			:done()
	:done()
	
	-- Remaining cells for grand totals table
	local grand_total = total_mining + total_smelting + total_mw
	if total_mining > 0 then
		tt:tag('tr')
			:tag('td')	:wikitext('Mining')														:done()
			:tag('td')	:wikitext(clock(total_mining))			:css('text-align', 'center')    :done()
	end
	if total_smelting > 0 then
		tt:tag('tr')
			:tag('td')	:wikitext('Smelting')													:done()
			:tag('td')	:wikitext(clock(total_smelting))		:css('text-align', 'center')    :done()
	end
	tt:tag('tr')
		:tag('td')	:wikitext('Masterwork')													:done()
		:tag('td')	:wikitext(clock(total_mw))				:css('text-align', 'center')    :done()
	if unlock == 1 then
		grand_total = grand_total + total_unlock
		tt:tag('tr')
			:tag('td')	:wikitext('Unlock')														:done()
			:tag('td')	:wikitext(clock(total_unlock))			:css('text-align', 'center')	:done()
	end
	if tmw == 1 then
		grand_total = grand_total + total_tmw
		tt:tag('tr')
			:tag('td')	:wikitext('Trimmed Masterwork')										:done()
			:tag('td')	:wikitext(clock(total_tmw))			:css('text-align', 'center')	:done()
	end
	tt:tag('tr')
		:tag('th')	:wikitext('Grand Total')												:done()
		:tag('th')	:wikitext(clock(grand_total))											:done()
	:done()
	
	local flex = '<div style="display: flex; flex-flow: row wrap; justify-content: center;">'
	local tables = flex..tostring(tt)..tostring(tc)..'</div>'..flex
	if total_mining > 0 then tables = tables..tostring(mt) end
	if total_smelting > 0 then tables = tables..tostring(st) end
	if total_mining > 0 or total_smelting > 0 then
		tables = tables..'</div>'..flex
	end
	if unlock == 1 then tables = tables..tostring(ut) end
	tables = tables..tostring(mwt)
	if tmw == 1 then tables = tables..tostring(tmwt) end
	tables = tables..'</div>'

	-- For ores purchased due to mining level
	if lowmining then
		local msgtxt = 'Due to an insufficient [[Mining|mining level]] the following ores were purchased:'..string.gsub(buy_ores, ',$', '')
		local msg = mw.html.create('div')
		msg:tag('p')
			:css({['text-align'] = "center", ['font-size'] = "1.1em", ['font-weight'] = "bold"})
			:wikitext(msgtxt)
			:done()
		tables = tostring(msg) .. tables
	end
	
	return tables
end

return p