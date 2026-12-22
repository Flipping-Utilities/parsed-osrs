local p = {}

p.main = function(frame)
	local updatename = frame.args[1]
	local res = bucket('update').select('date').where({'page_name', 'Update:'..updatename}).run()
	if #res < 1 or not res[1].date then
		return 'Unknown date'
	end
	return mw.getContentLanguage():formatDate('j F Y', '@'..tostring(res[1].date))
end

return p