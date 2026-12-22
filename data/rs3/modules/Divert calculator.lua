local p = {}
local lang = mw.getContentLanguage()
local yesno = require ("Module:Yesno")
local htmlext = require('Module:Mw.html extension')
local min = math.min
local max = math.max
local floor = math.floor
local ceil = math.ceil

function p.main(frame)
	
    local args = frame:getParent().args
    
    local setting = args.setting
    local damageTaken = tonumber(args.damageTaken) or 1
    local adrenalineDesired = tonumber(args.adrenalineDesired) or 0
    local shieldTier = tonumber(args.shieldTier) or 1
    local nati = yesno(args.nati) or false
    
    local divisor = 200 - shieldTier
    
	if (setting=="Adrenaline") then 
		local adrenGain = calcAdrenalineGained(damageTaken,shieldTier,nati,divisor)
		local toreturnp = mw.html.create('div')
		toreturnp:css('margin', '0 0 0')
			:wikitext(string.format('Adrenaline gained: %s%%', adrenGain))
			:done()
		return toreturnp
	elseif (setting=="Damage") then 
		local minimumDamageNeeded = calcDamageNeeded(adrenalineDesired,shieldTier,nati,divisor)
		local toreturnp = mw.html.create('div')	
	    toreturnp:css('margin', '0 0 0')
	    :IF(minimumDamageNeeded > -1)
			:wikitext(string.format('Minimum damage to Divert: %s', lang:formatNum(ceil(minimumDamageNeeded))))
			:done()
		:ELSEIF(minimumDamageNeeded == -1)
			:wikitext(string.format('Not possible to gain %s%% adrenaline with this shield tier and Natural Instinct setting.<br>Maximum possible adrenaline: %s%% with minimum damage to Divert: %s', adrenalineDesired,calcAdrenalineGained(30000,shieldTier,nati,divisor), lang:formatNum(calcDamageNeeded(calcAdrenalineGained(30000,shieldTier,nati,divisor),shieldTier,nati,divisor))))
			:done()	
	    :ELSEIF(minimumDamageNeeded == -2)
			:wikitext('Not possible to have Divert give over 100% adrenaline.')
			:done()	
	    :ELSE()
			:wikitext(string.format('Error in minimum damage calculation.<br>Minimum damage value: %s', lang:formatNum(minimumDamageNeeded)))
			:done()	
	    :END()
    
    	return toreturnp
	end
	
end

function calcAdrenalineGained(damageTaken,shieldTier,nati,divisor)
	
    local upTo3k = floor(min(damageTaken,3000)/divisor) * 0.8
    local upTo6k = floor(max(min(damageTaken-3000,3000),0)/divisor) * 0.6
    local upTo9k = floor(max(min(damageTaken-6000,3000),0)/divisor) * 0.4
    local upTo12k = floor(max(min(damageTaken-9000,3000),0)/divisor) * 0.1
    
    local adrenGain = min(upTo3k + upTo6k + upTo9k + upTo12k,50)
    
    if (nati) then adrenGain = adrenGain * 2 end
    
	return adrenGain
    
end

function calcDamageNeeded(adrenalineDesired,shieldTier,nati,divisor)
	
	--Adrenaline values used are 10x what they should be for the purpose of fixing a comparison issue: 0.8 -> 8, 0.6 -> 6, 0.4 -> 4, 0.1 -> 1
	adrenalineDesired = floor(adrenalineDesired*10)
	local natiMod = 0
	if (nati) then natiMod = 1 end
	
	local nAdrenalineValuesPerBlock = floor(3000/divisor)
	local upTo3kBlock = nAdrenalineValuesPerBlock * 8 * (1 + natiMod)
	local upTo6kBlock = nAdrenalineValuesPerBlock * (8 + 6) * (1 + natiMod)
	local upTo9kBlock = nAdrenalineValuesPerBlock * (8 + 6 + 4) * (1 + natiMod)
	local upTo12kBlock = nAdrenalineValuesPerBlock * (8 + 6 + 4 + 1) * (1 + natiMod)
	
	local minimumDamageNeeded = -999
	
	if (adrenalineDesired <= upTo3kBlock) then
		minimumDamageNeeded = ceil(adrenalineDesired/8/(1 + natiMod))*divisor
	elseif (adrenalineDesired > upTo3kBlock and adrenalineDesired <= upTo6kBlock) then
		minimumDamageNeeded = 3000 + ceil((adrenalineDesired-upTo3kBlock)/6/(1 + natiMod))*divisor
	elseif (adrenalineDesired > upTo6kBlock and adrenalineDesired <= upTo9kBlock) then
		minimumDamageNeeded = 6000 + ceil((adrenalineDesired-upTo6kBlock)/4/(1 + natiMod))*divisor
	elseif (adrenalineDesired > upTo9kBlock and adrenalineDesired <= upTo12kBlock) then
		minimumDamageNeeded = 9000 + ceil((adrenalineDesired-upTo9kBlock)/1/(1 + natiMod))*divisor
	end
	
	if(adrenalineDesired > upTo12kBlock and adrenalineDesired <= 1000) then minimumDamageNeeded = -1
	elseif(adrenalineDesired > 1000) then minimumDamageNeeded = -2
	end
	
	return minimumDamageNeeded

end

return p