local cha = require 'Module:Chart data'
local arr = require 'Module:Array'
local p = {}

function p.getExpectedPlot(expectedUniques, streak, startEnrage, currentEnrage, averageEnrageGained)
	local opts = {
	    scales = {
            x = { -- setXLimits overrides the tick stepSize, and we don't want that
                ["min"]= 1,
                ["max"] = streak,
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
	        }
        }
    end

	local expPlot = cha.newChart{ type='scatter' }
        :setTitle( 'Expected number of uniques vs streak length' )
        :setXLabel( 'Streak length' )
        :setYLabel( 'Expected number of uniques' )
        :showLegend( false )
        :setDimensions('80vw', '70vh')
    	:setOptions(opts)
    local expSet = expPlot:newDataSet()
    for _, pair in ipairs(cha.convertToXYFormat(expectedUniques, arr.range(1, streak))) do
    	expSet:addDataPoint(pair)
    end
    expSet.label = 'Chance of at least one unique'
    return expPlot
end

return p