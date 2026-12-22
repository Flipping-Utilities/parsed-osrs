
local p = {}

local gemw = require('Module:ExchangeLite')
local coins = require('Module:Coins')
local yn = require("Module:Yesno");

local data = {
	malevolent = {
		{name = 'Malevolent helm',		bbc = 2},		
		{name = 'Malevolent cuirass',	bbc = 6},
		{name = 'Malevolent greaves',	bbc = 4},
		essence = "Malevolent essence",
		set = 12
	},
	['praesulic-melee'] = {
		{name = 'Torva full helm',	bbc = 2},
		{name = 'Torva platebody',	bbc = 5},
		{name = 'Torva platelegs',	bbc = 3},
		{name = 'Torva gloves',		bbc = 1},
		{name = 'Torva boots',		bbc = 1},
		essence = "Praesulic essence (melee)",
		set = 12
	},
	['praesulic-magic'] = {
		{name = 'Virtus mask',		bbc = 2},
		{name = 'Virtus robe top',	bbc = 5},
		{name = 'Virtus robe legs',	bbc = 3},
		{name = 'Virtus gloves',	bbc = 1},
		{name = 'Virtus boots',		bbc = 1},
		essence = "Praesulic essence (magic)",
		set = 12
	},
	['praesulic-ranged'] = {
		{name = 'Pernix cowl',		bbc = 2},
		{name = 'Pernix body',		bbc = 5},
		{name = 'Pernix chaps',		bbc = 3},
		{name = 'Pernix gloves',	bbc = 1},
		{name = 'Pernix boots',		bbc = 1},
		essence = "Praesulic essence (ranged)",
		set = 12
	},
	chaotic = { -- not valued in GP but in dungeoneering tokens, so doesn't really work
		{name = 'Chaotic rapier',				bbc = 2},
		{name = 'Chaotic longsword',			bbc = 2},
		{name = 'Off-hand chaotic rapier',		bbc = 2},
		{name = 'Off-hand chaotic longsword',	bbc = 2},
		{name = 'Chaotic maul',					bbc = 2},
		{name = 'Chaotic spear',				bbc = 2},
		{name = 'Chaotic claw',					bbc = 2},
		{name = 'Off-hand chaotic claw',		bbc = 2},
		essence = "Chaotic essence",
		set = 4
	},
	demonic = {
		{name = 'Blade of Avaryss',	bbc = 2},
		{name = 'Blade of Nymora',	bbc = 2},
		essence = "Demonic essence",
		set = 4
	},
	kalphite = {
		{name = 'Drygore mace',					bbc = 2},
		{name = 'Drygore longsword',			bbc = 2},
		{name = 'Drygore rapier',				bbc = 2},
		{name = 'Off-hand drygore mace',		bbc = 2},
		{name = 'Off-hand drygore longsword',	bbc = 2},
		{name = 'Off-hand drygore rapier',		bbc = 2},
		essence = "Kalphite essence",
		set = 4
	},
	ascended = {
		{name = 'Ascension crossbow',			bbc = 2},
		{name = 'Off-hand ascension crossbow',	bbc = 2},
		essence = "Ascended essence",
		set = 2
	},
	noxious = {
		{name = 'Noxious scythe',	bbc = 2},
		{name = 'Noxious longbow',	bbc = 2},
		{name = 'Noxious staff',	bbc = 2},
		essence = "Noxious essence",
		set = 2
	},
	binding = {
		{name = 'Seismic wand',			bbc = 2},
		{name = 'Seismic singularity',	bbc = 2},
		essence = "Binding essence",
		set = 4
	},
	melodic = {
		{name = 'Wand of the Cywir elders',	bbc = 2},
		{name = 'Orb of the Cywir elders',	bbc = 2},
		essence = "Melodic essence",
		set = 4
	},
	crystalline = { -- not valued in GP but in attuned crystal seeds and harmonic dust, so doesn't really work
		{name = 'Attuned crystal staff',	bbc = 2},
		{name = 'Attuned crystal wand',		bbc = 2},
		{name = 'Attuned crystal orb',		bbc = 2},
		essence = "Crystalline essence",
		set = 4
	},
	tectonic = {
		{name = 'Tectonic mask',		bbc = 2},
		{name = 'Tectonic robe top',	bbc = 6},
		{name = 'Tectonic robe bottom',	bbc = 4},
		essence = "Tectonic essence",
		set = 12
	},
	sirenic = {
		{name = 'Sirenic mask',		bbc = 2},
		{name = 'Sirenic hauberk',	bbc = 6},
		{name = 'Sirenic chaps',	bbc = 4},
		essence = "Sirenic essence",
		set = 12
	}
}
for j,k in pairs(data) do
	local prices = {};
	for i,v in ipairs(k) do
		local p = gemw.price(v.name);
		prices[i] = (p and p / v.bbc) or 0;
		v.price = p or 0;
	end
	k["min"] = math.min(unpack(prices));
end
local ticks = 10	-- Number of ticks per base bar cost it takes to turn items into essence

local function plink(name, opts)
    local file = name.. '.png'
    local link = name
    local text = name
    if type(opts) == 'table' then
        if opts.txt then
            text = opts.txt
        end
        if opts.img then
            file = opts.img
        end
    end
    if text ~= '' then
        text = string.format(' [[%s|%s]]', link,text)
    end

    return string.format('[[File:%s|link=%s]]%s', file, link, text)
end
local function plinkp(name, img)
    return plink(name, {img = img, txt = ''})
end

function p.essence(frame)
	return p._essence(frame:getParent().args)
end
function p._essence(args)
	local ess_type = string.lower(args[1] or '')
	local profit = yn(args.profit);
	local d = data[ess_type]

	if not d then
		error('Unrecognised essence type')
	end

	return p._main(d, {
		profit = (profit == nil and true or profit)
	});
end

function p._main(info, opts)
	local opts = opts or {}
	local t = mw.html.create('table')
	local essencePrice = info.essence and gemw.price(info.essence) or nil;
	local showProfit = essencePrice and opts.profit or false

	local tr = t:addClass('wikitable sortable align-center-3 align-right-2 align-right-4 align-right-5')
		:tag('tr')
		:tag('th')	:wikitext('Item')				:done()
		:tag('th')	:wikitext('Price')				:done()
		:tag('th')	:wikitext('Essence')			:done()
		:tag('th')	:wikitext('Price per essence')	:done()
	if showProfit then
		tr:tag("th"):attr("scope", "col"):wikitext("Profit per essence"):done()
	end

	for index,i in ipairs(info) do
		local p = math.ceil(i.price/i.bbc);
		tr = t:tag('tr')
			:tag('td')	:wikitext(plink(i.name))			:done()
			:tag('td')	:wikitext(coins._amount(i.price))	:done()
			:tag('td')	:wikitext(i.bbc)					:done()
			:tag('td')	:wikitext(coins._amount(p))			:done()
		if showProfit then
			tr:tag("td"):wikitext(coins._amount(essencePrice - p)):done();		end
	end
	local p = math.ceil(info['min'] * info.set)
	tr = t:tag('tr')
		:tag('th')	:wikitext('Total (best value)')			:done()
		:tag('th')	:wikitext(coins._amount(p))				:done()
		:tag('th')	:wikitext(info.set)						:done()
		:tag('th')	:wikitext(coins._amount(info['min']))	:done()
	if showProfit then
		tr:tag("th"):wikitext(coins._amount(essencePrice - info['min']))
	end

	return t
end
return p