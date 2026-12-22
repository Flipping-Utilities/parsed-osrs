local volumeData = mw.loadJsonData('Module:GEVolumes/data.json')
local GETable = require('Module:GETable')._table
local p = {}

local volumes = {}
do
	for k, v in pairs(volumeData) do
		if string.sub(k, 1, 1) ~= '%' then
			-- Opimisation: Ignore anything with low volume. Shouldn't be requesting this much anyways
			if (v or 0) > 10 then
				table.insert(volumes, {item=k, volume=v or -1})
			end
		end
	end
	table.sort(volumes, function(a, b) return a.volume > b.volume end)
end

function p.table(frame)
	local count = tonumber(frame.args.count) or 100
	local items = {}
	for i=1,count do
		items[i] = volumes[i].item
	end
	return GETable(items)
end

return p