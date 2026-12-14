-- <pre>

local coins = require('Module:Coins')._amount
local curr = require('Module:Currency')._amount
local exchange = require('Module:Exchange')
local geprice = exchange._price
local yesno = require("Module:Yesno")
local adv = require('Module:Average drop value')

local p = {}

local function calculateDroprateInverse(loot, luck, fail)
	--sanitise
	if type(loot) ~= 'number' or loot < 0 or loot > 500 then
		return nil
	end

	if yesno(fail) then
		loot = math.floor(loot / 2)
	end

	--rare chance modifiers
	local rares_mod = 0
	if tonumber(luck) == 2 then
		rares_mod = 0.01
	elseif tonumber(luck) == 3 then
		rares_mod = 0.02
	elseif tonumber(luck) == 4 then
		rares_mod = 0.03
	end

	--rare chances and breakpoints
	local raresInverse = {
		[0] = nil,
		[100] = 234,
		[200] = 144,
		[300] = 90,
		[400] = 54,
		[500] = 36
	}
	if rares_mod > 0 then
		for i, _ in pairs(raresInverse) do
			raresInverse[i] = raresInverse[i] * (1 - rares_mod)
		end
	end

	-- interpolate
	local rate = nil
	if raresInverse[loot] then
		rate = raresInverse[loot]
	elseif loot < 100 then
		local partial = loot / 100
		rate = raresInverse[100] / partial
	else
		local lb = math.floor(loot / 100) * 100
		local ub = lb + 100
		local partial = (loot - lb) / 100
		rate = 1 / ((1 - partial) / raresInverse[lb] + partial / raresInverse[ub])
	end

	return rate
end

function calculateDroprate(loot, luck, fail)
	return 1 / calculateDroprateInverse(loot, luck, fail)
end

function p._calculateDroprateInverse(loot, luck, fail)
	return calculateDroprateInverse(loot, luck, fail)
end

function p._calculateDroprate(loot, luck, roar)
	return calculateDroprate(loot, luck, roar)
end

local function plink(itemname)
	return string.format("[[File:%s.png|link=%s]] [[%s]]", itemname, itemname, itemname)
end

function p.main(frame)
	local args = frame.args
	
	local loot = tonumber(args.loot) or 0
	local luck = string.gsub(args.luck or '', 'Tier ', '')
	local luck = tonumber(luck) or 0
	local fail = yesno(args.fail) or false

	local uniqueInverse = calculateDroprateInverse(loot, luck, fail)
	if uniqueInverse == nil then
		return error('Please provide a valid loot point from 0 to 500.')
	end

    local commonRolls = fail and math.floor(loot/2) / 25 or loot / 25
	local averageRoll = p._commonValue()

	local res = ""
	res = res .. "<div style=\"font-weight:bold\">The chance of receiving any unique is " .. "1/" .. string.format("%.1f", uniqueInverse) .. "</div>"
	res = res .. "The chance of receiving a " .. plink("Gloomfire bow") .. " is " .. "1/" .. string.format("%.1f", uniqueInverse * 3) .. "<br>"
	res = res .. "The chance of receiving a " .. plink("Legatus's emberstaff") .. " is " .. "1/" .. string.format("%.1f", uniqueInverse * 3) .. "<br>"
	res = res .. "The chance of receiving " .. plink("Misalionar's death mask") .. " is " .. "1/" .. string.format("%.1f", uniqueInverse * 3) .. "<br>"
	res = res .. "The expected profit per completion from uniques is:<br>"
	res = res .. coins(string.format("%.0f", (1 / (uniqueInverse * 3) * geprice("Gloomfire bow") + 1 / (uniqueInverse * 3) * geprice("Legatus's emberstaff") + 1 / (uniqueInverse * 3) * geprice("Misalionar's death mask")))) .. "<br>"
	res = res .. "The expected profit per completion from " .. string.format("%.2f", commonRolls) .. " common loot rolls is:<br>"
	res = res .. coins(string.format("%.0f", commonRolls * averageRoll))

	return res
end

function p._commonValue()
	return adv.totalval('Vault of Hereditas', {}, false, {}, true, { "Gloomfire bow", "Legatus's emberstaff", "Misalionar's death mask" }) -- excludes rares by name
end

function p.commonValue()
	return curr(math.floor(p._commonValue() + 0.5), 'nocoinsc')
end

return p