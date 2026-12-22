--------------------------
-- Module for [[Template:Infobox Excavation Site]]
------------------------
local p = {}

local arr = require('Module:Array')
local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local materials = require("Module:SkillUtils/Data/Archaeology_Materials")
local get_material, SMWarg, addcategories

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'members', func = 'has_content'},
		{ name = 'requirements', func = 'has_content' },
		{ name = 'material1', func = { name = get_material, params = { 'material1' }, flags = { 'p' }}},
		{ name = 'amount1', func = 'numbers'},
		{ name = 'material2', func = { name = get_material, params = { 'material2' }, flags = { 'p' }}},
		{ name = 'amount2', func = 'numbers'},
		{ name = 'material3', func = { name = get_material, params = { 'material3' }, flags = { 'p' }}},
		{ name = 'amount3', func = 'numbers'},
		{ name = 'material4', func = { name = get_material, params = { 'material4' }, flags = { 'p' }}},
		{ name = 'amount4', func = 'numbers'},
		{ name = 'SMWarg', func = { name = SMWarg, params = {
			'name', 'requirements',
			'material1', 'amount1', 'material2', 'amount2', 'material3', 'amount3', 'material4', 'amount4' },
			flag = 'p' } }
		}

	ret:setMaxButtons(4)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)

	ret:defineLinks({ hide = true })

	ret:defineName('Infobox Excavation Site')
	ret:addClass('infobox-excavation-site left-info')

	ret:addButtonsCaption()

	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', class = 'infobox-header',  colspan = '3' }
	}
	ret:pad(3)

	local caches = {}
	for i=1,4 do
		if ret:paramDefined("material"..i) and ret:paramDefined("amount"..i) then
			local amount = ret:param("amount"..i)
			local material = ret:param("material"..i)
			local material_page = materials.to_pagename(material)
			local title = "[[Material cache (" .. material_page .. ")|" .. material .. "]]"
			table.insert(caches, '* '.. amount .." x ".. title)
		end
	end
	ret:addRow{
		{ tag = 'th', content = '[[Material caches|Caches]]' },
		{ tag = 'td', content = '\n'..table.concat(caches,'\n'), colspan = '2' }
	}

	-- PARAMETER: requirements
	local reqs = 'None'
	if ret:paramDefined('requirements') then
		reqs = ret:param('requirements')
	end
	ret:addRow{
		{ tag = 'th', content = 'Requirements' },
		{ tag = 'td', content = reqs, colspan = '2' }
	}
	ret:pad(3)

	ret:finish()

	if onmain() then
		local a1 = args
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

function get_material(material)
	if materials.set[material:lower()] then return material end
	return nil
end

local function jsonify(mats, amounts)
	local function double_exists(pair) return pair[1] and pair[2] end
	return arr.filter(arr.zip(mats, amounts), double_exists)
end

function SMWarg(name, requirements, material1, amount1, material2, amount2, material3, amount3, material4, amount4)
	local toJSON = {
		name = name,
		requirements = requirements,
		materials = jsonify({material1, material2, material3, material4}, {amount1, amount2, amount3, amount4})
	}

	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		end
	end

	return mw.text.killMarkers(mw.text.nowiki(mw.text.jsonEncode(toJSON)))
end

function addcategories(args, catargs)
	local ret = { 'Excavation sites' }

	local cat_map = {
		-- Added if the parameter has content
		defined = {
		},
		-- Added if the parameter has no content
		notdefined = {
		},
	}

	for i=1,4 do
		if args["material"..i] then
			local material = args["material"..i]
			local material_page = materials.to_pagename(material)
			cat_map.defined[material] = 'Excavation sites with ' .. material_page .. ' caches'
		end
	end
	-- Run and add mapped categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret,v)
		end
	end
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret,v)
		end
	end

	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end

	return table.concat(ret, '')
end

return p