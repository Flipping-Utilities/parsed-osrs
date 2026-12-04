local p = {}

local function trim(value)
	return mw.text.trim(tostring(value or ''))
end

local function readNumber(value, description)
	local text = trim(value)

	-- Allow numbers with thousands separators.
	text = text:gsub(',', '')

	local number = tonumber(text)

	if not number
		or number ~= number
		or number == math.huge
		or number == -math.huge then
		error('Invalid number for ' .. description .. ': ' .. text)
	end

	return number
end

local function formatNumber(value, decimals)
	local rounded = tonumber(
		string.format('%.' .. decimals .. 'f', value)
	)

	return mw.getContentLanguage():formatNum(rounded)
end

local function dominates(candidate, current)
	if candidate == current then
		return false
	end

	local noDearer = candidate.gpxp <= current.gpxp
	local noSlower = candidate.xphr >= current.xphr

	local strictlyCheaper = candidate.gpxp < current.gpxp
	local strictlyFaster = candidate.xphr > current.xphr

	return noDearer
		and noSlower
		and (strictlyCheaper or strictlyFaster)
end

local function betterChoice(candidate, best)
	if candidate.gpxp ~= best.gpxp then
		return candidate.gpxp < best.gpxp
	end

	if candidate.xphr ~= best.xphr then
		return candidate.xphr > best.xphr
	end

	return candidate.name < best.name
end

local function findAlternative(current, rows)
	local best = nil

	for _, candidate in ipairs(rows) do
		if dominates(candidate, current) then
			if not best or betterChoice(candidate, best) then
				best = candidate
			end
		end
	end

	return best
end

function p.table(frame)
	local args = frame.args
	local mode = string.lower(trim(args.mode))

	if mode == '' then
		mode = 'cost'
	end

	if mode ~= 'cost' and mode ~= 'gp' then
		error('Unknown mode. Use mode=cost or mode=gp.')
	end

	local groupSize = mode == 'gp' and 3 or 4
	local lastIndex = 0

	for key in pairs(args) do
		local index = tonumber(key)

		if index
			and index >= 1
			and index == math.floor(index)
			and index > lastIndex then
			lastIndex = index
		end
	end

	if lastIndex == 0 then
		error('No rows supplied.')
	end

	if lastIndex % groupSize ~= 0 then
		if mode == 'gp' then
			error('Each row needs: Name | GP/XP | XP/hr.')
		else
			error('Each row needs: Name | Total cost | XP | XP/hr.')
		end
	end

	local rows = {}

	for index = 1, lastIndex, groupSize do
		local name = trim(args[index])

		if name == '' then
			error('Missing name at argument ' .. index .. '.')
		end

		local row = {
			name = name
		}

		if mode == 'gp' then
			-- Accept positive costs or negative expenditure.
			-- Internally, lower positive cost per XP is better.
			row.gpxp = math.abs(readNumber(
				args[index + 1],
				name .. ' GP/XP'
			))

			row.xphr = readNumber(
				args[index + 2],
				name .. ' XP/hr'
			)
		else
			row.cost = readNumber(
				args[index + 1],
				name .. ' total cost'
			)

			row.xp = readNumber(
				args[index + 2],
				name .. ' XP'
			)

			row.xphr = readNumber(
				args[index + 3],
				name .. ' XP/hr'
			)

			if row.cost < 0 then
				error(name .. ': total cost must not be negative.')
			end

			if row.xp <= 0 then
				error(name .. ': XP must be greater than zero.')
			end

			row.gpxp = row.cost / row.xp
		end

		if row.xphr <= 0 then
			error(name .. ': XP/hr must be greater than zero.')
		end

		table.insert(rows, row)
	end

	local output = {
		'{| class="wikitable sortable"',
		'! Method'
	}

	if mode == 'cost' then
		table.insert(output, '! Total cost')
		table.insert(output, '! XP')
	end

	table.insert(output, '! XP/hr')
	table.insert(output, '! GP/XP')
	table.insert(output, '! Efficiency')

	for _, row in ipairs(rows) do
		local best = findAlternative(row, rows)

		table.insert(output, '|-')
		table.insert(output, '| ' .. mw.text.nowiki(row.name))

		if mode == 'cost' then
			table.insert(
				output,
				'| data-sort-value="' .. row.cost .. '" | '
					.. formatNumber(row.cost, 0)
			)

			table.insert(
				output,
				'| data-sort-value="' .. row.xp .. '" | '
					.. formatNumber(row.xp, 0)
			)
		end

		table.insert(
			output,
			'| data-sort-value="' .. row.xphr .. '" | '
				.. formatNumber(row.xphr, 0)
		)

		table.insert(
			output,
			'| data-sort-value="' .. row.gpxp .. '" | '
				.. formatNumber(row.gpxp, 2)
		)

		if best then
			table.insert(
				output,
				'| data-sort-value="1" | Better alternative: '
					.. mw.text.nowiki(best.name)
			)
		else
			table.insert(
				output,
				'| data-sort-value="0" | No strictly better alternative'
			)
		end
	end

	table.insert(output, '|}')

	return table.concat(output, '\n')
end

return p