local yn = require("Module:Yesno")
local p = {}

function p.icon(status)
	local members = yn(status, 'both')
	if members == true then
		return "[[File:P2P icon.png|30px|link=Members|Members]]"
	elseif members == false then
		return "[[File:F2P icon.png|30px|link=Free-to-play|Free-to-play]]"
	else
		return "[[File:P2P-F2P icon.png|30px|link=Membership subscription]]"
	end
end

return p