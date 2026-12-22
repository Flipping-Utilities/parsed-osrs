local p = {}
local perks = {
	['Cautious'] = {
		{ 45, 35 }
	},
	['Blunted'] = {
		{ 40, 30 },
		{ 70, 30 },
		{ 120, 30 },
		{ 155, 30 },
		{ 195, 30 }
	},
	['Equilibrium'] = {
		{ 55, 40 },
		{ 115, 90 },
		{ 220, 175 }
	},
	['Precise'] = {
		{ 50, 35 },
		{ 80, 65 },
		{ 130, 120 },
		{ 170, 160 },
		{ 210, 195 }
	},
	['Flanking'] = {
		{ 40, 30 },
		{ 140, 110 },
		{ 210, 180 }
	}
}
local mats = {
	['Precise'] = {
		['Cautious'] = { 12, 44 },
		['Blunted'] = { 12, 45 },
		['Equilibrium'] = { 9, 33 },
		['Precise'] = { 9, 32 },
		['Flanking'] = { 9, 32 },
	},
	['Armadyl'] = {
		['Precise'] = { 44, 8 },
		
	}
}

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	local inv_level = tonumber(args.level) or 120
	local num_precise = tonumber(args.precise) or 5
	local inv_val = 0
	local t = mw.site.stats.edits + mw.site.stats.pages + os.time() + math.floor(os.clock() * 1000000000)
	math.randomseed(t)
	local ret = {
		'Random seed is '..t..'\n'
	}
	for i=1,5 do
		inv_val = inv_val + math.random(0, math.floor(inv_level/2) + 20)
	end
	table.insert(ret, string.format('Weapon gizmo for %s Precise components at level %s Invention\n* Your invent value this time is %s', num_precise, inv_level, inv_val) )
	if inv_val < inv_level then
		table.insert(ret, '** As this is below your invention level, we set it to that')
		inv_val = inv_level
	end
	table.insert(ret, '* The rolled perk values are:')
	local perk_values = {}
	for k,v in pairs(mats.Precise) do
		local val = v[1] * num_precise
		for i=1,num_precise do
			val = val + math.random(0, v[2])
		end
		rank = 0
		for i,v in ipairs(perks[k]) do
			if val > v[1] then
				rank = rank + 1
			else
				break
			end
		end
		table.insert(perk_values, { k, val, rank, perks[k][rank][2] })
	end
	table.sort(perk_values, function(a,b) return a[4] > b[4] end)
	for i,v in ipairs(perk_values) do
		table.insert(ret, string.format('** %s: %s (rank %s)', v[1], v[2], v[3]))
	end
	
	local perks_generated = {}
	for i,v in ipairs(perk_values) do
		if v[3] > 0 then
			local pdata = perks[v[1]][v[3]]
			if inv_val >= pdata[2] then
				table.insert(perks_generated, {v[1], v[3]})
				inv_val = inv_val - pdata[2]
				local ord = 'First'
				if #perks_generated == 2 then
					ord = 'Second'
				end
				table.insert(ret, string.format('* %s perk is %s %s', ord, v[1], v[3]))
				table.insert(ret, string.format('* Invent value reduced by %s; it is now %s', pdata[2], inv_val))
			end
			if #perks_generated >= 2 then
				break
			end
		end
	end
	if #perks_generated == 0 then
		table.insert(ret, 'You failed to generate any perks')
	else
		local s1, s2 = '',''
		if #perks_generated >= 2 then
			s1 = ' and '
			s2 = perks_generated[2][1]..' '..perks_generated[2][2]
		end
		table.insert(ret, string.format('Thus you generated a gizmo with %s %s%s%s', perks_generated[1][1], perks_generated[1][2], s1, s2))
	end
	
	return table.concat(ret, '\n')
end

return p