p = {}

local GEPRICES = mw.loadJsonData('Module:GEPrices/data.json')
local backupgeprice = require('Module:Exchange')._price
local amount = require('Module:Currency')._amount
local lang = mw.getContentLanguage()

local POUCHES = {
	["None"] = 0,
	["Small"] = 2,
	["Medium"] = 7,
	["Large"] = 15,
	["Giant"] = 26,
	["Massive"] = 43,
	["Expansive"] = 69
}

local OUTFIT = {
	["None"] = 0,
	["Blood/Death/Law"] = 6,
	["Infinity"] = 12
}

local FAMILIAR = {
	["None"] = 0,
	["Abyssal parasite"] = 7,
	["Abyssal lurker"] = 12,
	["Abyssal titan"] = 20
}

local RUNES = {
	{name="Air rune", lvls={1,11,22,33,44,55,66,77,88,99,110,121,132,143}},
	{name="Spirit rune", lvls={1,11,22,33,44,55,66,77,88,99,110,121,132,143}},
	{name="Mind rune", lvls={1,14,28,42,56,70,84,98,112,126,140}},
	{name="Water rune", lvls={5,19,38,57,76,95,114,133,152}},
	{name="Earth rune", lvls={9,26,52,78,104,130}},
	{name="Fire rune", lvls={14,35,70,105,140}},
	{name="Body rune", lvls={20,46,92,138}},
	{name="Bone rune", lvls={20,46,92,138}},
	{name="Cosmic rune", lvls={27,59,118,177}},
	{name="Chaos rune", lvls={35,74,148}},
	{name="Astral rune", lvls={40,82,164}},
	{name="Flesh rune", lvls={40,82,164}},
	{name="Nature rune", lvls={44,91,182}},
	{name="Law rune", lvls={54,110,220}},
	{name="Miasma rune", lvls={60,120,180}},
	{name="Death rune", lvls={65,131}},
	{name="Blood rune", lvls={77,154}},
	{name="Time rune", lvls={100,200}},
}

local POTIONS = {
	["None"] = {percent=0, constant=0, price=0},
	["Runecrafting potion"] = {percent=0, constant=3, 
		price=GEPRICES["Runecrafting potion (3)"]/3},
	["Super runecrafting"] = {percent=0, constant=5, 
		price=GEPRICES["Super runecrafting (3)"]/3},
	["Extreme runecrafting"] = {percent=0.15, constant=3, 
		price=(GEPRICES["Super runecrafting (3)"] + GEPRICES["Spider venom"])/3},
}

function p.main(frame)
	local args = frame.args
	local level = tonumber(args.level)
	local pouches = args.pouches
	local outfit = args.outfit
	local familiar = args.familiar
	local hero = args.hero
	local ring = args.ring
	local legs = args.legs
	local dino = args.dino
	local powerburst = args.powerburst
	local elemental_stone = args.elemental_stone
	local catalytic_stone = args.catalytic_stone
	local necrotic_stone = args.necrotic_stone
	local potion = POTIONS[args.potion]
	local tripsper = tonumber(args.tripsper)
	local boost = math.max(tonumber(args.boost), math.min(17, 
		math.floor(level * potion.percent) + potion.constant))
	
	level = boost + level

	local essencePerInventory = 28
	local pouchesEssence = POUCHES[pouches]
	local outfitEssence = OUTFIT[outfit]
	local familiarEssence = FAMILIAR[familiar]
	
	essencePerInventory = essencePerInventory + pouchesEssence + outfitEssence + familiarEssence
	
	if powerburst=="true" then
		essencePerInventory = essencePerInventory - 1
	end
	
	local essPrice = geprice("Pure essence")*essencePerInventory
	local potionCost = (potion.price / math.max(1, tripsper))
	
	local results = {}
	for k,v in ipairs(RUNES) do
		
		local name = v.name
		--mw.log(name)
		local multLvls =v.lvls
		local runesPerEss = 0
		local i = 1
		local len = #multLvls
		local localEssencePerInventory = essencePerInventory
		if name=="Air rune" or name=="Water rune" or name=="Earth rune" or name=="Fire rune" then
			if elemental_stone == "true" then
				localEssencePerInventory = localEssencePerInventory - 1
			end
		elseif name=="Spirit rune" or name=="Bone rune" or name=="Flesh rune" or name=="Miasma rune" then
			if necrotic_stone == "true" then
				localEssencePerInventory = localEssencePerInventory - 1
			end
		else
			if catalytic_stone == "true" then
				localEssencePerInventory = localEssencePerInventory - 1
			end
		end 
		local essCost = geprice("Pure essence")*localEssencePerInventory
		while i<=len-1 and multLvls[i]<=level do
			reqLvl = multLvls[i]
			nextLvl = multLvls[i+1]
			runesPerEss = runesPerEss+1
			i = i+1
			mw.log(runesPerEss)
		end
		if i>1 then
			local rem = level-reqLvl
			local dist = nextLvl-reqLvl
			local frac = 0.6 * rem/dist
			if not(name =="Spirit rune" or name=="Bone rune" or name=="Flesh rune" or name=="Miasma rune") then
				runesPerEss = runesPerEss+frac
			end
			
			if name=="Air rune" or name=="Water rune" or name=="Earth rune" or name=="Fire rune" then
				if dino=="1" then
					runesPerEss = runesPerEss + 1
				elseif dino=="2" then
					runesPerEss = runesPerEss + 2
				end
			end
			if name=="Blood rune" then
				if legs=="true" then
					runesPerEss = runesPerEss + 0.1	
				end
			end
			local bonusMult = 1
			if hero=="true" then
				bonusMult = bonusMult + 0.05
			end
			if name=="Air rune" or name=="Water rune" or name=="Earth rune" or name=="Fire rune" then
				if ring=="Explorer's ring 2+" or ring=="Ring of imbuing" then
					bonusMult = bonusMult + 0.1
				end
			else
				if ring=="Ring of imbuing" then
					bonusMult = bonusMult + 0.1
				end
			end
			runesPerEss = runesPerEss * bonusMult
			if powerburst=="true" then
				runesPerEss = runesPerEss*2	
			end
			if name=="Air rune" or name=="Water rune" or name=="Earth rune" or name=="Fire rune" then
				if elemental_stone=='true' then
					runesPerEss = runesPerEss + 2
				end
			elseif name=="Spirit rune" or name=="Bone rune" or name=="Flesh rune" or name=="Miasma rune" then
				if necrotic_stone=='true' then
					runesPerEss = runesPerEss + 2
				end
			elseif catalytic_stone=='true' then
				runesPerEss = runesPerEss + 2
			end
		end
		
		local totalCrafted = localEssencePerInventory * runesPerEss
		mw.log(name .. ", " .. math.floor(totalCrafted*100)/100)
		local totalGEP = geprice(name) * totalCrafted
		local totalProfit = totalGEP - essCost - potionCost
		
		if powerburst=="true" then
			totalProfit = totalProfit - (geprice("Powerburst of sorcery (4)")/4)	
		end
		
		if name=="Air rune" or name=="Water rune" or name=="Earth rune" or name=="Fire rune" then
			if elemental_stone=='true' then
				totalProfit = totalProfit - (localEssencePerInventory * geprice('Elemental anima stone'))
			end
		elseif name=="Spirit rune" or name=="Bone rune" or name=="Flesh rune" or name=="Miasma rune" then
			if necrotic_stone=='true' then
				totalProfit = totalProfit - (localEssencePerInventory * geprice('Necrotic anima stone'))
			end
		elseif catalytic_stone=='true' then
			totalProfit = totalProfit - (localEssencePerInventory * geprice('Catalytic anima stone'))
		end
		
		local result = {
			["rune"] = name,
			["runesPerEss"] = rnd(runesPerEss,2),
			["totalCrafted"] = rnd(totalCrafted,2),
			["totalGEP"] = rnd(totalGEP,2),
			["totalProfit"] = rnd(totalProfit,2)
		}
		
		table.insert(results,result)
		
	end
	
	--table.sort(results, function(a,b) return a["totalProfit"] > b["totalProfit"] end)
	--mw.logObject(results)
	
	local t = mw.html.create("table")
	:addClass("wikitable sortable")
	:tag("th")	:wikitext("Rune")	:done()
	:tag("th")	:wikitext("Runes per essence")	:done()
	:tag("th")	:wikitext("Number crafted")	:done()
	:tag("th")	:wikitext("Total value")	:done()
	:tag("th")	:wikitext("Total profit")	:done()
	:done()
	
	for i,v in ipairs(results) do
		if v["runesPerEss"] ~= 0 then
			row = t:tag("tr")
			row:tag("td")	:wikitext(plink(v["rune"]))	:done()
			row:tag("td")	:wikitext(v["runesPerEss"])	:done()
			row:tag("td")	:wikitext(v["totalCrafted"])	:done()
			row:tag("td")	:wikitext(coins(v["totalGEP"]))	:attr("data-sort-value",v["totalGEP"])	:done()
			row:tag("td")	:wikitext(coins(v["totalProfit"]))	:attr("data-sort-value",v["totalProfit"])	:done()
			:done()
		end
	end
	
	t:done()
	return(t)
	
end

function geprice(item)
	return GEPRICES[item]
end

function round(n)
	return n % 1 >= 0.5 and math.ceil(n) or math.floor(n)
end

function rnd(num, decplaces)
  local m = math.pow(10, decplaces)
  return math.floor(num * m + 0.5) / m
end

function coins(n)
	return amount(n,"coins")
end

function plink(itemname)
	return string.format("[[File:%s.png|link=%s]] [[%s]]",itemname,itemname,itemname)
end

return p