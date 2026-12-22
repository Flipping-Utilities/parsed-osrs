local p = {}

function p.main(frame)
	local args = frame:getParent().args
	local out_args = {}
	for k, v in pairs(args) do
		if type(v) == 'string' then
			out_args[k] = mw.text.killMarkers(v)
		else
			out_args[k] = v	
		end
	end
	return mw.text.jsonEncode(out_args)
end

return p