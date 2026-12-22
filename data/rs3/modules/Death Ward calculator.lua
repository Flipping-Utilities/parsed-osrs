-- <pre>
local p = {}

local chart = require( 'Module:Chart data' )
local lang = mw.getContentLanguage()
local min = math.min
local max = math.max
local floor = math.floor
local ceil = math.ceil
local abs = math.abs

function p.main(frame)
	local invokeArgs = frame.args
    local args = frame:getParent().args
    
    return p._main( invokeArgs, args )
end

function Heaviside(startinghp,hpThreshold)
	local unit = -999
	if(startinghp==hpThreshold) then unit = 1
	else unit = (startinghp-hpThreshold+abs(startinghp-hpThreshold))/(2*(startinghp-hpThreshold))
	end
	return unit
end

function calculateRelicDamageSingleValue(currenthp,maxhp,basedamage)
	--calculating hp thresholds
    local halfhpThreshold = floor(maxhp/2)
    local quarterhpThreshold = floor(maxhp/4)
    
    --calculating damage taken due to death ward relic
    local Abovehalfunit = Heaviside(currenthp,halfhpThreshold)
    local Abovequarterunit = Heaviside(currenthp,quarterhpThreshold)
	local prethreshdamage = Abovehalfunit*min(currenthp-halfhpThreshold,basedamage)
    local halfthreshdamage = Abovequarterunit*ceil(min(min(currenthp,halfhpThreshold)-quarterhpThreshold,min(basedamage,max(0,basedamage-(currenthp-halfhpThreshold))))*0.95)
    local quarterthreshdamage = max(0,ceil((basedamage-max(0,currenthp-quarterhpThreshold))*0.90))
    
    --calculating total damage after death ward relic
	return prethreshdamage+halfthreshdamage+quarterthreshdamage
end
	
function p._main( invokeArgs, args )
    local maxhp = tonumber(args.maxhp) or 0
    local currenthp = tonumber(args.currenthp) or 0
    local damagetoggle = args.damagetoggle
    local damagetaken = tonumber(args.damagetaken) or 0
    local damagetakenLow = tonumber(args.damagetakenLow) or 0
    local damagetakenHigh = tonumber(args.damagetakenHigh) or 0
    local outputType = args.outputType
    
    if(damagetakenLow>damagetakenHigh) then 
    	return "<div style=\"font-weight:bold\">The lower bound must not be higher than upper bound.</div>" 
    end
    
    local DEBUG = false
    
    --values that factor in the player's current life points
    local noDWdamage = min(currenthp,damagetaken)
    local noDWdamageLow = min(currenthp,damagetakenLow)
    local noDWdamageHigh = min(currenthp,damagetakenHigh)
    
    --calculate values as determined from the Death Ward relic power
	local relicdamage = calculateRelicDamageSingleValue(currenthp,maxhp,damagetaken)
	local relicdamageLow = calculateRelicDamageSingleValue(currenthp,maxhp,damagetakenLow)
	local relicdamageHigh = calculateRelicDamageSingleValue(currenthp,maxhp,damagetakenHigh)
	
	--calculate values as determined from the Death Ward relic power that also factor in the player's current life points
	local finaldamage = min(currenthp,relicdamage)
	local finaldamageLow = min(currenthp,relicdamageLow)
	local finaldamageHigh = min(currenthp,relicdamageHigh)
	
	--calculate damage reduction values (%)
	local damageReduction = (1-finaldamage/noDWdamage)*100
	local damageReductionLow = (1-finaldamageLow/noDWdamageLow)*100
	local damageReductionHigh = (1-finaldamageHigh/noDWdamageHigh)*100
	
	--calculate remaining life points
	local lifepointsRemaining = currenthp-finaldamage
	local lifepointsRemainingLow = currenthp-finaldamageLow
	local lifepointsRemainingHigh = currenthp-finaldamageHigh
    
    --create plot of damage reduction (%) base damage taken
    local damageReductionRelicArr = { {x=0, y=0} }
    local damageReductionRelicBoundsArr = { {x=damagetakenLow, y=damageReductionLow} }
    local lifepointsRemainingArr = { {x=0, y=currenthp} }
    local lifepointsRemainingBoundsArr = { {x=damagetakenLow, y=lifepointsRemainingLow} }
    local arrLen = 1
    local arrLenBounds = 1
    local damageBoundsSum = 0
    local damageReductionBoundsSum = 0
    local stepSize = max(1,ceil(max(damagetaken,damagetakenHigh)/15000))
    local baseDamageCausesZeroHp = -999
    local minimumDamageReductionValue = damageReductionLow
    local maximumDamageReductionValue = -999
	
	--calculate damageReductionValues and store
	local damageMax = max(damagetaken,(damagetakenLow+damagetakenHigh)/2)
	for i = 1, 2*damageMax, stepSize do
		local noDWdamageStep = min(currenthp,i)
		local relicdamageStep = calculateRelicDamageSingleValue(currenthp,maxhp,i)
		local finaldamageStep = min(currenthp,relicdamageStep)
		local lifepointsRemainingStep = currenthp-finaldamageStep
		local damageReductionStep = (1-finaldamageStep/noDWdamageStep)*100
		damageReductionRelicArr[arrLen + 1] = { x=i, y=damageReductionStep } 
		lifepointsRemainingArr[arrLen + 1] = { x=i, y=lifepointsRemainingStep } 
		if(baseDamageCausesZeroHp==-999 and relicdamageStep>=currenthp) then 
			for j = max(1,i-stepSize), i do
				local relicdamageStepFirst = calculateRelicDamageSingleValue(currenthp,maxhp,j)
				if(relicdamageStepFirst==currenthp) then 
					baseDamageCausesZeroHp = j
					break
				end
			end
		end
		if(damagetoggle=="Range" and i>=damagetakenLow and i<=damagetakenHigh) then
			if(damageReductionStep<minimumDamageReductionValue) then minimumDamageReductionValue = damageReductionStep end --store minimum damage reduction value in interval
			if(damageReductionStep>maximumDamageReductionValue) then maximumDamageReductionValue = damageReductionStep end --store maximum damage reduction value in interval
			damageReductionRelicBoundsArr[arrLenBounds + 1] = { x=i, y=damageReductionStep }
			damageBoundsSum = damageBoundsSum + noDWdamageStep
			damageReductionBoundsSum = damageReductionBoundsSum + finaldamageStep
			lifepointsRemainingBoundsArr[arrLenBounds + 1] = { x=i, y=lifepointsRemainingStep } 
			arrLenBounds = arrLenBounds + 1
		end
		arrLen = arrLen + 1
	end
    
    local plot = chart.newChart{ type='scatter' }
	:setDimensions( '50vw', '50vh', '400px', '400px', true )
	:setXLabel( 'Base damage taken' )
	:showLegend( false )
	
	if(outputType=="Percent damage reduction") then
		plot:setTitle( 'Damage reduction (%) vs Base damage taken' )
		:setYLabel( 'Damage reduction (%)' )
		if (damagetoggle=="Single") then
			plot:newDataSet{
		        data = { {x=0, y=damageReduction}, {x=damagetaken, y=damageReduction}, {x=damagetaken, y=0} },
		        pointRadius = 0,
		        borderDash = {10, 10},
		        borderWidth = 1,
		        lineTension = 0,
		        label = '---'
			}
			:done()
			:newDataSet{
				data = damageReductionRelicArr,
				pointRadius = 0,
				label = 'Damage reduction (%)'
			}
			:done()
		elseif (damagetoggle=="Range") then
			plot.options.colorPalette = {
		        chart.rgba.new( 31,120,180 ),
		        chart.rgba.new( 166,206,227 ),
				chart.rgba.new( 31,120,180 ),
		        chart.rgba.new( 166,206,227 ),
			}
			plot:newDataSet{
				data = damageReductionRelicArr,
				pointRadius = 0,
				label = 'Damage reduction (%)'
			}
			:done()
			:newDataSet{
		        data = { {x=0, y=damageReductionLow}, {x=damagetakenLow, y=damageReductionLow}, {x=damagetakenLow, y=0} },
		        pointRadius = 0,
		        borderDash = {10, 10},
		        borderWidth = 1,
		        lineTension = 0,
		        label = 'Lower bound'
			}
			:done()
			:newDataSet{
				data = damageReductionRelicBoundsArr,
				pointRadius = 0,
				label = 'Bounded region',
				fill = true
			}
			:done()
			:newDataSet{
		        data = { {x=0, y=damageReductionHigh}, {x=damagetakenHigh, y=damageReductionHigh}, {x=damagetakenHigh, y=0} },
		        pointRadius = 0,
		        borderDash = {10, 10},
		        borderWidth = 1,
		        lineTension = 0,
		        label = 'Upper bound'
			}
		end
	elseif(outputType=="Life points remaining") then
		plot:setTitle( 'Life points remaining vs Base damage taken' )
		:setYLabel( 'Life points remaining' )
		if (damagetoggle=="Single") then
			plot:newDataSet{
		        data = { {x=0, y=lifepointsRemaining}, {x=damagetaken, y=lifepointsRemaining}, {x=damagetaken, y=0} },
		        pointRadius = 0,
		        borderDash = {10, 10},
		        borderWidth = 1,
		        lineTension = 0,
		        label = '---'
			}
			:done()
			:newDataSet{
				data = lifepointsRemainingArr,
				pointRadius = 0,
				label = 'Life points remaining'
			}
			:done()
		elseif (damagetoggle=="Range") then
			plot.options.colorPalette = {
		        chart.rgba.new( 31,120,180 ),
		        chart.rgba.new( 166,206,227 ),
				chart.rgba.new( 31,120,180 ),
		        chart.rgba.new( 166,206,227 ),
			}
			plot:newDataSet{
				data = lifepointsRemainingArr,
				pointRadius = 0,
				label = 'Life points remaining'
			}
			:done()
			:newDataSet{
		        data = { {x=0, y=lifepointsRemainingLow}, {x=damagetakenLow, y=lifepointsRemainingLow}, {x=damagetakenLow, y=0} },
		        pointRadius = 0,
		        borderDash = {10, 10},
		        borderWidth = 1,
		        lineTension = 0,
		        label = 'Lower bound'
			}
			:done()
			:newDataSet{
				data = lifepointsRemainingBoundsArr,
				pointRadius = 0,
				label = 'Bounded region',
				fill = true
			}
			:done()
			:newDataSet{
		        data = { {x=0, y=lifepointsRemainingHigh}, {x=damagetakenHigh, y=lifepointsRemainingHigh}, {x=damagetakenHigh, y=0} },
		        pointRadius = 0,
		        borderDash = {10, 10},
		        borderWidth = 1,
		        lineTension = 0,
		        label = 'Upper bound'
			}
		end
	end
    --returning results
    local res=""
	res = res .. tostring( plot ) .. "<br>"
    if (damagetoggle=="Single") then
	    if (currenthp<relicdamage) then
	    	res = res .. "<div style=\"font-weight:bold\">Damage taken: " .. lang:formatNum(relicdamage) .. ". Due to the current life points, the actual damage taken is " .. lang:formatNum(currenthp) .. ".</div>"
	    else
	    	res = res .. "<div style=\"font-weight:bold\">Damage taken: " .. lang:formatNum(relicdamage) .. "</div>"
	    end
	    res = res .. "<div style=\"font-weight:bold\">Remaining life points: " .. lang:formatNum(currenthp-min(currenthp,relicdamage)) .. "</div>"
	    res = res .. "<br>"
	    res = res .. "Damage reduced by: " .. lang:formatNum(max(0,min(currenthp,damagetaken)-relicdamage)) .. "<br>"
	    res = res .. "Percent damage reduction: " .. string.format("%.2f",damageReduction) .. "%<br>"
	elseif (damagetoggle=="Range") then
		if (currenthp>relicdamageLow and currenthp<relicdamageHigh) then
	    	res = res .. "<div style=\"font-weight:bold\">Damage taken is between: " .. lang:formatNum(relicdamageLow) .. " and  " .. lang:formatNum(relicdamageHigh) .. ". Given the player's current life points, the actual damage taken is between " .. lang:formatNum(relicdamageLow) .. " and " .. lang:formatNum(currenthp) .. ".</div>"
	    	res = res .. "<div style=\"font-weight:bold\">Remaining life points between: " .. lang:formatNum(0) .. " and " .. lang:formatNum(currenthp-relicdamageLow) .. "</div>"
	    elseif (currenthp<relicdamageLow) then
	    	res = res .. "<div style=\"font-weight:bold\">Damage taken is between: " .. lang:formatNum(relicdamageLow) .. " and  " .. lang:formatNum(relicdamageHigh) .. ". Given the player's current life points, the actual damage taken is " .. lang:formatNum(currenthp) .. ".</div>"
	    	res = res .. "<div style=\"font-weight:bold\">Remaining life points: " .. lang:formatNum(0) .. "</div>"
	    else
	    	res = res .. "<div style=\"font-weight:bold\">Damage taken is between: " .. lang:formatNum(relicdamageLow) .. " and " .. lang:formatNum(relicdamageHigh) .. "</div>"
	    	res = res .. "<div style=\"font-weight:bold\">Remaining life points between: " .. lang:formatNum(currenthp-min(currenthp,relicdamageHigh)) .. " and " .. lang:formatNum(currenthp-min(currenthp,relicdamageLow)) .. "</div>"
	    end
	    res = res .. "<br>"
		res = res .. "Percent damage reduction between: " .. string.format("%.2f",minimumDamageReductionValue) .. "% and " .. string.format("%.2f",maximumDamageReductionValue) .. "%<br>" 
		res = res .. "Average percent damage reduction: " .. string.format("%.2f",(1-damageReductionBoundsSum/damageBoundsSum)*100) .. "%<br>"
	end
    if(baseDamageCausesZeroHp~=-999) then
    	res = res .. "Given the player's current and maximum life points, base damage values of " .. lang:formatNum(baseDamageCausesZeroHp) .. "+ will deplete all of the player's current life points.<br>"
    end
    
    --debug
    if DEBUG == true then
    	res = res .. "</br>"
    	res = res .. "prethreshdamage: " .. lang:formatNum(prethreshdamage) .. "</br>"
    	res = res .. "halfthreshdamage: " .. lang:formatNum(halfthreshdamage) .. "</br>"
    	res = res .. "quarterthreshdamage: " .. lang:formatNum(quarterthreshdamage) .. "</br>"
    end
	    
    return res
end

return p