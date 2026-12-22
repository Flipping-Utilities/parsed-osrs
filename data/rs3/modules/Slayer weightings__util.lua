
local checkType = require("libraryUtil").checkType;
local ustr = mw.ustring;

local p = {};

local assignmentNameMapping = {
	["cave slimes"] = "Cave slime",
};

local function remapAssignmentName(name)
	return type(name) == "string"
		and assignmentNameMapping[ustr.lower(name)]
		or name;
end
p.remapAssignmentName = remapAssignmentName;

--
-- Converts data from a subpage of [[Module:Slayer assignments]]
-- to data useable by [[Module:Slayer weightings]].
--
function p.fromSlayerAssignments(data)
	checkType("fromSlayerAssignments", 1, data, "table");

	local ret = {};

	for k, v in pairs(data) do
		ret[remapAssignmentName(k)] = {
			weight = v.weight or 0,
		};
	end

	return ret;
end

return p;