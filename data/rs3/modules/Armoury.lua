require('strict')
require('Module:Mw.html extension')
local hc = require('Module:Paramtest').has_content
local yn = require('Module:Yesno')
local p = {}

local cellDef = {
	['name'] = { header = 'Item', align = 'left' },
	['tier'] = { header = 'Tier', align = 'right' },
	['class'] = { header = 'Class', align = 'center' },
	['type'] = { header = 'Type', align = 'center' },
	['style'] = { header = 'Style', align = 'left' },
	['armour'] = { header = 'Armour', align = 'right' },
	['lp'] = { header = 'Life<br>points', align = 'right' },
	['strength'] = { header = 'Strength<br>bonus', align = 'right' },
	['magic'] = { header = 'Magic<br>bonus', align = 'right' },
	['ranged'] = { header = 'Ranged<br>bonus', align = 'right' },
	['necromancy'] = { header = 'Necromancy<br>bonus', align = 'right' },
	['prayer'] = { header = 'Prayer<br>bonus', align = 'right' },
	['ability_damage'] = { header = 'Ability<br>damage', align = 'right' },
	['damage'] = { header = 'Damage', align = 'right' },
	['speed'] = { header = 'Speed', align = 'right' },
	['accuracy'] = { header = 'Accuracy', align = 'right' },
	['attack_range'] = { header = 'Attack<br>range', align = 'right' },
}

local classImg = {
	melee = '[[File:Attack.png|x24px|link=Melee|Melee]]',
	ranged = '[[File:Ranged.png|x24px|link=Ranged|Ranged]]',
	magic = '[[File:Magic.png|x24px|link=Magic|Magic]]',
	necromancy = '[[File:Necromancy.png|x24px|link=Necromancy|Necromancy]]',
	hybrid = '[[File:CombatSwords.png|x24px|link=Armour#Hybrid|Hybrid]]',
	all = '[[File:CombatSwords.png|x24px|link=Armour#All|All]]',
	none = '',
}

local typeLink = {
	['Tank armour'] = '[[Armour#Tank|Tank]]',
	['Power armour'] = '[[Armour#Power|Power]]',
	['PvP armour'] = '[[Armour#PvP|PvP]]',
	['Hybrid armour'] = '[[Armour#Hybrid|Hybrid]]',
	['Power Hybrid armour'] = '[[Armour#Hybrid power|Power Hybrid]]',
	['Cosmetic'] = '[[Cosmetic override|Cosmetic]]',
}

local printouts = {
	['_types'] = {
		head = 1,
		torso = 1,
		legs = 1,
		hands = 1,
		feet = 1,
		back = 1,
		['main hand weapon'] = 2,
		['2h weapon'] = 2,
		['off-hand'] = 3,
		['off-hand weapon'] = 3,
		neck = 4,
		ring = 4,
		pocket = 4,
		ammo = 5,
	},
	[1] = { 'class', 'tier', 'type', 'armour', 'lp', 'strength', 'magic', 'ranged', 'necromancy', 'prayer' },                           -- armour
	[2] = { 'class', 'tier', 'type', 'style', 'ability_damage', 'accuracy', 'damage', 'prayer', 'speed', 'attack_range' },              -- mh/2h weapons
	[3] = { 'class', 'tier', 'type', 'style', 'ability_damage', 'accuracy', 'damage', 'armour', 'lp', 'prayer', 'speed', 'attack_range' }, -- offhands inc shields
	[4] = { 'class', 'tier', 'armour', 'strength', 'magic', 'ranged', 'necromancy', 'prayer' },                                         -- ring neck pocket
	[5] = { 'class', 'tier', 'damage', 'prayer', 'strength', 'magic', 'ranged', 'necromancy', 'armour' },                               -- ammo
}

local no_tier_search = {
	neck = true,
	ring = true,
	pocket = true,
}

local function empty_table(page, args)
	local ret = mw.html.create('div')
		:addClass('armoury no-results-found table-bg-red')
		:attr {
			id = 'armoury-no-results-found',
			['data-page'] = page,
			['data-query'] = mw.text.jsonEncode(args),
		}
		:wikitext('No results found for that filter set')
		:done()

	return ret
end

local function row(data, rowLayout)
	local json = mw.text.jsonDecode(data['json'] or '{}')

	local name = ('[[%s|%s <span class="armoury-version">%s</span>]]'):format(data.page_name_sub, data.page_name, mw.text.split(data.page_name_sub,'#')[2] or '')

	json['class'] = classImg[json['class']] or json['class']
	json['type'] = typeLink[json['type']] or json['type']

	local tr = mw.html.create('tr')
		:td(name)

	for _, v in ipairs(rowLayout) do
		if hc(json[v]) then
			tr:td(json[v])
		else
			tr:na()
		end
	end

	return tr:allDone()
end

function p._main(args)
	local rowtype = printouts._types[args.slot]
	local rowLayout = printouts[rowtype]

	local b = bucket('infobox_bonuses')
		.select('json', 'page_name', 'page_name_sub', 'infobox_item.location_restriction')
		.join('infobox_item', 'infobox_item.page_name_sub', 'infobox_bonuses.page_name_sub')

	if args.augmented == 'only' or args.augmented == 'hide' then
		b.select('usage_cost.is_augmented')
			.join('usage_cost', 'usage_cost.page_name', 'infobox_bonuses.page_name')
		if args.augmented == 'only' then
			b.where { 'usage_cost.is_augmented', '=', true }
		elseif args.augmented == 'hide' then
			b.where(bucket.Or({ 'usage_cost.is_augmented', '=', false }, { 'usage_cost.is_augmented', '=', bucket.Null() }))
		end
	end

	if rowtype then
		b.where { 'equipment_slot', '=', args.slot }
	else
		error('Please provide a valid equipment slot')
	end

	if hc(args.cbclass) and args.cbclass ~= 'any' then
		b.where { 'combat_class', '=', args.cbclass }
	end

	if hc(args.members) and args.members ~= 'any' and yn(args.members) ~= nil then
		b.where { 'infobox_item.is_members_only', '=', yn(args.members) }
	end

	if yn(args.tradeable) ~= nil then
		b.where { 'infobox_item.tradeable', '=', yn(args.tradeable) }
	end

	if hc(args.restriction) and args.restriction ~= 'any' then
		b.where(bucket.Not('Category:Removed content'))
		if args.restriction == 'surface' then
			b.where(bucket.Or({ 'infobox_item.location_restriction', '=', args.restriction }, { 'infobox_item.location_restriction', '=', bucket.Null() }))
		else
			b.where { 'infobox_item.location_restriction', '=', args.restriction }
		end
	end

	if hc(args.hiderecolour) and yn(args.hiderecolour) == true then
		b.where { 'is_cosmetic_recolour', '=', false }
	end

	local t_min = tonumber(args.tier_min)
	local t_max = tonumber(args.tier_max)
	if yn(args.enable_tier_min) == true and t_min and t_min > 0 and no_tier_search[args.slot] == nil then
		b.where { 'equipment_tier', '>=', t_min }
	end
	if yn(args.enable_tier_max) == true and t_max and t_max < 120 and no_tier_search[args.slot] == nil then
		b.where { 'equipment_tier', '<=', t_max }
	end

	if hc(args.orderby) then
		b.select(args.orderby)
		b.orderBy(args.orderby, hc(args.orderdir) and args.orderdir or 'asc')
	else
		b.orderBy('page_name_sub', 'ASC')
	end

	local limit = math.min(tonumber(args.limit) or 250, 250)
	local page = tonumber(args.page) or 0
	local offset = page * limit

	b.limit(limit)
		.offset(offset)
		.printSQL()
	local data = b.run()

	if not data[1] then
		return empty_table(page, args)
	end

	local ret = mw.html.create('table')
		:addClass('wikitable armoury sticky-header sortable alternating-rows')
		:attr {
			['data-page'] = page,
			['data-count'] = #data,
			['data-limit'] = limit,
			['data-offset'] = offset,
			['data-query'] = mw.text.jsonEncode(args),
		}

	local headers = ret:tag('tr')
		:tag('th')
		:wikitext('Item')
		:css('min-width', '250px')
		:done()

	for i, v in ipairs(rowLayout) do
		headers:th(cellDef[v].header)

		ret:addClass(cellDef[v].align and string.format('align-%s-%d', cellDef[v].align, i + 1))
	end

	ret:newline()

	for _, v in ipairs(data) do
		ret
			:node(row(v, rowLayout))
			:newline()
	end

	--TODO: This breaks sticky headers, removing until it can be fixed
	--[[
	local wrapper = mw.html.create('div')
		:css('max-width', '100%')
		:css('overflow-x', 'auto')
		:node(ret)
	:done()
	return wrapper:allDone()
	]] --

	return ret:allDone()
end

function p.main(frame)
	return p._main(frame:getParent().args)
end

return p