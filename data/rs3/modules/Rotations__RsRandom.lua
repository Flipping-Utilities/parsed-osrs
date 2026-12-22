--[=[
-- Super spooky secret Jagex random function used for various rotations
-- Current known uses: Traveling Merchant, Vis Wax, Penguin spawns
--]=]
local p = {}

local function rshift(x, by) -- >>
  return math.floor(x / (2 ^ by))
end

local function bitxor(a,b) -- Bitwise xor
    local p, c = 1, 0
    while a > 0 and b > 0 do
        local ra, rb = a % 2, b % 2
        if ra ~= rb then c = c + p end
        a = (a - ra) / 2
        b = ( b - rb) / 2
        p = p * 2
    end
    if a < b then a = b end
    while a > 0 do
        local ra = a % 2
        if ra > 0 then c = c + p end
        a = (a - ra) / 2
        p = p * 2
    end
    return c
end

local function isPowerOfTwo(n)
	if n <= 0 then
        return false
	end

	local mantissa, exponent = math.frexp(n)
    return mantissa == 0.5
end

-- 53-bit safe version of seed = (seed * 0x5DEECE66DL + 0xBL) & ((1L << 48) - 1)
-- faster implementation from https://github.com/raybellis/java-random/blob/master/lib/index.js#L35
local c0 = 0xe66d
local c1 = 0xdeec
local c2 = 0x0005
local chunk = 2^16
local function multiply_avoidlimit(seed)
	local s0 = seed % chunk
	local s1 = math.floor(seed/chunk) % chunk
	local s2 = math.floor(seed/chunk/chunk)
	
	local carry = 11
	
	local r0 = (s0 * c0) + carry
	carry = math.floor(r0 / chunk)
	r0 = r0 % chunk
	
	local r1 = (s1 * c0 + s0 * c1) + carry
	carry = math.floor(r1 / chunk)
	r1 = r1 % chunk
	
	local r2 = (s2 * c0 + s1 * c1 + s0 * c2) + carry
	r2 = r2 % chunk
	
	return r2 * chunk * chunk + r1 * chunk + r0
end

-- constants
local MULTI = 0x5DEECE66D
local MASK = 2^48
local ADDEND = 0xB

-- export some of these just in case
p.rshift = rshift
p.bitxor = bitxor


------------ BEGIN OOP API ------------
-- object constructor
local RsRandom = {}
RsRandom.__index = RsRandom
function p.new(initialSeed)
	return setmetatable(
		{
			seed = initialSeed,
			init = false,
		},
		RsRandom
	)
end

-- instance method nextInt(), each call performs a repeat
function RsRandom:nextInt(n)
	local seed = self.seed
	
	if not self.init then
		seed = bitxor(seed, MULTI) % MASK
		self.init = true
	end

	seed = multiply_avoidlimit(seed)

	-- store full seed state before it gets shifted and converted to a slot number
	self.seed = seed
	seed = rshift(seed, 17)
	
	-- check if n is a power of 2; if so, mult & shift, else modulo
	-- if bitand(n, n - 1) == 0 then
	-- 	return math.floor(seed * n / 2^31)
	-- end
	return seed % n
end
------------ END OOP API ------------

function p.nextInt(seed, n, repeats)
	repeats = repeats or 1
	seed = bitxor(seed, MULTI) % MASK

	for i = 1, repeats do
		seed = multiply_avoidlimit(seed)
	end

	seed = rshift(seed, 17)

	-- check if n is a power of 2; if so, mult & shift, else modulo
	if isPowerOfTwo(n) then
		return math.floor(seed * n / 2^31)
	end
	return seed % n
end

-- RuneDate of a day in relation to today
-- offset can be positive or negative, number of days away from today
function p.runeDate_offset(offsetFromNow)
	local offset = (tonumber(offsetFromNow) or 0) * 86400
	local runedate = os.time() + offset - os.time({ day=27, month=2, year=2002, hour=0 })
	return math.floor(runedate / 86400)
end

-- RuneDate of today
-- quick alias
function p.runeDate_today()
	return p.runeDate_offset(0)
end

-- RuneDate of a specific date
function p.runeDate_date(day, month, year)
	local runedate = os.time({day=day, month=month, year=year}) - os.time({ day=27, month=2, year=2002, hour=0 })
	return math.floor(runedate / 86400)
end

return p