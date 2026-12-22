--<nowiki/>

local p = {}

function p.main(frame)
	local args = frame:getParent().args
	local inputvalue = tonumber(args[1])
	local outputvalue = -1
	
	if inputvalue > 0 then
	    if inputvalue < 10000 then
	        outputvalue = 0.15 * inputvalue
	    elseif inputvalue < 50000 then
	        outputvalue = 500 + (0.1 * inputvalue)
	    elseif inputvalue < 250000 then
	        outputvalue = 3000 + (0.05 * inputvalue)
	    elseif inputvalue < 1000000 then
	        outputvalue = 10500 + (0.02 * inputvalue)
	    elseif inputvalue < 10000000 then
	        outputvalue = 20500 + (0.01 * inputvalue)
	    elseif inputvalue >= 10000000 then
	        outputvalue = 70500 + (0.005 * inputvalue)
	    end
    end

    return math.floor(outputvalue)

end

return p