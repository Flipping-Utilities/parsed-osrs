local p = {}
local filter = {}

local weakness_data = mw.loadData('Module:Weakness clickpic/data')
local yn = require('Module:Yesno')
local l = mw.getContentLanguage()

local membersMap = {
	-- key = { JSON name, bucket conditions }
	all = { '*' },
	yes = { 'yes', {'is_members_only', true} },
	no = { 'no', {'is_members_only', false} },
}

local restrictionMap = {
	-- key = { JSON name, bucket conditions }
	all = { '*' },
	-- Surface is the default if nothing is defined
	surface = { 'surface', bucket.Or({'location_restriction', 'surface'}, {'location_restriction', bucket.Null()}) },
	dg = { 'dungeoneering', {'location_restriction','dungeoneering'} },
	quest = { 'quest', {'location_restriction', 'quest'} },
	minigame = { 'minigame', {'location_restriction', 'minigame'} },
}

local styleMap = {
	-- key = { JSON name, bucket conditions }
	any = { '*' },
	melee = { 'melee', {'attack_style', 'File:Attack-icon.png'} },
	magic = { 'magic', {'attack_style', 'File:Magic-icon.png'} },
	ranged = { 'ranged', {'attack_style', 'File:Ranged-icon.png'} },
	dragonfire = { 'dragonfire', {'attack_style', 'File:Dragonfire icon.png'} },
	typeless = { 'zero', {'attack_style', 'File:Zero weakness icon.png'} },
}

local weaknessMap = {
	-- key = { JSON name, bucket conditions }
	any = { '*' },
	none = { 'zero', {'weakness', 'File:Zero weakness icon.png'} },

	melee = { 'melee', {'weakness_by_class', 'melee'} },
	stab = { 'stab', {'weakness', 'File:Stab weakness icon.png'} },
	slash = { 'slash', {'weakness', 'File:Slash weakness icon.png'} },
	crush = { 'crush', {'weakness', 'File:Crush weakness icon.png'} },

	magic = { 'magic', {'weakness_by_class', 'magic'} },
	air = { 'air', {'weakness', 'File:Air weakness icon.png'} },
	water = { 'water', {'weakness', 'File:Water weakness icon.png'} },
	earth = { 'earth', {'weakness', 'File:Earth weakness icon.png'} },
	fire = { 'fire', {'weakness', 'File:Fire weakness icon.png'} },

	ranged = { 'ranged', {'weakness_by_class', 'ranged'} },
	arrows = { 'arrows', {'weakness', 'File:Arrow weakness icon.png'} },
	bolts = { 'bolts', {'weakness', 'File:Bolt weakness icon.png'} },
	thrown = { 'thrown', {'weakness', 'File:Thrown weakness icon.png'} },
}

local extendedMap = {
	-- not passed to bucket so no query or JSON needed
	standard = false,
	extended = true
}

local otherFilterMap = {
	none = nil,
	deflect = {'susceptible_to_deflect', 'true'},
	drain = {'susceptible_to_drain', 'true'},
	poison = {'susceptible_to_poison', 'true'},
	stun = {'susceptible_to_stun', 'true'},
	poisonous = {'is_poisonous', 'true'},
	aggressive = {'is_aggressive', 'true'},
	slayer = {'assigned_by', '!=', bucket.Null()}
}

local slayerCatMap = {
	--TODO
	na = { '*' },
}
local slayerMasterMap = {
	na = { '*' },
	any = { '*', {'assigned_by', '!=', bucket.Null()} },
	turael = { 'turael', {'assigned_by', 'Turael'} },
	mazchna = { 'mazchna', {'assigned_by', 'Mazchna'} },
	chaeldar = { 'chaeldar', {'assigned_by', 'Chaeldar'} },
	vannaka = { 'vannaka', {'assigned_by', 'Vannaka'} },
	sumona = { 'sumona', {'assigned_by', 'Sumona'} },
	duradel = { 'duradel', {'assigned_by', 'Duradel'} },
	kuradal = { 'kuradal', {'assigned_by', 'Kuradal'} },
	morvran = { 'morvran', {'assigned_by', 'Morvran'} },
}

local image_map = {
	['attack_style'] = {
		['File:Attack-icon.png'] = 'Melee',
		['File:Ranged-icon.png'] = 'Ranged',
		['File:Magic-icon.png'] = 'Magic',
		['File:Dragonfire icon.png'] = 'Dragonfire',
		['File:Zero weakness icon.png'] = 'Typeless',
	}
}
local _w = {}
for _, v in pairs(weakness_data) do
	_w['File:'..v.image] = v.link
end
image_map['weakness'] = _w


local boolStrs = {
	['is_aggressive'] = { 'Aggressive', 'Not aggressive', 'Both aggressive and not aggessive, see article' },
	['is_poisonous'] = { 'Poisonous', 'Not poisonous', 'Both poisonous and not poisonous, see article' },
	['susceptible_to_stun'] = { 'Susceptible to stuns', 'Immune to stuns', 'Both immune and susceptible to stuns, see article' },
	['susceptible_to_poison'] = { 'Susceptible to poison', 'Immune to poison', 'Both immune and susceptible to poison, see article' },
	['susceptible_to_deflect'] = { 'Susceptible to deflect damage', 'Immune to deflect damage', 'Both immune and susceptible to deflect damage, see article' },
	['susceptible_to_drain'] = { 'Susceptible to stat drain', 'Immune to stat drain', 'Both immune and susceptible to stat drain, see article' }
}

local printouts = {
	-- use # or #- to specify printout to have no formatting (image/page properties)
	default = {
		'page_name_sub',
		'page_name',
		'version_anchor',
		'combat_level',
		'attack_style',
		'life_points',
		'weakness',
		'combat_experience',
		'slayer_level',
		'slayer_experience',
		'slayer_category',
		'assigned_by'
	},
	extended = {
		'attack_level',
		'magic_level',
		'ranged_level',
		'defence_level',
		'melee_max_hit',
		'magic_max_hit',
		'ranged_max_hit',
		'special_max_hit',
		'melee_accuracy',
		'magic_accuracy',
		'ranged_accuracy',
		'armour',
		'melee_affinity',
		'magic_affinity',
		'ranged_affinity',
		'weakness_affinity',
		'is_aggressive',
		'is_poisonous',
		'susceptible_to_deflect',
		'susceptible_to_drain',
		'susceptible_to_poison',
		'susceptible_to_stun',
	}
}

local function makeHeader()
	local t = mw.html.create('table')
	local r = t:tag('tr')

	t	:addClass('wikitable bestiary sortable sticky-header alternating-rows')
		:attr({
			['data-page'] = filter.info.page,
			['data-count'] = filter.info.count,
			['data-offset'] = filter.info.offset,
			['data-limit'] = filter.info.limit,
			['data-query'] = mw.text.nowiki(table.concat(filter.info.query,' '))
		})
	r	:tag('th'):wikitext('Monster'):done()
		:tag('th'):wikitext('Level'):done()
		:tag('th'):wikitext('Attack<br />style'):done()
		:tag('th'):wikitext('Life<br />points'):done()
		:tag('th'):wikitext('Weakness'):done()
		:tag('th'):wikitext('XP'):done()
		:tag('th'):wikitext('Slayer<br />level'):done()
		:tag('th'):wikitext('Slayer<br />XP'):done()
		:tag('th'):wikitext('Slayer<br />category'):done()
		:tag('th'):wikitext('Assigned<br />by'):done()

	if filter.extended then
		r	:tag('th'):wikitext('Attack<br />level'):done()
			:tag('th'):wikitext('Magic<br />level'):done()
			:tag('th'):wikitext('Ranged<br />level'):done()
			:tag('th'):wikitext('Defence<br />level'):done()
			:tag('th'):wikitext('Melee<br />damage'):done()
			:tag('th'):wikitext('Magic<br />damage'):done()
			:tag('th'):wikitext('Ranged<br />damage'):done()
			:tag('th'):wikitext('Special<br />damage'):done()
			:tag('th'):wikitext('Melee<br />accuracy'):done()
			:tag('th'):wikitext('Magic<br />accuracy'):done()
			:tag('th'):wikitext('Ranged<br />accuracy'):done()
			:tag('th'):wikitext('Armour'):done()
			:tag('th'):wikitext('Melee<br />affinity'):done()
			:tag('th'):wikitext('Magic<br />affinity'):done()
			:tag('th'):wikitext('Ranged<br />affinity'):done()
			:tag('th'):wikitext('Weakness<br />affinity'):done()
			:tag('th'):wikitext('Aggressive'):done()
			:tag('th'):wikitext('Poisonous'):done()
			:tag('th'):wikitext('Susceptible<br />to stun'):done()
			:tag('th'):wikitext('Susceptible<br />to poison'):done()
			:tag('th'):wikitext('Susceptible<br />to deflect'):done()
			:tag('th'):wikitext('Susceptible<br />to drain'):done()
	end

	return t
end

function p.query(frame)
	return p._query(frame:getParent().args)
end
p.main = p.query
function p._query(args)
	filter.members = membersMap[string.lower(args.members or 'all')] or membersMap.all
	filter.restriction = restrictionMap[string.lower(args.restriction or 'all')] or restrictionMap.all
	filter.style = styleMap[string.lower(args.style or 'any')] or styleMap.any
	filter.weakness = weaknessMap[string.lower(args.weakness or 'any')] or weaknessMap.any
	filter.enable_level_min = yn(args.enable_level_min, false)
	filter.enable_level_max = yn(args.enable_level_max, false)
	filter.level_min = tonumber(args.level_min or 0) or 0
	filter.level_max = tonumber(args.level_max or 100000) or 100000
	filter.other = otherFilterMap[string.lower(args.other or 'none')] or otherFilterMap.none
	filter.slayer_category = slayerCatMap[string.lower(args.slayer_category or 'na')] or slayerCatMap.na
	filter.slayer_master = slayerMasterMap[string.lower(args.slayer_master or 'na')] or slayerMasterMap.na
	filter.extended = extendedMap[string.lower(args.extended or 'any')] or extendedMap.standard

	local wheres = {}
	table.insert(wheres, filter.members[2])
	table.insert(wheres, filter.restriction[2])
	table.insert(wheres, filter.style[2])
	table.insert(wheres, filter.other)
	table.insert(wheres, filter.slayer_category[2])
	table.insert(wheres, filter.slayer_master[2])
	table.insert(wheres, filter.weakness[2])
	
	local query = bucket('infobox_monster')
	
	if #wheres > 0 then
		query.where(wheres)
	end

	if filter.enable_level_min and filter.level_min > 0 then
		query.where('combat_level', '>=', filter.level_min)
	end
	if filter.enable_level_max and filter.level_max < 100000 then
		query.where('combat_level', '<=', filter.level_max)
	end
	
	query.select(unpack(printouts.default))

	if filter.extended then
		query.select(unpack(printouts.extended))
	end
	
	query.limit(500)
	local page = tonumber(args.page or 0) or 0
	query.offset(page * 500)
	query.orderBy('page_name_sub', 'asc')
	
	filter.info = {
		page = page,
		offset = page * 500,
		limit = 500,
		query = query
	}
	
	mw.logObject(query, 'mudscape')

	local ret = query.run()
	if ret then
		filter.info.count = #ret
		local t = makeHeader()

		for _, v in ipairs(ret) do
			t:node(p._make_row(v))
		end
		return t
	else
		return '<div id="bestiary-no-results-found" class="bestiary no-results-found table-bg-red">No results found for that filter set</div>'
	end
end

function p._make_row(data)
	local function process(key, sep)
		sep = sep or ', '
		local info = data[key]
		if type(info) == 'table' then
			for i,v in ipairs(info) do
				if type(v) == 'number' then
					info[i] = l:formatNum(v)
				end
			end
			return table.concat(info, sep)
		elseif type(info) == 'number' then
			info = l:formatNum(info)
		end
		return info or ''
	end
	local function file(key)
		local files = data[key]
		local links = image_map[key] or {}
		local ret = ''
		if type(files) == 'table' then
			local tmp = {}
			for _, v in ipairs(files) do
				table.insert(tmp, mw.ustring.format('[[%s|25x25px|frameless|link=%s]]', v, links[v] or ''))
			end
			ret = table.concat(tmp, ' ')
		elseif type(files) == 'string' then
			ret = mw.ustring.format('[[%s|25x25px|frameless|link=%s]]', files, links[files] or '')
		end
		return ret
	end
	local function bool(key)
		local bools = data[key]
		local strs = boolStrs[key]
		if type(bools) == 'table' then
			return string.format('[[File:Yes check.svg|20x20px|link=|%s]][[File:X mark.svg|20x20px|link=|%s]]', strs[3], strs[3])
		end
		if yn(bools) == true then
			return string.format('[[File:Yes check.svg|20x20px|link=|%s]]', strs[1])
		elseif yn(bools) == false then
			return string.format('[[File:X mark.svg|20x20px|link=|%s]]', strs[2])
		end
		return '?'
	end

	local namestr = mw.ustring.format('[[%s]]', data.page_name_sub)
	if data['page_name'] then
		namestr = mw.ustring.format('[[%s|%s <span class="beast-version">%s</span>]]', data.page_name, data['page_name'], data['version_anchor'] or '')
	end
	local slayercat = process('slayer_category')
	if string.lower(slayercat) == 'n/a' then
		slayercat = ''
	else
		slayercat = l:ucfirst(slayercat)
	end
	local slayerheads = type(data['assigned_by']) ~= 'table' and {data['assigned_by']} or data['assigned_by']
	for i, v in ipairs(slayerheads) do
		if v == 'Raptor' then
			v = 'The Raptor'
		end
		slayerheads[i] = string.format('[[File:%s chathead.png|25x25px|frameless|link=%s]]', v, v)
	end
	local slayerheadstring = table.concat(slayerheads, ' ')

	local tr = mw.html.create('tr'):addClass('bestiaryrow')
	tr	:tag('td'):addClass('beast-name b_string')
			:wikitext(namestr)
		:done()
		:tag('td'):addClass('beast-level b_number b_level')
			:wikitext(process('combat_level'))
		:done()
		:tag('td'):addClass('beast-style b_image')
			:wikitext(file('attack_style'))
		:done()
		:tag('td'):addClass('beast-lifepoints b_number')
			:wikitext(process('life_points'))
		:done()
		:tag('td'):addClass('beast-weakness b_image')
			:wikitext(file('weakness'))
		:done()
		:tag('td'):addClass('beast-experience b_number')
			:wikitext(process('combat_experience'))
		:done()
		:tag('td'):addClass('beast-slayer b_number b_level')
			:wikitext(process('slayer_level'))
		:done()
		:tag('td'):addClass('beast-slayerexperience b_number')
			:wikitext(process('slayer_experience'))
		:done()
		:tag('td'):addClass('beast-slayercategory b_string')
			:wikitext(slayercat)
		:done()
		:tag('td'):addClass('beast-assignedby b_image')
			:wikitext(slayerheadstring)
		:done()

	-- TODO rework this to actually fit on a page
	if filter.extended then
		if not data['weakness_affinity'] then
			data['weakness_affinity'] = '-'
		end
		tr	:tag('td'):addClass('beast-attack b_number b_level')
				:wikitext(process('attack_level'))
			:done()
			:tag('td'):addClass('beast-magic b_number b_level')
				:wikitext(process('magic_level'))
			:done()
			:tag('td'):addClass('beast-ranged b_number b_level')
				:wikitext(process('ranged_level'))
			:done()
			:tag('td'):addClass('beast-defence b_number b_level')
				:wikitext(process('defence_level'))
			:done()
			:tag('td'):addClass('beast-maxmelee b_number')
				:wikitext(process('melee_max_hit'))
			:done()
			:tag('td'):addClass('beast-maxmagic b_number')
				:wikitext(process('magic_max_hit'))
			:done()
			:tag('td'):addClass('beast-maxranged b_number')
				:wikitext(process('ranged_max_hit'))
			:done()
			:tag('td'):addClass('beast-maxspecial b_number')
				:wikitext(process('special_max_hit'))
			:done()
			:tag('td'):addClass('beast-accmelee b_number')
				:wikitext(process('melee_accuracy'))
			:done()
			:tag('td'):addClass('beast-accmagic b_number')
				:wikitext(process('magic_accuracy'))
			:done()
			:tag('td'):addClass('beast-accranged b_number')
				:wikitext(process('ranged_accuracy'))
			:done()
			:tag('td'):addClass('beast-armour b_number')
				:wikitext(process('armour'))
			:done()
			:tag('td'):addClass('beast-affmelee b_number')
				:wikitext(process('melee_affinity'))
			:done()
			:tag('td'):addClass('beast-affmagic b_number')
				:wikitext(process('magic_affinity'))
			:done()
			:tag('td'):addClass('beast-affranged b_number')
				:wikitext(process('ranged_affinity'))
			:done()
			:tag('td'):addClass('beast-affweakness b_number')
				:wikitext(process('weakness_affinity'))
			:done()
			:tag('td'):addClass('beast-aggressive b_boolean')
				:wikitext(bool('is_aggressive'))
			:done()
			:tag('td'):addClass('beast-poisonous b_boolean')
				:wikitext(bool('is_poisonous'))
			:done()
			:tag('td'):addClass('beast-stunsuscept b_boolean')
				:wikitext(bool('susceptible_to_stun'))
			:done()
			:tag('td'):addClass('beast-poisonsuscept b_boolean')
				:wikitext(bool('susceptible_to_poison'))
			:done()
			:tag('td'):addClass('beast-deflectsuscept b_boolean')
				:wikitext(bool('susceptible_to_deflect'))
			:done()
			:tag('td'):addClass('beast-drainsuscept b_boolean')
				:wikitext(bool('susceptible_to_drain'))
			:done()
	end

	return tr
end

return p