--------------------------------------------------------------------------------
-- Lua port of https://www.npmjs.com/package/ulp
--
-- @license MIT
--------------------------------------------------------------------------------

local p = {};

local EPSILON = 2.0 ^ -52; -- 0x1.0p-52;
local MAX_VALUE = (2.0 - 2.0 ^ -52) * 2.0 ^ 1023; -- 0x1.FFFFFFFFFFFFFp+1023;
local MIN_NORMAL = 2.0 ^ -1022; -- 0x1.0p-1022;
local INF = 2.0 ^ 1024;

--------------------------------------------------------------------------------
-- @function p.nextUp
-- @param {number} x
-- @return {number}
--------------------------------------------------------------------------------
local function nextUp(x)
	if (x ~= x) then return x; end
	if (x == -INF) then return -MAX_VALUE; end
	if (x >= MAX_VALUE) then return INF; end

	local y = x * ((x < 0) and (1 - EPSILON / 2) or (1 + EPSILON));
	if (x == y) then y = x + MIN_NORMAL * EPSILON; end
	if (y == INF) then y = MAX_VALUE; end

	local b = x + (y - x) / 2;
	if (x < b and b < y) then y = b; end

	local c = (y + x) / 2;
	if (x < c and c < y) then y = c; end
	return y == 0 and -0 or y;
end
p.nextUp = nextUp;

--------------------------------------------------------------------------------
-- @function p.nextDown
-- @param {number} x
-- @return {number}
--------------------------------------------------------------------------------
local function nextDown(x)
	return -nextUp(-x);
end
p.nextDown = nextDown;

--------------------------------------------------------------------------------
-- @param {number} x
-- @return {number}
--------------------------------------------------------------------------------
function p.ulp(x)
	if (x < 0) then
		return nextUp(x) - x;
	else
		return x - nextDown(x);
	end
end

return p;