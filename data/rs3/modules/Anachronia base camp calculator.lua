local lang = mw.language.getContentLanguage()

local p = {}

local resource_names = { 'Wood', 'Vines', 'Leaves', 'Hides', 'Stone', 'Clay' }

local targets = {
	['Town Hall Tier 2'] = { 20000, 20000, 0, 0, 20000, 0 },
	['Town Hall Tier 3'] = { 70000, 70000, 0, 0, 70000, 0 },
	['Storehouse Tier 1'] = { 0, 3000, 0, 3000, 3000, 0 },
	['Storehouse Tier 2'] = { 0, 22000, 0, 22000, 22000, 0 },
	['Storehouse Tier 3'] = { 0, 75000, 0, 75000, 75000, 0 },
	['Sleeping Quarters Tier 1'] = { 10000, 0, 10000, 10000, 0, 0 },
	['Sleeping Quarters Tier 2'] = { 65000, 0, 65000, 65000, 0, 0 },
	['Sleeping Quarters Tier 3'] = { 130000, 0, 130000, 130000, 0, 0 },
	['Spa Tier 1'] = { 7500, 0, 7500, 0, 0, 7500 },
	['Spa Tier 2'] = { 60000, 0, 60000, 0, 0, 60000 },
	['Spa Tier 3'] = { 120000, 0, 120000, 0, 0, 120000 },
	['Hunter Lodge Tier 1'] = { 7500, 0, 7500, 7500, 0, 0 },
	['Hunter Lodge Tier 2'] = { 60000, 0, 60000, 60000, 0, 0 },
	['Hunter Lodge Tier 3'] = { 120000, 0, 120000, 120000, 0, 0 },
	['Slayer Lodge Tier 1'] = { 0, 7500, 0, 0, 7500, 7500 },
	['Slayer Lodge Tier 2'] = { 0, 60000, 0, 0, 60000, 60000 },
	['Slayer Lodge Tier 3'] = { 0, 120000, 0, 0, 120000, 120000 },
	['Player Lodge Tier 1'] = { 0, 12000, 0, 12000, 0, 12000 },
	['Player Lodge Tier 2'] = { 0, 75000, 0, 75000, 0, 75000 },
	['Player Lodge Tier 3'] = { 0, 150000, 0, 150000, 0, 150000 },
	['Bank Chest'] = { 500, 0, 0, 0, 500, 0 },
	['Lodestone'] = { 0, 0, 0, 0, 150, 150 },
	['Bait Box Tier 1'] = { 500, 0, 0, 500, 0, 0 },
	['Bait Box Tier 2'] = { 5000, 0, 0, 5000, 0, 0 },
	['Bait Box Tier 3'] = { 100000, 0, 0, 100000, 0, 0 },
	['Deposit Box'] = { 30000, 0, 0, 0, 30000, 0 },
	['Small Dinosaur Pen'] = { 1000, 1000, 0, 0, 1000, 0 },
	['Medium Dinosaur Pen'] = { 25000, 25000, 0, 0, 25000, 0 },
	['Large Dinosaur Pen'] = { 75000, 75000, 0, 0, 75000, 0 },
	['Dinosaur Breeding Pen'] = { 100000, 100000, 0, 0, 100000, 0 },
	['Anachronia Storm Barn'] = { 15000, 0, 15000, 15000, 0, 0 },
	['Remote Totem Charging Point'] = { 150000, 150000, 0, 0, 150000, 0 },
	['Max Resources For Storehouse Tier 1'] = { 25000, 25000, 25000, 25000, 25000, 25000 },
	['Max Resources For Storehouse Tier 2'] = { 80000, 80000, 80000, 80000, 80000, 80000 },
	['Max Resources For Storehouse Tier 3'] = { 150000, 150000, 150000, 150000, 150000, 150000 },
	['Dream of Iaia Skilling Station'] = { 50000, 50000, 50000, 50000, 50000, 50000 },
}

-- Length of an interval (in minutes)
local interval_length = 10

-- How much is produced every interval
local production_per_interval = 10

-- If building this, this is the maximum possible workers you could have
local max_worker_amounts = {
	['Storehouse Tier 1'] = 10,
	['Storehouse Tier 2'] = 15,
	['Storehouse Tier 3'] = 30,
}

local function time_text(intervals)
	local minutes = intervals * interval_length
	local hours = math.floor(minutes / 60)
	minutes = minutes % 60
	local days = math.floor(hours / 24)
	hours = hours % 24
	if days ~= 0 then
		return ('%s day%s, %s hour%s and %s minute%s'):format(days, days ~= 1 and 's' or '', hours, hours ~= 1 and 's' or '', minutes, minutes ~= 1 and 's' or ''), ('%d:%02d:%02d'):format(days, hours, minutes)
	elseif hours ~= 0 then
		return ('%s hour%s and %s minute%s'):format(hours, hours ~= 1 and 's' or '', minutes, minutes ~= 1 and 's' or ''), ('%d:%02d'):format(hours, minutes)
	end
	return ('%s minute%s'):format(minutes, minutes ~= 1 and 's' or ''), ('%d:%02d'):format(hours, minutes)
end

local function time_cell(intervals, tag)
	local title_text, cell_contents = time_text(intervals)
	return mw.html.create(tag)
		:attr{ title = title_text }
		:wikitext(cell_contents)
end

function p.main(frame)
	local args = frame:getParent().args
	local current_resources = { }
	for i = 1,6 do
		current_resources[i] = tonumber(args['cur' .. resource_names[i]]) or 0	
	end
	local target_resources = targets[args.target or ''] or targets['Max Resources For Storehouse Tier 3']
	local workers = tonumber(args.workers) or 70

	local missing_resources = { }
	local total_missing = 0
	for i = 1,6 do
		local current_missing = math.max(target_resources[i] - current_resources[i], 0)
		missing_resources[i] = current_missing
		total_missing = total_missing + current_missing
	end

	local assigned_workers = { }
	local total_assigned = 0
	for i = 1,6 do
		if missing_resources[i] == 0 then
			assigned_workers[i] = 0	
		else
			-- Ensure always 1; Subtract 1 then distribute the remaining
			-- one by one to ensure that all workers are assigned and
			-- the minimum time is needed (greedy apportionment algorithm)
			local current_assigned = math.max(1, math.ceil(missing_resources[i] * workers / total_missing) - 1)
			assigned_workers[i] = current_assigned
			total_assigned = total_assigned + current_assigned
		end
	end

	if total_missing ~= 0 then
		for _ = 1,6 do
			if total_assigned < workers then
				break	
			end
			-- Possible to overassign workers if the minimum of 1 is assigned
			-- too many times; e.g. { 1, 1, 1, 1, 9 } when there are 10 workers
			for i = 1,6 do
				if assigned_workers[i] > 1 then
					assigned_workers[i] = assigned_workers[i] - 1
					total_assigned = total_assigned - 1
				end
			end
		end
		assert(total_assigned < workers)
		local need_assignment = workers - total_assigned
		assert(need_assignment < 12)
		for _ = 1,need_assignment do
			local max_time_resource = 0
			local max_time_amount = -1
			for i = 1,6 do
				if assigned_workers[i] ~= 0 then
					local resource_current_time = missing_resources[i] / assigned_workers[i]
					if resource_current_time > max_time_amount then
						max_time_amount = resource_current_time
						max_time_resource = i
					end
				end
			end
			assigned_workers[max_time_resource] = assigned_workers[max_time_resource] + 1
		end

		total_assigned = workers
	end

	local result = { }

	local max_workers = max_worker_amounts[args.target]
	if max_workers ~= nil and workers > max_workers then
		table.insert(result, ("'''Invalid worker number; %s is more than you have (%s)'''\n\n"):format(workers, max_workers))
	end

	local tbl = mw.html.create('table'):addClass('wikitable sortable')
	tbl:tag('tr')
		:tag('th')
			:wikitext('Resource')
			:attr('colspan', '2')
		:done()
		:tag('th')
			:wikitext('Current')
		:done()
		:tag('th')
			:wikitext('Target')
		:done()
		:tag('th')
			:wikitext('Needed')
		:done()
		:tag('th')
			:wikitext('Workers')
		:done()
		:tag('th')
			:wikitext('Time')
		:done()
	:done()

	local align_right = { ['text-align'] = 'right !important' }

	local total_current_resources = 0
	local total_target_resources = 0
	local maximum_intervals = 0
	for i = 1,6 do
		local resource_name = resource_names[i]
		total_current_resources = total_current_resources + current_resources[i]
		total_target_resources = total_target_resources + target_resources[i]
		local resource_link = resource_name .. ' (Anachronia base camp)'
		local row = tbl:tag('tr')
		row
			:tag('th')
				:addClass('plinkt-image no-border')
				:wikitext('[[File:' .. resource_link .. '.png|link=' .. resource_link .. '|20px]]')
			:done()
			:tag('th')
				:addClass('plinkt-link no-border')
				:wikitext('[[' .. resource_link .. '|' .. resource_name .. ']]')
			:done()
		if target_resources[i] == 0 then
			row
				:tag('td')
					:addClass('table-na')
					:css(align_right)
					:wikitext(lang:formatNum(current_resources[i]))
				:done()
				:tag('td')
					:addClass('table-na')
					:css(align_right)
					:wikitext('0')
				:done()
				:tag('td')
					:addClass('table-na')
					:css(align_right)
					:wikitext('0')
				:done()
				:tag('th')
					:addClass('table-na')
					:wikitext('0')
				:done()
				:node(
					time_cell(0, 'td')
						:addClass('table-na')
						:css(align_right)
				)
		else
			local intervals_needed = 0
			if missing_resources[i] ~= 0 then
				intervals_needed = math.ceil(missing_resources[i] / (assigned_workers[i] * production_per_interval))
			end
			maximum_intervals = math.max(maximum_intervals, intervals_needed)
			row
				:tag('td')
					:css(align_right)
					:wikitext(lang:formatNum(current_resources[i]))
				:done()
				:tag('td')
					:css(align_right)
					:wikitext(lang:formatNum(target_resources[i]))
				:done()
				:tag('td')
					:css(align_right)
					:wikitext(lang:formatNum(missing_resources[i]))
				:done()
				:tag('th')
					:wikitext(lang:formatNum(assigned_workers[i]))
				:done()
				:node(
					time_cell(intervals_needed, 'td'):css(align_right)
				)
		end
	end

	tbl:tag('tr')
		:tag('th')
			:attr('colspan', '2')
			:wikitext('Total')
		:done()
		:tag('th')
			:css(align_right)
			:wikitext(lang:formatNum(total_current_resources))
		:done()
		:tag('th')
			:css(align_right)
			:wikitext(lang:formatNum(total_target_resources))
		:done()
		:tag('th')
			:css(align_right)
			:wikitext(lang:formatNum(total_missing))
		:done()
		:tag('th')
			:wikitext(lang:formatNum(total_assigned))
		:done()
		:node(
			time_cell(maximum_intervals, 'th'):css(align_right)
		)

	table.insert(result, ("'''Target will be reached in %s'''\n"):format((time_text(maximum_intervals))))
	table.insert(result, tostring(tbl:done()))

	return table.concat(result)
end

return p