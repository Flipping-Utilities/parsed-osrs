-- <pre>

local coins = require('Module:Coins')._amount
local curr = require('Module:Currency')._amount
local exchange = require('Module:Exchange')
local geprice = exchange._price
local yesno = require ("Module:Yesno")
local adv = require('Module:Average drop value')

local p = {}
 

local function calculateDroprateInverse(loot,luck,roar,fail)
	
	--sanitise
	if type(loot)~='number' or loot<0 or loot>500 then
		return nil
	end
	if yesno(fail) then 
		loot = math.floor(loot/2)
	end
	
	--rare chance modifiers
	local rares_mod = 0
	if tonumber(luck)==2 then
		rares_mod = 0.01
	elseif tonumber(luck)==3 then
		rares_mod = 0.02
	elseif tonumber(luck)==4 then
		rares_mod = 0.03
	end
	
	if yesno(roar) then
		rares_mod = rares_mod + 0.01
	end
	
	--rare chances and breakpoints
	local raresInverse = {
		[0] = nil,
		[100] = 585,
		[200] = 360,
		[300] = 225,
		[400] = 135,
		[500] = 90
	}
		if rares_mod>0 then
		for i,_ in pairs(raresInverse) do
			raresInverse[i] = raresInverse[i] * ( 1 - rares_mod )
		end
	end
	
	-- interpolate
	local rate = nil
	if raresInverse[loot] then
		rate = raresInverse[loot]
	elseif loot <100 then
		local partial = loot / 100
		rate =  raresInverse[100] / partial 
	else
		local lb = math.floor(loot/100)*100
		local ub = lb + 100
		local partial = (loot - lb)/100
		rate =  1/ ((1-partial) / raresInverse[lb] + partial / raresInverse[ub] )
	end
	
	return rate
	
end

function calculateDroprate(loot,luck,roar,fail)
	return 1/calculateDroprateInverse(loot,luck,roar,fail)
end

function p._calculateDroprateInverse(loot,luck,roar,fail)
	return calculateDroprateInverse(loot,luck,roar,fail)
end

function p._calculateDroprate(loot,luck,roar,fail)
	return calculateDroprate(loot,luck,roar,fail)
end

local function plink(itemname)
    return string.format("[[File:%s.png|link=%s]] [[%s]]",itemname,itemname,itemname)
end

function p.main(frame)
	local args = frame.args
	local loot = tonumber(args.loot) or 0
    local luck = string.gsub(args.luck or '','Tier ','')
    local luck = tonumber(luck ) or 0
    local roar = yesno(args.roar) or false
    local fail = yesno(args.fail) or false

    local uniqueInverse = calculateDroprateInverse(loot, luck, roar, fail)
	if uniqueInverse == nil then
		return error('Please provide a valid loot point from 0 to 500.')
	end
	
    local commonRolls = fail and math.floor(loot/2) / 25 or loot / 25
    local averageRoll = p._commonValue()
    
    local res = ""
    res = res .. "<div style=\"font-weight:bold\">The chance of receiving any unique is " .. "1/" .. string.format("%.1f",uniqueInverse / 2) .. "</div>"
    res = res .. "The chance of receiving a "..plink("Varanus's Mercy").." is " .. "1/" .. string.format("%.1f",uniqueInverse) .. "<br>"
    res = res .. "The chance of receiving a "..plink("Nodon spike harness").." is " .. "1/" .. string.format("%.1f",uniqueInverse) .. "<br>"
    res = res .. "The expected profit per completion from uniques is:<br>"
    res = res .. coins(string.format("%.0f",((1/(uniqueInverse)) * geprice("Varanus's Mercy")) + ((1/(uniqueInverse)) * geprice("Nodon spike harness")) )).."<br>"
    res = res .. "The expected profit per completion from "..string.format("%.2f",commonRolls).." common loot rolls is:<br>"
    res = res .. coins(string.format("%.0f",commonRolls * averageRoll))
 
    return res

end

function p._commonValue()
	return adv.totalval('Asuran Arsenal',{},false,{},true,{"Varanus's Mercy","Nodon spike harness"}) -- excludes rares by name
end

function p.commonValue()
	return curr(math.floor(p._commonValue()+0.5), 'nocoinsc')
end

return p