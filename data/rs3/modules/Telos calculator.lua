-- <pre>

local coins = require('Module:Coins')._amount
local exchange = require('Module:Exchange')
local arr = require('Module:Array')
local uniques = require('Module:Telos_calculator/Uniques')

local geprice = exchange._price

local orbSword = (geprice("Zaros godsword") - geprice("Dormant Zaros godsword")) / 3
local orbBow = (geprice("Seren godbow") - geprice("Dormant Seren godbow")) / 3
local orbStaff = (geprice("Staff of Sliske") - geprice("Dormant staff of Sliske")) / 3
local dormantCodex = geprice("Dormant Seren godbow") + geprice("Dormant staff of Sliske") + geprice("Dormant Zaros godsword") + geprice("Reprisal ability codex")

local p = {}
 
local yesno = require ("Module:Yesno")

local function calculateDroprateInverse(enrage, streak, lotd)
    local modifiedEnrage = enrage
    if lotd then
        modifiedEnrage = math.min(enrage + 25,4000)
    end

    local numerator = (1000 + 25*modifiedEnrage + 300*streak)
    local denominator = 1000000
    local unique = numerator/denominator
    
    if enrage<100 then
        unique = unique/10
    end
    if enrage<25 then
        unique = unique/3
    end
    
    return math.floor(math.max(1/unique,15)) --highest drop chance appears to be 1/15 and not 1/9
end

local function calculateDroprate(enrage, streak, lotd)
	return 1/calculateDroprateInverse(enrage, streak, lotd)
end

function p._calculateDroprate(enrage, streak, lotd)
	return calculateDroprate(enrage, streak, lotd)
end

local function plink(itemname)
    return string.format("[[File:%s.png|link=%s]] [[%s]]",itemname,itemname,itemname)
end

function p.main(frame)
	local invokeArgs = frame.args
    local args = frame:getParent().args
    
    return p._main( invokeArgs, args )
end

local function calculateDropRate_(args)
    local enrage = tonumber(args.enrage) or 0
    local streak = tonumber(args.streak) or 0    
    local lotd = yesno(args.lotd) or false

    local uniqueInverse = calculateDroprateInverse(enrage, streak, lotd)
    
    local res = ""
    res = res .. "<div style=\"font-weight:bold\">The chance of receiving any unique is " .. "1/" .. uniqueInverse .. "</div>"
    res = res .. "The chance of receiving an orb is " .. "1/" .. string.format("%.1f",uniqueInverse * 115/75) .. "<br/>"
    res = res .. "The chance of receiving any dormant/codex is " .. "1/" .. string.format("%.1f",uniqueInverse * 115/40) .. "<br/>"
    res = res .. "The chance of receiving a specific dormant/codex is " .. "1/" .. string.format("%.1f",uniqueInverse * 115/10) .. "<br/><br/>"
    res = res .. "The expected profit per kill from uniques (only) is:<br/>"
    res = res .. coins(string.format("%.0f",(10/(uniqueInverse * 115)) * (dormantCodex) + (75/(uniqueInverse * 115)) * orbSword )) .. " (when creating " .. plink("Zaros godsword") .. ")<br/>"
    res = res .. coins(string.format("%.0f",(10/(uniqueInverse * 115)) * (dormantCodex) + (75/(uniqueInverse * 115)) * orbBow )) .. " (when creating " .. plink("Seren godbow") .. ")<br/>"
    res = res .. coins(string.format("%.0f",(10/(uniqueInverse * 115)) * (dormantCodex) + (75/(uniqueInverse * 115)) * orbStaff )) .. " (when creating " .. plink("Staff of Sliske") .. ")"
 
    return res
end

local function getplot(oddsOfUniqueArray, expectedUniquesArray, streak, opts)
	local chart = require 'Module:Chart data'
	local plot = chart.newChart{ type='scatter' }
        :setTitle( 'Chance chest contains at least one unique vs streak length' )
        :setXLabel( 'Streak length' )
        :showLegend( false )
        :setDimensions('80vw', '70vh')
        :setOptions(opts)
    local drySet = plot:newDataSet()
    for _, pair in ipairs(chart.convertToXYFormat(oddsOfUniqueArray, arr.range(1, streak))) do
    	drySet:addDataPoint(pair)
    end
    drySet:setOptions{["yAxisID"] = "y", ["label"] = 'Chance of at least one unique'}
    local expSet = plot:newDataSet()
    for _, pair in ipairs(chart.convertToXYFormat(expectedUniquesArray, arr.range(1, streak))) do
    	expSet:addDataPoint(pair)
    end
    expSet:setOptions{["yAxisID"] = "y1", ["label"] = 'Expected number of uniques'}
    return plot
end

local function getOpts(streak, startEnrage, averageEnrageGained, currentEnrage, expectedUniques)
	local opts = {
	    scales = {
			x = { -- setXLimits overrides the tick stepSize, and we don't want that
				["min"]= 1,
				["max"] = streak,
			},
            y = {
            	["position"] = 'left', 
            	['min'] = 0, 
            	['max'] = 100,
            	['scaleLabel'] = {
            		['labelString'] = 'Chance of at least one unique',
            		['display'] = true
            	}
            },
			y1 =  {
				["position"] = 'right',
				['min'] = 0,
				['max'] = math.ceil(expectedUniques),                
				['scaleLabel'] = {
					['labelString'] = 'Expected Total Uniques',
					['display'] = true
				},
			    ["grid"] = {
        			["display"] = false,
        			["drawOnChartArea"] = false,
        		},
			}
        }
    }
    if math.floor(startEnrage + averageEnrageGained * (streak - 1)) <= 4000 then -- This scale makes little sense if streaking past 4k
    	opts.scales['x1'] = {
	        ['position'] = 'top',
	        ['min'] = startEnrage,
	        ['max'] = currentEnrage,
	        ['scaleLabel'] = {
	        	['labelString'] = 'Enrage',
	        	['display'] = true
	        },
	        ["grid"] = {
    			["display"] = false,
        		["drawOnChartArea"] = false,
    		},
        }
	end
	return opts
end

local function uniques_calculator(startEnrage, streak, lotd, averageEnrageGained)
	local expectedUniques = 0
	local oddsOfNoUnique = 1
	local currentEnrage = startEnrage
	local oddsOfUniqueArray = {}
	local enrageArray = {}
	local expectedUniquesArray = {}
	for kill = 1, streak do
		currentEnrage = math.min(4000, math.floor(startEnrage + averageEnrageGained * (kill - 1)))
		local droprate = calculateDroprate(currentEnrage, kill, lotd)
	    expectedUniques = expectedUniques + droprate
	    oddsOfNoUnique = oddsOfNoUnique*(1-droprate)
	    
        table.insert( expectedUniquesArray, expectedUniques )
        table.insert( enrageArray, currentEnrage )
        table.insert( oddsOfUniqueArray,  (1-oddsOfNoUnique) * 100 )
	end
	return currentEnrage, oddsOfUniqueArray, expectedUniquesArray, oddsOfNoUnique, expectedUniques 
end

local function innerCalculateFixedStreak(oddsOfNoUnique, expectedUniques)
	local oddOfUnique = (1 - oddsOfNoUnique)
    local res = ""
    res = res .. "<div>The estimated chance of receiving at least one unique is " .. string.format("%.2f",oddOfUnique*100) .. "% or 1/" .. string.format("%.2f",1/oddOfUnique)  .. ".</div>"
    res = res .. "<div>The expected number of uniques is " .. string.format("%.2f", expectedUniques) .. ".</div>"
    return res 
end

local function calculateFixedStreak(startEnrage, averageEnrageGained, streak)
    return "<div>Expected final enrage: " .. math.min(4000, math.floor(startEnrage + averageEnrageGained * (streak - 1))) .. "%.</div>"
end

local function calculateStreakUntilEnrage(streak)
    return "<div>Expected number of kills: " .. streak .. ".</div>"
end

function p._main(invokeArgs,args)
	local mode = args.mode
	local startEnrage = tonumber(args.startEnrage) or 0
    local endEnrage = tonumber(args.endEnrage) or 0
    local lotd = yesno(args.lotd) or false
    local averageEnrageGained = tonumber(args.averageEnrageGained) or 11.5
    local streak = args.streak
	local to_return = ""
	if(mode~="Fixed streak length" and mode~="Streak until enrage") then
		return calculateDropRate_(args)
	else
		local streak = args.streak and tonumber(args.streak) or math.ceil((endEnrage - startEnrage)/averageEnrageGained)+1 or 1
		local currentEnrage, oddsOfUniqueArray, expectedUniquesArray, oddsOfNoUnique, expectedUniques = uniques_calculator(startEnrage, streak, lotd, averageEnrageGained)
		if (mode=="Fixed streak length") then
			to_return = calculateFixedStreak(startEnrage, averageEnrageGained, streak)
		elseif(mode == "Streak until enrage") then
			if(streak < 1) then return "Your ending enrage must be greater than your starting enrage." end
			to_return = calculateStreakUntilEnrage(streak)
		end
		local plot = getplot(oddsOfUniqueArray, expectedUniquesArray, streak, getOpts(streak, startEnrage, averageEnrageGained, currentEnrage, expectedUniques))
		return to_return .. innerCalculateFixedStreak(oddsOfNoUnique, expectedUniques) .. plot
	end
end

return p