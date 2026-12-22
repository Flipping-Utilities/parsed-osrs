local p = {}
local data = mw.loadData('Module:MS Data')
local gemw = require('Module:Exchange')
local xp = require('Module:Experience').xp_at_level
local level = require('Module:Experience').level_at_xp
local coins = require('Module:Currency')._amount
require('Module:Mw.html extension')

local lang = mw.getContentLanguage() -- Number format helper function.
function fnum(x)
	if type(x) == 'number' then
		return lang:formatNum( x )
	end
	return x
end

function p.main(frame)
	local args = frame:getParent().args
	local smith_level = tonumber(args.smith_level) or 1			-- Smithing level
	local fm_level = tonumber(args.fm_level) or 1				-- Firemaking level
	local smith_xp = tonumber(args.smith_xp) or 1				-- Smithing xp
	local target_lvl = tonumber(args.target_level) or 0			-- Target mining level
	local target_xp = tonumber(args.target_xp) or 0				-- Target mining xp
	local base_method = args.base_method or 'Forging'			-- Use forging or smelting
	local method = data.method_s[args.method] or 'High Heat'	-- Method selected
	local result = args.result or 'Fastest'						-- Determines which results to show
	local time_value = 25000000									-- Cost of spending extra time smithing for "Best" methods
	local itemtype = args.item or 'All'							-- Item types chosen to display
	local metal = args.metal or 'All'							-- Only show items of this metal
	local upgrade = args.upgrd or 'From Previous'				-- Which upgraded item methods to show
	local lvl20 = tonumber(args.lvl20) or 1						-- Augmented item is level 20
	local tinkertmp = args.tinker or 'None'
	local tinker = data.tinker[tinkertmp]						-- Tinker perk
	local rapidtmp = args.rapid or 'None'
	local rapid = data.rapid[rapidtmp]							-- Rapid perk
	local wisetmp = args.wise or 'None'
	local wise = data.wise[wisetmp]								-- Wise perk
	local fortunetmp = args.fortune or 'None'
	local fortune = data.fortune[fortunetmp]					-- Fortune perk	
	local urntmp = args.urns or 'None'
	local urns = data.urns[urntmp] or 0							-- Urns
	local urnexquisite = urntmp == 'Exquisite urn' 
					  or urntmp == 'Exquisite urn + Enhancer'
	local shf = tonumber(args.superheatform) or 0				-- Superheat form
	local shi = tonumber(args.superheatitem) or 0				-- Superheat item
	local hammer = tonumber(args.hammer) or 0					-- Crystal hammer
	local vartmp = args.varrock or 'None'
	local varrock = data.varrock[vartmp]						-- Varrock armour
	local newvar = tonumber(args.newvar) or 1					-- New varrock tasks
	local outfittmp = args.outfit or 'None'
	local outfit = data.outfit_s[outfittmp]						-- Blacksmith's outfit
	local addon = tonumber(args.addon) or 0						-- Modified Blacksmith's Helmet
	local cape = tonumber(args.cape) or 0						-- Smithing skillcape
	local injector = tonumber(args.injector) or 0				-- Luminite Injector
	local soltmp = args.solemn or 'None'
	local solemn = data.solemn[soltmp]							-- Solemn Smithing upgrades
	local avatmp = args.avatar or 'None'
	local avatar = data.avatar[avatmp]							-- Avatar buff
	local juju = tonumber(args.juju) or 0						-- Perfect juju smithing potion
	local powerburst = tonumber(args.powerburst) or 0			-- Powerburst of masterstroke
	local scroll = tonumber(args.scroll) or 0					-- Scroll of efficiency
	local trah = tonumber(args.trah) or 0						-- Trahaearn Hour
	local pcore = tonumber(args.pulsecore) or 0					-- Advanced pulse core (only xp boost)
	local raf = tonumber(args.raf) or 0							-- Refer a friend bonus
	local dxptmp = args.dxp or 'None'
	local dxp = data.dxp[dxptmp]							    -- Double XP Weekend
	local customtmp = tonumber(args.custom) or 0
	local custom = customtmp / 100								-- Custom XP boost
	local custom_smith = tonumber(args.customsmith) or 0		-- Custom smithing level boost (flat #)
	local custom_fm = tonumber(args.customfire) or 0			-- Custom firemaking level boost (flat #)
	local bxp = tonumber(args.bxp) or 0							-- Bonus XP 
	local bxpnum = tonumber(args.bxpnum) or 0					-- Amount of bonus XP
	local method_refill = method.refill 						-- table from mw.loadData is read-only but we need to change it if shi is active

	-- deal with no bxp but claiming to have bxp
	if bxpnum == 0 then
		bxp = 0
	end
	
	-- Levels and targets
	local remaining = 0
	smith_level, smith_xp, target_lvl, target_xp, remaining = remainingExp(smith_level, smith_xp, target_lvl, target_xp)

	local has_target = false									-- Has a target
	if remaining > 0 then has_target = true end					-- Has target true if remaining xp > 0
	
	local t = mw.html.create('table')
	t:addClass('wikitable sortable sticky-header')
	if not has_target then
		if base_method == 'Smelting' then
			local r = t:tag('tr')
				r:tag('th')	:wikitext('')						:attr('rowspan', 2)	:addClass('unsortable')	:done()
				:tag('th')	:wikitext('Metal')					:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Level')					:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Bars smelted per hour')	:attr('colspan', 3)	:done()
				:tag('th')	:wikitext('Ore/hr')					:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('XP per hour')			:attr('rowspan', 2)	:done()
				if urns > 0 then
					r:tag('th')	:wikitext('Urns used per hour')			:attr('rowspan', 2)	:done()
					:tag('th')	:wikitext('Ore + Urn cost per hour')	:attr('rowspan', 2)	:done()
				else
					r:tag('th')	:wikitext('Ore cost per hour')			:attr('rowspan', 2)	:done()
				end
				r:tag('th')	:wikitext('Bar value per hour')				:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Profit per hour')			:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('GE trade volume')				:attr('rowspan', 2)	:done()
			:done()
			t:tag('tr')
				:tag('th')	:wikitext('Base')										:done()
				:tag('th')	:wikitext('Free')										:done()
				:tag('th')	:wikitext('Total')										:done()
			:done()
		else
			t:tag('tr')
				:tag('th')	:wikitext('')						:addClass('unsortable')	:done()
				:tag('th')	:wikitext('Item')										:done()
				:tag('th')	:wikitext('Level')										:done()
				:tag('th')	:wikitext('Items/hr')									:done()
				:tag('th')	:wikitext('Materials/hr')								:done()
				:IF(urns > 0)
					:tag('th')	:wikitext('Urns used per hour')						:done()
				:END()
				:tag('th')	:wikitext('XP per hour')								:done()
				:tag('th')	:wikitext('Cost/hr')									:done()
				:tag('th')	:wikitext('Item value per hour')						:done()
				:tag('th')	:wikitext('Profit per hour')						:done()
				:tag('th')	:wikitext('GE trade volume')							:done()
			:done()
		end
	else
		if base_method == 'Smelting' then
			local r = t:tag('tr')
				r:tag('th')	:wikitext('')						:attr('rowspan', 2)	:addClass('unsortable')	:done()
				:tag('th')	:wikitext('Metal')					:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Level')					:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Bars smelted')			:attr('colspan', 3)	:done()
				:tag('th')	:wikitext('Time required<br>(hrs)')	:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Ore required')			:attr('rowspan', 2)	:done()
				if urns > 0 then
					r:tag('th')	:wikitext('Urns used')			:attr('rowspan', 2)	:done()
					:tag('th')	:wikitext('Ore + Urn cost')		:attr('rowspan', 2)	:done()
				else
					r:tag('th')	:wikitext('Ore cost')			:attr('rowspan', 2)	:done()
				end
				r:tag('th')	:wikitext('Bar value')				:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Profit')			:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('Profit/XP')				:attr('rowspan', 2)	:done()
				:tag('th')	:wikitext('GE trade volume')		:attr('rowspan', 2)	:done()
			:done()
			t:tag('tr')
				:tag('th')	:wikitext('Base')										:done()
				:tag('th')	:wikitext('Free')										:done()
				:tag('th')	:wikitext('Total')										:done()
			:done()
		else
			t:tag('tr')
				:tag('th')	:wikitext('')						:addClass('unsortable')	:done()
				:tag('th')	:wikitext('Item')										:done()
				:tag('th')	:wikitext('Level')										:done()
				:tag('th')	:wikitext('Items forged')								:done()
				:tag('th')	:wikitext('Time required (hrs)')						:done()
				:tag('th')	:wikitext('Materials required')							:done()
				:IF(urns > 0)
					:tag('th')	:wikitext('Urns used')								:done()
				:END()
				:tag('th')	:wikitext('Materials cost')								:done()
				:tag('th')	:wikitext('Item value')									:done()
				:tag('th')	:wikitext('Profit')								:done()
				:tag('th')	:wikitext('Profit/XP')									:done()
				:tag('th')	:wikitext('GE trade volume')							:done()
			:done()
		end
	end

	-- Smithing level boosts
	smith_level = smith_level + custom_smith
	if cape > 0 then
		smith_level = smith_level + 1
	end
	-- Firemaking level boosts
	fm_level = fm_level + custom_fm

	-- Heat values
	local base_max_heat = 300 + (smith_level * 3) + (fm_level * 3)	-- Maximum heat pool (using the old formula temporarily)
	local heat_range = data.high_heat
	if shf == 1 then heat_range = data.low_heat end -- If superheat form is active, high heat players can drop to 33% heat without penalty
	local heat_loss = data.heat_loss * rapid.heat -- Heat lost per strike
	
	-- Experience boosts
	if base_method == 'Smelting' then
		scroll = 0
	end
	-- XP boost stacking, and dxp weekend effect (f2p or p2p rate)
	local xp_boost = 1 * dxp * (1 + raf) * (1 + pcore) + avatar + urns + bxp + outfit + wise + custom

	-- Storage for rows for forging
	local forgingrows = {}

	for index,i in ipairs(data.metals) do
		local ismetal = false
		if metal == 'All' or metal == i.metal then
			ismetal = true
		end

		if smith_level >= i.level and ismetal or has_target and ismetal and i.level <= target_lvl then
			-- Smelting
			if base_method == 'Smelting' then
				-- Smelting rate
				local smelt_rate = data.smelt_rate_base
				if smith_level >= i.smelt_rate_level[2] then
					smelt_rate = data.smelt_rate[2]
				elseif smith_level >= i.smelt_rate_level[1] then
					smelt_rate = data.smelt_rate[1]
				end
				local base_bars = 6000/(smelt_rate - shf) -- Base bars smelted

				-- Half number of bars for Elder rune from scratch
				if i.metal == 'Elder rune' and i.smelting_only then
					base_bars = math.floor(base_bars / 2)
				end
				
				-- Glorious bars (2004 ticks per bar)
				if i.metal == 'Glorious bar' then
					-- Use 2000 so floored rate is better. (3 vs 2 per hour)
					base_bars = 6000/2000
				end

				-- Extra smelting chance (free bars smelted)
				local double_chance = 0
				if smith_level >= i.double_smelt then double_chance = data.double_bars end -- Levelling benefit
				if i.double_smelt < 200 or i.metal == 'Gold' or i.metal == 'Silver' then double_chance = double_chance + addon end -- modified helmet
				-- Varrock armour smelting chance
				if varrock.no > 0 then -- Skips if no varrock armour is selected
					if i.varrock[varrock.no] == 1 then -- Checks if the armour selected applies to the bar
						double_chance = double_chance + (data.varrock[i.varrock_no]['effect'] * newvar) -- If new varrock tasks then double the effect
						end 
					end
				-- Smithing = 0.1% per rank so we /10	
				if fortune > 0 then
					double_chance = double_chance + fortune/10
				end
				
				local free_bars = math.floor(base_bars * double_chance)	-- Amount of free bars smelted
				base_bars = math.floor(base_bars)							-- Round base bar number
				local total_bars = base_bars + free_bars					-- Total bars smelted

				-- Ore cost
				local ore_cost = 0
				for _,ore in ipairs(i.ores) do
					ore_cost = ore_cost + ore.ge * ore.count
				end
				-- Bar cost
				local bar_cost = i.price
				
				-- Bar volume
				local bar_name = i.metal
				local bar_vol = -1
				if gemw._exists(bar_name) then
					bar_vol = gemw._volume(bar_name)
				else
					bar_name = i.metal..' bar'
					if gemw._exists(bar_name) then
						bar_vol = gemw._volume(bar_name)
					end
				end
				
				-- VoS Trah boost
				local smelt_xp_boost = xp_boost
				if i.metal == 'Corrupted ore' and trah == 1 then
					smelt_xp_boost = smelt_xp_boost + 0.2
				end

				if not has_target then
					-- Experience per hour
					local xp_per_hour = total_bars * i.smelt * smelt_xp_boost
					xp_per_hour = math.floor(xp_per_hour * 10 + 0.5) / 10

					-- Urns
					local urns_used = 0
					local urn_cost = 0
					local urn_disp = '-'
					if urns > 0 then
						local trah_bonus = 1
						if i.metal == 'Corrupted ore' and trah > 0 then
							-- Vos helps corrupted ore fill urns
							trah_bonus = 1.2
						end
						urns_used, urn_cost, urn_disp = getUrns(total_bars * i.smelt * trah_bonus, urnexquisite, i.level)
					end
					
					local tot_cost = ore_cost * base_bars + urn_cost
					-- Multiply base number of bars for Primal by 5
					if i.metal == 'Primal' then
						bar_cost = bar_cost * total_bars * 5
					else
						bar_cost = bar_cost * total_bars
					end
					local profit = bar_cost - tot_cost

					local ore_required = ''
					local ore_count = 0
					for _,ore in ipairs(i.ores) do
						ore_required = ore_required .. ore.link .. ' ' .. fnum(ore.count * base_bars) .. '<br>'
						ore_count = ore_count + ore.count * base_bars
					end
					
					-- Multiply everything else for primal
					if i.metal == 'Primal' then
						base_bars = base_bars * 5
						free_bars = free_bars * 5
						total_bars = total_bars * 5
					end

					local r = t:tag('tr')
						r:tag('td')	:wikitext(i.img)					:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(i.name)													:done()
						:tag('td')	:wikitext(i.level)					:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(base_bars))			:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(free_bars))			:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(total_bars))			:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(ore_required)				:attr('data-sort-value', ore_count)	:done()
						:tag('td')	:wikitext(fnum(xp_per_hour))		:css('text-align', 'center')	:done()
						if urns > 0 then
							r:tag('td')	:wikitext(urn_disp)				:css('text-align', 'center')	:attr('data-sort-value', urns_used)	:done()
						end	
						r:tag('td')	:wikitext(coins(tot_cost,'coins'))	:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(coins(bar_cost,'coins'))	:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(coins(profit,'coins'))	:css('text-align', 'center')	:attr('data-sort-value', profit)	:done()
						:IF(bar_vol >= 0)
							:tag('td')	:wikitext(fnum(bar_vol))				:css('text-align', 'center')	:done()
						:ELSE()
							:tag('td')	:wikitext('-')	:addClass('table-na')	:css('text-align', 'center')	:attr('data-sort-value', -1):done()
						:END()
					:done()

				else
					local bars_needed = math.ceil(remaining / (i.smelt * smelt_xp_boost))
					-- Limit bxp
					if bxpnum > 0 and bxpnum < bars_needed * i.smelt then
						bars_needed = math.ceil( (remaining - bxpnum) / (i.smelt * (smelt_xp_boost - 1)))
					end

					local total_xp = bars_needed * i.smelt * smelt_xp_boost
					local time = math.floor(bars_needed * 10 / total_bars + 0.5) / 10

					base_bars = math.ceil(bars_needed / (1 + double_chance))
					free_bars = bars_needed - base_bars

					-- Urns
					local urns_used = 0
					local urn_cost = 0
					local urn_disp = '-'
					if urns > 0 then
						urns_used, urn_cost, urn_disp = getUrns(bars_needed * i.smelt, urnexquisite, i.level)
					end

					local tot_cost = ore_cost * base_bars + urn_cost
					-- Multiply number of bars for Primal by 5
					if i.metal == 'Primal' then
						bar_cost = bar_cost * bars_needed * 5
					else
						bar_cost = bar_cost * bars_needed
					end
					local profit = bar_cost - tot_cost
					local profit_xp = math.floor(profit * 100 / total_xp + 0.5) / 100

					local ore_required = ''
					local ore_count = 0
					for _,ore in ipairs(i.ores) do
						ore_required = ore_required .. ore.link .. ' ' .. fnum(ore.count * base_bars) .. '<br>'
						ore_count = ore_count + ore.count * base_bars
					end

					-- Row colors
					local tr_class = 'table-bg-yellow sortbottom'
					if i.level > target_lvl then
						tr_class = 'table-bg-red sortbottom'
					elseif i.level <= smith_level then
						tr_class = 'table-bg-green'
					end
					
					-- Multiply everything else for primal
					if i.metal == 'Primal' then
						base_bars = base_bars * 5
						free_bars = free_bars * 5
						bars_needed = bars_needed * 5
					end
					
					local r = t:tag('tr'):addClass(tr_class)
						r:tag('td')	:wikitext(i.img)					:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(i.name)													:done()
						:tag('td')	:wikitext(i.level)					:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(base_bars))			:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(free_bars))			:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(bars_needed))		:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(fnum(time))				:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(ore_required)				:attr('data-sort-value', ore_count)	:done()
						if urns > 0 then
							r:tag('td')	:wikitext(urn_disp)				:css('text-align', 'center')	:attr('data-sort-value', urns_used)	:done()
						end
						r:tag('td')	:wikitext(coins(tot_cost,'coins'))	:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(coins(bar_cost,'coins'))	:css('text-align', 'center')	:done()
						:tag('td')	:wikitext(coins(profit,'coins'))	:css('text-align', 'center')	:attr('data-sort-value', profit)	:done()
						:tag('td')	:wikitext(coins(profit_xp,'coins'))	:css('text-align', 'center')	:done()
						:IF(bar_vol >= 0)
							:tag('td')	:wikitext(fnum(bar_vol))				:css('text-align', 'center')	:done()
						:ELSE()
							:tag('td')	:wikitext('-')	:addClass('table-na')	:css('text-align', 'center')	:attr('data-sort-value', -1):done()
						:END()
					:done()
				end

			-- Forging
			elseif not i.smelting_only then
				-- Heat values
				local max_heat = base_max_heat
				if i.max_heat_inc[2] and smith_level >= i.max_heat_inc[2] then
					max_heat = max_heat + data.max_heat_inc[2]
				elseif smith_level >= i.max_heat_inc[1] then
					max_heat = max_heat + data.max_heat_inc[1]
				end
				local high_heat = math.floor(max_heat * heat_range)
				local heat_diff = max_heat - high_heat -- How much heat will give the high heat bonus

				-- Double progress chance
				local double_progress = tinker + hammer + juju
				-- Varrock armour
				if varrock.no > 0 then -- Skips if no varrock armour is selected
					if i.varrock[varrock.no] == 1 then -- Checks if the selected armour applies to the metal
						double_progress = double_progress + (data.varrock[i.varrock_no]['effect'] * newvar)
					end
				end
				
				-- Progress per strike (PPS)
				local pps_base = data.base_progress + injector
				if args.method == '2-Ticking' then pps_base = pps_base + (data.smithing_cape / 2) end
					-- Levelling benefit (+1 PPS)
				if smith_level >= i.extra_progress then pps_base = pps_base + 1 end
				local pps = 0
				if shf == 1 then pps = pps_base * method.superheat else pps = pps_base * method.progress end
				pps = (pps + (pps * double_progress)) * rapid.progress
					-- powerburst used off cooldown is 36% more pps on average over 2 mins
				if powerburst == 1 then pps = pps * 1.36 end
				
				-- Reheat rate (the amount of ticks it takes to reheat an item from 0 to full)
				if shi == 1 then method_refill = 0 end	-- Turn off refilling if using Superheat item (because it's lossless)
				local reheat_rate = data.reheat_base	-- Determine how many ticks it takes to refill from 0 to full based on level
				if		smith_level >= i.reheat_level[2] then reheat_rate = data.reheats[2]
				elseif	smith_level >= i.reheat_level[1] then reheat_rate = data.reheats[1] end

				-- Ticks wasted creating each item (this also includes reheating to max if not already starting at max when the method uses refilling)
				local tw = 0
				if method_refill == 0 then tw = data.tickwaste_afk -- Doesn't waste ticks for reheating if the method doesn't call for it (shi, autoheater, zero heat)
				else
					if smith_level >= i.max_heat then	tw = data.tickwaste_max -- Doesn't waste ticks for reheating if you have the level for max heat
					else								tw = data.tickwaste + reheat_rate end 
				end		-- tw should be added to every 'ticks spent per item'
				
				-- Reheats past the initial creation (this section only applies to high heat smithing without superheat item)
				local reheat_strikes = (math.ceil(heat_diff / heat_loss)) * data.strike -- Number of ticks spent on strikes per reheat
				local reheat_progress = reheat_strikes * pps							-- Amount of progress made per reheat
				local reheat_rate_repeat = math.ceil(reheat_rate * heat_range)			-- Reheats past the initial creation aren't done from 0 so will use a % of reheat_rate
				if reheat_rate_repeat < 1 then reheat_rate_repeat = 1 end				-- Minimum 1 tick to reheat
				local tw_reheat = (data.tw_turn * 2) + data.tw_delay + reheat_rate_repeat -- Total ticks wasted per reheat (excluding the initial creation)
				if method_refill == 0 then tw_reheat = 0 end

				-- Items to use
				local items = {}
				if itemtype == 'All' then
					items = i.items
				else
					for _,item in ipairs(i.items) do
						if item.cat == itemtype then
							table.insert(items, item)
						end
					end
				end

				-- Holders for Burial Set total values, without burial step
				local bs_total_xp = 0
				local bs_total_progress = 0
				local bs_total_bars = 0

				-- Loop over all items
				for _,item in ipairs(items) do

					-- Rows to add
					local row = {
						img		= '[[File:'..item.name..'.png|link='..item.name..']]',
						name	= '[['..item.name..']]',
						level	= i.level,
					}

					-- Base Calculations
					local bbc = item.bars	-- Base bar cost multiplier based on item chosen
					local progress_base = bbc * i.progress
					local xp_base		= bbc * i.xp 
					local reheats_base	= math.ceil((progress_base - reheat_progress) / reheat_progress) * tw_reheat -- Ticks wasted on further reheats past the initial creation phase
					if reheats_base < 0 then reheats_base = 0 end -- Can't have negative number of ticks wasted due to reheats
							-- Strikes per item = (rounded up) progress / progress per strike(pps)
							-- Ticks per item = strikes per item + reheat ticks wasted + tickwaste for initial item
					local ticks_item_base = (math.ceil(progress_base / pps) * data.strike) + reheats_base + tw
					local items_hr_base = math.floor(6000 / ticks_item_base) -- Items created per hour
					local hasge, item_ge = pcall(gemw._price, item.name)
					if not hasge then
						item_ge = 0
					end
					local num = item.number or 1
					if gemw._exists(item.name) then
						row.ge_vol = gemw._volume(item.name) or 0
					else
						row.ge_vol = -1
					end

					if has_target then
						row.items = math.ceil( remaining / (xp_base * xp_boost) ) -- number to make
						-- Limit bxp
						if bxpnum > 0 and bxpnum < row.items * xp_base then
							row.items = math.ceil( (remaining - bxpnum) / (xp_base * (xp_boost - 1)))
						end
						local total_xp = row.items * xp_base * xp_boost -- actual xp generated
						row.time = math.floor(10 * ( row.items / items_hr_base ) + 0.5) / 10 -- time to complete
						row.item_val = row.items * item_ge * num -- total value items

						local mats = getMats(i, bbc, item.mats, row.items)
						row.mats = mats.display -- materials required
						row.mats_cost = mats.cost -- cost of materials
						row.mats_count = mats.count -- Total number of materials
						row.profit = row.item_val - mats.cost -- total profit
						row.prof_xp = math.floor(100 * row.profit / total_xp + 0.5) / 100

						row.items = row.items * num -- Correct number of items made
					else
						row.items = math.floor(items_hr_base) -- items made per hour
						row.xp_hr = row.items * xp_base * xp_boost -- xp per hour
						row.item_val = items_hr_base * item_ge * num -- item value (per hour)

						local mats = getMats(i, bbc, item.mats, row.items)
						row.mats = mats.display -- materials required per hour
						row.mats_cost = mats.cost -- cost of materials per hour
						row.mats_count = mats.count -- Total number of materials
						row.profit = row.item_val - mats.cost -- profit per hour

						row.items = row.items * num -- Correct number of items made
					end

					-- Urns
					local urns_used = 0
					local urn_cost = 0
					local urn_disp = '-'
					if urns > 0 then
						urns_used, urn_cost, urn_disp = getUrns((row.items/num) * xp_base, urnexquisite, i.level)
					end
					row.urns_used = urns_used -- Total number of urns 
					row.urn_disp = urn_disp -- urns required
					row.mats_cost = row.mats_cost + urn_cost -- add urn cost
					row.profit = row.profit - urn_cost -- subtract urn cost

					-- Add item to rows
					table.insert(forgingrows, row)

					-- Keep track of cumalitive totals
					local total_bars = bbc
					local total_progress = progress_base
					local total_xp_item = xp_base

					if item.plus then
						-- Loop per item level
						for plusx = 1, i.max, 1 do
							local plusrow = {
								img		= '[[File:'..item.name..' + '..plusx..'.png|link='..item.name..' + '..plusx..']]',
								name	= '[['..item.name..' + '..plusx..']]',
								level	= i.level,
							}

							local progress = progress_base * data.progress_mult[plusx]
							local xp = xp_base * data.bar_mult[plusx]
							local reheats = math.ceil( (progress - reheat_progress) / reheat_progress ) * tw_reheat
							if reheats < 0 then reheats = 0 end
							local ticks_item = ( math.ceil(progress / pps) * data.strike ) + reheats + tw
							local items_hr = 6000 / ticks_item

							local bars = bbc * math.pow(2, (plusx - 1))

							local pmats = {}
							for _,mat in ipairs(item.mats) do
								table.insert(pmats, mat)
							end
							if plusx == 1 then
								table.insert(pmats, item.name)
							else
								table.insert(pmats, item.name .. ' + ' .. (plusx - 1))
							end
							
							local hasge, item_ge = pcall(gemw._price, item.name .. ' + ' .. plusx)
							if not hasge then
								item_ge = 0
							end
							
							local ge_vol = -1
							if gemw._exists(item.name .. ' + ' .. plusx) then
								ge_vol = gemw._volume(item.name .. ' + ' .. plusx)
							end
							plusrow.ge_vol = ge_vol

							-- Increase cumalitive totals
							total_bars = total_bars + bars
							total_progress = total_progress + progress
							total_xp_item = total_xp_item + xp

							if upgrade == 'All' or upgrade == 'From Previous' then
								if has_target then
									plusrow.items = math.ceil( remaining / (xp * xp_boost) )
									if bxpnum > 0 and bxpnum < plusrow.items * xp then
										plusrow.items = math.ceil( (remaining - bxpnum) / (xp * (xp_boost - 1)))
									end
									local total_xp = plusrow.items * xp * xp_boost
									plusrow.time = math.floor(10 * (plusrow.items / items_hr) + 0.5) / 10
									plusrow.item_val = plusrow.items * item_ge

									local mats = getMats(i, bars, pmats, plusrow.items)
									plusrow.mats = mats.display
									plusrow.mats_cost = mats.cost
									plusrow.mats_count = mats.count
									plusrow.profit = plusrow.item_val - mats.cost
									plusrow.prof_xp = math.floor(100 * plusrow.profit / total_xp + 0.5) / 100
								else
									plusrow.items = math.floor(items_hr)
									plusrow.xp_hr = plusrow.items * xp * xp_boost
									plusrow.item_val = plusrow.items * item_ge

									local mats = getMats(i, bars, pmats, plusrow.items)
									plusrow.mats = mats.display
									plusrow.mats_cost = mats.cost
									plusrow.mats_count = mats.count
									plusrow.profit = plusrow.item_val - mats.cost
								end
								
								-- Urns
								local urns_used = 0
								local urn_cost = 0
								local urn_disp = '-'
								if urns > 0 then
									urns_used, urn_cost, urn_disp = getUrns(plusrow.items * xp, urnexquisite, i.level)
								end
								plusrow.urns_used = urns_used -- Total number of urns 
								plusrow.urn_disp = urn_disp -- urns required
								plusrow.mats_cost = plusrow.mats_cost + urn_cost -- add urn cost
								plusrow.profit = plusrow.profit - urn_cost -- subtract urn cost

								table.insert(forgingrows, plusrow)
							end

							if upgrade == 'All' or upgrade == 'From Bars' then
								local reheats_bars = math.ceil( (total_progress - reheat_progress) / reheat_progress ) * tw_reheat
								if reheats_bars < 0 then reheats_bars = 0 end
								local ticks_item_bars = ( math.ceil(total_progress / pps) * data.strike ) + reheats_bars + tw
								local items_hr_bars = 6000 / ticks_item_bars

								local plusbrow = {
									img = plusrow.img,
									name = plusrow.name,
									level = plusrow.level,
									item_val = plusrow.item_val,
									ge_vol = ge_vol,
								}

								if has_target then
									plusbrow.items = math.ceil( remaining / (total_xp_item * xp_boost) )
									if bxpnum > 0 and bxpnum < plusbrow.items * total_xp_item then
										plusbrow.items = math.ceil( (remaining - bxpnum) / (total_xp_item * (xp_boost - 1)))
									end
									local total_xp = plusbrow.items * total_xp_item * xp_boost
									plusbrow.time = math.floor(10 * (plusbrow.items / items_hr_bars) + 0.5) / 10
									plusbrow.item_val = plusbrow.items * item_ge

									local mats = getMats(i, total_bars, {}, plusbrow.items)
									plusbrow.mats = mats.display
									plusbrow.mats_cost = mats.cost
									plusbrow.mats_count = mats.count
									plusbrow.profit = plusbrow.item_val - mats.cost
									plusbrow.prof_xp = math.floor(100 * plusbrow.profit / total_xp + 0.5) / 100
								else
									plusbrow.items = math.floor(items_hr_bars)
									plusbrow.xp_hr = plusbrow.items * total_xp_item * xp_boost
									plusbrow.item_val = plusbrow.items * item_ge

									local mats = getMats(i, total_bars, {}, plusbrow.items)
									plusbrow.mats = mats.display
									plusbrow.mats_cost = mats.cost
									plusbrow.mats_count = mats.count
									plusbrow.profit = plusbrow.item_val - mats.cost
								end

								-- Urns
								local urns_used = 0
								local urn_cost = 0
								local urn_disp = '-'
								if urns > 0 then
									urns_used, urn_cost, urn_disp = getUrns(plusbrow.items * total_xp_item, urnexquisite, i.level)
								end
								plusbrow.urns_used = urns_used -- Total number of urns 
								plusbrow.urn_disp = urn_disp -- urns required
								plusbrow.mats_cost = plusbrow.mats_cost + urn_cost -- add urn cost
								plusbrow.profit = plusbrow.profit - urn_cost -- subtract urn cost
								
								table.insert(forgingrows, plusbrow)
							end
						end
					end

					-- Burial version
					if i.burial == 1 then
						local words = {}
						for w in string.gmatch(item.name, '[^%s]+') do
							table.insert(words, w)
						end
						local burname = words[1]
						table.remove(words, 1)
						if words[1] == 'rune' then
							burname = burname .. ' rune'
							table.remove(words, 1)
						end
						local item_type = table.concat(words, ' ')
						local burname = burname .. ' burial ' .. item_type

						if data.burial_items[item_type] then
							local burrow = {
								img		= '[[File:'..burname..'.png|link='..burname..']]',
								name	= '[['..burname..']]',
								level	= i.level,
								item_val = 0,
								ge_vol = -1,
							}

							-- Burial is half progress of max
							local progress_burial = progress_base * data.progress_mult[i.max] / 2
							local xp_burial = xp_base * data.bar_mult[i.max]
							local reheats_burial = math.ceil( (progress_burial - reheat_progress) / reheat_progress ) * tw_reheat
							if reheats_burial < 0 then reheats_burial = 0 end
							local ticks_item_burial = ( math.ceil(progress_burial / pps) * data.strike ) + reheats_burial + tw
							local items_hr_burial = 6000 / ticks_item_burial

							local burmat = { item.name..' + '..i.max }

							if upgrade == 'All' or upgrade == 'From Previous' then
								if has_target then
									burrow.items = math.ceil( remaining / (xp_burial * xp_boost) )
									if bxpnum > 0 and bxpnum < burrow.items * xp_burial then
										burrow.items = math.ceil( (remaining - bxpnum) / (xp_burial * (xp_boost - 1)))
									end
									local total_xp = burrow.items * xp_burial * xp_boost
									burrow.time = math.floor(10 * (burrow.items / items_hr_burial) + 0.5) / 10

									local mats = getMats(i, 0, burmat, burrow.items)
									burrow.mats = mats.display
									burrow.mats_cost = mats.cost
									burrow.mats_count = mats.count
									burrow.profit = 0 - mats.cost
									burrow.prof_xp = math.floor(100 * burrow.profit / total_xp + 0.5) / 100
								else
									burrow.items = math.floor(items_hr_burial)
									burrow.xp_hr = burrow.items * xp_burial * xp_boost

									local mats = getMats(i, 0, burmat, burrow.items)
									burrow.mats = mats.display
									burrow.mats_cost = mats.cost
									burrow.mats_count = mats.count
									burrow.profit = 0 - mats.cost
								end

								-- Urns
								local urns_used = 0
								local urn_cost = 0
								local urn_disp = '-'
								if urns > 0 then
									urns_used, urn_cost, urn_disp = getUrns(burrow.items * xp_burial, urnexquisite, i.level)
								end
								burrow.urns_used = urns_used -- Total number of urns 
								burrow.urn_disp = urn_disp -- urns required
								burrow.mats_cost = burrow.mats_cost + urn_cost -- add urn cost
								burrow.profit = burrow.profit - urn_cost -- subtract urn cost

								table.insert(forgingrows, burrow)
							end

							if upgrade == 'All' or upgrade == 'From Bars' then
								local progress_burial_bar = total_progress + progress_burial
								local xp_burial_bar = total_xp_item + xp_burial
								local reheats_burial_bar = math.ceil( (progress_burial_bar - reheat_progress) / reheat_progress ) * tw_reheat
								if reheats_burial < 0 then reheats_burial = 0 end
								local ticks_item_burial_bar = ( math.ceil(progress_burial_bar / pps) * data.strike ) + reheats_burial_bar + tw
								local items_hr_burial_bar = 6000 / ticks_item_burial_bar

								local burbrow = {
									img = burrow.img,
									name = burrow.name,
									level = burrow.level,
									item_val = burrow.item_val,
									ge_vol = -1,
								}

								if has_target then
									burbrow.items = math.ceil( remaining / (xp_burial_bar * xp_boost) )
									if bxpnum > 0 and bxpnum < burbrow.items * xp_burial_bar then
										burbrow.items = math.ceil( (remaining - bxpnum) / (xp_burial_bar * (xp_boost - 1)))
									end
									local total_xp = burbrow.items * xp_burial_bar * xp_boost
									burbrow.time = math.floor(10 * (burbrow.items / items_hr_burial_bar) + 0.5) / 10

									local mats = getMats(i, total_bars, {}, burbrow.items)
									burbrow.mats = mats.display
									burbrow.mats_cost = mats.cost
									burbrow.mats_count = mats.count
									burbrow.profit = 0 - mats.cost
									burbrow.prof_xp = math.floor(100 * burbrow.profit / total_xp + 0.5) / 100
								else
									burbrow.items = math.floor(items_hr_burial_bar)
									burbrow.xp_hr = burbrow.items * xp_burial_bar * xp_boost

									local mats = getMats(i, total_bars, {}, burbrow.items)
									burbrow.mats = mats.display
									burbrow.mats_cost = mats.cost
									burbrow.mats_count = mats.count
									burbrow.profit = 0 - mats.cost
								end

								-- Urns
								local urns_used = 0
								local urn_cost = 0
								local urn_disp = '-'
								if urns > 0 then
									urns_used, urn_cost, urn_disp = getUrns(burbrow.items * xp_burial_bar, urnexquisite, i.level)
								end
								burbrow.urns_used = urns_used -- Total number of urns 
								burbrow.urn_disp = urn_disp -- urns required
								burbrow.mats_cost = burbrow.mats_cost + urn_cost -- add urn cost
								burbrow.profit = burbrow.profit - urn_cost -- subtract urn cost

								-- Add to burial set totals
								if item.bs then
									bs_total_xp = bs_total_xp + total_xp_item
									bs_total_progress = bs_total_progress + total_progress
									bs_total_bars = bs_total_bars + total_bars
								end

								table.insert(forgingrows, burbrow)
							end
						end
					end
				end

				-- Burial set
				if i.burial == 1 and itemtype == 'All' or i.burial == 1 and itemtype == 'Armour' then
					local bsrow = {
						img		= '[[File:'..i.bs_name..'.png|link='..i.bs_name..']]',
						name	= '[['..i.bs_name..']]',
						level	= i.level,
						item_val = 0,
						ge_vol = -1,
					}

					local progress_bs = ((data.progress_mult[i.max] * i.progress) / 2) * data.burial_set
					local xp_mod_bs = 1 + data.burial_set_xp + solemn
					local xp_bs = data.bar_mult[i.max] * i.xp * data.burial_set * xp_mod_bs
					reheats_bs = math.ceil((progress_bs - reheat_progress) / reheat_progress) * tw_reheat
					local ticks_item_bs = (math.ceil(progress_bs / pps) * data.strike) + reheats_bs + tw
					local items_hr_bs = 6000 / ticks_item_bs

					local bur_mats = {}
					for _,mat in ipairs(data.burial_set_mats) do
						table.insert(bur_mats, i.metal..mat..i.max)
					end
					local bur_bars = 12 * 2 ^ i.max

					if upgrade == 'All' or upgrade == 'From Previous' then
						if has_target then
							bsrow.items = math.ceil( remaining / (xp_bs * xp_boost) )
							if bxpnum > 0 and bxpnum < bsrow.items * xp_bs then
								bsrow.items = math.ceil( (remaining - bxpnum) / (xp_bs * (xp_boost - 1)))
							end
							local total_xp = bsrow.items * xp_bs * xp_boost
							bsrow.time = math.floor(10 * (bsrow.items / items_hr_bs) + 0.5) / 10

							local mats = getMats(i, 0, bur_mats, bsrow.items)
							bsrow.mats = mats.display
							bsrow.mats_cost = mats.cost
							bsrow.mats_count = mats.count
							bsrow.profit = 0 - mats.cost
							bsrow.prof_xp = math.floor(bsrow.profit * 100 / total_xp + 0.5) / 100
						else
							bsrow.items = math.floor(items_hr_bs)
							bsrow.xp_hr = bsrow.items * xp_bs * xp_boost

							local mats = getMats(i, 0, bur_mats, bsrow.items)
							bsrow.mats = mats.display
							bsrow.mats_cost = mats.cost
							bsrow.mats_count = mats.count
							bsrow.profit = 0 - mats.cost
						end

						-- Urns
						local urns_used = 0
						local urn_cost = 0
						local urn_disp = '-'
						if urns > 0 then
							urns_used, urn_cost, urn_disp = getUrns(bsrow.items * xp_bs, urnexquisite, i.level)
						end
						bsrow.urns_used = urns_used -- Total number of urns 
						bsrow.urn_disp = urn_disp -- urns required
						bsrow.mats_cost = bsrow.mats_cost + urn_cost -- add urn cost
						bsrow.profit = bsrow.profit - urn_cost -- subtract urn cost

						table.insert(forgingrows, bsrow)
					end

					if upgrade == 'All' or upgrade == 'From Bars' then
						bs_total_xp = bs_total_xp + xp_bs
						bs_total_progress = bs_total_progress + progress_bs
						local reheats_bsb = math.ceil((bs_total_progress - reheat_progress) / reheat_progress) * tw_reheat
						local ticks_item_bsb = (math.ceil(bs_total_progress / pps) * data.strike) + reheats_bs + tw
						local items_hr_bsb = 6000 / ticks_item_bsb

						local bsbrow = {
							img = bsrow.img,
							name = bsrow.name,
							level = bsrow.level,
							item_val = bsrow.item_val,
							ge_vol = -1,
						}

						if has_target then
							bsbrow.items = math.ceil( remaining / (bs_total_xp * xp_boost) )
							if bxpnum > 0 and bxpnum < bsbrow.items * xp_bs then
								bsbrow.items = math.ceil( (remaining - bxpnum) / (bs_total_xp * (xp_boost - 1)))
							end
							local total_xp = bsbrow.items * bs_total_xp * xp_boost
							bsbrow.time = math.floor(10 * (bsbrow.items / items_hr_bsb) + 0.5) / 10

							local mats = getMats(i, bur_bars, {}, bsbrow.items)
							bsbrow.mats = mats.display
							bsbrow.mats_cost = mats.cost
							bsbrow.mats_count = mats.count
							bsbrow.profit = 0 - mats.cost
							bsbrow.prof_xp = math.floor(bsbrow.profit * 100 / total_xp + 0.5) / 100
						else
							bsbrow.items = math.floor(items_hr_bsb)
							bsbrow.xp_hr = bsbrow.items * bs_total_xp * xp_boost

							local mats = getMats(i, bur_bars, {}, bsbrow.items)
							bsbrow.mats = mats.display
							bsbrow.mats_cost = mats.cost
							bsbrow.mats_count = mats.count
							bsbrow.profit = 0 - mats.cost
						end

						-- Urns
						local urns_used = 0
						local urn_cost = 0
						local urn_disp = '-'
						if urns > 0 then
							urns_used, urn_cost, urn_disp = getUrns(bsbrow.items * bs_total_xp, urnexquisite, i.level)
						end
						bsbrow.urns_used = urns_used -- Total number of urns 
						bsbrow.urn_disp = urn_disp -- urns required
						bsbrow.mats_cost = bsbrow.mats_cost + urn_cost -- add urn cost
						bsbrow.profit = bsbrow.profit - urn_cost -- subtract urn cost

						table.insert(forgingrows, bsbrow)
					end
				end

			end

		end
	end

	-- Print item rows
	if base_method ~= 'Smelting' then
		-- Sort/Filter rows to display
		if result == 'Most Profit' then
			-- 50 most Profitable
			table.sort(forgingrows, function(a,b)
				return a.profit > b.profit
			end)
			forgingrows = trimArray(forgingrows)
		elseif result == 'Fastest' then
			-- 50 fastest
			if has_target then
				table.sort(forgingrows, function(a,b)
					return a.time < b.time
				end)
			else
				table.sort(forgingrows, function(a,b)
					return a.xp_hr > b.xp_hr
				end)
			end
			forgingrows = trimArray(forgingrows)
		elseif result == 'Best (Profit + Speed)' then
			-- 50 based on speed & profit weighted
			table.sort(forgingrows, function(a,b)
				local a_weight = 0
				local b_weight = 0
				-- 1 hour valued at 10,000,000
				if has_target then
					a_weight = a.profit - a.time * time_value
					b_weight = b.profit - b.time * time_value
				else
					a_weight = a.profit + a.xp_hr / time_value
					b_weight = a.profit + b.xp_hr / time_value
				end

				return a_weight > b_weight
			end)
			forgingrows = trimArray(forgingrows)
		end

		for _,row in ipairs(forgingrows) do
			if not has_target then
				t:tag('tr')
					:tag('td')	:wikitext(row.img)							:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(row.name)															:done()
					:tag('td')	:wikitext(row.level)						:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(fnum(row.items))					:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(row.mats)							:css('text-align', 'center')	:attr('data-sort-value', row.mats_count)	:done()
					:IF(urns > 0)
						:tag('td')	:wikitext(row.urn_disp)					:css('text-align', 'center')	:attr('data-sort-value', row.urns_used)		:done()
					:END()
					:tag('td')	:wikitext(fnum(row.xp_hr))					:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(coins(row.mats_cost, 'coins'))	:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(coins(row.item_val, 'coins'))		:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(coins(row.profit, 'coins'))		:css('text-align', 'center')	:attr('data-sort-value', row.profit)		:done()
					:IF(row.ge_vol and row.ge_vol >= 0)
						:tag('td')	:wikitext(fnum(row.ge_vol))				:css('text-align', 'center')	:done()
					:ELSE()
						:tag('td')	:wikitext('-')	:addClass('table-na')	:css('text-align', 'center')	:attr('data-sort-value', row.ge_vol)		:done()
					:END()
				:done()
			else
				-- Row colors
				local tr_class = 'table-bg-yellow sortbottom'
				if row.level > target_lvl then
					tr_class = 'table-bg-red sortbottom'
				elseif row.level <= smith_level then
					tr_class = 'table-bg-green'
				end

				t:tag('tr'):addClass(tr_class)
					:tag('td')	:wikitext(row.img)							:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(row.name)															:done()
					:tag('td')	:wikitext(row.level)						:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(fnum(row.items))					:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(fnum(row.time))					:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(row.mats)							:css('text-align', 'center')	:attr('data-sort-value', row.mats_count)	:done()
					:IF(urns > 0)
						:tag('td')	:wikitext(row.urn_disp)					:css('text-align', 'center')	:attr('data-sort-value', row.urns_used)		:done()
					:END()
					:tag('td')	:wikitext(coins(row.mats_cost, 'coins'))	:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(coins(row.item_val, 'coins'))		:css('text-align', 'center')	:done()
					:tag('td')	:wikitext(coins(row.profit, 'coins'))		:css('text-align', 'center')	:attr('data-sort-value', row.profit)		:done()
					:tag('td')	:wikitext(coins(row.prof_xp, 'coins'))		:css('text-align', 'center')	:done()
					:IF(row.ge_vol and row.ge_vol >= 0)
						:tag('td')	:wikitext(fnum(row.ge_vol))				:css('text-align', 'center')	:done()
					:ELSE()
						:tag('td')	:wikitext('-')	:addClass('table-na')	:css('text-align', 'center')	:attr('data-sort-value', row.ge_vol)		:done()
					:END()
				:done()
			end
		end
	end

	local msg = mw.html.create('div')

	-- Add message of xp needed to reach target
	if has_target then
		local msgtxt = 'To train Smithing from '..fnum(smith_xp)..' experience (level '..smith_level..') to '..fnum(target_xp)..' experience (level '..target_lvl..'), '..fnum(remaining)..' experience is required.'
		msg:tag('p'):css({['font-size'] = "1.1em", ['font-weight'] = "bold"}):wikitext(msgtxt):done()
	end

	return tostring(msg)..tostring(t)
end

--[=[ getMats
-- Calculates and returns the required materials and their cost
-- Inputs:
--      metal		The data for the metal from the data module
--		barnum		The number of bars required to forge item
--		mats		The materials needed to forge current item
--      amount		Total number of itemas made
-- Returns:
--      Wikitext string of materials, the number needed and the price.
--]=]
function getMats( metal, barnum, mats, amount )
	local ret = ''
	local cost = 0
	local count = 0

	if amount == 0 then
		return { display = '-', cost = 0, count = 0 }
	end

	if barnum > 0 then
		ret = metal.img .. ' ' .. fnum( amount * barnum ) .. '<br>'
		cost = cost + metal.price * amount * barnum
		count = count + amount * barnum
	end

	local matnum = fnum( amount )
	if mats then
		for _,mat in ipairs(mats) do
			ret = ret .. '[[File:' .. mat .. '.png|link=' .. mat .. ']] ' .. matnum .. '<br>'
            local hasge, mat_ge = pcall(gemw._price, mat)
            if not hasge then
                mat_ge = 0
            end

			cost = cost + mat_ge * amount
			count = count + amount
		end
	end

	return { display = ret, cost = cost, count = count }
end

--[=[ trimArray
-- Trims an array to a given length
-- Inputs:
--      array		The array to be trimmed
-- Returns:
--      The array trimmed to a length of 50
--]=]
function trimArray(array)
	local len = table.getn(array)
	if len > 50 then
		for i=len, 50, -1 do
			array[i] = nil
		end
	end
	return array
end

--[=[ remainingExp
-- Finds and returns experiences and levels based on inputs
-- Inputs:
--      curLvl		The current level or 1
--		curXP		The current xp or 1
--      tgtLvl		The target level or 0
--		tgtXP		The target xp or 0
-- Returns:
--      current level,
--      current experience,
--      goal level,
--      goal experience,
--      experience remaining
--]=]
function remainingExp(curLvl, curXP, tgtLvl, tgtXP)
	local remaining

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

--[=[ getUrns
-- Calculates and returns the required urns and their cost
-- Inputs:
--		gainedXP	The amount of base XP gained
--		isExquisite	If exquisite urns are used
--		ilvl		The smithing level required to create the item
-- Returns:
--      urns used,
--		urn cost,
--		display text for the urns
--]=]
function getUrns(gainedXP, isExquisite, ilvl)
	local urns_used = 0
	local urn_cost = 0
	local urn_disp = '-'

	if isExquisite then
		local urn = data.urn_exquisite_smelt
		urns_used = math.ceil( gainedXP / urn.xp )
		urn_cost = urn.ge * urns_used
		urn_disp = urn.img .. ' ' .. fnum(urns_used)
	else
		for _, urn in ipairs(data.urn_types_smelt) do
			if urn.level >= ilvl then
				urns_used = math.ceil( gainedXP / urn.xp )
				urn_cost = urn.ge * urns_used
				urn_disp = urn.img .. ' ' .. fnum(urns_used)
				break
			end
		end
	end

	return urns_used, urn_cost, urn_disp
end

return p