-- <pre>
local p = {}

local chart = require( 'Module:Chart data' )
local yesno = require ("Module:Yesno")
local lang = mw.getContentLanguage()
local min = math.min
local max = math.max
local floor = math.floor
local ceil = math.ceil
local abs = math.abs

function plink(itemname)
    return string.format("[[File:%s.png|link=%s]] [[%s]]",itemname,itemname,itemname)
end

function splitSoul(damage,secondary,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
    local amountHealed = floor(min(2000,damage)*.1) + floor(max(0,min(2000,damage-2000))*.05) + floor(max(0,damage-4000)*.0125)
    if(secondary~=0) then
    	amountHealed = floor(min(2000,damage)*.1*.5) + floor(max(0,min(2000,damage-2000))*.05*.5) + floor(max(0,damage-4000)*.0125*.5)
    end
    local avgIncreaseHealed = 0    
    if souls then
        avgIncreaseHealed = floor(amountHealed*.375)
    end
    local damageFromSpec = min(10000,floor(floor(floor(floor(floor( (.5*floor(amountHealed*4) + .5*floor((amountHealed+avgIncreaseHealed)*4)) * vulnMod) * slayerPerkMod) * slayerAbilityMod) * spiderMod) * croesusDeathsporesMod))
	damageFromSpec = min(damageFromSpec + floor(0.2*necroAD),floor(damageFromSpec * hauntedMod))
    return min(10000,damageFromSpec)
end
function splitSoulCap(splitSoulDamage)
	return min(10000,splitSoulDamage)
end

function damageAfterCap(damage,cap)
    return min(damage,cap)
end
function jasCap(damage,icyTempest)
	local maxHit = 30000
	if (icyTempest) then maxHit = 32000 end
    return min(damage,maxHit)
end
function wenCap(damage,icyTempest)
    local maxHit = 10000
	if (icyTempest) then maxHit = 13000 end
    return min(damage,maxHit)
end
function damageAfterMods(damage,vulnMod,metaMod,berserkMod,auraSlotMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
	local step1 = floor(damage * vulnMod)
	local step2 = floor(step1 * metaMod)
	local step3 = floor(step2 * berserkMod)
	local step4 = floor(step3 * auraSlotMod)
	local step5 = floor(step4 * slayerPerkMod)
	local step6 = floor(step5 * slayerAbilityMod)
	local step7 = floor(step6 * spiderMod)
	local step8 = floor(step7 * croesusDeathsporesMod)
	local step9 = min(step8 + floor(0.2*necroAD),floor(step8 * hauntedMod))
	local finalDamageAfterMods = step9
	return finalDamageAfterMods
end

function p.main(frame)
	local invokeArgs = frame.args
    local args = frame:getParent().args
    
    return p._main( invokeArgs, args )
end

function p._main( invokeArgs, args )
	local ad = tonumber(args.AD)
	--local baseDamage = tonumber(args.baseDamage) or 0
	local dpm = tonumber(args.dpm)
	local jasPercentage = tonumber(args.jasPercentage) or 0
	local wenNTargets = tonumber(args.wenNTargets) or 0
	local fulPercentage = tonumber(args.fulPercentage) or 0
	local amascutNHits = tonumber(args.amascutNHits) or 0
	local amascutNTargets = tonumber(args.amascutNTargets) or 0
	local damageCap = args.damageCap --damage cap to hit after Split Soul
	local leng = yesno(args.leng) or false
	local ecb = yesno(args.ecb) or false
	local splitSoulIncantation = yesno(args.splitSoulIncantation) or false
	local souls = yesno(args.souls) or false
	local uptime = tonumber(args.uptime) or 0
	local auraSlot = args.auraSlot --None, Berserker/Maniacal/Reckless aura, Mahjarrat aura
	local vuln = yesno(args.vuln) or false
	local haunted = yesno(args.haunted) or false
	local necroAD = tonumber(args.necroAD) or 0
	local meta = yesno(args.meta) or false
	local berserk = yesno(args.berserk) or false
	local ultPercentage = tonumber(args.ultPercentage) or 0
	local slayerPerk = yesno(args.slayerPerk) or false
	local slayerAbility = yesno(args.slayerAbility) or false
	local spider = args.spider --0%, 2%, 3%
	local croesusDeathspores = yesno(args.croesusDeathspores) or false
	local hits = tonumber(args.hits) or 0
	
	--quick calcs
	local baseDamage = ceil(dpm*1000/hits)
	local uptime = uptime/100
	local ultFraction = ultPercentage/100
	
	--damage cap
	local damageCapValue = 999999
	if(damageCap~="None") then
		damageCapValue = tonumber(args.damageCap)
	end
	
	--damage modifiers
	local vulnMod = 1; if(vuln) then vulnMod = 1.1 end
	local metaMod = 1; if(meta) then metaMod = 1.625 end
	local berserkMod = 1; if(berserk) then berserkMod = 2 end
	local auraSlotModYesUlt = 1; if(auraSlot == "Berserker/Maniacal/Reckless aura" and (berserkMod == 1 and metaMod == 1)) then auraSlotModYesUlt = 1.1 elseif (auraSlot == "Mahjarrat aura") then auraSlotModYesUlt = 1.05 end
	local auraSlotModNoUlt = 1; if(auraSlot == "Berserker/Maniacal/Reckless aura") then auraSlotModNoUlt = 1.1 elseif (auraSlot == "Mahjarrat aura") then auraSlotModNoUlt = 1.05 end
	
	local slayerPerkMod = 1; if(slayerPerk) then slayerPerkMod = 1.07 end
	local slayerAbilityMod = 1; if(slayerAbility) then slayerAbilityMod = 1.15 end
	local spiderMod = 1; if (spider=="2%") then spiderMod = 1.02 elseif (spider=="3%") then spiderMod = 1.03 end 
	local croesusDeathsporesMod = 1; if(croesusDeathspores) then croesusDeathsporesMod = 1.1 end
	local hauntedMod = 1; if (haunted) then hauntedMod = 1.1 end

	--calculate dpm
	local finalDamage = (1-ultFraction)*damageAfterMods(baseDamage,vulnMod,1,1,auraSlotModNoUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) + ultFraction*damageAfterMods(baseDamage,vulnMod,metaMod,berserkMod,auraSlotModYesUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
	local baseSplitSoul = 0
	local finalSplitSoul = 0
	if (ecb or splitSoulIncantation) then
		baseSplitSoul = splitSoulCap(splitSoul(baseDamage,0,souls,1,1,1,1,1,1,0))
		finalSplitSoul = splitSoulCap(splitSoul(finalDamage,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD))
	end
	local baseDamageDPM = damageAfterCap(baseDamage,damageCapValue)*hits/1000
	local baseSplitSoulDPM = baseSplitSoul*hits/1000
	local finalDPMUncapped = (finalDamage + finalSplitSoul*uptime)*hits/1000
	finalDamage = floor((1-ultFraction)*damageAfterCap(damageAfterMods(baseDamage,vulnMod,1,1,auraSlotModNoUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD),damageCapValue) + ultFraction*damageAfterCap(damageAfterMods(baseDamage,vulnMod,metaMod,berserkMod,auraSlotModYesUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD),damageCapValue))
	local finalDamageDPM = finalDamage*hits/1000
	local finalSplitSoulDPM = finalSplitSoul*hits/1000
	local baseDPM = baseDamageDPM + baseSplitSoulDPM*uptime
	local finalDPM = finalDamageDPM + finalSplitSoulDPM*uptime

	--scripture hits (sum of InJas + OutJas = 26 ticks)
	local nHitsInJas = hits/100*17 --Time Rift lands 17t
	local nHitsOutJas = hits/100*9 --cooldown after
	local nTotalHitsInCooldown = nHitsInJas + nHitsOutJas
	local procChance = 1/15
	
	--plot info
	local stepSize = max(1,ceil(baseDamage/100))
	local jasIncrease = { {x=0, y=0} }
	local wenIncrease = { {x=0, y=max(0,wenNTargets*ad*99)} }
	local fulIncrease = { {x=0, y=0} }
	local amascutIncrease = { {x=0, y=0} }
	if amascutNTargets > 0 then
		amascutIncrease = { {x=0, y=max(0,amascutNTargets*ad*99)} }
	end
	local arrLen = 1
	local playerTotalDamageSingleValue = 0
	local jasDamageIncreaseOverCycleSingleValue = 0
	local wenDamageIncreaseOverCycleSingleValue = 0
	local fulDamageIncreaseOverCycleSingleValue = 0
	local amascutDamageIncreaseOverCycleSingleValue = 0
	local jasDamageIncreaseOverCycleSingleValuePrevious = 0
	local wenDamageIncreaseOverCycleSingleValuePrevious = 0
	local fulDamageIncreaseOverCycleSingleValuePrevious = 0
	local amascutDamageIncreaseOverCycleSingleValuePrevious = 0
	local combinedDamageSingleValue = 0
	local damageIncreaseSingleValue = 0
	local damageIncreaseOverCycleSingleValue = 0
	local foundBaseDamageValue = -999
	local foundBaseDamageValuePrevious = -999
	
	local wenBeamDamageSingleValue = 0
	local wenShatterDamageSingleValue = 0
	
	--calculate damage values and store
	local maxValue = max(ceil(100000/hits),ceil(floor((2*finalDPMUncapped*1000)/100)*100/hits))
	for i = 1, maxValue, stepSize do
		----------------
		--- Baseline ---
		----------------
		--uncapped values
		local damageNoUlt = damageAfterMods(i,vulnMod,1,1,auraSlotModNoUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
		local damageYesUlt = damageAfterMods(i,vulnMod,metaMod,berserkMod,auraSlotModYesUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
		local damage = (1-ultFraction)*damageNoUlt + ultFraction*damageYesUlt
		local damageWithCap = (1-ultFraction)*damageAfterCap(damageNoUlt,damageCapValue) + ultFraction*damageAfterCap(damageYesUlt,damageCapValue)
		local splitSoulDamage = 0
		if (ecb or splitSoulIncantation) then
			splitSoulDamageNoUlt = splitSoul(damageNoUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			splitSoulDamageYesUlt = splitSoul(damageYesUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			splitSoulDamage = (1-ultFraction)*splitSoulDamageNoUlt + ultFraction*splitSoulDamageYesUlt
		end
		local finalDamageDPM_i = damage*hits/1000
		local finalSplitSoulDPM_i = splitSoulDamage*hits/1000
		local finalDPM_i = finalDamageDPM_i + finalSplitSoulDPM_i*uptime --removed floor function so values don't stack on same DPM value on plot

		-----------
		--- JAS ---
		-----------
		---cycle---
		-- n hits to proc, nth hit contributes toward damage (n-1) do not. there are 17t where any hits that land will contribute, starting the tick after proc
		
		local playerDamageTotalInJas = floor((damage+splitSoulDamage*uptime)*nHitsInJas)
		local playerDamageTotalInJasCap = floor((damageWithCap+splitSoulCap(splitSoulDamage)*uptime)*nHitsInJas)
		local jasDamage = floor(playerDamageTotalInJas*0.2)
		local jasDamageNoUlt = damageAfterMods(jasDamage,vulnMod,metaMod,1,auraSlotModNoUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) --berserk does not affect jas hit
		local jasDamageYesUlt = damageAfterMods(jasDamage,vulnMod,metaMod,1,auraSlotModYesUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) --berserk does not affect jas hit
		jasDamage = (1-ultFraction)*jasDamageNoUlt + ultFraction*jasDamageYesUlt
		local jasSplitSoulDamage = 0
		if (ecb or splitSoulIncantation) then
			jasSplitSoulDamage = splitSoulCap(splitSoul(jasDamage,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD))
		end
		jasDamage = jasCap(jasDamage,leng)
		--combined
		local combinedInJas = playerDamageTotalInJasCap + jasDamage + floor(jasSplitSoulDamage*uptime)
		local jasDamageIncreaseOverCycle = max(0,nHitsInJas*(combinedInJas/playerDamageTotalInJasCap-1)/(nTotalHitsInCooldown-1+1/procChance)*100)
		local jasFraction = jasPercentage/100 --fraction of damage that is affected by Jas (non auto-attacks, etc.)
		if(finalDPM_i<=max(100,floor((2*finalDPMUncapped+50)/100)*100)) then
			jasIncrease[arrLen + 1] = { x=finalDPM_i, y=jasFraction*jasDamageIncreaseOverCycle }
		end
		
		-----------
		--- WEN ---
		-----------
		---cycle---
		-- n hits to proc, damage is completely dependant on ability damage and other boosts. can't proc again for 15s
		
		local wenBeamDamage = floor(ad*0.5*(2.4+4)/100)
		local wenBeamDamageNoUlt = damageAfterMods(wenBeamDamage,vulnMod,metaMod,1,auraSlotModNoUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) --berserk does not affect wen hit
		local wenBeamDamageYesUlt = damageAfterMods(wenBeamDamage,vulnMod,metaMod,1,auraSlotModYesUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) --berserk does not affect wen hit
		wenBeamDamage = (1-ultFraction)*wenBeamDamageNoUlt + ultFraction*wenBeamDamageYesUlt
		local wenShatterDamage = floor(ad*0.5*(2.4+4))
		local wenShatterDamageNoUlt = damageAfterMods(wenShatterDamage,vulnMod,metaMod,1,auraSlotModNoUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) --berserk does not affect wen hit
		local wenShatterDamageYesUlt = damageAfterMods(wenShatterDamage,vulnMod,metaMod,1,auraSlotModYesUlt,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD) --berserk does not affect wen hit
		wenShatterDamage = (1-ultFraction)*wenShatterDamageNoUlt + ultFraction*wenShatterDamageYesUlt
		local wenBeamSplitSoulDamage = 0
		local wenShatterSplitSoulDamage = 0
		local wenBeamSplitSoulSecondaryDamage = 0
		local wenShatterSplitSoulSecondaryDamage = 0
		if (ecb or splitSoulIncantation) then
			wenBeamSplitSoulDamage = splitSoulCap(splitSoul(wenBeamDamage,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD))
			wenShatterSplitSoulDamage = splitSoulCap(splitSoul(wenShatterDamage,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD))
			wenBeamSplitSoulSecondaryDamage = splitSoulCap(splitSoul(wenBeamDamage,1,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD))
			wenShatterSplitSoulSecondaryDamage = splitSoulCap(splitSoul(wenShatterDamage,1,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD))
		end
		wenBeamDamage = wenCap(wenBeamDamage,leng)
		wenShatterDamage = wenCap(wenShatterDamage,leng)
		wenCombinedDamage = wenNTargets*(5*wenBeamDamage + wenShatterDamage)
		wenCombinedSplitSoulDamage = min(1,wenNTargets)*(5*floor(wenBeamSplitSoulDamage*uptime) + floor(wenShatterSplitSoulDamage*uptime)) + max(0,wenNTargets-1)*(5*floor(wenBeamSplitSoulSecondaryDamage*uptime) + floor(wenShatterSplitSoulSecondaryDamage*uptime))
		local playerDamageInWen = nTotalHitsInCooldown*(damageWithCap+floor(splitSoulCap(splitSoulDamage)*uptime))
		local wenDamageIncreaseOverCycle = max(0,nTotalHitsInCooldown*(wenCombinedDamage+wenCombinedSplitSoulDamage)/playerDamageInWen/(nTotalHitsInCooldown-1+1/procChance)*100)
		if(finalDPM_i<=max(100,floor((2*finalDPMUncapped+50)/100)*100)) then
			wenIncrease[arrLen + 1] = { x=finalDPM_i, y=wenDamageIncreaseOverCycle }
		end
		
		-----------
		--- FUL ---
		-----------
		---cycle---
		-- n hits to proc, nth hit does not contribute toward damage. there are 25t where any affected abilities released on these ticks will contribute, starting the tick after proc.
		
		local fulDamageNoUlt = floor(damageNoUlt*1.2)
		local fulDamageYesUlt = floor(damageYesUlt*1.2)
		local fulDamage = (1-ultFraction)*fulDamageNoUlt + ultFraction*fulDamageYesUlt
		local fulSplitSoulDamage = 0
		if (ecb or splitSoulIncantation) then
			fulSplitSoulDamageNoUlt = splitSoul(fulDamageNoUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			fulSplitSoulDamageYesUlt = splitSoul(fulDamageYesUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			fulSplitSoulDamage = (1-ultFraction)*fulSplitSoulDamageNoUlt + ultFraction*fulSplitSoulDamageYesUlt
		end
		fulDamage = (1-ultFraction)*damageAfterCap(fulDamageNoUlt,damageCapValue) + ultFraction*damageAfterCap(fulDamageYesUlt,damageCapValue)
		local fulDamageIncreaseOverCycle = max(0,procChance*(nTotalHitsInCooldown-hits/100)*((fulDamage+floor(fulSplitSoulDamage*uptime))/(damageWithCap+floor(splitSoulCap(splitSoulDamage)*uptime))-1)/(1 + procChance*(nTotalHitsInCooldown-hits/100))*100)
		local fulFraction = fulPercentage/100 --fraction of damage that is affected by Ful (non-bleeds, etc.)
		if(finalDPM_i<=max(100,floor((2*finalDPMUncapped+50)/100)*100)) then
			fulIncrease[arrLen + 1] = { x=finalDPM_i, y=fulFraction*fulDamageIncreaseOverCycle }
		end
		
		---------------
		--- AMASCUT ---
		---------------
		---cycle---
		-- n hits to proc, nth hit does not contribute toward damage. there are 25t where any affected abilities released on these ticks will contribute, starting the tick after proc.
		
		local amascutDamageNoUlt = floor(damageNoUlt*1.1)
		local amascutDamageYesUlt = floor(damageYesUlt*1.1)
		local playerDamageTotalInAmascutCap = floor((damageWithCap+splitSoulCap(splitSoulDamage)*uptime)*nHitsInJas) -- same as Jas for window of hits
		local amascutSplitSoulDamage = 0
		local devourersContagionHitNoUlt = floor(ad*0.32) -- ranges from 24-40% and initial hit is not affected by 1.1x increase from devourer's corruption
		local devourersContagionHitYesUlt = floor(ad*0.32) -- ranges from 24-40% and initial hit is not affected by 1.1x increase from devourer's corruption
		local devourersContagionHitSplitSoulDamage = 0
		local devourersContagionHitSplitSoulSecondaryDamage = 0
		if (ecb or splitSoulIncantation) then
			local amascutSplitSoulDamageNoUlt = splitSoul(amascutDamageNoUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			local amascutSplitSoulDamageYesUlt = splitSoul(amascutDamageYesUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			amascutSplitSoulDamage = (1-ultFraction)*amascutSplitSoulDamageNoUlt + ultFraction*amascutSplitSoulDamageYesUlt
			local devourersContagionHitSplitSoulDamageNoUlt = splitSoul(amascutDamageNoUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			local devourersContagionHitSplitSoulDamageYesUlt = splitSoul(amascutDamageYesUlt,0,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			devourersContagionHitSplitSoulDamage = (1-ultFraction)*devourersContagionHitSplitSoulDamageNoUlt + ultFraction*devourersContagionHitSplitSoulDamageYesUlt
			local devourersContagionHitSplitSoulSecondaryDamageNoUlt = splitSoul(amascutDamageNoUlt,1,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			local devourersContagionHitSplitSoulSecondaryDamageYesUlt = splitSoul(amascutDamageYesUlt,1,souls,vulnMod,slayerPerkMod,slayerAbilityMod,spiderMod,croesusDeathsporesMod,hauntedMod,necroAD)
			devourersContagionHitSplitSoulSecondaryDamage = (1-ultFraction)*devourersContagionHitSplitSoulSecondaryDamageNoUlt + ultFraction*devourersContagionHitSplitSoulSecondaryDamageYesUlt
		end
		local amascutDamage = (1-ultFraction)*damageAfterCap(amascutDamageNoUlt,damageCapValue) + ultFraction*damageAfterCap(amascutDamageYesUlt,damageCapValue)
		local devourersContagionHit = (1-ultFraction)*damageAfterCap(devourersContagionHitNoUlt,damageCapValue) + ultFraction*damageAfterCap(devourersContagionHitYesUlt,damageCapValue)
		local combinedInAmascut = nHitsInJas*(amascutDamage + uptime*amascutSplitSoulDamage) + amascutNHits*(amascutNTargets*devourersContagionHit + uptime*(min(1,amascutNTargets)*devourersContagionHitSplitSoulDamage + max(0,amascutNTargets-1)*devourersContagionHitSplitSoulSecondaryDamage))
		local amascutDamageIncreaseOverCycle = max(0,nHitsInJas*(combinedInAmascut/(playerDamageTotalInAmascutCap)-1)/(nTotalHitsInCooldown-1+1/procChance)*100)
		if(finalDPM_i<=max(100,floor((2*finalDPMUncapped+50)/100)*100)) then
			amascutIncrease[arrLen + 1] = { x=finalDPM_i, y=amascutDamageIncreaseOverCycle }
		end	
		--------------------------
		--- Values of interest ---
		--------------------------
		if(foundBaseDamageValue==-999 and i>=baseDamage) then
			jasDamageIncreaseOverCycleSingleValue = jasDamageIncreaseOverCycleSingleValuePrevious
			wenDamageIncreaseOverCycleSingleValue = wenDamageIncreaseOverCycleSingleValuePrevious
			fulDamageIncreaseOverCycleSingleValue = fulDamageIncreaseOverCycleSingleValuePrevious
			amascutDamageIncreaseOverCycleSingleValue = amascutDamageIncreaseOverCycleSingleValuePrevious
			foundBaseDamageValue = foundBaseDamageValuePrevious
		elseif(foundBaseDamageValue==-999) then
			jasDamageIncreaseOverCycleSingleValuePrevious = jasFraction*jasDamageIncreaseOverCycle
			wenDamageIncreaseOverCycleSingleValuePrevious = wenDamageIncreaseOverCycle
			fulDamageIncreaseOverCycleSingleValuePrevious = fulFraction*fulDamageIncreaseOverCycle
			amascutDamageIncreaseOverCycleSingleValuePrevious = amascutDamageIncreaseOverCycle
			foundBaseDamageValuePrevious = i
		end
		
		arrLen = arrLen + 1
	end
	
	---------------------------
	--- Values to be output ---
	---------------------------
	local outputBaseDamage = floor(damageAfterCap(baseDamage,damageCapValue)+baseSplitSoul*uptime+0.5)
	local outputBaseDPM = floor(baseDPM+0.5)
	
	local nScriptureProcsPerMin = floor(10^2*(100*procChance/(26*procChance+100/hits*(1-procChance)))+0.5)/10^2
	
	local jasFinalDPM = floor(finalDPM*(1+jasDamageIncreaseOverCycleSingleValue/100)+0.5)
	local wenFinalDPM = floor(finalDPM*(1+wenDamageIncreaseOverCycleSingleValue/100)+0.5)
	local fulFinalDPM = floor(finalDPM*(1+fulDamageIncreaseOverCycleSingleValue/100)+0.5)
	local amascutFinalDPM = floor(finalDPM*(1+amascutDamageIncreaseOverCycleSingleValue/100)+0.5)
	
	local jasPercentDamgeIncrease = floor(10^2*jasDamageIncreaseOverCycleSingleValue+0.5)/10^2
	local wenPercentDamgeIncrease = floor(10^2*wenDamageIncreaseOverCycleSingleValue+0.5)/10^2
	local fulPercentDamgeIncrease = floor(10^2*fulDamageIncreaseOverCycleSingleValue+0.5)/10^2
	local amascutPercentDamgeIncrease = floor(10^2*amascutDamageIncreaseOverCycleSingleValue+0.5)/10^2	
	
	local outputFinalDamage = floor(finalDamage+finalSplitSoul*uptime+0.5)
	local outputFinalDamageUncapped = floor(finalDPMUncapped+0.5)
	local outputFinalDPM = floor(finalDPM+0.5)

	------------
	--- Plot ---
	------------
	local plot = chart.newChart{ type='scatter' }
	:setDimensions( '50vw', '50vh', '400px', '400px', true )
	:setXLabel( 'Final DPM (thousands) (uncapped)' )
	:setYLabel( 'Average damage increase over a cycle (%) (capped)' )
	:setTitle( 'Average damage increase over a cycle (%) (capped) vs Final DPM (thousands) (uncapped)' )
	:setYLimits(0,max(20,floor(2*wenPercentDamgeIncrease)),2)
	:setXLimits(0,max(100,floor((2*finalDPMUncapped+50)/100)*100),50)
	:showLegend( true )

	plot:newDataSet{
		data = jasIncrease,
		label = "Jas",
		color = chart.rgba.new( 225,215,0 )
	}
	:done()
	
	:newDataSet{
		data = wenIncrease,
		label = "Wen",
		color = chart.rgba.new( 31,120,180 )
	}
	:done()
	
	:newDataSet{
		data = fulIncrease,
		label = "Ful",
		color = chart.rgba.new( 255,82,51 )
	}
	:done()
	
	:newDataSet{
		data = amascutIncrease,
		label = "Amascut",
		color = chart.rgba.new( 13,168,189 )
	}
	:done()
	
	----------------------
	--- Return results ---
	----------------------
	local res=""
	res = res .. tostring( plot ) .. "<br>"
	res = res .. "Base damage (without selected damage modifiers) (capped): " .. lang:formatNum(outputBaseDamage) .. " (DPM: " .. lang:formatNum(outputBaseDPM) .. "k)<br>"
	res = res .. "Uncapped final DPM: " .. lang:formatNum(outputFinalDamageUncapped) .. "k<br>"
	res = res .. "Expected number of scripture procs/min: " .. nScriptureProcsPerMin .. "<br><br>"
	res = res .. "Using a capped final damage of " .. lang:formatNum(outputFinalDamage) .. " (DPM: " .. lang:formatNum(outputFinalDPM) .. "k) for a total of " .. nTotalHitsInCooldown .. " hits and a proc chance of 6.6%: <br>"
	res = res .. "Total damage increase from " .. plink("Scripture of Jas") .. ": " .. lang:formatNum(jasPercentDamgeIncrease) .. "% (DPM → " .. lang:formatNum(jasFinalDPM) .. "k)<br>"
	res = res .. "Total damage increase from " .. plink("Scripture of Wen") .. ": " .. lang:formatNum(wenPercentDamgeIncrease) .. "% (DPM → " .. lang:formatNum(wenFinalDPM) .. "k)<br>"
	res = res .. "Total damage increase from " .. plink("Scripture of Ful") .. ": " .. lang:formatNum(fulPercentDamgeIncrease) .. "% (DPM → " .. lang:formatNum(fulFinalDPM) .. "k)<br>"
	res = res .. "Total damage increase from " .. plink("Scripture of Amascut") .. ": " .. lang:formatNum(amascutPercentDamgeIncrease) .. "% (DPM → " .. lang:formatNum(amascutFinalDPM) .. "k)<br>"
	return res
end

return p