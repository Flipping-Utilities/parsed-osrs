local data = mw.loadData('Module:Vic credit conversion/data')

local p = {}

local modes = {
	['BXP yield in credits'] = 1,
	['Cost of credits in BXP'] = 4,
}

function comma_value(amount)
	local formatted = amount
	while true do  
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1,%2')
		if (k==0) then
			break
		end
	end
	return formatted
end

function p.invoke_main(frame)
	return p.calc(frame:getParent().args)
end

-- =p.calc{skill='Summoning',level='73',mode='4',num_credits='1'}
function p.calc(args)
	local skill = args.skill
	local level = tonumber(args.level or 99)
	local mode = modes[args.mode] or 1
	local bonus_xp = tonumber(args.bonus_xp or 0) * 10
	local num_credits = tonumber(args.num_credits or 1)
	local credits_bought = tonumber(args.credits_bought or 0)
	
	local skill_data = data[skill]
	if skill_data == nil then
		return mw.html.create('div'):node("''Select a skill.''")
	end

	local base_bxp_cost = skill_data[level]
	if base_bxp_cost == nil and level > 99 then
		level = 99
		base_bxp_cost = skill_data[level]
	end
	base_bxp_cost = math.floor((110 * base_bxp_cost) / 100)
	local credit_milestone = 200
	local bxp_cost_multiplier = math.max(1, math.pow(2, math.floor(credits_bought / credit_milestone)))
	local creds_until_price_increase = credit_milestone - credits_bought % credit_milestone
	local creds_available = 0
	local bxp_per_cred = base_bxp_cost * bxp_cost_multiplier
	local creds_per_bxp = math.floor(bonus_xp / bxp_per_cred)
	local bxp_cost_multiplier_init = bxp_cost_multiplier
	if mode == 2 then
		-- bxp/credit rate
		-- return bxp_per_cred
	elseif mode == 3 then
		-- credits available until next price increase
		-- return creds_until_price_increase
	elseif mode == 5 then
		-- bxp cost multiplier, based on credits spent
		-- return bxp_cost_multiplier
	elseif mode == 1 then
		-- total credits available for purchase, based on bxp
		while bonus_xp > bxp_per_cred do
			creds_per_bxp = math.floor(bonus_xp / bxp_per_cred)
			if creds_per_bxp >= creds_until_price_increase then
				creds_available = creds_available + creds_until_price_increase
				bonus_xp = bonus_xp - bxp_per_cred * creds_until_price_increase
				bxp_per_cred = bxp_per_cred * 2
				creds_until_price_increase = credit_milestone
			else
				creds_available = creds_available + creds_per_bxp
				bonus_xp = bonus_xp - bxp_per_cred * creds_per_bxp
			end
		end
		-- return creds_available
	elseif mode == 4 then
		-- total bxp to spend, based on credits wanted
		bonus_xp = 0
		while num_credits > 0 do
			if num_credits >= creds_until_price_increase then
				bonus_xp = bonus_xp + bxp_per_cred * creds_until_price_increase
				num_credits = num_credits - creds_until_price_increase
				bxp_per_cred = bxp_per_cred * 2
				creds_until_price_increase = credit_milestone
				bxp_cost_multiplier = bxp_cost_multiplier * 2
			else
				bonus_xp = bonus_xp + bxp_per_cred * num_credits
				num_credits = 0
			end
		end
		-- return bonus_xp
	end
	return p._main({
		bxp_per_cred = bxp_per_cred,
		creds_until_price_increase = creds_until_price_increase,
		bxp_cost_multiplier_init = bxp_cost_multiplier_init,
		bxp_cost_multiplier_end = bxp_cost_multiplier,
		creds_available = creds_available,
		bonus_xp = bonus_xp / 10,
	}, args)
end

-- Format results
function p._main(results, args)
	local skill = args.skill
	local level = tonumber(args.level or 99)
	local mode = modes[args.mode] or 1
	local bonus_xp = tonumber(args.bonus_xp or 0)
	local num_credits = tonumber(args.num_credits or 1)
	local credits_bought = tonumber(args.credits_bought or 0)
	
	local div = mw.html.create('div'):node('\n')
	local skill_icon = "[[File:" .. skill .. ".png|21x21px|link=" .. skill .. "]]"
	local skill_icon_name = skill_icon .. " " .. skill
	if mode == 1 then
		local price_perc_init = results.bxp_cost_multiplier_init / 2 * 100
		local price_perc_end = (math.pow(2, math.floor((results.creds_available + credits_bought) / 200))) / 2 * 100
		div:node("* You can buy " .. comma_value(results.creds_available) .. " credits with " .. comma_value(bonus_xp) .. " " .. skill_icon_name .. " BXP.\n")
		div:node("* You have bought " .. comma_value(credits_bought) .. " credits with " .. skill_icon_name .. " BXP.\n")
		div:node("* You are currently buying credits at a " .. price_perc_init .. "% price rate.\n")
		return div:node("* At the end of this transaction your price rate will be " .. price_perc_end .. "%.\n")
	elseif mode == 4 then
		local price_perc_init = results.bxp_cost_multiplier_init / 2 * 100
		local price_perc_end = results.bxp_cost_multiplier_end / 2 * 100
		div:node("* " .. comma_value(num_credits) .. " credits will cost " .. comma_value(results.bonus_xp) .. " " .. skill_icon_name .. " BXP.\n")
		div:node("* You have bought " .. comma_value(credits_bought) .. " credits with " .. skill_icon_name .. " BXP.\n")
		div:node("* You are currently buying credits at a " .. price_perc_init .. "% price rate.\n")
		return div:node("* At the end of this transaction your price rate will be " .. price_perc_end .. "%.\n")
	end
end

return p