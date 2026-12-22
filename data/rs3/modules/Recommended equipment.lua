local p = {}

local params = require('Module:Paramtest')
local on_main = require( "Module:Mainonly" ).on_main

local slots = {
	{ placement = 1, name = 'helm', icon = 'Head slot', txt = 'Head' },
	{ placement = 2, name = 'neck', icon = 'Neck slot', txt = 'Neck' },
	{ placement = 3, name = 'cape', icon = 'Back slot', txt = 'Back' },
	{ placement = 4, name = 'body', icon = 'Torso slot', txt = 'Body' },
	{ placement = 5, name = 'legs', icon = 'Legs slot', txt = 'Legs' },
	{ placement = 6, name = 'weapon', icon = 'Main hand slot', txt = 'Main hand' },
	{ placement = 7, name = '2hweapon', icon = '2h slot', txt = 'Two-handed weapon' },
	{ placement = 8, name = 'off', icon = 'Off-hand weapon slot', txt = 'Off-hand weapon' },
	{ placement = 9, name = 'shield', icon = 'Off-hand slot', txt = 'Off-hand weapon' },
	{ placement = 10, name = 'ammo', icon = 'Ammo slot', txt = 'Ammo/Spell' },
	{ placement = 11, name = 'gloves', icon = 'Gloves slot', txt = 'Gloves' },
	{ placement = 12, name = 'boots', icon = 'Feet slot', txt = 'Feet' },
	{ placement = 13, name = 'ring', icon = 'Ring slot', txt = 'Ring' },
	{ placement = 14, name = 'aura', icon = 'Aura slot (historical)', txt = 'Aura' },
	{ placement = 15, name = 'pocket', icon = 'Pocket slot', txt = 'Pocket' }
}

function p.main(frame)
	local args = frame:getParent().args	
	-- Dynamic colspan and N/A generation value
	local greatest_row_size = 0
	-- Number of choices each slot can have
	local number_of_possible_choices = 5
	-- Have to sort this table or else the order is messed up when you use it
	table.sort(slots, function(a, b) return a.placement < b.placement end)
	
	local function make_row(slot, data)
		local tr = mw.html.create('tr')
		tr:tag('td'):wikitext(string.format('[[File:%s.png|%s|link=]]', slot.icon, slot.txt))
		for _, v in ipairs(data) do
			tr:tag('td'):wikitext(v)
		end
		
		-- If the data size is smaller than GRS, then we need to fill up the remaining td's with N/As
		if #data < greatest_row_size then
			local difference = greatest_row_size - #data
			for i = 1, difference, 1 do
				tr:tag('td'):addClass('table-na'):wikitext('N/A')	
			end
		end
		return tr
	end
	
	-- Find the greatest row count
	for _, v in next, slots, nil do
		local grs = 0
		for i = 1, number_of_possible_choices, 1 do
			local check = args[v.name .. i]
			if check and params.has_content(check) then
				grs = grs + 1	
			end
		end
		
		if greatest_row_size < grs then
			greatest_row_size = grs	
		end
	end
	
	local parent = mw.html.create('table'):addClass('wikitable align-center-1')
	
	-- If style is passed in, apply it above the table
	if args.style and params.has_content(args.style) then
		parent:tag('caption'):wikitext(string.format('Recommended equipment for %s', args.style))
	end
	
	parent:tag('tr')
		:tag('th'):wikitext('Slot'):done()
		:tag('th'):attr('colspan', greatest_row_size):wikitext('Item (most effective → least effective)'):done()
		
	for _, v in next, slots, nil do
		local row_data = {}
		for i = 1, number_of_possible_choices, 1 do
			local gear = args[v.name .. i]
			if gear and params.has_content(gear) then
				table.insert(row_data, gear)
			end
		end
		
		if #row_data > 0 then
			parent:node(make_row(v, row_data))
			
			if on_main() and v.name == "aura" then
				parent:wikitext("[[Category:Pages with equipment table using aura slot]]")
			end
		end
	end
		
	return tostring(parent)
end

return p