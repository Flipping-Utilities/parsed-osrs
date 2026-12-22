require('strict')
require('Module:Mw.html extension')
local xp = require('Module:Experience').xp_at_level
local level = require('Module:Experience').level_at_xp
local yn = require('Module:Yesno')
local lang = mw.getContentLanguage()

local p = {}

local function fnum(x)
	if type(x) == 'number' then
		return lang:formatNum( tonumber(('%.2f'):format(x)) )
	end
	return x
end

local themes = {
	['Frozen'] = {1,2,3,4,5,6,7,8,9,10,11},
	['Abandoned 1'] = {12,13,14,15,16,17},
	['Furnished'] = {18,19,20,21,22,23,24,25,26,27,28,29},
	['Abandoned 2'] = {30,31,32,33,34,35},
	['Occult'] = {36,37,38,39,40,41,42,43,44,45,46,47},
	['Warped'] = {48,49,50,51,52,53,54,55,56,57,58,59,60},
}

local themes_lookup = {}
for theme,list in pairs(themes) do
	for _,item in ipairs(list) do
		themes_lookup[item] = theme
	end
end

function p.main(frame)
	local args = frame.args
	local params = p.parse_args(args)
	
	local msg = p.create_msg(params)
	local speed = p.create_speed(params)
	local farm, compare= p.create_farm(params,{})
	local rush, compare = p.create_rush(params,compare)
	local start, compare = p.create_start(params,compare)
	local all, compare = p.create_all(params,compare)
	local summary = p.create_summary(params,compare)
	
	local out = mw.html.create('div')
	out:node(msg)
		:tag('hr')
	out:node(speed)
		:tag('hr')
	out:node(summary)
		:tag('hr')
	out:node(farm)
		:tag('hr')
	out:node(rush)
		:tag('hr')
	out:node(start)
		:tag('hr')
	out:node(all)
	
	return out
end

function p.parse_args(args)
	
	local params = {}
	
	local dg_level = tonumber(args.dg_level) or 1
	local dg_xp = tonumber(args.dg_xp) or 1
	local target_lvl = tonumber(args.target_level) or 0
	local target_xp = tonumber(args.target_xp) or 0
	
	-- Levels and targets
	params.remaining = 0
	params.dg_level, params.dg_xp, params.target_lvl, params.target_xp, params.remaining = p.remainingExp(dg_level, dg_xp, target_lvl, target_xp)
	params.has_target = params.remaining > 0
	
	-- max floor
	params.max_floor = args.max_floor_toggle and tonumber(args.max_floor) or math.ceil(params.dg_level/2)
	
	-- is solo?
	params.is_solo = yn(args.is_solo) or false
	
	-- timing (all in minutes)
	params.small_time_full = tonumber(args.small_time_full) or 0
	params.small_time_fast = tonumber(args.small_time_fast) or 0
	params.medium_time_full = tonumber(args.medium_time_full) or 0
	params.medium_time_fast = tonumber(args.medium_time_fast) or 0
	params.large_time_full = tonumber(args.large_time_full) or 0
	params.large_time_fast = tonumber(args.large_time_fast) or 0
	params.hour_time = 60
	
	-- floor buffs
	params.floor_buff_recurrence = 5
	
	--floor completion 
	params.average_rooms_fraction = 0.5
	params.average_kills_fraction = 0.5
	
	-- fast or full?
	params.small_fast = select(2,p.simulate_floor(params,1,1,'small',0,params.average_rooms_fraction)) / params.small_time_fast
	params.small_full = select(2,p.simulate_floor(params,1,1,'small',0,1)) / params.small_time_full
	params.is_small_fast_better = params.small_fast > params.small_full
	params.small_rooms_fraction = params.is_small_fast_better and 1 or params.average_rooms_fraction
	params.small_time = params.is_small_fast_better and params.small_time_fast or params.small_time_full
	
	params.medium_fast = select(2,p.simulate_floor(params,1,1,'medium',0,params.average_rooms_fraction)) / params.medium_time_fast
	params.medium_full = select(2,p.simulate_floor(params,1,1,'medium',0,1)) / params.medium_time_full
	params.is_medium_fast_better = params.medium_fast > params.medium_full
	params.medium_rooms_fraction = params.is_medium_fast_better and 1 or params.average_rooms_fraction
	params.medium_time = params.is_medium_fast_better and params.medium_time_fast or params.medium_time_full
	
	params.large_fast = select(2,p.simulate_floor(params,1,1,'large',0,params.average_rooms_fraction)) / params.large_time_fast
	params.large_full = select(2,p.simulate_floor(params,1,1,'large',0,1)) / params.large_time_full
	params.is_large_fast_better = params.large_fast > params.large_full
	params.large_rooms_fraction = params.is_large_fast_better and 1 or params.average_rooms_fraction
	params.large_time = params.is_large_fast_better and params.large_time_fast or params.large_time_full
	
	return params	
end

function p.simulate_floor(params,floor_num,level,size,floor_buffs,average_rooms_fraction)
	
	local floor_xp = floor_num * 100
	local level_xp = math.ceil(60*math.exp(0.05*level))
	local base_xp = floor_xp + level_xp
	
	size = tostring(size):lower()
	local size_mod_vals = {
		['small'] = 0,
		['medium'] = 2.5,
		['large'] = 5,
	}
	local size_mod = size_mod_vals[size] or 0
	
	local function rooms_mod_vals(rooms_fraction,size)
		local rooms_mod_size_vals = {
			['small'] = 0.6,
			['medium'] = 1.1,
			['large'] = 3.6,
		}
		local low_limit = 0
		local low_value = 0
		local high_limit = 1
		local high_value = rooms_mod_size_vals[size]
		if rooms_fraction <= low_limit then 
			return low_value
		elseif rooms_fraction >= high_limit then
			return high_value
		end
		return (rooms_fraction - low_limit) / (high_limit - low_limit) * (high_value - low_value) + low_value
	end
	average_rooms_fraction = average_rooms_fraction or params.average_rooms_fraction
	local rooms_mod = rooms_mod_vals(average_rooms_fraction,size)
	
	local difficulty_mod_group = 0.2
	local difficulty_mod_solo = {
		['small'] = 0.75,
		['medium'] = 1.5,
		['large'] = 3.0,
	}
	local difficulty_mod = params.is_solo and difficulty_mod_solo[size] or difficulty_mod_group
	
	local function kills_mod_vals(kills_fraction,size)
		local kills_mod_size_vals = {
			['small'] = 0.1,
			['medium'] = 0.2,
			['large'] = 0.3,
		}
		local low_limit = 0
		local low_value = -0.1
		local high_limit = 0.8
		local high_value = kills_mod_size_vals[size]
		if kills_fraction <= low_limit then 
			return low_value
		elseif kills_fraction >= high_limit then
			return high_value
		end
		return (kills_fraction - low_limit) / (high_limit - low_limit) * (high_value - low_value) + low_value
	end
	local average_kills_fraction = params.average_kills_fraction
	local kills_mod = kills_mod_vals(average_kills_fraction,size)
	
	local complexity_mod = 0
	
	local floor_buff_magnitude = 0.25
	local floor_buffs_mod = math.floor(floor_buffs/params.floor_buff_recurrence) * floor_buff_magnitude
	if tostring(size):lower()~='large' then
		floor_buffs_mod = 0
	end
	
	local deaths_mod = 0
	
	local total_mod = (1 + size_mod + rooms_mod + difficulty_mod + kills_mod + floor_buffs_mod) * (1 + complexity_mod) * (1 + deaths_mod)
	
	local total_xp = math.floor(base_xp * total_mod)
	
	return base_xp, total_mod, total_xp
	
end

function p.create_table(data,options)
	
	options = options or {}
	local average = options.average and '<br>(average)' or ''
	
	local tab = mw.html.create('table')
		:addClass('wikitable sortable sticky-header')
	
	local header_row = tab:tag('tr')
		:tag('th')
			:wikitext('Strategy')
		:done()
		:tag('th')
			:wikitext('Floor base XP'..average)
		:done()
		:tag('th')
			:wikitext('Floor XP Modifier'..average)
		:done()
		:tag('th')
			:wikitext('Floor total XP'..average)
		:done()
		:tag('th')
			:wikitext('Floor time in minutes'..average)
		:done()
		:tag('th')
			:wikitext('XP per hour'..average)
		:done()
	:done()
	
	for _,item in ipairs(data) do
		local datum_row = tab:tag('tr')
			:tag('td')
				:wikitext(item.strat)
			:done()
			:tag('td')
				:wikitext(item.base)
			:done()
			:tag('td')
				:wikitext(item.mod)
			:done()
			:tag('td')
				:wikitext(item.total)
			:done()
			:tag('td')
				:wikitext(item.time)
			:done()
			:tag('td')
				:wikitext(item.xp_per_hour)
			:done()
		:done()
	end
	
	return tab
	
end

function p.create_msg(params)
	
	local msg = mw.html.create('div')

	-- Add message of xp needed to reach target
	if params.has_target then
		local msgtxt = 'To train Dungeoneering from '..fnum(params.dg_xp)..' experience (level '..params.dg_level..') to '..fnum(params.target_xp)..' experience (level '..params.target_lvl..'), '..fnum(params.remaining)..' experience is required.'
		msg:tag('dt')
			:wikitext('Target')
		:done()
		:tag('div')
			:wikitext(msgtxt)
		:done()
	end
	
	return msg
	
end

function p.create_speed(params)
	
	local msg = mw.html.create('div')
	:tag('dt')
		:wikitext('Fast or Full?')
	:done()
	:tag('div')
		:wikitext('For the floor completion times specified, the average floor multiplier per minute is given by the table below.')
	:done()
	:tag('table')
		:addClass('wikitable')
		:tag('caption')
			:wikitext('Average floor multiplier per minute')
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Size')
			:done()
			:tag('th')
				:wikitext('Fast')
			:done()
			:tag('th')
				:wikitext('Full')
			:done()
			:tag('th')
				:wikitext('Ratio')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext('Small')
			:done()
			:tag('td')
				:addClassIf(params.is_small_fast_better,'production-selected')
				:wikitext(fnum(params.small_fast*100)..'%')
			:done()
			:tag('td')
				:addClassIf(not params.is_small_fast_better,'production-selected')
				:wikitext(fnum(params.small_full*100)..'%')
			:done()
			:tag('td')
				:wikitext('x '..lang:formatNum( tonumber(('%.3f'):format(params.small_fast / params.small_full)) ))
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext('Medium')
			:done()
			:tag('td')
				:addClassIf(params.is_medium_fast_better,'production-selected')
				:wikitext(fnum(params.medium_fast*100)..'%')
			:done()
			:tag('td')
				:addClassIf(not params.is_medium_fast_better,'production-selected')
				:wikitext(fnum(params.medium_full*100)..'%')
			:done()
			:tag('td')
				:wikitext('x '..lang:formatNum( tonumber(('%.3f'):format(params.medium_fast / params.medium_full)) ))
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext('Large')
			:done()
			:tag('td')
				:addClassIf(params.is_large_fast_better,'production-selected')
				:wikitext(fnum(params.large_fast*100)..'%')
			:done()
			:tag('td')
				:addClassIf(not params.is_large_fast_better,'production-selected')
				:wikitext(fnum(params.large_full*100)..'%')
			:done()
			:tag('td')
				:wikitext('x '..lang:formatNum( tonumber(('%.3f'):format(params.large_fast / params.large_full)) ))
			:done()
		:done()
	:done()
	:tag('div')
		:wikitext('All further strategies in this calculator use the optimal value from the table above when determining whether to complete a floor fast, or full. ')
		:wikitext('The exceptions are the Rush to N strategies, which always do fast completion for small floors, since those optimise for most overall XP, not just the XP of the small floors. ')
	:done()

	return msg
	
end

function p.create_farm(params,compare)
	
	compare = compare or {}
	
	-- Small farm: for when you really cannot find groups, smalls might be faster. 
	local small_farm = {
		strat = ('Farm %s (small)'):format(params.max_floor)
	}
	local farm_base, farm_mod, farm_xp = p.simulate_floor(params,params.max_floor,params.dg_level,'small',0,params.small_rooms_fraction)
	small_farm.base = fnum(farm_base)
	small_farm.mod = fnum(farm_mod*100)..'%'
	small_farm.total = fnum(farm_xp)
	small_farm.time = fnum(params.small_time)
	small_farm.xp_per_hour = fnum( math.floor(params.hour_time / params.small_time * farm_xp))
	
	-- Medium farm: for when you really cannot find groups, mediums might be faster. 
	local medium_farm = {
		strat = ('Farm %s (medium)'):format(params.max_floor)
	}
	local farm_base, farm_mod, farm_xp = p.simulate_floor(params,params.max_floor,params.dg_level,'medium',0,params.medium_rooms_fraction)
	medium_farm.base = fnum(farm_base)
	medium_farm.mod = fnum(farm_mod*100)..'%'
	medium_farm.total = fnum(farm_xp)
	medium_farm.time = fnum(params.medium_time)
	medium_farm.xp_per_hour = fnum( math.floor(params.hour_time / params.medium_time * farm_xp))
	
	-- Large farm, need to worry about floor buffs, and changing them between runs
	local theme = themes_lookup[params.max_floor]
	local floors_in_theme = 0
	for _,floor_num in ipairs(themes[theme]) do
		if floor_num <= params.max_floor then
			floors_in_theme = floors_in_theme + 1
		end
	end
	local large_farm_data = {}
	local floor_buffs = 0
	local tally_base, tally_mod, tally_xp, tally_time = 0, 0, 0, 0
	for i=1,params.max_floor do
		local item = {
			strat = ('Farm %s: run %s'):format(params.max_floor,i)
		}
		if i <= floors_in_theme then
			floor_buffs = floor_buffs + 1
		end
		local base, mod, xp = p.simulate_floor(params,params.max_floor,params.dg_level,'large',floor_buffs,params.large_rooms_fraction)
		item.base = fnum(base)
		item.mod = fnum(mod*100)..'%'
		item.total = fnum(xp)
		item.time = fnum(params.large_time)
		item.xp_per_hour = fnum( math.floor(params.hour_time / params.large_time * xp))
		large_farm_data[i] = item
		
		tally_base = tally_base + base
		tally_mod = tally_mod + mod
		tally_xp = tally_xp + xp
		tally_time = tally_time + params.large_time
	end
	local large_farm = {
		strat = ('Farm %s (large)'):format(params.max_floor)
	}
	large_farm.base = fnum(tally_base/params.max_floor)
	large_farm.mod = fnum((tally_mod/params.max_floor)*100)..'%'
	large_farm.total = fnum(tally_xp/params.max_floor)
	large_farm.time = fnum(tally_time/params.max_floor)
	large_farm.xp_per_hour = fnum( math.floor(params.hour_time / tally_time * tally_xp))
	
	-- Overview table is simple vs complex
	local farm_data = {
		small_farm,
		medium_farm,
		large_farm,
	}
	local tab1 = p.create_table(farm_data,{average=true})
	for _,item in ipairs(farm_data) do
		table.insert(compare,item)
	end
	
	-- Detailed table is each of the runs in the complex farm
	local tab2 = p.create_table(large_farm_data)
	
	-- HTML output to allow a combination of paragraphs of text, and tables
	local out = mw.html.create('div')
		:tag('dt')
			:wikitext('Farm strategy')
		:done()
		:node(tab1)
		:tag('div')
			:wikitext(('In the Farm strategy, only floor %s is completed at a constant size on high complexity with no deaths, no size penalty, a 50%% completion rate for and monster kills, and a side rooms completed as per the "Fast or Full" section above. '):format(params.max_floor))
			:wikitext(('At the small floor size, this gives an average XP per hour of \'\'\'%s\'\'\', or at a medium size this gives an average XP per hour of \'\'\'%s\'\'\'. '):format(small_farm.xp_per_hour,medium_farm.xp_per_hour))
			:wikitext('When farming large floors, the stacking [[floor buffs]] should be considered. ')
			:wikitext(('Floor %s is in the %s theme, and under these conditions %s of these floors can be ticked off to give floor buffs. '):format(params.max_floor,theme,floors_in_theme))
			:wikitext(('This can give the +10%% XP boost for large floors up to \'\'\'%s\'\'\' times, increasing the overall XP rate until the floor buffs reset. '):format(math.floor(floors_in_theme/params.floor_buff_recurrence)))
			:wikitext(('These floor buffs increase the overall XP per hour to \'\'\'%s\'\'\'. '):format(large_farm.xp_per_hour))
			:wikitext('To see what the XP is for each floor of this strategy, expand the link below. ')
		:done()
		:tag('div')
			:addClass('mw-collapsible mw-collapsed')
			:attr('data-expandtext', ('Click here to show each floor of the %s strategy'):format(large_farm.strat))
			:attr('data-collapsetext', 'Hide this table')
			:node(tab2)
		:done()
		:tag('div')
			:addClass('clear-template clear-both')
			:css('clear','both')
		:done()
		
	return out, compare
	
end

function p.create_rush(params,compare)
	
	compare = compare or {}
	
	-- Need to know how many floors to rush
	local theme = themes_lookup[params.max_floor]
	local floors_in_theme = 0
	for _,floor_num in ipairs(themes[theme]) do
		if floor_num <= params.max_floor then
			floors_in_theme = floors_in_theme + 1
		end
	end
	local rush_N_min = params.floor_buff_recurrence - floors_in_theme%params.floor_buff_recurrence
	local rush_N_max = params.max_floor - floors_in_theme
	local rush_N = {}
	for i = rush_N_min, rush_N_max, params.floor_buff_recurrence do
		table.insert(rush_N,i)
	end
	
	-- Repeat the calculations for each possible N
	local rush_overview = {}
	local rush_data = {}
	for i,N in ipairs(rush_N) do
		
		-- Rush strategy is N in sequence then all max
		local rush_N_data = {}
		local floor_buffs = 0
		local tally_base, tally_mod, tally_xp, tally_time = 0, 0, 0, 0
		for j=1,params.max_floor do
			local size = 'large'
			local floor_time = params.large_time
			local floor_num = params.max_floor
			local average_rooms_fraction = params.large_rooms_fraction
			if j<=N then
				size = 'small'
				floor_time = params.small_time_fast
				floor_num = j
				average_rooms_fraction = params.average_rooms_fraction
			end
			if j<=(N+floors_in_theme) then
				floor_buffs = floor_buffs + 1
			end
			local item = {
				strat = ('Rush to %s: Floor %s'):format(N,floor_num)
			}
			local base, mod, xp = p.simulate_floor(params,floor_num,params.dg_level,size,floor_buffs,average_rooms_fraction)
			item.base = fnum(base)
			item.mod = fnum(mod*100)..'%'
			item.total = fnum(xp)
			item.time = fnum(floor_time)
			item.xp_per_hour = fnum( math.floor(params.hour_time / floor_time * xp))
			rush_N_data[j] = item
		
			tally_base = tally_base + base
			tally_mod = tally_mod + mod
			tally_xp = tally_xp + xp
			tally_time = tally_time + floor_time
		end
		local rush_average = {
			strat = ('Rush to %s'):format(N)
		}
		rush_average.base = fnum(tally_base/params.max_floor)
		rush_average.mod = fnum((tally_mod/params.max_floor)*100)..'%'
		rush_average.total = fnum(tally_xp/params.max_floor)
		rush_average.time = fnum(tally_time/params.max_floor)
		rush_average.xp_per_hour = fnum( math.floor(params.hour_time / tally_time * tally_xp))
		
		rush_data[i] = rush_N_data
		rush_overview[i] = rush_average
	end
	
	-- Overview table
	local tab1 = p.create_table(rush_overview,{average=true})
	for _,item in ipairs(rush_overview) do
		table.insert(compare,item)
	end
	
	-- HTML output to allow a combination of paragraphs of text, and tables
	local out = mw.html.create('div')
		:tag('dt')
			:wikitext('Rush to N strategy')
		:done()
		:tag('div')
			:wikitext(('In the Rush to N strategies, a number of floors are completed quickly at a small size, to gain [[floor buffs]] which will give the later floor %s runs a higher XP modifier. '):format(params.max_floor))
			:wikitext(('Floor %s is in the %s theme, and under these conditions %s of these floors can be ticked off to give [[floor buffs]]. '):format(params.max_floor,theme,floors_in_theme))
			:wikitext(('Since floor buffs are given for every %s floors ticked off, this means that rushing floors should only be done if the number of floors that are rushed will bring the total number of floor buffs to a multiple of %s. '):format(params.floor_buff_recurrence, params.floor_buff_recurrence))
			:wikitext(('Under these conditions, the list of acceptable numbers of floors to rush is: %s. '):format(table.concat(rush_N,', ')))
		:done()
		:node(tab1)
		:tag('div')
			:wikitext('Rushing more floors increases the number of floor buffs available to the farmed floors, but takes time that would otherwise be spent farming those floors. ')
			:wikitext('Therefore the exact relationship between the different rush numbers depends heavily on which floors are available, how many floors are in the highest floor\'s theme, and espeically on the speed at which both small and large floors can be completed. ')
			:wikitext('For each rush number, the XP is for each floor of that strategy can be seen by expanding one of the links below.')
		:done()
		
		-- each expandable table
		for i,N in ipairs(rush_N) do
			local sub_tab = p.create_table(rush_data[i])
			out:tag('div')
				:addClass('mw-collapsible mw-collapsed')
				:attr('data-expandtext', ('Click here to show each floor of the %s strategy'):format(rush_overview[i].strat))
				:attr('data-collapsetext', 'Hide this table')
				:node(sub_tab)
			:done()
			:tag('div')
				:addClass('clear-template clear-both')
				:css('clear','both')
			:done()
		end
		
	return out, compare
	
end

function p.create_start(params,compare)
	
	compare = compare or {}
	
	-- Need to know where to start
	local theme = themes_lookup[params.max_floor]
	local floors_in_theme = 0
	for _,floor_num in ipairs(themes[theme]) do
		if floor_num <= params.max_floor then
			floors_in_theme = floors_in_theme + 1
		end
	end
	local start_N_max = params.max_floor - math.ceil(floors_in_theme/params.floor_buff_recurrence)*params.floor_buff_recurrence + 1
	local start_N = {}
	for i = start_N_max, 2, -params.floor_buff_recurrence do
		table.insert(start_N,i)
	end
	
	-- Repeat the calculations for each possible N
	local start_overview = {}
	local start_data = {}
	for i,N in ipairs(start_N) do
		
		-- Start strategy is N in sequence then all max
		local start_N_data = {}
		local floor_buffs = 0
		local floor_num = N-1
		local tally_base, tally_mod, tally_xp, tally_time = 0, 0, 0, 0
		for j=1,params.max_floor do
			if floor_num<params.max_floor then
				floor_buffs = floor_buffs + 1
				floor_num = floor_num + 1
			end
			local item = {
				strat = ('Start at %s: Floor %s'):format(N,floor_num)
			}
			local base, mod, xp = p.simulate_floor(params,floor_num,params.dg_level,'large',floor_buffs,params.large_rooms_fraction)
			item.base = fnum(base)
			item.mod = fnum(mod*100)..'%'
			item.total = fnum(xp)
			item.time = fnum(params.large_time)
			item.xp_per_hour = fnum( math.floor(params.hour_time / params.large_time * xp))
			start_N_data[j] = item
		
			tally_base = tally_base + base
			tally_mod = tally_mod + mod
			tally_xp = tally_xp + xp
			tally_time = tally_time + params.large_time
		end
		local start_average = {
			strat = ('Start at %s'):format(N)
		}
		start_average.base = fnum(tally_base/params.max_floor)
		start_average.mod = fnum((tally_mod/params.max_floor)*100)..'%'
		start_average.total = fnum(tally_xp/params.max_floor)
		start_average.time = fnum(tally_time/params.max_floor)
		start_average.xp_per_hour = fnum( math.floor(params.hour_time / tally_time * tally_xp))
		
		start_data[i] = start_N_data
		start_overview[i] = start_average
	end
	
	-- Overview table
	local tab1 = p.create_table(start_overview,{average=true})
	for _,item in ipairs(start_overview) do
		table.insert(compare,item)
	end
	
	-- HTML output to allow a combination of paragraphs of text, and tables
	local out = mw.html.create('div')
		:tag('dt')
			:wikitext('Start at N strategy')
		:done()
		:tag('div')
			:wikitext(('In the Start at N strategies, instead of only farming the highest available floor, a number of floors in previous themes are also completed at a large size, to gain [[floor buffs]] which will give the later floor %s runs a higher XP modifier. '):format(params.max_floor))
			:wikitext(('Floor %s is in the %s theme, and under these conditions %s of these floors can be ticked off to give [[floor buffs]]. '):format(params.max_floor,theme,floors_in_theme))
			:wikitext(('Since floor buffs are given for every %s floors ticked off, this means that starting at a lower floor should only be done if the number of additional floors  will bring the total number of floor buffs to a multiple of %s. '):format(params.floor_buff_recurrence, params.floor_buff_recurrence))
			:wikitext(('Under these conditions, the list of acceptable numbers of floors to start at is: %s. '):format(table.concat(start_N,', ')))
			:wikitext('Start at 1 is never included in this list, as it is identical to the All strategy shown below. ')
		:done()
		:node(tab1)
		:tag('div')
			:wikitext('Starting at an earlier floor increases the number of floor buffs available to the farmed floors, but those floors have a lower base XP than if only farming the highest available floor. ')
			:wikitext('Therefore the exact relationship between the different start numbers depends heavily on how many floor buffs can be gained, against the lower base XP. ')
			:wikitext('For each start number, the XP is for each floor of that strategy can be seen by expanding one of the links below.')
		:done()
		
		-- each expandable table
		for i,N in ipairs(start_N) do
			local sub_tab = p.create_table(start_data[i])
			out:tag('div')
				:addClass('mw-collapsible mw-collapsed')
				:attr('data-expandtext', ('Click here to show each floor of the %s strategy'):format(start_overview[i].strat))
				:attr('data-collapsetext', 'Hide this table')
				:node(sub_tab)
			:done()
			:tag('div')
				:addClass('clear-template clear-both')
				:css('clear','both')
			:done()
		end
		
	return out, compare
	
end

function p.create_all(params,compare)
	
	compare = compare or {}
	
	-- All strategy is just each floor in sequence
	local all_data = {}
	local tally_base, tally_mod, tally_xp, tally_time = 0, 0, 0, 0
	for i=1,params.max_floor do
		local item = {
			strat = ('All: Floor %s'):format(i)
		}
		local base, mod, xp = p.simulate_floor(params,i,params.dg_level,'large',i)
		item.base = fnum(base)
		item.mod = fnum(mod*100)..'%'
		item.total = fnum(xp)
		item.time = fnum(params.large_time)
		item.xp_per_hour = fnum( math.floor(params.hour_time / params.large_time * xp))
		all_data[i] = item
		
		tally_base = tally_base + base
		tally_mod = tally_mod + mod
		tally_xp = tally_xp + xp
		tally_time = tally_time + params.large_time
	end
	local all_average = {
		strat = ('All %s'):format(params.max_floor)
	}
	all_average.base = fnum(tally_base/params.max_floor)
	all_average.mod = fnum((tally_mod/params.max_floor)*100)..'%'
	all_average.total = fnum(tally_xp/params.max_floor)
	all_average.time = fnum(tally_time/params.max_floor)
	all_average.xp_per_hour = fnum( math.floor(params.hour_time / tally_time * tally_xp))
	
	-- Optimised strategy is that instead of doing each floor in a theme, you always do the 
	-- highest floor in the theme, but the same number of times
	local all_optimised_data = {}
	local tally_base, tally_mod, tally_xp, tally_time = 0, 0, 0, 0
	for i=1,params.max_floor do
		local theme = themes_lookup[i]
		local max_in_theme = math.min(math.max(unpack(themes[theme])),params.max_floor)
		local item = {
			strat = ('All: Floor %s'):format(max_in_theme)
		}
		local base, mod, xp = p.simulate_floor(params,max_in_theme,params.dg_level,'large',i)
		item.base = fnum(base)
		item.mod = fnum(mod*100)..'%'
		item.total = fnum(xp)
		item.time = fnum(params.large_time)
		item.xp_per_hour = fnum( math.floor(params.hour_time / params.large_time * xp))
		all_optimised_data[i] = item
		
		tally_base = tally_base + base
		tally_mod = tally_mod + mod
		tally_xp = tally_xp + xp
		tally_time = tally_time + params.large_time
	end
	local all_optimised_average = {
		strat = ('All %s (optimised)'):format(params.max_floor)
	}
	all_optimised_average.base = fnum(tally_base/params.max_floor)
	all_optimised_average.mod = fnum((tally_mod/params.max_floor)*100)..'%'
	all_optimised_average.total = fnum(tally_xp/params.max_floor)
	all_optimised_average.time = fnum(tally_time/params.max_floor)
	all_optimised_average.xp_per_hour = fnum( math.floor(params.hour_time / tally_time * tally_xp))
	
	-- Overview table is all vs optimised
	local all = {
		all_average,
		all_optimised_average,
	}
	local tab1 = p.create_table(all,{average=true})
	for _,item in ipairs(all) do
		table.insert(compare,item)
	end
	
	-- each run in the all strategy
	local tab2 = p.create_table(all_data)
	
	-- each run in the optimised strategy
	local tab3 = p.create_table(all_optimised_data)
	
	-- HTML output to allow a combination of paragraphs of text, and tables
	local out = mw.html.create('div')
		:tag('dt')
			:wikitext('All strategy')
		:done()
		:node(tab1)
		:tag('div')
			:wikitext(('In the All strategy, Each floor from 1 to %s is completed in sequence at a large size on high complexity with no deaths, no size penalty, and a 50 completion rate for side rooms and monster kills. '):format(params.max_floor))
			:wikitext('This ticks off every floor to give the maximum amount of [[floor buffs]]. ')
			:wikitext(('This can give the +10 XP boost for large floors up to %s times, with the higher values present on the higher floor numbers. '):format(math.floor(params.max_floor/params.floor_buff_recurrence)))
			:wikitext(('This gives an averge XP per hour of \'\'\'%s\'\'\'. '):format(all_average.xp_per_hour))
			:wikitext('To see what the XP is for each floor of this strategy, expand the link below.')
		:done()
		:tag('div')
			:addClass('mw-collapsible mw-collapsed')
			:attr('data-expandtext', ('Click here to show each floor of the %s strategy'):format(all_average.strat))
			:attr('data-collapsetext', 'Hide this table')
			:node(tab2)
		:done()
		:tag('div')
			:addClass('clear-template clear-both')
			:css('clear','both')
		:done()
		:tag('div')
			:wikitext('There is one optimisation that can be made. ')
			:wikitext('Since completing any floor in a theme will tick off one of the floors in that theme for a floor buff, slightly more XP can be obtained by only completing the highest floor in each theme, for the number of times there are available floors in that theme. ')
			:wikitext(('This optimisation gives an averge XP per hour of \'\'\'%s\'\'\', however it comes at the time cost of needing to exit and re-enter after every floor (not included in this result). '):format(all_optimised_average.xp_per_hour))
			:wikitext('To see what the XP is for each floor of this optimised strategy, expand the link below.')
		:done()
		:tag('div')
			:addClass('mw-collapsible mw-collapsed')
			:attr('data-expandtext', ('Click here to show each floor of the %s strategy'):format(all_optimised_average.strat))
			:attr('data-collapsetext', 'Hide this table')
			:node(tab3)
		:done()
		:tag('div')
			:addClass('clear-template clear-both')
			:css('clear','both')
		:done()
		
	return out, compare
	
end

function p.create_summary(params,compare)
	
	local tab1 = p.create_table(compare,{average=true})
	
	local default_index = 3
	local default_strat = compare[default_index].strat
	local default_xp = lang:parseFormattedNumber(compare[default_index].xp_per_hour)
	local default_total = lang:parseFormattedNumber(compare[default_index].total)
	local best_strat = ''
	local worst_strat = ''
	local best_xp = 0
	local worst_xp = 200000000
	for _,item in ipairs(compare) do
		if lang:parseFormattedNumber(item.xp_per_hour) > best_xp then
			best_strat = item.strat
			best_xp = lang:parseFormattedNumber(item.xp_per_hour)
		end
		if lang:parseFormattedNumber(item.xp_per_hour) < worst_xp then
			worst_strat = item.strat
			worst_xp = lang:parseFormattedNumber(item.xp_per_hour)
		end
	end
	local best_increase = fnum((best_xp / default_xp - 1) * 100)..'%'
	local worst_increase = fnum((worst_xp / default_xp - 1) * 100)..'%'
	
	local floors_to_target = params.remaining / default_total
	local hours_to_target = params.remaining / default_xp
	
	local out = mw.html.create('div')
		:tag('dt')
			:wikitext('Summary')
		:done()
		:tag('div')
			:wikitext(('This calculator shows a total of %s different strategies across 4 categories for the given level information. '):format(#compare))
			:wikitext('These strategies can be very dependent on the floor completion times supplied. ')
			:wikitext('For an explanation and analysis of these strategies, see further down this calculator output. ')
			:tag('table')
				:addClass('wikitable')
				:tag('tr')
					:tag('th')
						:wikitext('Case')
					:done()
					:tag('th')
						:wikitext('Strategy')
					:done()
					:tag('th')
						:wikitext('XP per hour')
					:done()
					:tag('th')
						:wikitext('Comparison to default')
					:done()
				:done()
				:tag('tr')
					:tag('td')
						:wikitext('Default')
					:done()
					:tag('td')
						:wikitext(default_strat)
					:done()
					:tag('td')
						:wikitext(fnum(default_xp))
					:done()
					:tag('td')
						:addClass('table-na')
						:wikitext('-')
					:done()
				:done()
				:tag('tr')
					:tag('td')
						:wikitext('Best')
					:done()
					:tag('td')
						:wikitext(best_strat)
					:done()
					:tag('td')
						:wikitext(fnum(best_xp))
					:done()
					:tag('td')
						:wikitext(best_increase)
					:done()
				:done()
				:tag('tr')
					:tag('td')
						:wikitext('Worst')
					:done()
					:tag('td')
						:wikitext(worst_strat)
					:done()
					:tag('td')
						:wikitext(fnum(worst_xp))
					:done()
					:tag('td')
						:wikitext(worst_increase)
					:done()
				:done()
			:done()
		:done()
	
	if params.has_target then 
		out:tag('div')
			:wikitext(('To reach the target specified above using the default strategy of \'\'\'%s\'\'\', it will take %s floors, which will take %s hours. '):format(default_strat,fnum(floors_to_target),fnum(hours_to_target)))
			:wikitext('This does not take into account unlocking new floors or reaching a higher level before reaching the target.  ')
		:done()
	end
	out:tag('div')
		:addClass('mw-collapsible mw-collapsed')
		:attr('data-expandtext', 'Click here to show each compared strategy')
		:attr('data-collapsetext', 'Hide this table')
		:node(tab1)
	:done()
	:tag('div')
		:addClass('clear-template clear-both')
		:css('clear','both')
	:done()
	
	return out
	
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
function p.remainingExp(curLvl, curXP, tgtLvl, tgtXP)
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


return p