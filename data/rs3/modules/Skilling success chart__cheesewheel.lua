local stat_random = require('Module:Skilling success chart').stat_random
local chart = require('Module:Chart data')

local data = {
	req=48,
	maxlv=120,
	low=40,
	high=175,
	lives=3
}

local p = {}

function p.main(frame)
	local args = frame.args
	local vals = {}
	for lvl=data.req,data.maxlv do
		local ch = 1 - stat_random(data.low, data.high, lvl)
		table.insert(vals, {x=lvl, y=3/ch})
	end
	local plot = chart.newChart{ type = 'scatter' }
        :setTitle(args.label)
        :setDimensions('540px', '400px', '300px', '300px', true)
        :setTooltipFormat('harvestLives')
        
        :setXLabel('Cooking level')
        :setXLimits(nil, nil, 1)
        
        :setYLabel('Average cheese')
	    :setYLimits(nil, nil, 0.1)
        plot:newDataSet({
			data = vals,
			borderDash={},
			borderCapStyle='round',
			pointRadius=0,
			label='Average cheese cut',
			pointStyleImg = 'Cheese.png'
		})
	return plot
end

return p