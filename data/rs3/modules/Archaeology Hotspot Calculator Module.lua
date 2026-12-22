local p = {}

local data = mw.loadData('Module:Skill_calc/Archaeology/data')
local gemw = require('Module:Exchange')
local xp = require('Module:Experience').xp_at_level
local level = require('Module:Experience').level_at_xp
local coins = require('Module:Currency')._amount
local commas = require('Module:Addcommas')._add
local round = require("Module:Round").round
local scp = require("Module:Skill clickpic")._main

local lang = mw.getContentLanguage() -- Number format helper function.

local function fnum(x) -- Formats numbers in the default language, means it will add comma separators
  if type(x) == "number" then
    return lang:formatNum(x)
  end
  return nil
end

local function getArtefactData(artefactName)
	return data.artefacts[string.gsub(tostring(artefactName), ' ?%(damaged%)', '')]
end

local function artefactXP(artefactName)  --returns restoration xp of an artefact from a specific hotspot
	local artData = getArtefactData(artefactName)
	if artData ~= nil then
		return artData.xp
	end
end


local function FindProfits(h,hotspot)  -- returns the average value of all materials gained from a hotspot.
	local numMaterialsTable = {}
	local totalProfits = 0
	local numMaterials = 0

    local materials = hotspot.materials
    local denominator = 0
    -- Materials have a total weighting of 2000/5000/10000
	for _, v in ipairs(materials) do
		local chance = v[2]
        denominator = denominator + chance
    end

	for _, v in ipairs(materials) do
		local chance = v[2]
		local materialsGained = h * (chance/denominator)

		numMaterialsTable[v[1]] = materialsGained
		numMaterials = numMaterials + 1
	end

	for i, _ in pairs(numMaterialsTable) do
		totalProfits = totalProfits + (gemw._price(i))
	end

	-- Gets the average profit from a hotspot in an hour
	totalProfits = totalProfits / numMaterials

	return totalProfits
end

-- Returns chance per hit to gain each material in a specific hotspot.
local function GetNumArtefactMaterials(havg, hotspot)
	local numMaterialsTable = {}

    local materials = hotspot.materials
    local denominator = 0
    -- Materials have a total weighting of 2000/5000/10000
	for _, v in ipairs(materials) do
		local chance = v[2]
        denominator = denominator + chance
    end

	for _, v in ipairs(materials) do
		local chance = v[2]
		numMaterialsTable[v[1]] = chance/denominator
	end

	return numMaterialsTable -- Return dictionary with materials name as index
end

-- returns total profit of all soil collected, checks soil type from specific hotspot
local function SoilPrice(havg,r)
	if r.soil then
		local soilNum = havg * 0.14
		return gemw._price(r.soil) * soilNum
	else
		return 0
	end
end

-- returns avg price of restoring one artefact from a specific hotspot
local function TotalRestoringPrice(havg, r, precision)
	local numArtefacts = 0
	local artefactsToRestore = r.artefacts
	local costTable = {}
	for _, m in ipairs(artefactsToRestore) do
		numArtefacts = numArtefacts + 1
		local artData = getArtefactData(m[1])
		if artData ~= nil then
			for j, k in pairs (artData.mats) do
				if not string.match(j,"damaged") and not string.match(j,"Phoenix") and not string.match(j,"mushroom ink") then
					costTable[#costTable + 1] = k * gemw._price(j)
				end
			end
		end
	end

	local sumSingularPrice = 0

	for i=1, #costTable do
		sumSingularPrice = sumSingularPrice + costTable[i]
	end

	local avgRestore = sumSingularPrice / numArtefacts
	return avgRestore
end

-- gets chronote value of artefacts from a specific hotspot
local function GetChronoteValue(hotspotName)
	local artefactName = data.hotspots[hotspotName].artefacts[1][1]
	local artData = getArtefactData(artefactName)
	if artData ~= nil then
		return artData.chronotes
	end
end

-- Returns mattock name based on parameters given
local function getMattockName(mattockTable, mattockLevel, mattockAugmentable)
	for k,v in pairs(mattockTable) do
		if v.Level == mattockLevel and v.Augmentable == mattockAugmentable then
			return k
		end
	end
	return nil
end

-- Gets remaining xp to a certain lvl and xp goal.
local function remainingExp(curLvl, curXP, tgtLvl, tgtXP)
	if curLvl > 120 and curXP == 1 then
		curXP = curLvl
	elseif curXP <= 120 and curLvl == 1 then
		curLvl = curXP
		curXP = 1
	end

	if tgtLvl > 120 and tgtXP == 0 then
		tgtXP = tgtLvl
	elseif tgtXP <= 120 and tgtLvl == 0 then
		tgtLvl = tgtXP
		tgtXP = 0
	end

	if curXP == 1 then
		curXP = xp({args = {curLvl, elite = 0}})
	else
		curLvl = level({args = {curXP, elite = 0}})
	end

	if tgtLvl > 0 or tgtXP > 0 then
		if tgtXP == 0 then
			tgtXP = xp({args = {tgtLvl, elite = 0}})
		else
			tgtLvl = level({args = {tgtXP, elite = 0}})
		end
	end
    -- Prevent negative values
    local remaining = math.ceil(tgtXP - curXP)
    if remaining < 0 then
        remaining = 0
    end

    return curLvl, curXP, tgtLvl, tgtXP, remaining
end

function p.main(frame)
	local args = frame:getParent().args
	local archaeology_level = tonumber(args.archaeology_level) or 1
	local archaeology_xp = tonumber(args.archaeology_xp) or 1
	local target_lvl = tonumber(args.target_level) or 0
	local target_xp = tonumber(args.target_xp) or 0
	local mattock = data.mattocks[args.mattock]
	local tony = 0
	if tonumber(mattock.Tony) == 1 then
		tony = 0.1
	end
	local methodtmp = args.method or 'AFK'
	local method = data.method[methodtmp]
	local gmo = 1-- Method chosen
	local outfittmp = args.outfit or 'None'
	local outfit = data.outfit_m[outfittmp]
	local piecetest = data.pieces or 'None'-- Outfit selected
	local pieces = data.pieces[args.pieces]
	if outfittmp ~= 'None' then
		gmo = pieces
	end-- outfit pieces unlocked
	local fullmasteroutfit = 0
	local avgRestore = 0
	local activity = tonumber(args.activity)
	local pylon = args.pylonroar or "None"
	local pylonboost = 1
	local pylonprecision = 1
	local roar = 1
	local roarboost = 1
		if tostring(pylon) == "Pylon active" then
			pylonboost = 1.1
			pylonprecision = 1.05
		elseif tostring(pylon) == "Osseus Roar" then
			roar = 1.1
			roarboost = 1.25
		end
	if tonumber(pieces) == 1.06 and tostring(outfittmp) == "Master Archaeologists Outfit" then
		fullmasteroutfit = 1
		masteroutfitbuff = 1.07
		else
		fullmasteroutfit = 0
		masteroutfitbuff = 1 + (pieces * 0.01)
	end

	local skillctmp = args.skillchompa or 'None'
	local skillchompa = data.skillchompa[skillctmp]
	local skillchompaperk = data.skillchompaperk[args.skillchompaperk] or 1
	local lvl20 = tonumber(args.lvl20) or 1
	local upgrade = data.upgrade[args.upgrade]
	local honed = 0
	local honed2 = data.honed[args.honed] or 0
	if skillchompa.Level <= mattock.Level then
			honed = (100+(honed2 * lvl20))/100
	end
	local fortune = 1
	local fortune2 = data.fortune[args.fortune]  or 0
	if skillchompa.Level <= mattock.Level then
			fortune = (100+(fortune2 * lvl20))/100
	end
	local furnace = 0
	local furnace2 = data.furnace[args.furnace] or 0
	if skillchompa.Level <= mattock.Level then
			furnace = (100+(furnace2 * lvl20))/100
	end
	local crit_chance = data.critchance
	local tick = 0.6
	local tea = args.tea or 1
	local monocle = tonumber(args.monocle) or 0
	local manual = tonumber(args.manual) or 1
	local brooch = tonumber(args.brooch) or 0
	local cosmic = tostring(args.cosmic) or "None"
	local sashbrush = tonumber(args.sashbrush) or 0
	local crit_bonus = 0
	local focus = mattock.Focus or 0
	local s = 0.21 + focus*0.0111 --s is for successchance. 1.11% additive increase. ITS ADDED BABY
	local precision = mattock.Precision + upgrade  --ironically this isn't precision.
		if skillchompa.Level > mattock.Level then
			precision = skillchompa.Precision + upgrade
		end
	local chronoteprice = gemw._price("Chronotes") --price of chronotes for profit calc
	local teaused = 0  --is arch tea buff used
	local skillchompaprice = 0  --are skillchompas used
	local monocleused = 0  --is hi spec monocle buff used
	local hmin = 1100  --minimum hits/h, theoretical maximum is 1500. 1100/1500 is 27% inactivity
	local hmax = 1500
	local havg = 15*activity -- since 1500 is theoretical maximum at 100% activity, 1500/100 = 15 hits per 1%. Now we multiply by activity % for true hit value.
	local autoscreener = args.autoscreener or 'None'
	local charge = (gemw._price("Divine charge"))/900
	local portablePrice = 0
	local dwarf = tonumber(args.dwarf) or 1
	local dwarfprice = 0
		if tonumber(dwarf) == 1.08 then
			dwarfprice = 6* (gemw._price("Dwarf weed incense sticks"))
		end
	local powerburst = tonumber(args.powerburst) or 0
	local powerburstprice = 0
		if tonumber(powerburst) > 0 then
			powerburstprice = powerburst * ((gemw._price("Powerburst of opportunity (4)"))/4)
		end
	local soilchance = 0.14  --current calculated percentage of gaining soil
	local soilgained = (soilchance * havg)  --total soil gained/h
	local chargeprice = 0
	local flowstate = 1
		if tostring(autoscreener) == 'Autoscreener' then
			chargeprice = charge*soilgained
		end
		if tostring(autoscreener) == 'Flow State Relic' then
			flowstate = 1.2
		end
	local n = furnace  --furnace xp boost, if no furnace then n=1
	-- Levels and targets
	local additional_xp = (0.01*tonumber(args.additional_xp))+1
	local wise = 1
	local wise2 = data.wise[args.wise] or 0
	if skillchompa.Level <= mattock.Level then
			wise = wise2+1
	end			-- Wise perk
	local impsouled = 1
	local impsouled2 = data.impsouled[args.impsouled] or 0
	if skillchompa.Level <= mattock.Level then
			impsouled = (impsouled2+1)*lvl20
	end			-- Impsouled perk
	local bxp = tonumber(args.bxp) or 0
	local alevel, axp, tlvl, txp, remaining = remainingExp(archaeology_level, archaeology_xp, target_lvl, target_xp)
	--now we update the hours so it goes with bxp
	local trueremaining = remaining

	local has_target = false	-- Has a target
	-- Arch level boosts
	local damage_bonus = upgrade		-- Total damage bonus
	local outputTableData = {}
	local waterfiend = args.waterfiend or 0
	local portable = data.porter[args.portable] or "None"
	if portable == "None" then
		havg = (15*activity)-((15*activity)/8)
	end
	local skillcape = args.capeselect or 'None'
	local spritesuccesschance
	local sprite_percneeded, sprite_percgained, sprite_accavg, sprite_accactivetime = 40, 2, 0, 60
	if skillcape ~= 'None' then
		sprite_percgained = 3
	end
	if cosmic == 'Cosmic accumulator' then
		-- 0.01 for additional percent
		sprite_accavg = havg * 0.01 / sprite_accactivetime
	end
	local sprite_hits_per_crit = sprite_percneeded / (sprite_percgained + sprite_accavg)
	spritesuccesschance = 1 / sprite_hits_per_crit
	local statsForNerds = tonumber(args.statsfornerds)
	local hide = args.hide or 1
	local difference = 120
	if tonumber(hide) == 1 then
		difference = 10
	end
	local chronoteparam = args.chronoteparam or 1

	--calculator rework new parameters:
	local effort = tonumber(args.effort) or 1
	local torstol = tonumber(args.torstol) or 1
	local torstolPrice = 0
		if tonumber(torstol) == 1.02 then
		torstolPrice = 6*gemw._price('Torstol incense sticks')
		end
	local avatar = (0.01*tonumber(args.avatar)) + 1 or 1 --automatically turns avatar boost to xp as a regular xp multiplier
	local displayVar = ""
	local dxp = tonumber(args.dxp) or 0

	if portable ~= "None" then
		if portable == "Pale energy" then
			portablePrice = (30*gemw._price(portable) + gemw._price("Sapphire necklace"))/5
		elseif portable == "Bright energy" then
			portablePrice = (35*gemw._price(portable) + gemw._price("Sapphire necklace"))/10
		elseif portable == "Sparkling energy" then
			portablePrice = (40*gemw._price(portable) + gemw._price("Emerald necklace"))/15
		elseif portable == "Vibrant energy" then
			portablePrice = (45*gemw._price(portable) + gemw._price("Emerald necklace"))/20
		elseif portable == "Radiant energy" then
			portablePrice = (60*gemw._price(portable) + gemw._price("Ruby necklace"))/25
		elseif portable == "Luminous energy" then
			portablePrice = (80*gemw._price(portable) + gemw._price("Diamond necklace"))/30
		elseif portable == "Incandescent energy" then
			portablePrice = (120*gemw._price(portable) + gemw._price("Dragonstone necklace"))/50
		elseif portable == "Magic notepaper" then
			portablePrice = gemw._price(portable)
		end
	end

	local waterfiendprice = 0
	local waterfiendchance = 1

	if tonumber(waterfiend) == 1 then
		waterfiendprice = gemw._price("Binding contract (waterfiend)")
		waterfiendchance = 1.05
	end

	local xp_boosts = 1 * furnace

	for i = 1,4 do -- Getting their appropriate crit_bonus_level for their archaeology level.
		if archaeology_level >= data.crit_bonus_level[i] then
			crit_bonus = data.crit_bonus[i] + brooch
		else
			break
		end
	end

	if remaining > 0 then has_target = true end					-- Has target true if remaining xp > 0

	local hits_per_crit = math.ceil(sprite_hits_per_crit) --round up
	local focusperhit = 1 + 1/(4*math.ceil(200/hits_per_crit))
	local spriteprecision = focusperhit * (sprite_hits_per_crit + crit_bonus) / hits_per_crit
	local chronal_focus_prec = 0

	local spritexpboost
	if methodtmp == "Time Sprite Medium Intensity" or methodtmp == "Time Sprite High Intensity" then
		spritexpboost = 1.2
	elseif cosmic ~= "None" then
		spritexpboost = 1.1
	else
		spritexpboost = 1
	end
	local baseprecision	--jk. it is.
	local prec_flowstate = flowstate-1
	local prec_master = masteroutfitbuff-1
	local prec_monocle = monocle * (data.monocle-1)
	local prec_sash = sashbrush * (data.sashbrush.precision_mult-1)
	local prec_pylon = pylonprecision-1
	local prec_dxp = dxp
	local prec_active = 0
	if methodtmp == "Time Sprite Medium Intensity" then
		prec_active = 0.1
	elseif methodtmp == "Time Sprite High Intensity" then
		-- chronal focus only matters here as only high intensity gets 100% sprite focus
		if sashbrush == 1 then
			-- 5 (hits benefitting from chronal focus) * proportion of huts that are crit * sashbrush proc chance
			local chronal_focus_bonus = 5 * 1/hits_per_crit * data.sashbrush.chronal_focus_activation
			crit_bonus =  crit_bonus + chronal_focus_bonus
			spriteprecision = focusperhit * (sprite_hits_per_crit + crit_bonus) / hits_per_crit
		end
		prec_active = spriteprecision-1
	end
	baseprecision = precision * (1 + prec_flowstate + prec_monocle + prec_master + prec_sash)
	precision = baseprecision * (1 + prec_pylon + prec_active + prec_dxp)

	local s_honed = honed - 1
	local s_master = masteroutfitbuff-1
	local s_sash = data.sashbrush.success_mult-1
	local s_incsprite = s
	if methodtmp == "Time Sprite High Intensity" then
		s_incsprite = s + spritesuccesschance
	end
	s = s_incsprite * (1 + s_honed + s_master + s_sash)

	local z = (1-s) -- fail chance
	if tonumber(tea) == 1.5 then
		teaused = chronoteprice * (3-fullmasteroutfit) * 2000  --the *3 is 3 used to get an hour buff, or 2 with master outfit
	end

	if tonumber(monocle) == 1 then
		monocleused = chronoteprice * (3-fullmasteroutfit) * 2000  --the *3 is 3 used to get an hour buff.
	end

	if skillchompa.Level > mattock.Level then
		skillchompaprice = gemw._price(skillctmp.." skillchompa")
	end

	-- If the selected outfit applies the archaeology outfit bonus then add it to xp boosts.
	if outfit.gmo == 1 then xp_boosts = xp_boosts + pieces end
	-- Quick note: I will be using group1 as it ony has the xp% increase. Group2 (master outfit) will be included in later in the module.

	local t = mw.html.create('table')	-- Creates an mw.html object for us, creates a table html element.
	t:addClass('wikitable sortable') -- Adding the wikitable sortable class means I can sort the entire class

	local row = t:tag('tr') -- Creates new row in the table

	row:tag('th')  :wikitext('Level')		:attr('rowspan', 2) :done()
	:tag("th")	:wikitext("Image")	:attr("rowspan", 2)	:done()
	:tag('th')  :wikitext('Excavation Hotspot')		:attr('rowspan', 2) :done()
	:tag('th')  :wikitext('Materials')	:attr('rowspan', 2) :done()
	:tag('th')  :wikitext('Artefacts')	:attr('rowspan', 2) :done()
	:tag('th')  :wikitext('XP/H')	:attr("rowspan",2) :done()

	if statsForNerds == 1 then
		row:tag("th")	:wikitext("Artefacts/H") :attr("rowspan", 2) :done()
	end

	row:tag("th")	:wikitext("Average Restore Cost") :attr("rowspan", 2) :done()
	:tag('th')  :wikitext('Materials/H')		:attr('rowspan', 2) :done()

	if statsForNerds == 1 then
		row:tag('th')  :wikitext('Materials Value')	:attr('rowspan', 2) :done()
		:tag('th')  :wikitext('GP Per Hour')	:attr('rowspan', 2) :done()
	end

	row:tag("th")	:wikitext("GP/XP")	:attr("rowspan",2)	:done()
	if has_target == true then
	row:tag("th")	:wikitext("Hours to Target")	:attr("rowspan", 2)	:done()
	end

	row:done()

	for index, hotspot in pairs(data.hotspots) do -- For every hotspot
		local e = hotspot.hitpoints
		if (e ~= nil and e ~= 0) and (tlvl +5 >= hotspot.level and alevel - difference <= hotspot.level) and (index ~= "Dragonkin remains (Desperate Measures)" and index ~= "Orthen rubble (Desperate Measures)" and index ~= "Fort debris" and index ~= "Forum entrance" and index ~= "Barricade (Archaeology)" and index ~= "Orthen rubble" and index ~= "Dragonkin remains") then	-- Remove excavations that cannot be done at the selected arch level, as well as excavations that can't be trained.

			local Tminxp = 0 -- Total min xp
			local Tavgxp = 0 -- Total avg xp
			local Tmaxxp = 0 -- Totalmaxxp
			local Tprofit = 0
			local mValue
			local artefactNum = 0
			local tRestoreCost, testingg

			if args.method == 'AFK' or args.method == 'Time Sprite Medium Intensity' or args.method == 'Time Sprite High Intensity' then

				local d = hotspot.failxp or (1*10^(0.0000965*(hotspot.level^2)))-- Finding the value of failure xp
				local a = (hotspot.successxp or d*9.3)   -- xp for successfully getting a material
				local b = hotspot.artefactxp or (100 * d)  --xp for finding an artefact
				local c = artefactXP(hotspot.artefacts[1][1])  --returns function, finds average experience of restoring one artefact

			--	hitpoints calculation
				if hotspot.level >19 and hotspot.hitpoints == nil then
					e = (17500/(1+(25*(1.035^(-2*(hotspot.level-20))))))+3000 --dm boi#9999 for formula usage
				end



				if skillcape == '120 cape' then --120 cape grants automatic 5-15% progress to next artefact, avg of 10%.
					e=e*0.9
				end

				--returns the hitpoints of one hotspot
				local g = hotspot.artefacts  --returns list of artefacts from one hotspot
				local ggained = (havg)/(e/precision) + tony*((havg)/(e/precision))  --total avg artefacts gained per hour, calculated by taking hitpoints / precision (which is damage dealt)
				local sp = SoilPrice(havg,hotspot)  --gets average profits for collecting soil
				if tostring(autoscreener) ~= 'None' then
					sp = 0
				end
				local materialboosts = 1+((roar-1)+(manual-1)+(data.sashbrush.doublemat_chance-1)*sashbrush )
				local f = havg * s * materialboosts --f stands for total raw materials gained, before fiend and furnace apply. drop an f in the chat


				local totalPrice = TotalRestoringPrice(havg, hotspot, precision)  --average price for restoring one artefact
				local mph = GetNumArtefactMaterials(havg,hotspot) --* 2  testing here
				local chronoteX = GetChronoteValue(index)  --Gets average chronote value of one artefact from one hotspot
				local x = (ggained * (1+((waterfiendchance - 1)+(fortune-1)))) * (totalPrice)  --calculating the average cost of all materials required for restoring artefacdts
				local i = (ggained * b)*(1+(spritexpboost-1)+(pylonboost-1)+(effort-1)+(roarboost-1)+dxp+(tea-1)) --i stands for total xp gained from finding artefacts
				if skillchompa.Level>mattock.Level then
					i = ((i*skillchompa.Boost)-i)
				end

				local j = (ggained * (1+((waterfiendchance - 1)+(fortune-1)))) * c --j stands for total xp gained from restoring artefacts
				--local totalmatsgained = f *materialboosts * (-1*(n-2)) * waterfiendchance --applies furnace perk, is a multiplicative multiplier with waterfiend chance and material boosts.
				local q = (n*f*a*materialboosts)*(1+(spritexpboost-1)+(pylonboost-1)+(effort-1)+(roarboost-1)+dxp+(tea-1)+tony*((havg)/(e/precision)))  --q stands for total xp for finding mats with + without furnace perk. no furnace perk, remember n=1. cancels.
				if skillchompa.Level>mattock.Level then
					q = ((q*skillchompa.Boost)-q)
				end
				local l = (havg * z * d)*(1+(spritexpboost-1)+(pylonboost-1)+(effort-1)+(roarboost-1)+dxp+(tea-1)) --l stands for total failure xp. make sense? get that L? hahahaha... good one Pog

				if skillchompa.Level>mattock.Level then
					l = ((l* (skillchompa.Boost / 2))-l)
				end

				local mp = FindProfits(havg,hotspot) --gets average profits for collecting materials

				local MAFKavg = l + q + j + i  --M means raw total xp/h without xp boosts. everything that follows the variable is logical.
				local boosts = ((1+(gmo-1) + (avatar-1) + (additional_xp-1)+ (torstol-1)+ (wise-1) )) --all xp multipliers, including ones that influence restoration xp

				local TAFKavg2--T means total xp/h including boosts.
				local hours  --then this... this is part 2 from the equation i figured out just a few lines earlier.
				local TAFKavg

				if remaining <= 0 then
					bxp = 0
					TAFKavg = MAFKavg * boosts
				elseif remaining < (bxp * boosts) + bxp then
					bxp = remaining/(boosts + 1) -- this DAMN formula took me 3 days to derive.. feeling frustrated and satisfied af that i figured this out. without algebra and fraction rules, i'd have never gotten here.
					TAFKavg2 = MAFKavg * boosts--T means total xp/h including boosts.
					hours = (remaining - bxp)/TAFKavg2  --then this... this is part 2 from the equation i figured out just a few lines earlier.
					TAFKavg = MAFKavg * boosts + (bxp/hours)
				else
					TAFKavg2 = MAFKavg * boosts--T means total xp/h including boosts.
					hours = (remaining - bxp)/TAFKavg2  --then this... this is part 2 from the equation i figured out just a few lines earlier.
					TAFKavg = MAFKavg * boosts + (bxp/hours)
				end   -- what it does is prevent ridiculously high amounts of bxp to accidentally overinflate xp/h rates. otherwise, it would use, say, the entire 900,000 bxp for a remaining xp amount of only 100,000. which isnt possible.

				local AFKProfit = ((1-(n-1))*f*(mp)) + tony*((havg)/(e/precision))*(mp) + (waterfiendchance*f - f)*(mp) + (f*fortune - f)*(mp) + ((ggained * (1+((waterfiendchance - 1)+(fortune-1)))) * chronoteX*chronoteprice*chronoteparam) - chargeprice  + sp -  x   - ((1-(dwarf-1)-(impsouled-1))*portablePrice*(1-(n-1))*f) - dwarfprice - powerburstprice - teaused - monocleused - ((havg * skillchompaprice) - (((havg * skillchompaprice) * skillchompaperk) - (havg * skillchompaprice))) - waterfiendprice -torstolPrice--TOTAL profit/loss calculation for the afk method!!! surprise surprise, arch makes you lose money. :P
				local mphValue = mph
				Tavgxp = TAFKavg
				Tprofit = AFKProfit
				mValue = (1-(n-1))*f + (waterfiendchance*f - f) + (f*fortune - f) + tony*((havg)/(e/precision))
				artefactNum = (ggained * (1+((waterfiendchance - 1)+(fortune-1))))
				tRestoreCost = totalPrice

				testingg = mphValue
			end

			local materialsList = {}
			local artefactsList = {}
			local numMaterials = 0
			local numArtefacts = 0

			for i,v in ipairs (hotspot.materials) do
				numMaterials = numMaterials + 1
			end

			for i,v in ipairs (hotspot.artefacts) do
				numArtefacts = numArtefacts + 1
			end

			for i,v in ipairs (hotspot.materials) do
				local endValue = ""


				if i == numMaterials then
					endValue = ""
				end

				table.insert(materialsList , "[[File:" .. v[1] .. ".png|" .. v[1] .. "|25x25px|link=" .. v[1] .. "]]" .. " [[" .. v[1] .. "]]" .. endValue)
			end

			for i,v in ipairs (hotspot.artefacts) do
				local endValue = ""

				if i == numArtefacts then
					endValue = ""
				end

				table.insert(artefactsList,"[[File:" .. v[1] .. ".png|" .. v[1] .. "|25x25px|link=" .. v[1] .. "]]" .. " [[" .. v[1] .. "]]" .. endValue)
			end

			local hotspot1 = "[[File:" .. index .. ".png|" .. index .. "|50x50px|link=" .. index .. "]]"

			local displayList = ("")

			for i,v in pairs (testingg) do
				displayList = (displayList .. "[[File:" .. i .. ".png|" .. i .. "|25x25px|link=" .. i .. "]]"  .. " "  .. tostring(math.floor(v * mValue))	.. "<br>")
			end

			local mValueColumn = ("")
			local mValueColumnPrice = 0

			for i,v in pairs (testingg) do
				displayVar = displayVar ..  " " .. tostring(i)
				mValueColumn = (mValueColumn .. "[[File:" .. i .. ".png|" .. i .. "|25x25px|link=" .. i .. "]]"  .. " "  .. commas(math.floor(gemw._price(i) * (v*mValue)))	.. "<br>")
				mValueColumnPrice = mValueColumnPrice + gemw._price(i)*(v*mValue)
			end

			mValueColumnPrice = math.floor(mValueColumnPrice)

			mValueColumn = mValueColumn .. "( " .. coins(mValueColumnPrice,"coins") .. ")"

			-- local start, end = string.find(index)
			if pylon == "Pylon active" then
				if hotspot.soil == "Ancient gravel" and index ~= "Venator remains" then
					outputTableData[index] = {
						["Level"] = hotspot.level,
						["Img"] = hotspot1,
						["Materials"] = table.concat(materialsList, '<br>'),
						["Artefacts"] = table.concat(artefactsList, '<br>'),
						["XP/H"] = Tavgxp,
						["Artefacts/H"] = tostring(artefactNum),
						["Restore Cost"] = tRestoreCost,
						["Materials/H"] = displayList,
						["MaterialsValue"] = {
							["Text"] = mValueColumn,
							["Sort"] = mValueColumnPrice
						},
						["GP/H"] = Tprofit,
						["GP/XP"] = Tprofit / Tavgxp,
						["HoursToTarget"] = trueremaining / Tavgxp,
					}
				end

			elseif pylon == "Osseus Roar" then
				if hotspot.soil == "Volcanic ash" then
					outputTableData[index] = {
						["Level"] = hotspot.level,
						["Img"] = hotspot1,
						["Materials"] = table.concat(materialsList, '<br>'),
						["Artefacts"] = table.concat(artefactsList, '<br>'),
						["XP/H"] = Tavgxp,
						["Artefacts/H"] = tostring(artefactNum),
						["Restore Cost"] = tRestoreCost,
						["Materials/H"] = displayList,
						["MaterialsValue"] = {
							["Text"] = mValueColumn,
							["Sort"] = mValueColumnPrice
						},
						["GP/H"] = Tprofit,
						["GP/XP"] = Tprofit / Tavgxp,
						["HoursToTarget"] = trueremaining / Tavgxp,
					}
				end

			elseif pylon == "None" then
				outputTableData[index] = {
					["Level"] = hotspot.level,
					["Img"] = hotspot1,
					["Materials"] = table.concat(materialsList, '<br>'),
					["Artefacts"] = table.concat(artefactsList, '<br>'),
					["XP/H"] = Tavgxp,
					["Artefacts/H"] = tostring(artefactNum),
					["Restore Cost"] = tRestoreCost,
					["Materials/H"] = displayList,
					["MaterialsValue"] = {
						["Text"] = mValueColumn,
						["Sort"] = mValueColumnPrice
					},
					["GP/H"] = Tprofit,
					["GP/XP"] = Tprofit / Tavgxp,
					["HoursToTarget"] = trueremaining / Tavgxp,
				}
			end
		end
	end

	local outputOrder = {}

	for i,v in pairs (outputTableData) do
		table.insert(outputOrder,i)
	end

	for x=1, #outputOrder-2 do
		local nextNodeLevel
		for i=1, #outputOrder-1 do
			local currentNodeLevel = outputTableData[outputOrder[i]].Level
			nextNodeLevel = outputTableData[outputOrder[i + 1]].Level

			if currentNodeLevel > nextNodeLevel then
				local temp = outputOrder[i+1]
				outputOrder[i+1] = outputOrder[i]
				outputOrder[i] = temp
			end
		end
	end

	for i=1, #outputOrder do
		local v = outputTableData[outputOrder[i]]

		local row_classes
	    if tonumber(alevel) >= tonumber(outputTableData[outputOrder[i]].Level) then
	        row_classes = 'table-bg-green'
	    else
	        row_classes ='table-bg-yellow sortbottom'
	    end

		local row = t:tag("tr") :addClass(row_classes)

		row:tag("td")	:wikitext(v["Level"])	:done()
		:tag("td")	:wikitext(v["Img"])		:done()
		:tag("td")	:wikitext("[["..outputOrder[i].."]]") :css("table-layout", "fixed")    :done()
		:tag("td")	:wikitext(v["Materials"]) :css("table-layout", "fixed")	:css('text-align', 'center')	:done()
		:tag("td")	:wikitext(v["Artefacts"]) :css('text-align', 'center')	:done()
		:tag("td")	:wikitext(fnum(math.ceil(v["XP/H"])))	:css('text-align', 'center')	:done()

		if statsForNerds == 1 then
			row:tag("td")	:wikitext(string.format("%.1f", math.floor(v["Artefacts/H"] * 10 + 0.5) / 10))	:css("text-align", "center") :done()
		end
		row:tag("td")	:wikitext(tostring(coins(math.floor(v["Restore Cost"]),"coins")))	:css("text-align", "center")	:done()
		:tag("td")	:wikitext(v["Materials/H"]) :css('text-align', 'center')	:done()

		if statsForNerds == 1 then
			row:tag("td")	:wikitext(v["MaterialsValue"]["Text"])	:css('text-align', 'center')	:attr('data-sort-value', v["MaterialsValue"]["Sort"])	:done()
			:tag("td")	:wikitext(coins(string.format("%.1f", math.floor(math.floor(v["GP/H"] * 10 + 0.5) / 10)),'coins')) :css('text-align', 'center')	:done()
		end
		row:tag("td")	:wikitext(coins(string.format("%.2f", ((v["GP/XP"] * 10 + 0.5) / 10)),'coins'))	:css("text-align", "center")	:done()
		if has_target == true then
		row:tag("td")	:wikitext(string.format("%.0f", v["HoursToTarget"] * 10 + 0.5) / 10)	:css("text-align", "center") :css("table-layout", "fixed")	:done()
		end
	end

	local msg = mw.html.create('div')

	-- Add message of xp needed to reach target
	if has_target then
		local msgtxt = 'To train archaeology from '..commas(axp)..' experience (level '..alevel..') to '..commas(txp)..' experience (level '..tlvl..'), '..commas(remaining)..' experience is required.'
		msg:tag('p'):css({['font-size'] = "1.1em", ['font-weight'] = "bold"}):wikitext(msgtxt):done()
	end

	return tostring(msg)..tostring(t) -- Final return of this function, should tell them the amount of xp they need to get from certain level to certain level.
end

-- [LIGHT CALCULATIONS FUNCTION BELOW] --
-- Parameters (pass these to the template you're invoking the function from, also make sure to name them in the same way, case-sensitive)
-- mattock (string) in the form of a mattock name from the indexes in the Archaeology data module
-- method (string) "AFK" or "Medium Intensity" or "High Intensity"
-- hotspotName (string) Should be the same as the hotspot name in the archaeology data module

-- In your template, give one parameter to the function directly which is the name of the hotspot you're using it for.
-- Make sure it's exactly the same as the string appears as an index in the hotspots dictionary in the data module.
function p.lightCalculations(frame) -- Take these parameters and output calculation values.
	local args = frame:getParent().args
	local mattock = args.mattock
	local method = args.method
	local hotspotName = args.name
	local crit_chance = data.critchance
	local s = 0.21  --s is for successchance, finally using a letter related to the word ;p
	local precision = data.mattocks[mattock].Precision  --ironically this isn't precision.
	local chronoteprice = gemw._price("Chronotes") --price of chronotes for profit calc
	local havg = 1300
	local soilchance = 0.14  --current calculated percentage of gaining soil
	local soilgained = (soilchance * havg)  --total soil gained/h
	local z = (1 - s) -- fail chance
	local outputTableData = {}
	local spritesuccesschance = 0.05
	local xpPerHour = 0
	local gpPerXP = 12.5
	local totalCalc = 3000000
	local restorationCost = 150000000000000
	local gatheringOnly = 15000
	local spriteprecision = 1.05
	local spritexpboost = 1
	if method == "Medium Intensity" or method == "High intensity" then
		spritexpboost = 1.2
	end
	if method == "Medium intensity" then
	    precision = precision * 1.1
	elseif method == "High intensity" then
		precision = precision * 1.1 * spriteprecision
	end
	if method == "High intensity" then  --calculating success chance
		s = s + spritesuccesschance
	end


	local Tminxp = 0 -- Total min xp
	local Tavgxp = 0 -- Total avg xp
	local Tmaxxp = 0 -- Totalmaxxp
	local Tprofit = 0
	local mValue
	local artefactNum = 0
	local tRestoreCost
	local ls = 0
	local qs = 0
	local is = 123
	local js = 0
	local Tavgxps = 0
	local Tprofits = 0
	local extension = false

	-- Table headers --
	-- Just make it so that the values to be in the table are variables that are or "None",
	-- and whenever page updates correctly they'll show.
	if hotspotName:match("Bandos") then
		hotspotName = "Bandos's sanctum debris"
	elseif hotspotName:match("Howl") then
		hotspotName = "Howl's workshop debris"
	elseif hotspotName:match("Kyzaj") then
		hotspotName = "Kyzaj champion's boudoir"
	elseif hotspotName:match("Yubiusk") then
		hotspotName = "Yu'biusk animal pen"
	end
	local r = data.hotspots[hotspotName]

	if (args.method == 'AFK' or args.method == 'Medium intensity' or args.method == 'High intensity') and r then
		local d = r.failxp or (1*10^(0.0000965*(r.level^2)))-- Finding the value of failure xp
		local a = (r.successxp or d*9.3)   -- xp for successfully getting a material
		local b = r.artefactxp or (100 * d)  --xp for finding an artefact
		local c = artefactXP(r.artefacts[1][1])  --returns function, finds average experience of restoring one artefact
		local e = r.hitpoints  --returns the hitpoints of one hotspot
			if r.level >19 --[[and r.level <=76--]] then
				e = (17500/(1+(25*(1.035^(-2*(r.level-20))))))+3000 --dm boi#9999 for formula usage
			end
		local g = r.artefacts  --returns list of artefacts from one hotspot
		local ggained = (havg)/(e/precision) --total avg artefacts gained per hour, calculated by taking hitpoints / precision (which is damage dealt)
		local sp = SoilPrice(havg,r)  --gets average profits for collecting soil
		local mph = GetNumArtefactMaterials(havg,r)
		local chronoteX = GetChronoteValue(hotspotName)  --Gets average chronote value of one artefact from one hotspot
		local totalPrice = TotalRestoringPrice(havg, r, precision)  --average price for restoring one artefact
		local x = ggained * (totalPrice)  --calculating the average cost of all materials required for restoring artefacdts
		local i = ggained * b * spritexpboost --i stands for total xp gained from finding artefacts
		local j = ggained * c --j stands for total xp gained from restoring artefacts
		local f = havg * s  --f stands for total raw materials gained, before fiend and furnace apply. drop an f in the chat
		local q = f*a*spritexpboost  --q stands for total xp for finding mats with + without furnace perk. no furnace perk, remember n=1. cancels.
		local l = havg * z * d * spritexpboost --l stands for total failure xp. make sense? get that L? hahahaha... good one Pog
		local mp = FindProfits(havg,r) --gets average profits for collecting materials
		local TAFKavg = l + q + j + i  --M means raw total xp/h without xp boosts. everything that follows the variable is logical.
		local AFKProfit = mp + (ggained * chronoteX*chronoteprice) + sp -  x --TOTAL profit/loss calculation for the afk method!!! surprise surprise, arch makes you lose money. :P
		Tavgxps = TAFKavg
		Tprofits = AFKProfit
		ls = l
		qs = q
		is = i
		js = j
	elseif not r then
		extension = true
	end

	local displayTable = mw.html.create("table")
	displayTable:addClass("wikitable")

	displayTable:tag("caption")
		:wikitext(scp("Archaeology") .. " Base XP per hour")
	:done()

	displayTable
	:tag("tr")
		:tag("th")
			:attr("colspan", "2")
			:wikitext("Gathering only")
		:done()
		:tag("td")
			:attr("colspan", "2")
			:wikitext(commas(math.floor(ls + qs + is)))
		:done()
	:done()
	:tag("tr")
		:tag("th")
			:attr("colspan", "2")
			:wikitext("Restoration")
		:done()
		:tag("td")
			:attr("colspan", "2")
			:wikitext(commas(math.floor(js)))
		:done()
	:done()
	:tag("tr")
		:tag("th")
			:attr("colspan", "2")
			:wikitext("Total")
		:done()
		:tag("td")
			:attr("colspan", "2")
			:css("font-weight", "bold")
			:wikitext(commas(math.floor(Tavgxps)))
		:done()
	:done()
	:tag("tr")
		:tag("th")
			:attr("colspan", "2")
			:wikitext("GP/XP")
		:done()
		:tag("td")
			:attr("colspan", "2")
			:wikitext(coins(string.format("%.2f", (((Tprofits/Tavgxps) * 10 + 0.5) / 10)), 'coins'))
		:done()
	:done()
	:tag("tr")
		:tag("td")
			:attr("colspan", "3")
			:css("text-align", "center")
			:tag("small")
				:wikitext("To see more information about this hotspot and Archaeology upgrades, visit [[Calculator:Archaeology/Hotspot]].")
			:done()
		:done()
	:done()

	if xpToReach and timeToReachLvl then
		return tostring(displayTable) .. tostring(xpToReachLvl) .. tostring(timeToReachLvl)
	elseif extension then
		return "Please make sure you have inputted the parameters correctly."
	else
		return tostring(displayTable)
	end
end

return p