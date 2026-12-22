require("strict")
local chart = require( 'Module:Chart data' )

local p = {}

function p.main()
    local plot = chart.newChart{ type = 'scatter' }
        :setDimensions( '50vw', '10vh', 300, 300, true )
        :setXLabel('Level')
        :setXLimits(0,150,5)
        :setYLabel('Damage')
        
    local series1 = plot:newDataSet()
        series1.label = 'old'
    local series2 = plot:newDataSet()
        series2.label = 'new'

    for i = 0,145 do
        series1:addDataPoint({x=i,y=2.5*i})
        series2:addDataPoint({x=i,y=math.floor(2.5*145*(math.log(1+0.6*i/145)/math.log(1.6))*10)/10})
    end

    return plot
end

return p