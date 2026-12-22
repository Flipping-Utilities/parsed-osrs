local arr = require('Module:Array')
local yesno = require('Module:Yesno')
local p = {}

function p.main(frame)
	local args = frame:getParent().args
	local is_open = yesno(args.active)
	local user = mw.title.getCurrentTitle().subpageText
	
	local out_str = "[[Category:Requests for Wikian]]"
	
	if is_open then 
		return out_str .. "[[Category:Active requests|"..user.."]]"
	elseif (not is_open) then 
		return out_str .. "[[Category:Closed requests|"..user.."]]"
	else 
		return out_str
	end
end

return p