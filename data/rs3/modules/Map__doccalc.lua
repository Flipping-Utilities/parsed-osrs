local p = {}

function p.main(frame)
	return p._main(frame:getParent().args)
end
function p._main(args)
	local look = args.look
	local look_split = mw.text.split(look, ',', true)
	if #look_split < 5 then
		return 'Not enough values provided. You should have a 5-value tuple'
	end
	
	local x1,y1,x2,y2 = tonumber(look_split[2]),tonumber(look_split[3]),tonumber(look_split[4]),tonumber(look_split[5])
	
	if not (x1 and x2 and y1 and y2) then
		return 'Failed to parse input, check that it is 5 numbers separated by commas'
	end
	
	local outx = x1*64+x2
	local outy = y1*64+y2
	if outx > 5000 then
		return string.format('x:%s,y:%s\n\nConversion for Anachronia: x:%s,y:%s', outx, outy, outx-1472, outy+1984)	
	else	
		return string.format('x:%s,y:%s', outx, outy)
	end
end

return p