local p = {}
local cursedsort = require('Module:Cursedsort')
local perks = mw.loadData('Module:Perk calculator/perk')
local mats = mw.loadData('Module:Perk calculator/mats')

local function parseMat(ord, arr, mat, gizmo)
	local infos = mats[mat]
	if infos then
		for _, info in ipairs(infos) do
			local perk = info.perk
			if perks[perk][gizmo] then
				local vals = info[gizmo] or info
				-- intentional repackage
				table.insert(arr, { perk = perk, fixed = vals.fixed, rand = vals.rand })
				if not ord._contains[perk] then
					ord._contains[perk] = true
					table.insert(ord.perks, perk)
				end
			end
		end
	end
end

local function getrng(x)
	return math.random(0, x-1)
end

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	local inv_level = tonumber(args.level) or 120
	local t = mw.site.stats.edits + mw.site.stats.pages + os.time() + math.floor(os.clock() * 1000000000)
	math.randomseed(t)
	local ret = {}
	local gizmo = string.lower(args.gizmo or 'weapon')
	local sims = tonumber(args.sims) or 1

	local perksAvailable = {}
	local perkOrder = {
		_contains = {},
		perks = {}
	}
	for _, direction in ipairs({'middle', 'top', 'left', 'right', 'bottom'}) do
		parseMat(perkOrder, perksAvailable, args[direction], gizmo)
	end
	-- mw.logObject(perksAvailable)

	local function retApp(x)
		if sims == 1 then
			table.insert(ret, x)
		end
	end

	local perks_tally = {}
	local no_perks = 0
	local inv_val
	for _ = 1, sims do
		local rng = math.floor(inv_level/2) + 20
		inv_val = getrng(rng)+getrng(rng)+getrng(rng)+getrng(rng)+getrng(rng)

		retApp(
			string.format('1 %s gizmo for [ %s, %s, %s, %s, %s ] at level %s Invention\n* Your invent value this time is %s',
			gizmo, args.top, args.left, args.middle, args.right, args.bottom, inv_level, inv_val)
		)

		if inv_val < inv_level then
			retApp('** As this is below your invention level, we set it to that')
			inv_val = inv_level
		end

		local perk_values = {}
		-- calculate perk values
		for _, perk in ipairs(perksAvailable) do
			local d = perk.fixed + getrng(perk.rand)
			if perk_values[perk.perk] then
				perk_values[perk.perk] = perk_values[perk.perk] + d
			else
				perk_values[perk.perk] = d
			end
		end
		--mw.logObject(perk_values)
		-- reorganise into a sortable array, calculate ranks
		local perk_array = {}
		for _, perk in ipairs(perkOrder.perks) do
			local v = perk_values[perk]
			local rank = 0
			for j,u in ipairs(perks[perk].thresholds) do
				if v >= u then
					rank = j
				else
					break
				end
			end
			table.insert(perk_array, {perk, v, rank, perks[perk].values[rank] or 0})
		end
		-- monkaS
		cursedsort(perk_array, function (a,b) return a[4] - b[4] end)

		-- printout
		if sims == 1 then
			retApp('* The rolled perk values are:')
			for i = #perk_array, 1, -1 do
				local v = perk_array[i]
				retApp(string.format('** %s: %s (rank %s)', v[1], v[2], v[3]))
			end
		end
		local ord = 'First'
		local generated_perks = {}
		for i=#perk_array,1,-1 do
			local v = perk_array[i]
			if v[3] > 0 then
				local pdata = perks[v[1]]
				if inv_val >= pdata.values[v[3]] and not (#generated_perks == 1 and pdata.doubleslot) then
					table.insert(generated_perks, v)
					inv_val = inv_val - pdata.values[v[3]]
					if sims == 1 then
						retApp(string.format('* %s perk is %s %s', ord, v[1], v[3]))
						retApp(string.format('** Invent value is reduced by %s to %s', pdata.values[v[3]], inv_val))
						if pdata.doubleslot then
							retApp('* This is a double slot perk, so we end')
							break
						end
					end
					if #generated_perks == 1 then
						ord = 'Second'
					elseif #generated_perks == 2 then
						break
					end
				end

			end
		end

		if #generated_perks == 0 then
			retApp('Failed to generate a perk in this gizmo')
			no_perks = no_perks + 1
		else
			local s1, s2 = '',''
			local key = string.format('%s %s', generated_perks[1][1], generated_perks[1][3])
			if #generated_perks == 2 then
				if sims == 1 then
					s1 = ' and '
					s2 = generated_perks[2][1] .. ' ' .. generated_perks[2][3]
				end
				key = string.format('%s/%s %s', key, generated_perks[2][1], generated_perks[2][3])
			end
			retApp(string.format('Generated perks are %s %s%s%s', generated_perks[1][1], generated_perks[1][3], s1, s2))
			if perks_tally[key] then
				perks_tally[key] = perks_tally[key] + 1
			else
				perks_tally[key] = 1
			end
		end
	end
	if sims == 1 then
		return table.concat(ret, '\n')
	else
		local perk_tally_2 = {}
		for i,v in pairs(perks_tally) do
			table.insert(perk_tally_2, { i, v })
		end
		cursedsort(perk_tally_2, function(a,b) return b[2]-a[2] end)
		local out = mw.html.create('table')
		out:addClass('wikitable align-center-2 align-right-3 align-right-4')
			:tag('tr')
				:tag('th'):wikitext('Perk combo'):done()
				:tag('th'):wikitext('Frequency'):done()
				:tag('th'):wikitext('Percent of sims'):done()
				:tag('th'):wikitext('Percent of successful gizmos'):done()
		out:tag('tr')
				:tag('td'):wikitext('No perk'):done()
				:tag('td'):wikitext(no_perks):done()
				:tag('td'):wikitext(no_perks/sims*100):done()
				:tag('td'):addClass('table-na'):wikitext('-'):done()
		local no_perk_sims = sims - no_perks
		for _, v in ipairs(perk_tally_2) do
			out:tag('tr')
					:tag('td'):wikitext(v[1]):done()
					:tag('td'):wikitext(v[2]):done()
					:tag('td'):wikitext(v[2]/sims*100):done()
					:tag('td'):wikitext(v[2]/no_perk_sims*100):done()

		end
		return string.format('%s %s gizmos for [ %s, %s, %s, %s, %s ] at level %s Invention\n',
			sims, gizmo, args.top, args.left, args.middle, args.right, args.bottom, inv_level) .. tostring(out)
	end
end

return p