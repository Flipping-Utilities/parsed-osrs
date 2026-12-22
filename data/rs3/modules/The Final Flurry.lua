require("strict")
local chart = require( 'Module:Chart data' )

local p = {}

function p.main()
	return p._main()
end

function p._main()
	
	local plot = chart.newChart{ type = 'scatter' }
		:setDimensions( 300, 300, 300, 300, true )
		:setXLabel('Critical hit chance (%)')
		:setXLimits( 0, 100, 10 )
		:setYLabel('Average ability damage (%)')
		:setYLimits( 0, 800, 100 )
	
	local FF = plot:newDataSet()
		FF.label = 'The Final Flurry'
	local SnD = plot:newDataSet()
		SnD.label = 'Slice & Dice'
		
	FF:addDataPoint({x=0,y=90*2 + 165})
	for crit = 0, 100 do
		local crit1 = math.min(crit+25, 100)/100
		local crit2 = math.min(crit+50,100)/100
		FF:addDataPoint({x=crit,y=90*(1+0.75*crit1)*2 + 165*(1+crit2)})
		SnD:addDataPoint({x=crit,y=400+400*0.5*(crit/100)})
	end
	
	return plot
end

return p