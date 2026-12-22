local tables = require('Module:Tables')

local p = {}

function p.invoke_main( frame )
	local args = frame:getParent().args
	
	return p.main( args )
end

-- =p.main{ successRate = '68', rewardsType = 'Trade goods (2)', reward1qty = '8', reward2qty = '5', merchant = 'Terracotta Merchant', successPlain = '74.2', warehouse = 'Sovereign', fortune = 'true'}
function p.main( args )
    local successRate = round(tonumber(args.successRate))
    local rewardsType = args.rewardsType
    local reward1qty = tonumber(args.reward1qty)
    local reward1Type = args.reward1Type or args.reward1Chimes
    local reward2qty = tonumber(args.reward2qty)
    local reward2Type = args.reward2Type
    local merchant = args.merchant
    local hasMerch = merchant ~= 'None'
    local successPlain = hasMerch and round(tonumber(args.successPlain)) or successRate
    local warehouse = args.warehouse
    local cherryTrees = (tonumber(args.cherryTrees) or 0) + 1
    local fortune = args.fortune == 'true'
    local isResources = string.match(rewardsType, '^R')
    local isTradeGoods = isResources == false
    local has2rewards = reward2qty and reward2qty ~= 0
    local colspan = 2 + (hasMerch and 1 or 0) + (fortune and 1 or 0) + ((hasMerch and fortune) and 1 or 0)
    
	if reward1qty == 0 or reward1qty == nil then
		return p.render_results(nil)
	end
    
    local resourceKeys = {
		['Chimes'] = 'r0',
		['Bamboo'] = 'r1',
		['Gunpowder'] = 'r2',
		['Slate'] = 'r3',
		['Cherrywood'] = 'r4',
		['Jade'] = 'r5',
		['Stainless steel'] = 'r6',
		['Terracotta'] = 'r7',
		['Azure'] = 'r8'
	}
	reward1TypeKey = resourceKeys[reward1Type] or false
	reward2TypeKey = resourceKeys[reward2Type] or false
    local merchantBonus = ({
    	['None']                = 1,
    	['Ardougne Shopkeeper'] = 1.1,
    	['Trader']              = 1.2,
    	['Merchant']            = 1.25,
    	['Jade Merchant']       = 1.3,
    	['Terracotta Merchant'] = 1.33
	})[merchant]
	local warehouseBonus = ({
		['Dilapidated'] = { r0 = 1.02 },
		['Refitted']    = { r0 = 1.03, r1 = 1.05 },
		['Renovated']   = { r0 = 1.04, r1 = 1.10, r2 = 1.05 },
		['Refurbished'] = { r0 = 1.05, r1 = 1.10, r2 = 1.10, r3 = 1.05 },
		['Spacious']    = { r0 = 1.06, r1 = 1.10, r2 = 1.10, r3 = 1.10, r4 = 1.05 },
		['Pristine']    = { r0 = 1.07, r1 = 1.10, r2 = 1.10, r3 = 1.10, r4 = 1.10, r5 = 1.05 },
		['Imperial']    = { r0 = 1.08, r1 = 1.10, r2 = 1.10, r3 = 1.10, r4 = 1.10, r5 = 1.10, r6 = 1.05 },
		['Dynastic']    = { r0 = 1.09, r1 = 1.10, r2 = 1.10, r3 = 1.10, r4 = 1.10, r5 = 1.10, r6 = 1.10, r7 = 1.05 },
		['Sovereign']   = { r0 = 1.10, r1 = 1.10, r2 = 1.10, r3 = 1.10, r4 = 1.10, r5 = 1.10, r6 = 1.10, r7 = 1.10, r8 = 1.05 }
	})[warehouse]
	local cherryBonus = ({ 1, 1.04, 1.07, 1.09, 1.10 })[cherryTrees]
	local fortuneBonus = fortune and 1.10 or 1
	
	-- mw.log(reward1qty, reward2qty)
	
	-- Reward 1 --
	---- Plain bonus
	local plainBonus1 = calc_resource_bonus(warehouseBonus, reward1TypeKey, cherryBonus)
	local plainReward1 = math.floor(plainBonus1 * reward1qty)
	local plainBonus1Effective = plainReward1 / reward1qty
	local plainReward1Average = round(plainReward1 * (successPlain / 100))
	
	---- Merchant bonus
	local merchBonus1 = plainBonus1 * merchantBonus
	local merchReward1 = math.floor(merchBonus1 * reward1qty)
	local merchBonus1Effective = merchReward1 / reward1qty
	local merchReward1Average = round(merchReward1 * (successRate / 100))

	---- Fortune of the Sea bonus
	local fortuneBonus1 = plainBonus1 * fortuneBonus
	local fortuneReward1 = math.floor(fortuneBonus1 * reward1qty)
	local fortuneBonus1Effective = fortuneReward1 / reward1qty
	local fortuneReward1Average = round(fortuneReward1 * (successPlain / 100))

	---- Merchant + Fortune of the Sea bonus
	local merchFortBonus1 = plainBonus1 * merchantBonus * fortuneBonus
	local merchFortReward1 = math.floor( math.floor(reward1qty * fortuneBonus) * merchantBonus )
	local merchFortBonus1Effective = merchFortReward1 / reward1qty
	local merchFortReward1Average = round(merchFortReward1 * (successRate / 100))

	-- Reward 2 --
	local plainBonus2,plainReward2,plainBonus2Effective,plainReward2Average,
		merchBonus2,merchReward2,merchBonus2Effective,merchReward2Average,
		fortuneBonus2,fortuneReward2,fortuneBonus2Effective,fortuneReward2Average,
		merchFortBonus2,merchFortReward2,merchFortBonus2Effective,merchFortReward2Average
	if has2rewards then
		---- Plain bonus
		plainBonus2 = calc_resource_bonus(warehouseBonus, reward2TypeKey, cherryBonus)
		plainReward2 = math.floor(plainBonus2 * reward2qty)
		plainBonus2Effective = plainReward2 / reward2qty
		plainReward2Average = round(plainReward2 * (successPlain / 100))
		
		---- Merchant bonus
		merchBonus2 = plainBonus2 * merchantBonus
		merchReward2 = math.floor(merchBonus2 * reward2qty)
		merchBonus2Effective = merchReward2 / reward2qty
		merchReward2Average = round(merchReward2 * (successRate / 100))
	
		---- Fortune of the Sea bonus
		fortuneBonus2 = plainBonus2 * fortuneBonus
		fortuneReward2 = math.floor(fortuneBonus2 * reward2qty)
		fortuneBonus2Effective = fortuneReward2 / reward2qty
		fortuneReward2Average = round(fortuneReward2 * (successPlain / 100))
	
		---- Merchant + Fortune of the Sea bonus
		merchFortBonus2 = plainBonus2 * merchantBonus * fortuneBonus
		merchFortReward2 = math.floor( math.floor(reward2qty * fortuneBonus) * merchantBonus )
		merchFortBonus2Effective = merchFortReward2 / reward2qty
		merchFortReward2Average = round(merchFortReward2 * (successRate / 100))
	end
	
    return p.render_results{
        -- Main params
        successRate,
        rewardsType,
        reward1qty,
        reward1Type or '(1)',
        reward2qty,
        reward2Type or '(2)',
        merchant,
        hasMerch,
        successPlain,
        warehouse,
        cherryTrees,
        fortune,
        isResources,
        isTradeGoods,
        has2rewards,
        colspan,
        -- Reward 1
        perc(plainBonus1),
        plainReward1,
        perc(plainBonus1Effective),
        plainReward1Average,
        perc(merchBonus1),
        merchReward1,
        perc(merchBonus1Effective),
        merchReward1Average,
        perc(fortuneBonus1),
        fortuneReward1,
        perc(fortuneBonus1Effective),
        fortuneReward1Average,
        perc(merchFortBonus1),
        merchFortReward1,
        perc(merchFortBonus1Effective),
        merchFortReward1Average,
        -- Reward 2
        perc(plainBonus2),
        plainReward2,
        perc(plainBonus2Effective),
        plainReward2Average,
        perc(merchBonus2),
        merchReward2,
        perc(merchBonus2Effective),
        merchReward2Average,
        perc(fortuneBonus2),
        fortuneReward2,
        perc(fortuneBonus2Effective),
        fortuneReward2Average,
        perc(merchFortBonus2),
        merchFortReward2,
        perc(merchFortBonus2Effective),
        merchFortReward2Average
    }
end

function calc_resource_bonus(warehouse, rtype, cherry)
	if not rtype then
		return 1
	end
	
	return (warehouse[rtype] or 1) * cherry
end

function round(num, dec)
	dec = 10^(dec or 1)
	local isInt = type(num) == 'number' and num % 1 == 0
	if isInt or num == nil or num == false then return num end
	
	return math.floor(num * dec) / dec
end

function perc(num)
	if type(num) == 'number' then
		return round((num - 1) * 100)
	end
end

function make_cell(value1, value2, reward1Icon, reward2Icon, omitPerc)
	local has2rewards = value2 and true
	local sep = omitPerc and ' ' or '% '
	return {tag = 'td', text = value1 .. sep .. reward1Icon .. ( has2rewards and ( '<br />' .. value2 .. sep .. reward2Icon ) or '' ) }
end

function p.render_results(...)
	if ... == nil then
		return mw.html.create('div'):wikitext("Reward quantities must be greater than zero.")
	end
	-- Unpack parameters
	local successRate,rewardsType,reward1qty,reward1Type,
		reward2qty,reward2Type,merchant,hasMerch,successPlain,warehouse,
		cherryTrees,fortune,isResources,isTradeGoods,has2rewards,colspan,
		plainBonus1,plainReward1,plainBonus1Effective,plainReward1Average,
		merchBonus1,merchReward1,merchBonus1Effective,merchReward1Average,
		fortuneBonus1,fortuneReward1,fortuneBonus1Effective,fortuneReward1Average,
		merchFortBonus1,merchFortReward1,merchFortBonus1Effective,merchFortReward1Average,
		plainBonus2,plainReward2,plainBonus2Effective,plainReward2Average,
		merchBonus2,merchReward2,merchBonus2Effective,merchReward2Average,
		fortuneBonus2,fortuneReward2,fortuneBonus2Effective,fortuneReward2Average,
		merchFortBonus2,merchFortReward2,merchFortBonus2Effective,merchFortReward2Average = unpack(...)
	merchFortBonus1 = tostring(fortuneBonus1) .. '% + ' .. tostring(merchBonus1)
	merchFortBonus2 = reward2qty and ( tostring(fortuneBonus2) .. '% + ' .. tostring(merchBonus2) )
	
	local replaceMerch = hasMerch and boost1 ~= 0 and boost2 ~= 0 and effectiveBoost1 == 0 and ((effectiveBoost2 and effectiveBoost2 == 0) or not effectiveBoost2)
	local reward1Icon = isResources and ('[[File:' .. reward1Type .. ' icon.png|20px|link=]]') or reward1Type
	local reward2Icon = (isResources and has2rewards) and ('[[File:' .. reward2Type .. ' icon.png|20px|link=]]') or reward2Type
	local merchLink = (merchant == 'Trader' or merchant == 'Merchant') and merchant .. ' (player-owned port)' or merchant
	local merchIcon = hasMerch and ('[[File:' .. merchLink .. '.png|20px|link=' .. merchLink .. ']]') or ''
	local fortuneIcon = '[[File:Fortune of the Sea.png|20px|link=Player-owned port/Random events#Rewards]]'
	local hasMerchAndFort = hasMerch and fortune
	
	local resultsDiv = mw.html.create('div')
	local rewardTable = resultsDiv:tag('table')
		:attr('id', 'rewardTable')
		:css{
			['text-align'] = 'right'
		}
    local rewardData = {
    	{
    		{tag = 'th', text = 'Base reward:'},
    		{tag = 'td', text = reward1qty .. ' ' .. reward1Icon },
    		has2rewards and {tag = 'td', text = reward2qty .. ' ' .. reward2Icon }
    	}
	}
	tables._table(rewardTable, rewardData)

	local successTable = resultsDiv:tag('table')
		:addClass('wikitable')
		:attr('id', 'successTable')
		:css{
			['text-align'] = 'right'
		}
	local successData = {
		{
    		{tag = 'th', text = 'Results per boosts applied', attr = { ['colspan'] = colspan } }
		},
		{
			{tag = 'th', text = '' },
    		{tag = 'th', text = 'Passive' },
    		fortune and {tag = 'th', text = fortuneIcon } or false,
    		hasMerch and {tag = 'th', text = merchIcon } or false,
    		hasMerchAndFort and {tag = 'th', text = fortuneIcon .. merchIcon } or false
		},
		{
			{tag = 'th', text = 'Success' },
    		{tag = 'td', text = successPlain .. '%', css = { ['text-align'] = 'center' }, attr = { ['colspan'] = fortune and 2 or 1 } },
    		hasMerch and {tag = 'td', text = successRate .. '%',  css = { ['text-align'] = 'center' }, attr = { ['colspan'] = hasMerchAndFort and 2 or 1 } } or false
		},
    	{
    		{tag = 'th', text = 'Boost'},
    		make_cell( plainBonus1, plainBonus2, reward1Icon, reward2Icon ),
    		fortune and make_cell( fortuneBonus1, fortuneBonus2, reward1Icon, reward2Icon ) or false,
    		hasMerch and make_cell( merchBonus1, merchBonus2, reward1Icon, reward2Icon ) or false,
    		hasMerchAndFort and make_cell( merchFortBonus1, merchFortBonus2, reward1Icon, reward2Icon ) or false
    	},
    	{
    		{tag = 'th', text = 'Effective boost'},
    		make_cell( plainBonus1Effective, plainBonus2Effective, reward1Icon, reward2Icon ),
    		fortune and make_cell( fortuneBonus1Effective, fortuneBonus2Effective, reward1Icon, reward2Icon ) or false,
    		hasMerch and make_cell( merchBonus1Effective, merchBonus2Effective, reward1Icon, reward2Icon ) or false,
    		hasMerchAndFort and make_cell( merchFortBonus1Effective, merchFortBonus2Effective, reward1Icon, reward2Icon ) or false
    	},
    	{
    		{tag = 'th', text = 'Expected reward'},
    		make_cell( plainReward1, plainReward2, reward1Icon, reward2Icon, true ),
    		fortune and make_cell( fortuneReward1, fortuneReward2, reward1Icon, reward2Icon, true ) or false,
    		hasMerch and make_cell( merchReward1, merchReward2, reward1Icon, reward2Icon, true ) or false,
    		hasMerchAndFort and make_cell( merchFortReward1, merchFortReward2, reward1Icon, reward2Icon, true ) or false
    	},
		{
			{tag = 'th', text = 'Avg. reward' },
    		make_cell( plainReward1Average, plainReward2Average, reward1Icon, reward2Icon, true ),
    		fortune and make_cell( fortuneReward1Average, fortuneReward2Average, reward1Icon, reward2Icon, true ) or false,
    		hasMerch and make_cell( merchReward1Average, merchReward2Average, reward1Icon, reward2Icon, true ) or false,
    		hasMerchAndFort and make_cell( merchFortReward1Average, merchFortReward2Average, reward1Icon, reward2Icon, true ) or false
		}
	}
    tables._table(successTable, successData)
    
    resultsDiv:wikitext("'''Success''' is the voyage success.<br />'''Boost''' follows the formula: floor( floor(quantity * Fortune of the Sea bonus) * Merchant bonus ).<br />'''Effective boost''' is the actual boost that you will receive, based on the fact that the boosted reward is rounded down. For example: 8 trade goods, with a 33% boost, become 10, making the effective boost 25%.<br />'''Expected reward''' is the reward you will receive based on the boosts applied, if the voyage succeeds.<br />'''Avg. reward''' is the average reward per voyage based on the given success. If the voyage has a success of 100%, this value is the same as the expected reward.<br />'''Passive''' refers only to the warehouse and cherry trees bonuses. This column is irrelevant for trade goods.")
    
	return resultsDiv
end

return p