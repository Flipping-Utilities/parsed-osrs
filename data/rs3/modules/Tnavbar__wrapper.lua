-- Implements {{tnavbar}}
local getArgs = require("Module:Arguments").getArgs;
local tnav = require("Module:Tnavbar");

local argOpts = {
	trim = true,
	removeBlanks = false,
	frameOnly = false,
	wrappers = { "Template:Tnavbar" },
};

local p = {};
for k, impl in pairs(tnav) do
	if (
		type(k) == "string" and type(impl) == "function"
		and k:len() > 1 and k:sub(1, 1) == "_"
	) then
		local name = k:sub(2);
		p[k] = impl;
		p[name] = function (frame)
			return impl(getArgs(frame, argOpts));
		end;
	end
end

setmetatable(p, { __index = tnav });
return p;