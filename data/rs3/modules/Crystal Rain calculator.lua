-- <pre>
local p = {}

local yesno = require ("Module:Yesno")
local lang = mw.getContentLanguage()

function p.main(frame)
	local invokeArgs = frame.args
    local args = frame:getParent().args
    
    return p._main( invokeArgs, args )
end

function p._main(invokeArgs,args)
	
	local ad = tonumber(args.AD) or 0
    local rangedlvl = tonumber(args.ranged) or 0
    local preciseRank = tonumber(args.precise) or 0
    local eruptiveRank = tonumber(args.er) or 0
    local weaponSwitch = args.weaponSwitch
    local erSwitchRank = tonumber(args.erswitch) or -1
    local splitSoul = args.splitSoul or ""
    local ruthlessRank = tonumber(args.ruthless) or 0
    local ruthlessStacks = tonumber(args.rstacks) or 0
    local bitingRank = tonumber(args.biting) or 0
    local bitingLevel20 = args.bitinglvl20
    local equilibriumRank = tonumber(args.equilibrium) or 0
    local pocket = args.pocket
    local potion = args.potion
    local berserkBloodEssence = args.essence or ""
    local prayer = args.prayer
    local aura = args.aura
    local vuln = args.vuln
    local swiftness = args.swiftness
    local dhrelic = args.dhrelic
    local ripper = tonumber(args.ripper) or 0
    local telosBeam = args.telosBeam
    
	return calculateDamage(ad,rangedlvl,preciseRank,eruptiveRank,weaponSwitch,erSwitchRank,splitSoul,ruthlessRank,ruthlessStacks,bitingRank,bitingLevel20,equilibriumRank,pocket,potion,berserkBloodEssence,prayer,aura,vuln,swiftness,dhrelic,ripper,telosBeam)
	
end

function calculateDamage(ad,rangedlvl,preciseRank,eruptiveRank,weaponSwitch,erSwitchRank,splitSoul,ruthlessRank,ruthlessStacks,bitingRank,bitingLevel20,equilibriumRank,pocket,potion,berserkBloodEssence,prayer,aura,vuln,swiftness,dhrelic,ripper,telosBeam)
	
	-- calculate effective level and Ability damage (AD)
	local lvlMult = 1
	local lvlAdd = 0
	if(potion=="Elder overload potion") then lvlMult = 1.17; lvlAdd = 5
	elseif(potion=="Supreme overload potion" or potion=="Supreme ranging potion") then lvlMult = 1.16; lvlAdd = 4
	elseif(potion=="Overload") then lvlMult = 1.15; lvlAdd = 3
	end
	local lvlAura = 0
	if(aura=="Reckless") then lvlAura = 0.1 end
	
	local rangedlvlEff = rangedlvl
	if(potion=="Supreme ranging potion") then
		rangedlvlEff = math.floor(rangedlvl*lvlMult+lvlAdd)
		if(berserkBloodEssence=="Yes") then -- 133 stats at level 99 
			rangedlvlEff = rangedlvlEff + math.floor(rangedlvl*1.14+2) - rangedlvl
		end
	elseif(potion=="None") then
		rangedlvlEff = math.floor(rangedlvl*(lvlAura + lvlMult))
		if(berserkBloodEssence=="Yes") then -- 114 stats at level 99
			rangedlvlEff = rangedlvlEff + math.floor(rangedlvl*1.14+2) - rangedlvl
		end
	else --overloads
		rangedlvlEff = math.floor(rangedlvl*(lvlAura + lvlMult)+lvlAdd)
	end
	
	local prayerMod = 1
	if(prayer=="Desolation") then prayerMod = 1.12
	elseif(prayer=="Anguish") then prayerMod = 1.10
	elseif(prayer=="Leech Range Strength + Amulet of zealots") then prayerMod = 1.18
	elseif(prayer=="Overpowering Force + Amulet of zealots") then prayerMod = 1.16
	elseif(prayer=="Rigour") then prayerMod = 1.08
	end
	
	--local adEff = math.floor(ad*prayerMod)
	
	-- base sgb arrow range %s
	local arrowFixedPercent = 125 -- same for all arrows
	local arrowVarPercent = 30 -- same for all arrows

	--base
	arrowFixedBase= math.floor(ad*arrowFixedPercent/100)
	arrowVarBase = math.floor(ad*arrowVarPercent/100)
	arrowFixed = math.floor(arrowFixedBase*prayerMod) -- prayerMod applied here
	arrowVar = math.floor(arrowVarBase*prayerMod) -- prayerMod applied here

	--boosted
	arrowFixed = arrowFixed + 4*(rangedlvlEff - rangedlvl)
	arrowVar = arrowVar + 4*(rangedlvlEff - rangedlvl)

	--precise
	local Aprecise = math.floor(.015*preciseRank*(arrowFixed+arrowVar))
	arrowFixed = arrowFixed + Aprecise
	arrowVar = arrowVar - Aprecise
	
	-- calculate p crit
	local bitingMod = 0
	if(bitingLevel20=="Yes") then bitingMod = 1 end
	local pCrit = 0.1 + .02*bitingRank*(1+.1*bitingMod) -- 10% base crit, plus biting perk
	if(pocket=="Erethdor's Grimoire") then pCrit = pCrit + 0.12 end
	if(equilibriumRank~=0) then pCrit = 0 end

	--calculate hits after vuln/swiftness/scrim
	local ruthlessMod = 0.005*ruthlessRank*ruthlessStacks
	local eruptiveMod = 0.005*eruptiveRank
	local vulnMod = 0
	if(vuln=="Yes") then vulnMod = 0.1 end
	local swiftnessMod = 0
	if(swiftness=="Yes" or swiftness=="Yes (cast on last few ticks)") then swiftnessMod = 0.5 end
	local auraMod = 0
	if(aura=="Mahjarrat") then auraMod = 0.05
	elseif(aura=="Reckless" and (swiftness=="Yes (cast on last few ticks)" or swiftness=="No")) then auraMod = 0.1
	elseif(aura=="Reckless" and swiftness=="Yes") then auraMod = 0
	end
	local pocketMod = 0
	if(pocket=="Scrimshaw of cruelty") then pocketMod = 0.05
	elseif(pocket=="Superior scrimshaw of cruelty") then pocketMod = 0.0666
	elseif(pocket=="Scripture of Ful") then pocketMod = 0.20
	end
	local equilibriumMod = 0
	if(equilibriumRank~=0) then equilibriumMod = 0.06 + 0.02*equilibriumRank end
	local berserkersFury = dhrelic/100
	local ripperDemonPassive = ripper/100
	local telosRedBeamMod = 0
	local telosBlackBeamMod = 0
	if(telosBeam=="Player is in black beam (Phases 2 or 5)") then telosBlackBeamMod=-0.30
	elseif(telosBeam=="Telos is in black beam (Phase 2)") then telosBlackBeamMod=-0.20
	elseif(telosBeam=="Player is in red beam (Phase 3)") then telosRedBeamMod=0.30
	elseif(telosBeam=="Player is in red beam; Telos is in black beam (Phase 5)") then telosRedBeamMod=0.30; telosBlackBeamMod=-0.20
	elseif(telosBeam=="Player is not in red beam; Telos is in black beam (Phase 5)") then telosBlackBeamMod=-0.20
	end
	local equilAuraMod = 0
	if(aura=="Equilibrium") then equilAuraMod = 0.12 end
	local critMod = 0.5 * pCrit
	local finalMod = (1+ruthlessMod) * (1+eruptiveMod) * (1+vulnMod) * (1+swiftnessMod) * (1+auraMod) * (1+pocketMod) * (1+equilibriumMod) * (1+berserkersFury) * (1+ripperDemonPassive) * (1+telosRedBeamMod) * (1+telosBlackBeamMod) * (1+equilAuraMod) * (1+critMod)
	
	--calculate average damage
	arrowMin = arrowFixed * finalMod
	arrowMax = (arrowFixed + arrowVar) * finalMod
	arrowAverage = (arrowMin + arrowMax) / 2
	
	--calculate ecb spec damages
	function dmgSplitSoul(n)
		local amountHealed = (math.floor(math.min(2000,n)*.1) + math.floor(math.max(0,math.min(2000,n-2000))*.05) + math.floor(math.max(0,n-4000)*.0125))
		local ammyOfSoulMod = 1.375
		if(splitSoul==("Yes (without Amulet of Souls)")) then return math.floor( math.floor(amountHealed*4) * (1+vulnMod) )
		elseif(splitSoul==("Yes (with Amulet of Souls)")) then return math.floor( math.floor(amountHealed*4*ammyOfSoulMod) * (1+vulnMod) )
		else return 0
		end
	end
	
	--calculate ecb average damages
	local ecbAverage = (dmgSplitSoul(arrowMin) + dmgSplitSoul(arrowMax))/2
	
	--create arrow damage table
	local resultsDiv = mw.html.create( 'div' )
	local resultsTable = mw.html.create( 'table' )
	if(splitSoul=="No" or splitSoul=="") then
		resultsTable:addClass( 'wikitable' )
				:addClass( 'align-center-1 align-center-2 align-center-3' )
				:tag( 'caption' )
					:wikitext( 'Average damage per arrow.' )				
					:css('text-align', 'left')
			:tag( 'tr' )
				:tag( 'th' )
					:wikitext( 'Minimum')
				:done()
				:tag( 'th' )
					:wikitext( 'Maximum')
				:done()
				:tag( 'th' )
					:wikitext( 'Average')
				:done()
			:done()
		:done()
		:tag( 'tr' )
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowMin+0.5)) ))
			:done()
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowMax+0.5)) ))
			:done()
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowAverage+0.5)) ))
			:done()
		:done()
	else
		resultsTable:addClass( 'wikitable' )
				:addClass( 'align-center-1 align-center-2 align-center-3 align-center-4 align-center-5' )
				:tag( 'caption' )
					:wikitext( 'Average damage per arrow, including split soul.' )	
			:tag( 'tr' )
				:tag( 'th' )
					:wikitext( 'Minimum')
				:done()
				:tag( 'th' )
					:wikitext( 'Maximum')
				:done()
				:tag( 'th' )
					:wikitext( 'Average')
				:done()
				:tag( 'th' )
					:wikitext( 'Average from Split Soul')
				:done()
				:tag( 'th' )
					:wikitext( 'Average from Arrow + Split Soul')
				:done()
			:done()
		:done()
		:tag( 'tr' )
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowMin+0.5)) ))
			:done()
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowMax+0.5)) ))
			:done()
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowAverage+0.5)) ))
			:done()
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(ecbAverage+0.5)) ))
			:done()
			:tag( 'td' )
				:wikitext ( string.format("%s",lang:formatNum(math.floor(arrowAverage+ecbAverage+0.5)) ))
			:done()
		:done()
	end
	
	--create arrays based on NPC size
	local nArrowsFromNPCSize = {1,3/2,7/3,7/2,5}

	local npcSizeDiv = mw.html.create( 'div' )
	local npcSizeTable = mw.html.create( 'table' )
	if(splitSoul=="No" or splitSoul=="") then
		npcSizeTable:addClass( 'wikitable' )
				:addClass( 'align-center-1 align-center-2 align-center-3' )
				:tag( 'caption' )
					:wikitext( 'Average damage based on the NPC size. In general, damage increases with the NPC size.' )
					:css('text-align', 'left')
			:tag( 'tr' )
				:tag( 'th' )
					:wikitext( 'NPC Size' )
				:done()
				:tag( 'th' )
					:wikitext( 'Expected number of Arrows' )
				:done()
				:tag( 'th' )
					:wikitext( 'Average Damage')
				:done()
			:done()
		:done()
		for size = 1,5 do
			local nArrows = nArrowsFromNPCSize[size]
			npcSizeTable:tag( 'tr' )
				:tag( 'td' )
					:wikitext ( string.format("%dx%d",size,size) )
				:done()
				:tag( 'td' )
					:wikitext ( string.format("%.2f",nArrows) )
				:done()
				:tag( 'td' )
					:wikitext ( string.format("%s",lang:formatNum(math.floor(nArrows*arrowAverage+0.5)) ))
				:done()
			:done()
		end
	else
		npcSizeTable:addClass( 'wikitable' )
				:addClass( 'align-center-1 align-center-2 align-center-3 align-center-4 align-center-5' )
				:tag( 'caption' )
					:wikitext( 'Average damage based on the NPC size. In general, damage increases with the NPC size.' )
			:tag( 'tr' )
				:tag( 'th' )
					:wikitext( 'NPC Size' )
				:done()
				:tag( 'th' )
					:wikitext( 'Expected number of Arrows' )
				:done()
				:tag( 'th' )
					:wikitext( 'Average from arrows')
				:done()
				:tag( 'th' )
					:wikitext( 'Average from Split Soul')
				:done()
				:tag( 'th' )
					:wikitext( 'Total Average')
				:done()
			:done()
		:done()
		for size = 1,5 do
			local nArrows = nArrowsFromNPCSize[size]
			npcSizeTable:tag( 'tr' )
				:tag( 'td' )
					:wikitext ( string.format("%dx%d",size,size) )
				:done()
				:tag( 'td' )
					:wikitext ( string.format("%.2f",nArrows) )
				:done()
				:tag( 'td' )
					:wikitext ( string.format("%s",lang:formatNum(math.floor(nArrows*arrowAverage+0.5)) ))
				:done()
				:tag( 'td' )
					:wikitext ( string.format("%s",lang:formatNum(math.floor(nArrows*ecbAverage+0.5)) ))
				:done()
				:tag( 'td' )
					:wikitext ( string.format("%s",lang:formatNum(math.floor(nArrows*arrowAverage+nArrows*ecbAverage+0.5)) ))
				:done()
			:done()
		end
	end

	--return results (table)
	resultsDiv:node(tostring(resultsTable))
	npcSizeDiv:node(tostring(npcSizeTable))
	return resultsDiv, npcSizeTable
end

return p
-- </nowiki>