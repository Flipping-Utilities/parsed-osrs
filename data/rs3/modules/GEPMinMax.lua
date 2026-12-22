--<nowiki>

--[[
Implements helper templates for [Module:Infobox Item]
{{GEPMin}} and {{GEPMax}}
Compare all prices of items and output the lowest or highest price
--]]
local p = {}

local helper = require('Module:GEPHelper')

function p.min_simple(frame)
    return helper._simple(frame, p._min)
end

function p.min_quantities(frame)
    return helper._quantities(frame, p._min)
end

function p.max_simple(frame)
    return helper._simple(frame, p._max)
end

function p.max_quantities(frame)
    return helper._quantities(frame, p._max)
end

--[[
Function to find the lowest prices
]] --
function p._min(list)
    local min = math.huge
    for i = 1, #list do
        min = min < list[i] and min or list[i]
    end
    return min
end

--[[
Function to find the highest prices
]] --
function p._max(list)
    local max = 0
    for i = 1, #list do
        max = max > list[i] and max or list[i]
    end
    return max
end

return p