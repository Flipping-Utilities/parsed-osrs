local p = {}
local exg = require('Module:Exchange')._price
local curr = require('Module:Currency')
local lang = mw.getContentLanguage()

local tablets_data = mw.loadData('Module:Magic tablet calculator/data')

function get_rune_name(_r)
	return string.upper(string.sub(_r,0,1)) .. string.lower(string.sub(_r, 2)) .. ' rune'
end

function get_rune_gep(_r)
	return exg(get_rune_name(_r))
end

function coins(x)
	return curr._amount(x, 'coins')
end

function get_lectern_info(_x)
	local x = string.lower(_x or '')
	if x == 'all' then
		return { speed=3, tier=3, type='all' }
	end
	if x == 'oak' then
		return { speed=6, tier=0, type='oak' }
	end
	if x == 'eagle' or x == 'demon' then
		return { speed=5, tier=1, type=x }
	end
	if x == 'teak eagle' or x == 'teak demon' then
		return { speed=4, tier=2, type=string.gsub(x,'teak ','') }
	end
	if x == 'mahogany eagle' or x == 'mahogany demon' then
		return { speed=3, tier=3, type=string.gsub(x,'mahogany ','') }
	end
	return { speed=6, tier=0, type='oak' }
end

function get_staff_info(_x)
	local x = string.lower(_x or '')
	local staff_map = {
		none = 0,
		['single-rune staff'] = 1,
		['double-rune staff'] = 2,
		['mystical staff'] = 3,
		['elemental battlestaff'] = 4
	}
	return staff_map[x] or 0
end

function can_make_tablet_with_lectern(tab, lec)
	-- if the tablet's type is all then it can be made on all lecterns
	if tab == 'all' then
		return true
	end
	-- if the lectern's type is all then we are ignoring lectern requirements
	if lec == 'all' then
		return true
	end
	-- otherwise the types have to match
	return lec == tab
end

-- map elemental staves to what they provide: {name, {runes}}
local elestaves = {
	{ -- single element
		{'air', {'air'}},
		{'water', {'water'}},
		{'earth', {'earth'}},
		{'fire', {'fire'}},
	},
	{ -- two-element combinations
		{'lava', {'earth', 'fire'}},
		{'steam', {'water', 'fire'}},
		{'mud', {'water', 'earth'}}
	},
	{ -- three-element combinations
		{'mystical', {'water', 'earth', 'fire'}}
	},
	{ -- four-element combinations
		{'elemental', {'air', 'water', 'earth', 'fire'}}
	}
}
function copyarray(t)
	local out = {}
	for i,v in ipairs(t) do
		out[i] = v
	end
	return out
end
function add_tablet_data(all_data, info, tablet)
	-- pre-calc checks for if we are including this tablet in the output
	
	-- magic level
	if tablet.level > info.level then
		return
	end
	-- unlock requirement
	if tablet.req then
		if not info[tablet.req] then
			return
		end
	end
	-- lectern tier
	if tablet.tier > info.lectern.tier then
		return
	end
	-- lectern type
	if not can_make_tablet_with_lectern(tablet.type, info.lectern.type) then
		return
	end
	
	--passed all checks, we are adding this tablet
	local data = {
		name=tablet.name,
		level=tablet.level,
		xp=tablet.xp,
		runes=copyarray(tablet.runes),
		geprice=exg(tablet.name),
		runecost=0,
		staff='na'
	}
	local runecost = {}
	for _,r in ipairs(tablet.runes) do
		runecost[r[1]] = r[2] * get_rune_gep(r[1])
	end
	local beststaff = {'na', 0}
	local saved_temp
	if runecost.law and info.lawstaff then
		saved_temp = 0.1 * runecost.law
		if saved_temp > beststaff[2] then
			beststaff = {'law', saved_temp}
		end
	end
	if runecost.nature and info.naturestaff then
		saved_temp = 0.1 * runecost.nature
		if saved_temp > beststaff[2] then
			beststaff = {'nature', saved_temp}
		end
	end
	if info.elestaff > 0 then
		for _,st in ipairs(elestaves[info.elestaff]) do
			saved_temp = 0
			for _,ele in ipairs(st[2]) do
				saved_temp = saved_temp + (runecost[ele] or 0)
			end
			if saved_temp > beststaff[2] then
				beststaff = { st[1], saved_temp }
			end
		end
	end
	local runecost_sum = 0
	for _,r in pairs(runecost) do
		runecost_sum = runecost_sum + r
	end
	data.staff = beststaff[1]
	data.runecost = runecost_sum - beststaff[2] + exg('Soft clay')
	data.profit = data.geprice - data.runecost
	table.insert(all_data, data)
end

function sort_table(a,b)
	-- default is a<b
	-- sort by profit, in descending order
	return a.profit > b.profit
end

function calculate_data(info)
	local data = {}
	for _,tablet in ipairs(tablets_data) do
		-- function allows us to return out of it to skip adding to the data table
		-- since we don't have a continue keyword
		add_tablet_data(data, info, tablet)
	end
	table.sort(data, sort_table)
	return data
end


function link_tab(tab)
	local tab_page = tab
	local tab_name = string.gsub(tab, ' %(item%)', '')
	return string.format('[[File:%s.png|link=%s|%s]] [[%s|%s]]', tab_page, tab_page, tab_name, tab_page, tab_name)
end

function link_runes(runes, staff)
	function check_staff(rune, staff)
		local map = {
			elemental = {air=0,water=0,earth=0,fire=0},
			mystical = {air=1,water=0,earth=0,fire=0},
			lava = {air=1,water=1,earth=0,fire=0},
			steam = {air=1,water=0,earth=1,fire=0},
			mud = {air=1,water=0,earth=0,fire=1},
		}
		if rune == staff then
			if rune == 'law' or rune == 'nature' then
				return 0.9
			else
				return 0
			end
		end
		if map[staff] then
			if map[staff][rune] then
				return map[staff][rune]
			end
		end
		return 1
	end
	function l_rune(ri)
		local amt = ri[2]
		local stf = check_staff(ri[1], staff)
		if stf == 0 then
			return nil
		end
		amt = amt * stf
		local rname = get_rune_name(ri[1])
		return string.format('%s [[File:%s.png|link=%s]]', amt, rname, rname)
	end
	
	
	local out = {}
	for _,r in ipairs(runes) do
		table.insert(out, l_rune(r))
	end
	return table.concat(out, '<br>')
end

local staff_link_map = {
	mystical = 'Mystical staff',
	elemental = 'Elemental battlestaff',
	law = 'Law staff',
	nature = 'Nature staff'
}

function link_staff(staff)
	local sname
	if staff == 'na' then
		return ''
	end
	if staff_link_map[staff] then
		sname = staff_link_map[staff]
	else
		sname = 'Mystic '..staff..' staff'
	end
	return string.format('[[File:%s.png|link=%s]]', sname, sname)
end

function make_table(data)
	local t = mw.html.create('table')
	t	:addClass('wikitable sticky-header sortable align-center-2 align-right-3 align-right-4 align-center-5 align-right-6 align-right-7 align-right-8 align-right-9 align-right-10')
		:tag('tr')
			:tag('th')
				:wikitext('Tablet')
			:done()
			:tag('th')
				:wikitext('Level')
			:done()
			:tag('th')
				:wikitext('XP')
			:done()
			:tag('th')
				:wikitext('Runes')
			:done()
			:tag('th')
				:wikitext('Staff')
			:done()
			:tag('th')
				:wikitext('Tablet GEP')
			:done()
			:tag('th')
				:wikitext('Runes GEP')
			:done()
			:tag('th')
				:wikitext('Profit')
			:done()
			:tag('th')
				:wikitext('Profit per hour')
			:done()
			:tag('th')
				:wikitext('XP per hour')
			:done()
	for _,tab in ipairs(data) do
		local tr = t:tag('tr')
		tr	:tag('td')
				:wikitext(link_tab(tab.name))
				:attr('data-sort-value', tab.name)
			:done()
			:tag('td')
				:wikitext(tab.level)
				:attr('data-sort-value', tab.level)
			:done()
			:tag('td')
				:wikitext(tab.xp)
				:attr('data-sort-value', tab.xp)
			:done()
			:tag('td')
				:wikitext(link_runes(tab.runes, tab.staff))
			:done()
			:tag('td')
				:wikitext(link_staff(tab.staff))
				:attr('data-sort-value', tab.staff)
			:done()
			:tag('td')
				:wikitext(coins(tab.geprice))
				:attr('data-sort-value', tab.geprice)
			:done()
			:tag('td')
				:wikitext(coins(tab.runecost))
				:attr('data-sort-value', tab.runecost)
			:done()
			:tag('td')
				:wikitext(coins(tab.profit))
				:attr('data-sort-value', tab.profit)
			:done()
			:tag('td')
				:wikitext(coins(tab.profit * data.meta.tabsperhour))
				:attr('data-sort-value', tab.profit * data.meta.tabsperhour)
			:done()
			:tag('td')
				:wikitext(lang:formatNum(tab.xp * data.meta.tabsperhour))
				:attr('data-sort-value', tab.xp * data.meta.tabsperhour)
			:done()
	end
	return t
end

function p._main(args)
	local info = {
		lectern = get_lectern_info(args.lectern),
		level = tonumber(args.magic) or 99,
		menaphos = args.menaphos == 'true',
		lunar = args.lunar == 'true',
		ancients = args.ancients == 'true',
		mazcab = args.mazcab == 'true',
		bonestopeaches = args.bonestopeaches == 'true',
		elestaff = get_staff_info(args.elestaff),
		lawstaff = args.lawstaff == 'true',
		naturestaff = args.naturestaff == 'true'
	}
	local data = calculate_data(info)
	data.meta = {tabsperhour = math.floor(6000 / (26*info.lectern.speed + 6)*26) } --TODO input to alter that
	mw.logObject(data)
	local unlocked = {}
	if info.menaphos then
		table.insert(unlocked, 'Menaphos teleports')
	end
	if info.lunar then
		table.insert(unlocked, 'Lunar teleports')
	end
	if info.ancients then
		table.insert(unlocked, 'Ancient teleport tablets ability')
	end
	if info.mazcab then
		table.insert(unlocked, 'Mazcab teleport')
	end
	if info.bonestopeaches then
		table.insert(unlocked, 'Bones to peaches')
	end
	if #unlocked == 0 then
		unlocked = {'none of the unlockable tablets'}
	end
	local staves = {}
	if info.elestaff == 1 then
		table.insert(staves, '[[File:Mystic air staff.png|link=Mystic air staff]][[File:Mystic water staff.png|link=Mystic water staff]][[File:Mystic earth staff.png|link=Mystic earth staff]][[File:Mystic fire staff.png|link=Mystic fire staff]] [[Elemental staves|Single-element staves]]')
	elseif info.elestaff == 2 then
		table.insert(staves, '[[File:Mystic lava staff.png|link=Mystic lava staff]][[File:Mystic mud staff.png|link=Mystic mud staff]][[File:Mystic steam staff.png|link=Mystic steam staff]] [[Elemental staves|Double-element staves]]')
	elseif info.elestaff == 3 then
		table.insert(staves, '[[File:Mystical staff (65).png|link=Mystical staff]] [[Mystical staff]]')
	elseif info.elestaff == 4 then
		table.insert(staves, '[[File:Elemental battlestaff.png|link=Elemental battlestaff]] [[Elemental battlestaff]]')
	end
	if info.lawstaff then
		table.insert(staves, '[[File:Law staff.png|link=Law staff]] [[Law staff]]')
	end
	if info.naturestaff then
		table.insert(staves, '[[File:Nature staff.png|link=Nature staff]] [[Nature staff]]')
	end
	if #staves == 0 then
		staves = {'no staves'}
	end
	local intro = {
		'Input information:',
		string.format('\n* [[File:%s lectern icon.png|link=%s lectern]] [[%s lectern]]', args.lectern, args.lectern, args.lectern),
		'\n*Unlocked: ', table.concat(unlocked, ', '),
		'\n* Staves considered: ', table.concat(staves, ', '),
		'\n* Assumes making ', lang:formatNum(data.meta.tabsperhour), ' tablets per hour - using a [[monkey butler]] to fetch 26 clay at a time, taking 6 ticks between inventories of 26',
		'\n'
	}
	if string.lower(args.lectern) == 'all' then
		intro[2] = '\n* Ignoring lectern requirements'
	end
	return table.concat(intro, '') .. tostring(make_table(data))
end

function p.main(frame)
	return p._main(frame:getParent().args)
end


return p