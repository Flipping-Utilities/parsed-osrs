
local exg = require('Module:Exchange')._price
local coins = require('Module:Currency')._coins
local lang = mw.getContentLanguage()

local p = {}

local data = {
	{
		beans = 3,
		variants = {"Common brown rabbit", "Piscatorian cottontail rabbit", "Rellekkan cream rabbit"}
	},
	{
		beans = 4,
		variants = {"Bandosian bantam hen", "Chicken egg", "Common white hen", "Oomlie hen", "Rooster", "Varrockian red hen"}
	},
	{
		beans = 25,
		variants = {"Azure chinchompa", "Carnivorous chinchompa", "Cobalt chinchompa", "Crimson chinchompa", "Crystal chinchompa", "Grey chinchompa", "Viridian chinchompa"}
	},
	{
		beans = 8,
		variants = {"Black ewe", "Black ram", "Fallfaced ewe", "Fallfaced ram", "Springsheared ewe", "Springsheared ram", "Summerdown ewe", "Summerdown ram", "White ewe", "White ram", "Winterwold ewe", "Winterwold ram"}
	},
	{
		beans = 25,
		variants = {"Araxyte spider egg", "Zombie spider egg", "Fever spider egg", "Giant spider egg", "Ice spider egg", "Night spider egg", "Spider egg"}
	},
	{
		beans = 85,
		variants = {"Arcspore zygomite", "Daemoncap zygomite", "Gloomshroom zygomite", "Zanarian zygomite"}
	},
	{
		beans = 17,
		variants = {"Bull", "Chocolate cow", "Kandarin cow", "Strawberry cow", "Vanilla cow"}
	},
	{
		beans = 75,
		variants = {"Fremennik yak", "Spirit yak"}
	},
	{
		beans = 200,
		variants = {"Black dragon egg", "Blue dragon egg", "Green dragon egg", "Red dragon egg", "Royal dragon egg"}
	},
	{
		beans = 10,
		variants = {"Common green frog", "Golden poison frog", "Phantasmal poison frog", "Sky-blue poison frog"}
	},
	{
		beans = 36,
		variants = {"Black salamander", "Green salamander", "Orange salamander", "Red salamander"}
	},
	{
		beans = 64,
		variants = {"Amphibious jadinko", "Aquatic jadinko", "Camouflaged jadinko", "Cannibal jadinko", "Carrion jadinko", "Common jadinko", "Diseased jadinko", "Draconic jadinko", "Igneous jadinko", "Shadow jadinko"}
	},
	{
		beans = 126,
		variants = {"Feral dinosaur", "Ripper dinosaur", "Venomous dinosaur"}
	},
	{
		beans = 207,
		variants = {"Beach dinosaur", "Brutish dinosaur", "Forest dinosaur"}
	},
	{
		beans = 193,
		variants = {"Arcane apoterrasaur", "Arcane apoterrasaur iratum", "Arcane apoterrasaur natura"}
	},
	{
		beans = 230,
		variants = {"Spicati apoterrasaur", "Spicati apoterrasaur purpura", "Spicati apoterrasaur tilia"}
	},
	{
		beans = 301,
		variants = {"Oculi apoterrasaur", "Oculi apoterrasaur glacies", "Oculi apoterrasaur oceanum"}
	},
	{
		beans = 211,
		variants = {"Scimitops", "Scimitops blavum", "Scimitops palus"}
	},
	{
		beans = 252,
		variants = {"Asciatops", "Asciatops acta", "Asciatops aurum"}
	},
	{
		beans = 327,
		variants = {"Malletops", "Malletops palus", "Malletops purpura"}
	},
	{
		beans = 221,
		variants = {"Bagrada nemus", "Bagrada purpura", "Bagrada rex"}
	},
	{
		beans = 274,
		variants = {"Corbicula gelum", "Corbicula malum", "Corbicula rex"}
	},
	{
		beans = 360,
		variants = {"Pavosaurus desertum", "Pavosaurus nemus", "Pavosaurus rex"}
	}
}

local function plink(x)
	return string.format('[[File:%s (unchecked).png|link=%s (unchecked)]] [[%s (unchecked)]]',x,x,x)
end

local function rnd(x)
	if x > 1000 then
		return lang:formatNum(math.floor(x + 0.5))
	end
	return math.floor(x*100 + 0.5)/100
end

function p._main(args)
	local t = mw.html.create('table')
	t:addClass('wikitable sortable align-left-1 align-right-2 align-right-3 align-right-4 autosort=4,a')
	t:tag('tr')
		:tag('th'):wikitext('Animal'):done()
		:tag('th'):wikitext('Bean value'):done()
		:tag('th'):wikitext('GE value'):done()
		:tag('th'):wikitext('Coins per bean'):done()

	local rows = {}
	for _, v in ipairs(data) do
		local b = v.beans
		for _, u in ipairs(v.variants) do
			local r = mw.html.create('tr')
			local gep = exg(u..' (unchecked)')
			local td = r:tag('td'):wikitext(plink(u))
			r:tag('td'):wikitext(b):attr('data-sort-value',b)
			r:tag('td'):wikitext(coins(gep)):attr('data-sort-value',gep)
			r:tag('td'):wikitext(rnd(gep/b)):attr('data-sort-value', gep/b)
			table.insert(rows, {gep/b, r})
		end
	end
	table.sort(rows, function(a,b) return a[1]<b[1] end)
	for _, v in ipairs(rows) do
		t:node(v[2])
		t:newline()
	end
	return t
end

function p.main(frame)
	return p._main(frame:getParent().args)
end

return p