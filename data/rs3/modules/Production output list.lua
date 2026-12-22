require("strict");
local p = {}

local commas = require('Module:Addcommas')
local skillPic = require('Module:Skill clickpic')._main
local yesNo = require('Module:Yesno')
local lang = mw.getContentLanguage()
local arr = require('Module:Array')

local TOOLBELT_TAG = '<sup>(<span class="hover-text" title="This item can be added to the tool belt. Some items are automatically added by default."}}>tb</span>)</sup>';
local toolsList, toolbeltTools, processIcons, facilitiesIcons, facilitiesList
local auxiliaryOrder = { "process", "tool", "facility" }
do
	local _data = mw.loadData("Module:Infobox Recipe/data");
	toolsList = _data.toolsList;
	toolbeltTools = _data.toolbeltTools;
	processIcons = _data.processIcons;
	facilitiesIcons = _data.facilitiesIcons;
	facilitiesList = _data.facilitiesList;
end

local function toolLink(name, txt)
	local toolbelt_tag = arr.contains(toolbeltTools, name) and TOOLBELT_TAG or '';
	return (txt or plink(name)) .. toolbelt_tag;
end

local function toolToAuxiliaryLink(item)
	local tools = toolsList[item];
	if type(tools) == "table" then
		local link = toolLink(item, tools[1]);
		local altTool = tools.alt;
		if altTool then
			link = link .. " /&nbsp;" .. toolLink(altTool);
		end
		return link
	else
		return toolLink(item, tools);
	end
end

local function processToAuxiliaryLink(item)
	local processIcon = processIcons[item]
	if processIcon ~= nil then
		return string.format("%s [[%s]]", processIcon, item)
	else
		return string.format("[[%s]]", item)
	end
end

local function facilityToAuxiliaryLink(item)
	local facilities = facilitiesList[item]
	if facilities ~= nil then
		return string.format("%s", facilities)
	end

	local facilitiesIcon = facilitiesIcons[item]
	if facilitiesIcon ~= nil then
		return string.format("%s [[%s]]", facilitiesIcon, item)
	else
		return string.format("[[%s]]", item)
	end
end

local function toAuxiliaryLink(kind, txt)
	local links = {}
	local items =  mw.text.split(txt, "%s*,%s*")
	for _, item in ipairs(items) do
		if kind == "tool" then
			table.insert(links, toolToAuxiliaryLink(item));
		elseif kind == "process" then
			table.insert(links, processToAuxiliaryLink(item));
		elseif kind == "facility" then
			table.insert(links, facilityToAuxiliaryLink(item));
		end
	end

	return table.concat(links, ", ")
end

local function buildItemTable(items, curr_items)
	local items_table = mw.html.create('table')
	items_table:addClass('products-materials')
		:attr({
			cellspacing = 0
		})
		:css({
			margin = 0
		})

	local sort_value = nil
	for _, item in ipairs(items) do
		local item_tr = items_table:tag('tr')

		local quantity = string.gsub(item.quantity, '%-', '–')
		for _, w in ipairs(curr_items) do
			if item.name:lower() == w:lower() then
				item_tr:addClass('production-selected')
				sort_value = tonumber(quantity) or 0
			end
		end

		if sort_value == nil then
			sort_value = quantity
		end

		local item_img = item.image ~= nil and ('[[File:' .. item.image .. '|link=' .. item.name .. ']]') or ''
		item_tr:tag('td')
			:css({
				['text-align'] = 'right',
				['white-space'] = 'pre'
			})
			:wikitext(string.format("%s × ", commas._add(quantity)))
			:tag('td')
			:css({
				['text-align'] = 'center'
			})
			:wikitext(item_img)
			:tag('td')
			:css({
				['text-align'] = 'left',
				['white-space'] = 'pre',
				['width'] = '100%'
			})
			:wikitext(string.format(' [[%s]]', item.name))
	end

	return items_table, sort_value
end

local function buildRow(recipe, outputs, hideAuxiliary)
	local ret = mw.html.create('tr')

	-- Outputs
	local outputs_table, outputs_sort_value = buildItemTable(recipe.outputs, outputs)
	if string.find(string.lower(recipe.facility or ''), 'ritual site') then
		ret:tag('td')
			:addClass('plainlist')
			:attr('data-sort-value', outputs_sort_value)
			:node(outputs_table)
			:wikitext('<small>Ritual: [[', recipe.process, ']]<br>Focus: ', recipe.materials[1].name, '</small>'):newline()
			:done()
	else
		ret:tag('td')
			:addClass('plainlist')
			:attr('data-sort-value', outputs_sort_value)
			:node(outputs_table)
			:wikitext((recipe.method ~= "" and '<small>(' .. recipe.method .. ')</small>' or ''))
			:done()
	end

	-- Members
	if yesNo(recipe.members) then
		ret:tag('td'):wikitext("[[File:P2P icon.png|x19px|link=Members]]")
	elseif not yesNo(recipe.members) then
		ret:tag('td'):wikitext("[[File:F2P icon.png|x19px|link=Free-to-play]]")
	end

	if not hideAuxiliary then
		-- Process/Facility/Tool. Not a great way to generalise this unless all of
		-- these, plus "skill used", are collected under something like "auxiliary"

		local auxiliaryList = {}
		for _, v in ipairs(auxiliaryOrder) do
			local auxiliaryLink = recipe[v] and toAuxiliaryLink(v, recipe[v]) or ""
			if auxiliaryLink ~= "" then
				table.insert(auxiliaryList, auxiliaryLink);
			end
		end

		if #auxiliaryList > 0 then
			ret:tag('td')
				:wikitext(table.concat(auxiliaryList, ", "))
				:done()
		else
			ret:tag('td')
				:wikitext(string.format('N/A'))
				:addClass('table-na')
				:css('text-align', 'center')
				:done()
		end
	end

	-- Skills (level)
	-- Skills (xp)
	local skillList = mw.html.create('ul'):addClass('skills-list')
	local xpList = mw.html.create('ul'):addClass('skills-list')

	if #recipe.skills == 0 then
		skillList:tag('li'):wikitext('None')
		xpList:tag('li'):wikitext('None')
		ret:tag('td'):addClass('table-na plainlist'):node(skillList)
		ret:tag('td'):addClass('table-na plainlist'):node(xpList)
	else
		for i, skill in ipairs(recipe.skills) do
			skillList:tag('li'):attr('data-sort-value', i == 1 and skill.level or ''):wikitext(skillPic(lang:ucfirst(skill.name), skill.level))
			xpList:tag('li'):attr('data-sort-value', i == 1 and skill.experience or ''):wikitext(commas._strip(skill.experience) ~= nil and skillPic(lang:ucfirst(skill.name), skill.experience) or skill.experience)
		end
		ret:tag('td'):addClass('plainlist'):node(skillList)
		ret:tag('td'):addClass('plainlist'):node(xpList)
	end

	-- Inputs
	local materials_table, materials_sort_value = buildItemTable(recipe.materials, outputs)
	ret:tag('td')
		:addClass('plainlist')
		:attr('data-sort-value', materials_sort_value)
		:node(materials_table)
		:done()

	return ret
end

local function createHeader(hideAuxiliary)
	local columns = 0
	local t = mw.html.create('table'):addClass('wikitable sortable products-list sticky-header')
	local header = t:tag('tr')

	header
		:tag('th'):wikitext('Product'):done()
		:tag('th'):wikitext('Members'):done()
	t:addClass("align-center-" .. (columns + 2))
	columns = columns + 2

	mw.log(hideAuxiliary)
	if not hideAuxiliary then
		header
			:tag('th'):wikitext('Using'):done()
		t:addClass("align-center-" .. (columns + 1))
		columns = columns + 1
	end

	header
		:tag('th'):attr('data-sort-type', 'number'):wikitext('Skills'):done()
		:tag('th'):attr('data-sort-type', 'number'):wikitext('XP'):done()
		:tag('th'):wikitext('Materials'):done()
	t:addClass("align-right-" .. (columns + 1) .. " align-right-" .. (columns + 2))
	columns = columns + 3

	return t
end

local function addRecipeByOutputs(data, recipe, outputs)
	for _, ro in ipairs(recipe.outputs) do
		for _, o in ipairs(outputs) do
			if mw.text.trim(ro.name) == mw.text.trim(o) then
				table.insert(data, recipe);
			end
		end
	end

	return false
end

function p.loadData(outputs, limit, offset)
	local t1 = os.clock()
	local outputCond = {}
	for _, c in pairs(outputs) do
		table.insert(outputCond, {'production_output', c})
	end
	local bucketData = bucket('recipe')
		.select('page_name', 'production_json')
		.where(bucket.Or(outputCond))
		.limit(tonumber(limit) or 500)
		.offset(tonumber(offset) or 0)
		.run()
	local t2 = os.clock()

	if bucketData == 0 then
		return nil
	end
	mw.log(string.format('Bucket: entries %d, time elapsed: %.3f ms.', #bucketData, (t2 - t1) * 1000))

	local data = {}
	for _, v in ipairs(bucketData) do
		local production = mw.text.jsonDecode(v['production_json'])
		addRecipeByOutputs(data, production, outputs)
	end

	return data
end

local function shouldHideAuxiliary(recipes)
	for _, recipe in ipairs(recipes) do
		for _, v in ipairs(auxiliaryOrder) do
			local auxiliary = recipe[v] or ""
			if auxiliary ~= "" then
				return false
			end
		end
	end

	return true
end

local function cleanName(name)
	local cleaned = string.gsub(name, "%p", "")

	if #cleaned then
		return cleaned
	end

	return name
end

local function outputsSort(r1, r2)
	local clean1 = cleanName(r1.outputs[1].name)
	local clean2 = cleanName(r2.outputs[1].name)

	return clean1 < clean2
end

function p._main(args)
	local output = args ~= nil and args[1] or mw.title.getCurrentTitle().text

	local outputs =  mw.text.split(output, "%s*,%s*")

	local data = p.loadData(outputs, args.limit, args.offset)
	--mw.logObject(data)

	if (data == nil) then
		return 'Failed to find products - ensure it is spelled correctly. (ERR: no results from Bucket)[[Category:Empty drop lists]]'
	end

	table.sort(data, outputsSort)
	local hideAuxiliary = shouldHideAuxiliary(data)

	local ret = createHeader(hideAuxiliary)
	for _, recipe in ipairs(data) do
		ret:node(buildRow(recipe, outputs, hideAuxiliary))
	end

	return tostring(ret)
end

--[[ DEBUG
= p._main({'Hammer'})
= p._main({'Hammer, Pickaxe'})
--]]

function p.main(frame)
	--mw.logObject(frame)
	local args = frame:getParent().args
	return p._main(args)
end

return p