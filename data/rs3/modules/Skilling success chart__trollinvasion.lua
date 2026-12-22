local stat_random = require('Module:Skilling success chart').stat_random
local chart = require('Module:Chart data')
local p = {}
local function clamp(value)
    return math.max(math.min(value, 1), 0)
end

local function getDatasets(args)
    local regimes = {
    	{
    		label='Start',
    		low1=103,
    		high1=746,
    		low2=84,
    		high2=359,
    	},
    	{
    		label='After 4 minutes',
    		low1=96,
    		high1=688,
    		low2=8,
    		high2=416
    	},
    	{
    		label='After 9 minutes',
    		low1=95,
    		high1=483,
    		low2=-17,
    		high2=390
		}
    }
    local dataSets = {}

    for index, regime in ipairs(regimes) do
        local under_data = {}
        local at_data = {}
        local max_data = {}

		local prev_is_100 = false
        for level = 1, 70 do
		    local low, high
		    if level < 30 then
		    	low = regime.low1
		    	high = regime.high1
		    else
		    	low = regime.low2
		    	high = regime.high2
		    end

		    local chance = stat_random(low, high, level)
			chance = clamp(chance)
            table.insert(at_data, { x = level, y = chance })
            if chance >= 0.999 then
            	if not prev_is_100 then
                	table.insert(max_data, { x = level, y = chance })
                end
                prev_is_100 = true
            else
            	prev_is_100 = false
            end
        end
        -- Dashed line before level requirement
        table.insert(dataSets, {
            data = under_data,
            label = regime.label .. "  ",
            borderDash = {},
            borderCapStyle = 'round',
            pointRadius = 0,
        })

        -- Line at level requirement
        table.insert(dataSets, {
            data = at_data,
            label = regime.label .. "  ",
            borderDash = {},
            borderCapStyle = 'round',
            pointRadius = 0,
        })

        -- Circle at max chance
        table.insert(dataSets, {
            data = max_data,
            label = regime.label .. "  ",
            borderDash = {},
            borderCapStyle = 'round',
            pointRadius = 5,
            borderWidth = 0
        })
    end
    return dataSets
end

function p.main()
    local dataSets = getDatasets()
    
    local plot = chart.newChart { type = 'scatter' }
        :setTitle('Troll Invasion repair success chance')
        :setDimensions('540px', '400px', '300px', '300px', true)
        :setTooltipFormat('skillingSuccess')
        :setDatasetsPerGroup(3)
        
        :setXLabel('Level')
        :setXLimits(nil, nil, 1)
        
        :setYLabel('Success chance')
	    :setYLimits(nil, nil, 0.1)
		:setYFormat('percent')
        :setOptions{
			tooltips = {
				mode = 'nearest',
				axis = 'x',
				intersect = false
			}
		}

    for _, dataSet in ipairs(dataSets) do
        plot:newDataSet(dataSet)
    end

    return plot
end
return p