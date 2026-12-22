require("strict")
local chart = require( 'Module:Chart data' )
local yn = require( 'Module:Yesno' )

local p = {}

function p.main(frame)
	local args = frame:getParent().args
	local hurricane = yn(args.hurricane,false)
	return p._main(hurricane)
end

function p._main(hurricane)
	
	local ret = mw.html.create('div')
		:css('display','flex')
		:css('flex-flow','row wrap')
		:css('justify-content','center')
		:css('align-items','flex-end')
		:css('margin','-10px')
		
		:tag('div')
			:css('min-width','350px')
			:css('margin','10px')
			:tag('div')
				:css('text-align','center')
				:css('font-weight','bold')
				:css('max-width','300px')
				:wikitext('Total damage')
			:done()
			:wikitext(p.total(hurricane))
		:done()
		
		:tag('div')
			:css('min-width','350px')
			:css('margin','10px')
			:tag('div')
				:css('text-align','center')
				:css('font-weight','bold')
				:css('max-width','300px')
				:wikitext('Damage increase')
			:done()
			:wikitext(p.increase(hurricane))
		:done()
	
	return ret
end

function p.total(hurricane)
	
	local plot = chart.newChart{ type = 'scatter' }
		:setDimensions( 300, 300, 300, 300, true )
		:setXLabel('Enemy Life Points (%)')
		:setXLimits( 0, 100, 10 )
		:setYLabel('Average ability damage when bloodlusted (%)')
		:setYLimits( 0, 1000, 200 )
	
	local Flurry = plot:newDataSet()
		Flurry.label = 'Flurry'
		for i = 0, 100 do
			Flurry:addDataPoint({x=i,y=math.min(520+520*(100-i)/100,520+520*0.65)})
		end
	
	local Assault = plot:newDataSet()
		Assault.label = 'Assault'
		Assault:addDataPoint({x=0,y=720})
		Assault:addDataPoint({x=100,y=720})

	if hurricane then
		local Hurricane = plot:newDataSet()
			Hurricane.label = 'Hurricane'
			Hurricane:addDataPoint({x=0,y=400})
			Hurricane:addDataPoint({x=100,y=400})
	end
	
	return tostring(plot)

end

function p.increase(hurricane)
	
	local plot = chart.newChart{ type = 'scatter' }
		:setDimensions( 300, 300, 300, 300, true )
		:setXLabel('Enemy Life Points (%)')
		:setXLimits( 0, 100, 10 )
		:setYLabel('Average ability damage increase from bloodlust (%)')
		:setYLimits( 0, 400, 50 )
	
	local Flurry = plot:newDataSet()
		Flurry.label = 'Flurry'
		for i = 0, 100 do
			Flurry:addDataPoint({x=i,y=math.min(520*(100-i)/100,520*0.65)})
		end
	
	local Assault = plot:newDataSet()
		Assault.label = 'Assault'
		Assault:addDataPoint({x=0,y=160})
		Assault:addDataPoint({x=100,y=160})
	
	if hurricane then
		local Hurricane = plot:newDataSet()
			Hurricane.label = 'Hurricane'
			Hurricane:addDataPoint({x=0,y=80})
			Hurricane:addDataPoint({x=100,y=80})
	end
	
	return tostring(plot)

end

return p