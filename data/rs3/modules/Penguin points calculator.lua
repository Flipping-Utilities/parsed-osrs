require("strict");
local p = {}
local lamps = require('Module:Lamp')
local lang = mw.getContentLanguage()

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	local pts = tonumber(args.points) or 1
	local lvl = tonumber(args.level) or 1
	lvl = math.floor(lvl)
	local _lvl = lvl
	if _lvl > 120 then
		_lvl = 120
	elseif _lvl < 1 then
		_lvl = 1
	end
	local xp_per_point = lamps._level_to_xp(_lvl, 1)
	local s = {
		pts, ' points are worth:', 
		'\n* ', lang:formatNum(10000 * pts), ' coins, or',
		'\n* ', lang:formatNum(xp_per_point * pts), ' experience (', lang:formatNum(xp_per_point), ' experience per point) at level ', lvl,
		'\n** All lamps are the same experience-to-point ratio'
	}
	return table.concat(s, '')
end

return p