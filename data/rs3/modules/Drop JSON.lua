local p = {}

local yesno = require('Module:Yesno')

function p.main(frame)
	local args = frame:getParent().args
	if args["QuantityNote Ref"] then
		args["QuantityNote Ref"] = yesno(args["QuantityNote Ref"])
	end
	if args["RarityNote Ref"] then
		args["RarityNote Ref"] = yesno(args["RarityNote Ref"])
	end
	
	bucket('dropsline').put({
		["item_name"] = args["Dropped item"],
		["rare_drop_table"] = false,
		["drop_json"] = mw.text.jsonEncode(args)
	})
end

return p