require("strict");
local p = {}

local function ucfirst(s)
	return string.upper(s:sub(0,1)) .. string.lower(s:sub(2))
end

function p._main(species, gender)
	species = ucfirst(species)
	gender = ucfirst(gender)
    local data = require('Module:AnimalNames/' .. species .. '/' .. gender)
    local tablelist = require( 'Module:Table list' )
    data.header = gender
    return tablelist._main(data)
end
function p.main(frame)
    local args = frame:getParent().args
    local species = args.species or 'Rabbit'
    local gender = args.gender or 'Male'
    return p._main(species, gender)
end

return p