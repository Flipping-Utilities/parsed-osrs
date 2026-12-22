-- <pre>

-- TODO:
-- add event categories
-- add skill categories
-- add minigame categories
local arr = require('Module:Array')
local p = {}

local category_map = {
	-- Combat styles
	['Melee weapons'] = 'Melee weapon images',
	['Magic weapons'] = 'Magic weapon images',
	['Ranged weapons'] = 'Ranged weapon images',
	['Melee armour'] = 'Melee armour images',
	['Magic armour'] = 'Magic armour images',
	['Ranged armour'] = 'Ranged armour images',
	['Hybrid armour'] = 'Hybrid armour images',
	['Typeless armour'] = 'Typeless armour images',
	['Typeless weapons'] = 'Typeless weapon images',

	-- Standard metals
	['Adamant'] = 'Adamant item images',
	['Black'] = 'Black item images',
	['Blurite'] = 'Blurite item images',
	['Bronze'] = 'Bronze item images',
	['Dragon metal'] = 'Dragon item images',
	['Iron'] = 'Iron item images',
	['Mithril'] = 'Mithril item images',
	['Rune'] = 'Rune item images',
	['Steel'] = 'Steel item images',
	['White knight equipment'] = 'White item images',

	-- Dungeoneering metals
	['Argonite '] = 'Argonite item images',
	['Bathus '] = 'Bathus item images',
	['Fractite '] = 'Fractite item images',
	['Gorgonite '] = 'Gorgonite item images',
	['Katagon '] = 'Katagon item images',
	['Kratonite '] = 'Kratonite item images',
	['Marmaros '] = 'Marmaros item images',
	['Novite '] = 'Novite item images',
	['Primal '] = 'Primal item images',
	['Promethium '] = 'Promethium item images',
	['Zephyrium '] = 'Zephyrium item images',

	-- Dungeoneering leathers
	['Archleather '] = 'Archleather item images',
	['Dromoleather '] = 'Dromoleather item images',
	['Gallileather '] = 'Gallileather item images',
	['Megaleather '] = 'Megaleather item images',
	['Paraleather '] = 'Paraleather item images',
	['Protoleather '] = 'Protoleather item images',
	['Sagittarian '] = 'Sagittarian item images',
	['Spinoleather '] = 'Spinoleather item images',
	['Stegoleather '] = 'Stegoleather item images',
	['Subleather '] = 'Subleather item images',
	['Tyrannoleather '] = 'Tyrannoleather item images',

	-- Dungeoneering cloths
	['Blightleaf '] = 'Blightleaf item images',
	['Bryll '] = 'Bryll item images',
	['Celestial '] = 'Celestial item images',
	['Duskweed '] = 'Duskweed item images',
	['Ectograss '] = 'Ectograss item images',
	['Roseblood '] = 'Roseblood item images',
	['Runic '] = 'Runic item images',
	['Salve '] = 'Salve item images',
	['Soulbell '] = 'Soulbell item images',
	['Spiritbloom '] = 'Spiritbloom item images',
	['Wildercress '] = 'Wildercress item images',

	-- Slots
	['Torso slot items'] = 'Torso slot item images',
	['Back slot items'] = 'Back slot item images',
	['Feet slot items'] = 'Feet slot item images',
	['Hand slot items'] = 'Hand slot item images',
	['Head slot items'] = 'Head slot item images',
	['Legs slot items'] = 'Legs slot item images',
	['Neck slot items'] = 'Neck slot item images',
	['Ammunition slot items'] = 'Ammunition slot item images',
	['Off-hand slot items'] = 'Off-hand slot item images',
	['Off-hand slot weapons'] = 'Off-hand slot item images',
	['Rings'] = 'Ring slot item images',
	['Main hand slot items'] = 'Main hand slot item images',
	['Pocket slot items'] = 'Pocket slot item images',
	['Auras'] = 'Aura images',

	-- Misc
	['Vanity items'] = 'Vanity item images',
	['Quest items'] = 'Quest item images',
	['Potions'] = 'Potion images',
	['Keys'] = 'Key images',
	['Texts and tomes'] = 'Text and tome images',
	['Seeds'] = 'Seed images',
	['Food'] = 'Food images',
	['Herbs'] = 'Herb images',
	['Dungeoneering herbs'] = 'Herb images',
	['Dungeoneering items'] = 'Dungeoneering item images',
	['Urns'] = 'Urn images',
	['Item sets'] = 'Item set images',
	['Summoning scrolls'] = 'Summoning scroll images',
	['Summoning pouches'] = 'Summoning pouch images',
	['Sinkholes'] = 'Sinkhole images',
	['Flatpacks'] = 'Flatpack images',
	['Stealing Creation'] = 'Stealing Creation images',
	['Logs'] = 'Log images',
}

local directCategories = {
	'Potion flasks',
	'Unfinished potions',
	'Item shards',
	'Dyed equipment',
	'Boss pets',
	'Grinning idols',
	'Lamp of the Djinn',
	'Burnt food',
	'Treasure Trails rewards',
	'Experience lamps',
	-- errors
	'Licenses with a non-existent subject'
}

local formats = {
	list = '* [[:Category:%s|%s]]',
	names = '[[:Category:%s|%s]] ',
	default = '[[Category:%s]]'
}

local function get_smw_ttl(ttl)
	local cats = mw.title.new(ttl)
	if not cats then 
		return {"Licenses with a non-existent subject"} 
	end
	cats = cats.categories
	if #cats == 0 then
		return {"Licenses with a non-existent subject"}
	end
	local out = {}
	for _,cat in ipairs(cats) do
		if cat == "Disambiguation" then
			return {"Licenses for disambiguation pages"}
		end
	end
	return cats
end

local function get_smw_quest_categories()
	local dpl = require('Module:DPLlua')
	local quests = dpl.ask({
			namespace='Category',
			category='Quest related entities',
			count=1000
		})
	local out = {}
	for _,cat in ipairs(quests) do
		table.insert(out, string.sub(cat, 11))
	end
	return out
end

local nilpage = 'random text that wont be a page'
function p.main(frame)
	-- arguments
	-- may need to rework later
	local args = frame:getParent().args

	local ttl = mw.title.new(args[1])

	if not ttl then
		return '[[Category:Licenses with a non-existent subject]]'
	end

	ttl = args[1] or nilpage
	-- get text of the categories to add
	local cats = get_smw_ttl(ttl)
	-- get desired format from user
	-- default to adding categories
	local frm = mw.text.trim(string.lower(args.format or ''))
	frm = formats[frm] or formats.default

	-- table of categories to add
	local tbl = {}

	-- for every category listed, find it and add to overall table
	for _, category in ipairs(cats) do
		table.insert(tbl,category)
	end

	-- get a list of all quest categories
	local quests = get_smw_quest_categories()
	local adddirect = {}

	-- set each quest name as a valid category
	for _, v in ipairs(quests) do
		adddirect[v] = true
	end

	-- set specified direct to add categories as valid
	for _, v in ipairs(directCategories) do
		adddirect[v] = true
	end
	-- return list
	local ret = {}

	for _, v in ipairs(tbl) do
		local cat_v = mw.text.trim(v)
		local catmapped = category_map[cat_v]
		-- map all categories to other categories
		if catmapped then
			table.insert(ret,string.format(frm,catmapped,catmapped))
		-- for everything that's in a directadd category, add that exact category
		elseif adddirect[cat_v] then
			table.insert(ret,string.format(frm,cat_v,cat_v))
		end
	end

	return table.concat(ret,'\n')
end

function p.list(frame)
	local retList = {}
	for w, v in pairs(category_map) do
		table.insert(retList, { w, v })
	end

	for _, v in ipairs(directCategories) do
		table.insert(retList, { v, v })
	end

	-- get a list of all quest categories
	local quests = get_smw_quest_categories()

	-- set each quest name as a valid category
	for _, v in ipairs(quests) do
		table.insert(retList, { v, v })
	end

    -- sort alphabetically
    table.sort(retList,
        function(a,b)
            local _a = string.lower(a[1])
            local _b = string.lower(b[1])

            -- remove articles at front
            _a = string.gsub(_a,'^the ',''):gsub('^an? ','')
            _b = string.gsub(_b,'^the ',''):gsub('^an? ','')

            return _a < _b
        end
        )

	local ret =
	mw.html.create('table')
		:css('border-collapse','collapse')
		:tag('tr')
			:css('border-bottom','3px solid #000')
			:tag('th')
				:css('border-bottom','inherit')
				:wikitext('Subject category')
			:done()
			:tag('th')
				:css('border-bottom','inherit')
			:done()
			:tag('th')
				:css('border-bottom','inherit')
				:wikitext('Image category')
			:done()
		:done()

	for _, v in ipairs(retList) do
		ret	:tag('tr')
				:css({ ['border-bottom'] = '1px dotted #999' })
				:addClass((v[1] == v[2]) and 'table-bg-green' or '')
				:tag('td')
					:css('border-bottom','inherit')
					:wikitext(string.format('[[:Category:%s|%s]]',v[1],v[1]))
				:done()
				:tag('td')
					:css('border-bottom','inherit')
					:tag('b')
						:wikitext('→')
					:done()
				:done()
				:tag('td')
					:css({ ['text-align'] = 'right',
						['border-bottom'] = 'inherit' })
					:wikitext(string.format('[[:Category:%s|%s]]',v[2],v[2]))
				:done()
			:done()
	end

	return ret
end

return p