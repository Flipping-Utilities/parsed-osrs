require("strict")
local p = {}

local category_map = {
	["uncategorised"]		= "Uncategorised status effects",
	["offensive abilities"]	= "Offensive ability status effects",
	["defensive abilities"]	= "Defensive ability status effects",
	["item effects"]		= "Item status effects",
	["pet effects"] 		= "Pet status effects",
	["auras"]				= "Aura status effects",
	["status effects"]		= "General status effects",
	["skilling"]			= "Skilling status effects",
	["invention perks"] 	= "Invention perk status effects",
	["gameplay boosts"]		= "Gameplay Boost status effects",
	["boosts"]				= "Gameplay Boost status effects",
	["prayers"] 			= "Prayer status effects",
	["overhead prayers"]	= "Overhead prayer status effects",
	["boss specific"]		= "Boss specific status effects",
	["potions"] 			= "Potion status effects",
	["stat buffs"]			= "Stat Buff status effects",
	["stat debuffs"]		= "Stat Debuff status effects",
	["boss bar"]			= "Status effects that are displayed on a boss' bar",
	["all"] 				= "Status effects",
	["removed"] 			= "Removed status effects",
	["cache"]				= "Status effect pages using information from cache",
	["dotd"]				= "Dimension of the Damned status effects",
	["leagues"]				= "Leagues status effects",
	["beta"]				= "Beta status effects",
	["fsw"]					= "Fresh Start Worlds status effects",
}

function p.main(frame)
	local args = frame:getParent().args
	local cat = string.lower(args["cat"])

	local category = category_map[cat]
	if category == nil then
		local names = {}
		for k, _ in pairs(category_map) do table.insert(names, k) end
		error('Error: Invalid value for parameter "cat". Valid categories are: "' .. table.concat(names, '", "') .. '"')
	end

	local query = bucket('infobox_buff')
		.join('infobox_buff_details', 'page_name', 'infobox_buff_details.page_name')
		.select(
			'page_name',
			'json',
			'infobox_buff_details.json'
		)
		.limit(5000)
		.orderBy('page_name', 'asc')
		.join('removal_date','page_name_sub','removal_date.page_name_sub')
	
	-- removed statuses can appear as versions on pages including non-removed statues, so are parsed differently
	if cat ~= "removed" then
		query.where({'removal_date.page_name_sub',bucket.Null()})
			.where('Category:'..category)
	else
		query.where({'removal_date.page_name_sub','!=',bucket.Null()})
	end
	
	if cat ~= "dotd" then
		query.where(bucket.Not('Category:Dimension of the Damned status effects'))
	end
	if cat ~= "cache" then
		query.where(bucket.Not('Category:Status effect pages using information from cache'))
	end
	if cat ~= "leagues" then
		query.where(bucket.Not('Category:Leagues status effects'))
	end
	if cat ~= "beta" then
		query.where(bucket.Not('Category:Beta status effects'))
	end
	if cat ~= "fsw" then
		query.where(bucket.Not('Category:Fresh Start Worlds status effects'))
	end
	if cat ~= "boss bar" then
		query.where(bucket.Not("Category:Status effects that are displayed on a boss' bar"))
	end	
	
	local data = query.run()

	-- Make table header
	local t = mw.html.create("table")
		:addClass("wikitable")
		:addClass("sticky-header")
		:addClass("align-center-1")
		:tag('caption'):wikitext('found: '):wikitext(#data)
	local row = t:tag('tr')

	row:tag('th'):wikitext('Icon')
	row:tag('th'):wikitext('Name'):css('width', '150px')
	row:tag('th'):wikitext('In-game description'):css('width', '20%')
	if cat == "removed" or cat == "cache" or cat == "leagues" or cat == "beta" or cat == "fsw" then
		row:tag('th'):wikitext('Category')
	end
	if cat == "removed" then
		row:tag('th'):wikitext('Removal')
	end
	if cat ~= "cache" then
		row:tag('th'):wikitext('Trigger'):css('width', '25%')
		row:tag('th'):wikitext('Duration'):css('width', '20%')
		row:tag('th'):wikitext('Effects'):css('width', '25%')
	end
	
	-- Table rows
	local lastPage = nil -- Used to deduplicate pages with self and target versions.
	local count = 0
	for _, entry in pairs(data) do
		if entry.page_name ~= lastPage then
			count = count + 1
			local infoboxData = mw.text.jsonDecode(entry.json or '{}')
			local detailsData = mw.text.jsonDecode(entry['infobox_buff_details.json'] or '{}')
			local row = t:tag('tr')
			
			--Icon
			row:tag('td'):wikitext(infoboxData.image)
			--Name
			row:tag('td'):wikitext('[['..entry.page_name..'|'..infoboxData.name..']]')
			--Description
			row:tag('td'):wikitext(infoboxData.desc)
			if cat == "removed" or cat == "cache" or cat == "leagues" or cat == "beta" or cat == "fsw" then
				--Category
				row:tag('td'):wikitext(infoboxData.cat)
			end
			if cat == "removed" then
				--Removal
				row:tag('td'):wikitext(infoboxData.removal)
			end
			if cat ~= "cache" then
				--Trigger
				row:tag('td'):wikitext(detailsData.trigger)
				--Duration
				row:tag('td'):wikitext(detailsData.duration)
				--Effects
				row:tag('td'):wikitext(detailsData.effects)
			end
		end
		lastPage = entry.page_name
	end
	t:tag('caption'):wikitext('shown: '):wikitext(count)
	return t:allDone()
end

return p