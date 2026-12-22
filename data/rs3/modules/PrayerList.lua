local round = require('Module:Round').round
local yesno = require('Module:Yesno')
local p = {}
require("Module:Mw.html extension")

function p.main(frame)
	local args = frame:getParent().args
	local book = args[1]
	local data =  bucket('infobox_prayer')
		.select('page_name', 'is_members_only', 'name', 'book', 'level', 'json')
		.where('book', book)
		.run()
		
	local prayers = {}
	for _, entry in pairs(data) do
		local prayer_data = mw.text.jsonDecode(entry["json"])
		table.insert(prayers, {
			page = entry["page_name"],
			name = entry["name"],
			level = entry["level"],
			members = entry["is_members_only"],
			book = entry["book"],
			drain1 = prayer_data.drain,
			drain2 = prayer_data.drain2,
			description = prayer_data.description,
			effect = prayer_data.effect,
			image = prayer_data.image,
		})
	end
	table.sort(prayers, function (a,b) return a.level < b.level end)
	
	-- Build table
	local mems_icons = {
		[false] = "[[File:F2P icon.png|30px|center|link=Free-to-play|Free-to-play]]",
		[true]  = "[[File:P2P icon.png|30px|center|link=Members|Members]]"
	}
	local t = mw.html.create('table')
		:addClass('wikitable sticky-header align-right-3 align-right-4 align-right-5')
		:tr()
			:th{"Prayer", attr={colspan="2"}}
			:th('Level')
			:th('Drain (points per minute)')
			:th('Drain (seconds per point)')
			:th('Description')
			:th('Effect')
			:th('Members')

	for _, prayer in ipairs(prayers) do
		if prayer.book:lower() == book:lower() then
			local members = yesno(prayer.members, nil)
			t:tr()
				:td(mw.text.unstrip(prayer.image))
				:td(string.format("[[%s|%s]]", prayer.page, prayer.name))
				:td(prayer.level)
				:td(prayer.drain1)
				:td(round(prayer.drain2, 1))
				:td(prayer.description)
				:td(prayer.effect)
				:td(members ~= nil and mems_icons[members] or 'Unknown')
		end
	end
	return t:allDone()
end

return p