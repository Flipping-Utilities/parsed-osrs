require('strict')
require('Module:Mw.html extension')

local p = {}

local comma = require('Module:Addcommas')._add

function p.main(frame)
	local out = mw.html.create('table')
		:addClass('wikitable qc-active sticky-header align-center-1 align-center-6 align-center-7 align-center-8 sortable autosort=1,a lighttable')
		:attr('data-tableid', 'Achievements list')
		:tag('tr')
		:th('Level')
		:th('Collection')
		:th('Collector')
		:th('One-time reward')
		:th('Recurring reward')
		:th('Chronotes reward')
		:th('Recurring')
		:th('Artefacts')
		:done()

	local bucketData = bucket('infobox_collection')
		.select('page_name', 'level', 'name', 'first', 'recurring', 'chronotes', 'collector', 'artefacts', 'achievement.id')
		.join('achievement', 'infobox_collection.achievement', 'achievement.page_name')
		.where(bucket.Not('Category:Recurring content'))
		.orderBy('level', 'ASC')
		.run()

	for _, row in pairs(bucketData) do
		if row['achievement.id'] == nil then
			if row.name == 'Museum - Training Weapons' then
			  row['achievement.id'] = 'tutorial_1'
			end
			-- add additional conditionals here for new collections with no achievement.id
		end
		local tr = out:tag('tr')
			:attrIf(row['achievement.id'], 'data-rowid', row['achievement.id']) -- required for wikisync marking
			:addClassIf(row['achievement.id'] == nil, 'nohighlight')

		tr:td(row.level)
			:td('[[' .. row.page_name .. '|' .. row.name .. ']]')
			:td('[[' .. row.collector .. ']]')

		if row.first then
			tr:td(mw.text.listToText(row.first))
		else
			tr:na()
		end

		if row.recurring and row.recurring[1] ~= 'No' then
			tr:td(mw.text.listToText(row.recurring))
		else
			tr:na()
		end

		if row.chronotes then
			tr:td(comma(row.chronotes) .. ' [[chronotes]]')
		else
			tr:na()
		end

		if row.recurring and row.recurring[1] == 'No' then
			tr:td('No')
		else
			tr:td('Yes')
		end

		tr:td(row.artefacts)
	end

	return out:allDone()
end

return p