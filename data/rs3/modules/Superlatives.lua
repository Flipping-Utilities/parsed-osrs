require('Module:Mw.html extension')
local Tables = require('Module:Tables')
local commas = require('Module:Addcommas')

local p = {}

function p.highestvalue(frame)
	local args = frame:getParent().args
	local ret = mw.html.create('table')
		:addClass("wikitable")

	local b = bucket('infobox_item')
		.select('page_name', 'value')
		.where('value', '>', 3000000)
		.limit(25)
		.orderBy('value', 'desc')

	local data = b.run()
	local header = {
		"Item",
		"Value"
	}
	Tables._row(ret:tr(), header, true)
	
	for _, line in ipairs(data) do
		local row = {
			"[["..line.page_name.."]]",
			commas._add(line.value)
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

function p.weight(members, ordering)
	local ret = mw.html.create('table')
		:addClass("wikitable align-center-1 align-right-3")

	local b = bucket('infobox_item')
		.select('page_name', 'weight')
		.limit(25)
		.orderBy('weight', ordering)
	
	local data = b.run()
	local header = {
		{text="Item", attr={colspan=2}},
		"Weight (kg)"
	}
	Tables._row(ret:tr(), header, true)
	
	for _, line in ipairs(data) do
		local row = {
			"[[File:"..line.page_name..".png]]",
			"[["..line.page_name.."]]",
			commas._add(line.weight)
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

--- Capitalizes the first letter of a string
-- @param str The string to capitalize
-- @return A new string with the first letter capitalized
local function uc_first(str)
    if not str or str == "" then
        return str
    end
    return string.upper(string.sub(str, 1, 1)) .. string.sub(str, 2)
end

function p.inslot(members, ordering)
	local slots = {"Head slot items", "Back slot items", "Neck slot items", "Ammunition slot items", "Two-handed slot items", "Torso slot items", "Legs slot items", "Hand slot items", "Feet slot items", "Rings", "Pocket slot items"}
	local all_data = {}
	for _, slot in ipairs(slots) do
		local b = bucket('infobox_bonuses')
			.select('infobox_bonuses.page_name', 'infobox_bonuses.equipment_slot', 'infobox_item.weight', 'infobox_item.is_members_only')
			.join('infobox_item', 'infobox_bonuses.page_name_sub', 'infobox_item.page_name_sub')
			.limit(1)
			.orderBy('infobox_item.weight', ordering)
			.where('Category:'..slot)
			.where('infobox_item.weight','!=',bucket.Null())
		
		if members == "false" then
			b.where('infobox_item.is_members_only','=',false)
		end
		
		local data = b.run()
		table.insert(all_data, data)
	end
	mw.logObject(all_data)
		
	local ret = mw.html.create('table')
		:addClass("wikitable align-center-1 align-center-3 align-right-4")
	local header = {
		{text="Item", attr={colspan=2}},
		"Slot",
		"Weight (kg)"
	}
	Tables._row(ret:tr(), header, true)
	for _, slot_data in ipairs(all_data) do
		for _, line in ipairs(slot_data) do
			local row = {
				"[[File:"..line["infobox_bonuses.page_name"]..".png]]",
				"[["..line["infobox_bonuses.page_name"].."]]",
				uc_first(line["infobox_bonuses.equipment_slot"]),
				commas._add(line["infobox_item.weight"])
			}
			Tables._row(ret:tr(), row, false)
		end
	end
	return ret
end

function p.main(frame)
	local args = frame:getParent().args
	local item_category = (args[1] or 'Items')
	local members = (args[2] or 'true')
	local ordering = (args[3] or 'desc')
	local return_table = {}
	if item_category == 'Items' then
		return_table = p.weight(members, ordering)
	elseif item_category == "Slot" then
		return_table = p.inslot(members, ordering)
	end
	return return_table
end

return p