local p = {}

require('Module:Mw.html extension')
local Tables = require('Module:Tables')

local comma = require('Module:Addcommas')._add

function p.main(frame)
	local args = frame:getParent().args
	local ret = mw.html.create('table')
		:addClass("wikitable sticky-header align-center-1 align-center-6 sortable autosort=1,a lighttable")
		:attr("data-tableid","Achievements list")

	local b = bucket('infobox_collection')
		.select('page_name', 'level', 'name', 'first', 'recurring', 'chronotes', 'collector', 'artefacts', 'achievement.id')
		.join('achievement', 'infobox_collection.achievement', 'achievement.page_name')
		.where('Category:Archaeology collections')
		.where('achievement.id', '!=', bucket.Null())
		.orderBy('level')
	
	b.printSQL()

	local out = mw.html.create('table')
		:addClass('wikitable sticky-header align-center-1 align-center-6 align-center-7 align-center-8 sortable autosort=1,a lighttable')
		:attr('data-tableid', 'Achievements list')
		:tag('tr')
		:th('Level')
		:th('Collection')
		:th('Collector')
		:th('One-time reward')
		:th('Recurring reward')
		:th('Chronotes reward')
		:th('Artefacts')
		:done()

	for _, row in ipairs(b.run()) do
		local tr = out:tag('tr')
			:attrIf(row['achievement.id'], 'data-rowid', row['achievement.id'])
			:addClassIf(row['achievement.id'] == nil, 'nohighlight')

		tr:td(row.level)
			:td('[[' .. row.page_name .. '|' .. row.name .. ']]')
			:td('[[' .. row.collector .. ']]')

		if row.first then
			tr:td(mw.text.listToText(row.first))
		else
			tr:na()
		end

		if row.recurring and row.recurring ~= 'No' then
			tr:td(mw.text.listToText(row.recurring))
		else
			tr:na()
		end

		if row.chronotes then
			tr:td(comma(row.chronotes) .. ' [[chronotes]]')
		else
			tr:na()
		end

		tr:td(row.artefacts)
	end

	return out:allDone()
end

return p