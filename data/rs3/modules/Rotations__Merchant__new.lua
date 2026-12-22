local p = {}

-- annoyingly lua doesn't have generalised bitwise operations until 5.3, we are on 5.2
-- bit32 library is only 32bit
function lshift(x, by) -- <<
  return x * (2 ^ by)
end

function rshift(x, by) -- >>
  return math.floor(x / (2 ^ by))
end

function bitand(a, b) -- &
    local result = 0
    local bitval = 1
    while a > 0 and b > 0 do
      if a % 2 == 1 and b % 2 == 1 then -- test the rightmost bits
          result = result + bitval      -- set the current bit
      end
      bitval = bitval * 2 -- shift left
      a = math.floor(a/2) -- shift right
      b = math.floor(b/2)
    end
    return result
end

function bitxor(a,b) -- Bitwise xor
    local p,c=1,0
    while a>0 and b>0 do
        local ra,rb=a%2,b%2
        if ra~=rb then c=c+p end
        a,b,p=(a-ra)/2,(b-rb)/2,p*2
    end
    if a<b then a=b end
    while a>0 do
        local ra=a%2
        if ra>0 then c=c+p end
        a,p=(a-ra)/2,p*2
    end
    return c
end

-- this is to avoid making a number too large for lua to be precise with
function multiply_avoidlimit(num)
	-- 0x5DEECE66D = 25214903917 in binary
	local multi = { [0] = true, [2] = true, [3] = true, [5] = true, [6] = true, [9] = true, [10] = true, [13] = true, [14] = true, [15] = true, [18] = true, [19] = true, [21] = true, [22] = true, [23] = true, [25] = true, [26] = true, [27] = true, [28] = true, [30] = true, [31] = true, [32] = true, [34] = true }
	local out = 0
	local mask = 2^48
	for i=0,35,1 do
		if multi[i] then
			out = (out + num) % mask
		end
		num = (num * 2) % mask
	end
	return out
end


p.slot_constants = {
	A = {3,19},
	B = {8,19},
	C = {5,13}
}

p.slot_map = {
	A = {[0] = "Gift for the Reaper", "Broken fishing rod", "Barrel of bait", "Anima crystal", "Small goebie burial charm", "Medium goebie burial charm", "Menaphite gift offering (small)", "Menaphite gift offering (medium)", "Shattered anima", "D&D token (daily)", "Sacred clay", "Livid plant", "Slayer VIP Coupon", "Silverhawk Down", "Unstable air rune", "Advanced pulse core", "Tangled fishbowl", "Unfocused damage enhancer", "Horn of honour"},
	C = {[0] = "Taijitu", "Large goebie burial charm", "Menaphite gift offering (large)", "D&D token (weekly)", "D&D token (monthly)", "Dungeoneering Wildcard", "Message in a bottle", "Crystal triskelion", "Starved ancient effigy", "Deathtouched dart", "Dragonkin lamp", "Harmonic dust", "Unfocused reward enhancer"}
}

p.slot_map['B'] = p.slot_map['A']

function p.get(runedate, slot)
	local k,n = unpack(p.slot_constants[slot])
	seed = lshift(runedate, 32) + (runedate % k)
	multiplier = 25214903917
	mask = lshift(1, 48)-1
	addend = 11
	seed = bitand(bitxor(seed, multiplier), mask)
	seed = multiply_avoidlimit(seed)
	seed = bitand(seed + addend, mask)
	slot_index = rshift(seed, 17) % n
	return p.slot_map[slot][slot_index]
end

function p.get_all(runedate)
	return {A=p.get(runedate, 'A'), B=p.get(runedate, 'B'), C=p.get(runedate, 'C')}
end

function p.test()
	for i=5850,7579,1 do
		local stock = p.get_all(i)
		mw.log(i, stock.A, stock.B, stock.C)
	end
end

return p