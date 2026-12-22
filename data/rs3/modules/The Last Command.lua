require("strict")
local chart = require( 'Module:Chart data' )

local p = {}

function p.main()
	return p._main()
end

function p._main()
	
	local plot = chart.newChart{ type = 'scatter' }
		:setDimensions( 300, 300, 300, 300, true )
		:setXLabel('Enemy Life Points (%)')
		:setXLimits( 0, 100, 10 )
		:setYLabel('Average ability damage (%)')
		:setYLimits( 0, 500, 100 )
	
	local FF = plot:newDataSet()
		FF.label = 'The Last Command'
		for i = 0, 100 do
			FF:addDataPoint({x=i,y=math.min(260+260*(100-i)/100,260+260*0.75)})
		end
	
	local IB = plot:newDataSet()
		IB.label = 'Iban Blast'
		IB:addDataPoint({x=0,y=365})
		IB:addDataPoint({x=59.62,y=365})
		IB:addDataPoint({x=100,y=365})

	local WM = plot:newDataSet()
		WM.label = 'Wild Magic'--level range is a bit wide, since it depends on crit modifiers
		WM:addDataPoint({x=0,y=299.6})
		WM:addDataPoint({x=84.8,y=299.6})
		WM:addDataPoint({x=100,y=299.6})
		WM:addDataPoint({x=100,y=318})
		WM:addDataPoint({x=77.4,y=318})
		WM:addDataPoint({x=0,y=318})
		WM:addDataPoint({x=0,y=299.6})
		WM:addDataPoint({x=84.8,y=299.6})
		
	local CoG = plot:newDataSet()
		CoG.label = 'Claws of Guthix'
		CoG:addDataPoint({x=0,y=220})
		CoG:addDataPoint({x=100,y=220})

	return plot

end

return p