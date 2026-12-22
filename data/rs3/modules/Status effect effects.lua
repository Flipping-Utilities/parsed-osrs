local p = {}

function p.main(frame)
	local pageName = frame:getParent().args[1]
	local data = bucket('infobox_buff_details')
		.select('json')
		.where('page_name', pageName)
		.limit(1)
		.run()
	for _, v in pairs(data) do
		local databox = mw.text.jsonDecode(v.json)
		return databox["effects"]
	end
	return "No status effect information found."
end

return p