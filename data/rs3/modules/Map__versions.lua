-- <nowiki>
local versions = require( "Module:Map/versions/data" )

local allvers = {}
for i,v in pairs(versions) do
	allvers[i] = v.url
	if v.alias then
		for _,k in ipairs(v.alias) do
			allvers[k] = v.url
		end
	end
end

return allvers