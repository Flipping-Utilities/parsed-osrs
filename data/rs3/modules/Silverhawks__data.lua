local lamp = require("Module:Lamp")._level_to_xp
local experience = {}

for i = 1, 120 do
	experience[i] = lamp(math.min(i, 99), 0.1)
end
	
return experience