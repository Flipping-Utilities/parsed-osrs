local nb = require('Module:Probability').nbinomial
local chart = require('Module:Chart_data')

local plot = {}

function plot.main(frame)
	local args = frame:getParent().args
	local p_success = tonumber(args.p) or 0
	local successes = tonumber(args.r) or 1
	return plot.pmf(p_success, successes)
end

function plot.pmf(p_success, successes)
    local hist = chart.newChart{ type = 'bar' }
        :setDimensions( '10vw', '10vh', 300, 300, true )
        :setTitle( 'Bar chart' )
        :setXLabel( 'Successes' )
        :setYLabel( 'Probability' )
	
	local labels = {}
	local set = hist:newDataSet()
	local hist_data = nb.pmf(p_success, successes)
	for key, value in pairs(hist_data) do
		set:addDataPoint({x=key, y=value})
		labels[key] = key
	end
	set.label = 'Probability of X Failures'
	set.color = chart.colorPalettes.dutch_field[2]
	hist:addDataLabels( labels )

    return hist
end

return plot