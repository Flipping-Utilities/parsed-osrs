-- <pre>

local p = {}
require('Module:Mw.html extension')
local gep = require('Module:Exchange')._price
local coins = require('Module:Coins')._amount
local yn = require('Module:Yesno')
local pt = require('Module:Paramtest')
local tooltip = require('Module:Tooltip')
local plink = require('Module:Plink')

local combo_runes = {
	['mist rune'] = { 'air rune', 'water rune' },
	['dust rune'] = { 'air rune', 'earth rune' },
	['smoke rune'] = { 'air rune', 'fire rune' },
	['mud rune'] = { 'water rune', 'earth rune' },
	['steam rune'] = { 'water rune', 'fire rune' },
	['lava rune'] = { 'earth rune', 'fire rune' }
}

-- The order of this table is used for the ordering of staffs displayed
-- name: the name of the staffs
-- runes: a table of the runes that the staff provides
-- fraction_saved: the fraction by which the rune cost is reduced. If not given, assumes 1.
local staffs = {
	-- standard one-element staffs
	{name = 'Staff of air', runes = { 'air rune' } },
	{name = 'Staff of water', runes = { 'water rune' } },
	{name = 'Staff of earth', runes = { 'earth rune' } },
	{name = 'Staff of fire', runes = { 'fire rune' } },
	{name = 'Air battlestaff', runes = { 'air rune' } },
	{name = 'Water battlestaff', runes = { 'water rune' } },
	{name = 'Earth battlestaff', runes = { 'earth rune' } },
	{name = 'Fire battlestaff', runes = { 'fire rune' } },
	{name = 'Mystic air staff', runes = { 'air rune' } },
	{name = 'Mystic water staff', runes = { 'water rune' } },
	{name = 'Mystic earth staff', runes = { 'earth rune' } },
	{name = 'Mystic fire staff', runes = { 'fire rune' } },
	{name = 'Staff of limitless air', runes = { 'air rune' } },
	{name = 'Staff of limitless water', runes = { 'water rune' } },
	{name = 'Staff of limitless earth', runes = { 'earth rune' } },
	{name = 'Staff of limitless fire', runes = { 'fire rune' } },
	
	-- misc single elements
	{name = 'Mindspike (air)', runes = { 'air rune' } },
	{name = 'Armadyl battlestaff', runes = { 'air rune' } },
	{name = 'Avernic wand', runes = { 'air rune' } },
	{name = 'Bat staff', runes = { 'air rune' } },
	{name = 'Mindspike (water)', runes = { 'water rune' } },
	{name = 'Tome of frost', runes = { 'water rune' } },
	{name = 'Penguin staff', runes = { 'water rune' } },
	{name = 'Mindspike (earth)', runes = { 'earth rune' } },
	{name = 'Earthborne staff', runes = { 'earth rune' } },
	{name = 'Wolf staff', runes = { 'earth rune' } },
	{name = 'Mindspike (fire)', runes = { 'fire rune' } },
	{name = 'Camel staff', runes = { 'fire rune' } },
	{name = 'Dragon staff', runes = { 'fire rune' } },
	
	-- standard two-element staffs
	{name = 'Mud battlestaff', runes = { 'water rune', 'earth rune' } },
	{name = 'Steam battlestaff', runes = { 'water rune', 'fire rune' } },
	{name = 'Lava battlestaff', runes = { 'earth rune', 'fire rune' } },
	{name = 'Mystic mud staff', runes = { 'water rune', 'earth rune' } },
	{name = 'Mystic steam staff', runes = { 'water rune', 'fire rune' } },
	{name = 'Mystic lava staff', runes = { 'earth rune', 'fire rune' } },
	{name = 'Staff of limitless mud', runes = { 'water rune', 'earth rune' } },
	{name = 'Staff of limitless steam', runes = { 'water rune', 'fire rune' } },
	{name = 'Staff of limitless lava', runes = { 'earth rune', 'fire rune' } },
	
	-- misc two-element staffs
	{name = 'Mudborne staff', runes = { 'water rune', 'earth rune' } },
	{name = 'Elemental battlestaff', runes = { 'air rune', 'water rune', 'earth rune', 'fire rune'} },

	-- other
	{name = 'Avernic of frost', runes = { 'air rune', 'water rune' } }, -- pseudo-staff made of mainhand and offhand
	{name = 'Nature staff', runes = { 'nature rune' }, fraction_saved = 0.1 },
	{name = 'Law staff', runes = { 'law rune' }, fraction_saved = 0.1 },
	
	-- mtx shown last
	{name = 'Lightning staff', runes = { 'air rune' } },
	{name = 'Mystical staff', runes = {'water rune', 'earth rune', 'fire rune'} },
	
}

local staff_subsets = {
	['Avernic of frost'] = { 'Avernic wand', 'Tome of frost' },
}

local non_rune_items = {
	['unpowered orb'] = true,
	['banana'] = true,
	['soft clay'] = true,
	['polypore spore'] = true,
}

function p.main(frame)
	_G.frame = frame
	local args = frame:getParent().args
	local runes = {}
	for i=1,10 do
		if not args['Rune'..i] then
			break
		end
		
		local rune = string.lower(args['Rune'..i])
		
		if not non_rune_items[rune] then
		    rune = rune..' rune'
		end
		    
		local num = tonumber(args['Rune'..i..'num'] or 1)
		table.insert(runes,{rune,num})
	end
	local no_staff = args.nostaff ~= nil
	local show_profit = yn(args.tablet)
	local sold_name = pt.default_to(args.sold_name, mw.title.getCurrentTitle().subpageText)

	return p._main(runes,no_staff,show_profit,sold_name)
end

function p._main(runes,no_staff,show_profit,sold_name)
	local cols = show_profit and 3 or 2
	local ret = mw.html.create('table')
					:addClass('wikitable inventory-image')
					:tag('tr')
						:tag('th')
							:wikitext('Input')
						:done()
						:tag('th')
							:wikitext('Cost')
						:done()
						:IF(show_profit)
							:tag('th')
								:wikitext('Profit')
							:done()
						:END()
					:done()
					:tag('tr')
						:tag('td')
							:wikitext(make_pics(runes))
						:done()
						:tag('td')
							:wikitext(coins(total_price(runes)))
						:done()
						:IF(show_profit)
							:tag('td')
								:wikitext(show_profit and (coins(gep(sold_name)-total_price(runes))))
							:done()
						:END()
					:done()

	local combos_used = {}
	for i, v in pairs(combo_runes) do
		local amtused = 0
		local tblcopy = copytbl(runes)
		for _, w in ipairs(v) do
			for j, x in ipairs(tblcopy) do
				if w == x[1] then
					table.remove(tblcopy,j)
					if x[2] > amtused then
						amtused = x[2]
					end
				end
			end
		end
		if amtused > 0 then
			table.insert(tblcopy,1,{i, amtused})
			table.insert(combos_used,tblcopy)
		end
	end
	if #combos_used > 0 then
		ret:tag('tr')
			:tag('th')
				:attr('colspan',cols)
				:wikitext('Combo runes')
			:done()
		:done()
		for _, v in ipairs(combos_used) do
			ret:tag('tr')
				:tag('td')
					:wikitext(make_pics(v))
				:done()
				:tag('td')
					:wikitext(coins(total_price(v)))
				:done()
				:IF(show_profit)
					:tag('td')
						:wikitext(show_profit and (coins(gep(sold_name)-total_price(v))))
					:done()
				:END()
			:done()
		end
	end

	local staffs_used = {}
	for i, v in ipairs(staffs) do
		local isused = false
		local tblcopy = copytbl(runes)
		for _, w in ipairs(v.runes) do
			for j, x in ipairs(tblcopy) do
				if w == x[1] then
				    isused = true
				    if v.fraction_saved == 1 or v.fraction_saved == nil then
					    table.remove(tblcopy,j)
					else
					    new_amnt = tblcopy[j][2] * (1 - (v.fraction_saved or 0))
					   tblcopy[j] = { tblcopy[j][1], new_amnt }
					end
				end
			end
		end
		if isused then
			table.insert(tblcopy,{v.name, 0})
			table.insert(staffs_used,tblcopy)
		end
	end
	
	-- combine rows of staffs that provide the same runes
	local function runecompare(tab1,tab2)
		if type(tab1)~='table' or type(tab2)~='table' then 
			return false
		elseif #tab1 ~= #tab2 then
			return false
		else
			for i = 1,#tab1-1 do --last entry is the staff
				if tab1[i][1]~=tab2[i][1] then
					return false
				elseif tab1[i][2]~=tab2[i][2] then
					return false
				end
			end
		end
		return true
	end
	
	local staffs_used_combined = {}
	for i,v in ipairs(staffs_used) do
		local duplicate = false
		for j,w in ipairs(staffs_used_combined) do
			if runecompare(v,w) then
				duplicate = true
				table.insert(w[#w],v[#v])
				break
			end
		end
		if not duplicate then
			local v_combined = copytbl(v)
			v_combined[#v_combined] = {v_combined[#v_combined]}
			table.insert(staffs_used_combined,v_combined)
		end
	end
	
	-- remove a staff when a subset of it is present
	for i,v in ipairs(staffs_used_combined) do
		local staffs = v[#v]
		local to_remove = {}
		for j,w in ipairs(staffs) do
			local subset = staff_subsets[w[1]]
			if subset then
				for k,x in ipairs(subset) do
					for l,y in ipairs(staffs) do
						if x==y[1] then
							table.insert(to_remove,j)
						end
					end
				end
			end
		end
		if #to_remove > 0 then
			table.sort(to_remove,function(a,b) return a>b end)
			for _,item in ipairs(to_remove) do
				table.remove(staffs,item)
			end
		end
	end
	
	if #staffs_used_combined > 0 and not no_staff then
		ret:tag('tr')
			:tag('th')
				:attr('colspan',cols)
				:wikitext('[[Elemental staves|Staves]]')
			:done()
		:done()
		for _, v in ipairs(staffs_used_combined) do
			ret:tag('tr')
				:tag('td')
					:wikitext(make_pics(v))
				:done()
				:tag('td')
					:wikitext(coins(total_price(v)))
				:done()
				:IF(show_profit)
					:tag('td')
						:wikitext(show_profit and (coins(gep(sold_name)-total_price(v))))
					:done()
				:END()
			:done()
		end
	end
	return ret
end

function copytbl(tbl)
	local ret = {}
	for _, v in ipairs(tbl) do
		table.insert(ret,v)
	end
	return ret
end

function make_pics(runes)
	local ret = {}
	for _, v in ipairs(runes) do
		if type(v[1])=='table' then
			table.insert(ret,make_staffpics(v))
		else
			if v[2] > 0 then
				table.insert(ret,'<sup>'..v[2]..'</sup>')
			end
			table.insert(ret,'[[File:'..v[1]..'.png|link='..v[1]..']]')
		end
	end
	return table.concat(ret)
end

function make_staffpic(staff,formatfun)
	if staff_subsets[staff[1]] then
		local subset = ''
		for i, v in ipairs(staff_subsets[staff[1]]) do
			if i~=1 then 
				subset = subset .. ' + '
			end
			subset = subset .. formatfun(v)
		end
		return subset
	else
		return formatfun(staff[1])
	end
end

function make_staffpics(stafflist)
	if #stafflist==0 then
		return ''
	end
	
	local first = make_staffpic(stafflist[1],plink._plinkp) -- no text
	if #stafflist==1 then
		return first
	end
	
	local ret = {}
	for i, v in ipairs(stafflist) do
		table.insert(ret,make_staffpic(v,plink._plink)) -- has text
	end
	
	local tt = mw.html.create('span')
		:wikitext(' ')
		:node(tooltip._span{ name = stafflist[1][1], alt = 'Alternatives'})
		:node(tooltip._div{ name = stafflist[1][1], content = table.concat(ret,'<br>') })
	
	return first .. tostring(tt)
	
end

function total_price(runes)
	local ret = 0
	for _, v in ipairs(runes) do
		if type(v[2])=='number' and v[2] > 0 then
			ret = ret + gep(v[1]) * v[2]
		end
	end
	return ret
end

return p