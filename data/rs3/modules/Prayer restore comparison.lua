-- <nowiki>
-- Generates tables comparing different types of potions

local p = {}

local price = require('Module:RecursiveExchange')._price
local coins = require('Module:Coins')._amount
local lang = mw.getContentLanguage()
require("Module:Mw.html extension")

function isnan(x)
	return tostring(math.abs(x)) == 'nan'
end
function ifnan(n, _then, _else)
	_else = _else or n
	if isnan(n) then
		return _then
	end
	return _else
end

-- Compares different potions restoring prayer points
function p.prayerpoints(frame)
	local restore_types = {
		regular = {
			instant_99 = 317,
			instant_formula = 'level * 2.5 + 70'
		},
		super_restore = {
			instant_99 = 327,
			instant_formula = 'level * 2.5 + 80'
		},
		sanfew = {
			instant_99 = 337,
			instant_formula = 'level * 3.0 + 40'
		},
		zamorak_brew = {
			instant_99 = 99,
			instant_formula = 'level * 0.8 + 20'
		},
		super_prayer = {
			instant_99 = 416,
			instant_formula = 'level * 3.5 + 70'
		},
		extreme_prayer = {
			instant_99 = 565,
			instant_formula = 'level * 5.0 + 70'
		},
		renewal = {
			overtime_99 = 545,
			overtime_formula = 'level * 4.3 + 120'
		},
		super_renewal = {
			instant_99 = 317,
			instant_formula = 'level * 2.5 + 70',
			overtime_99 = 595,
			overtime_formula = 'level * 4.7 + 130.5'
		},
		supreme_salve = {
			instant_99 = 416,
			instant_formula = 'level * 3.5 + 70',
			overtime_99 = 595,
			overtime_formula = 'level * 4.7 + 130.5'
		}
	}
	
	local pots = {
		{
			name = 'Prayer potion',
			herblore_level = 38,
			restore_type = 'regular'
		},
		{
			name = 'Prayer flask',
			herblore_level = 38,
			restore_type = 'regular',
			doses = 6
		},
		{
			name = 'Super restore',
			herblore_level = 63,
			restore_type = 'super_restore'
		},
		{
			name = 'Super restore flask',
			herblore_level = 63,
			restore_type = 'super_restore',
			doses = 6
		},
		{
			name = 'Sanfew serum',
			herblore_level = 65,
			restore_type = 'sanfew'
		},
		{
			name = 'Sanfew serum flask',
			herblore_level = 65,
			restore_type = 'sanfew',
			doses = 6
		},
		{
			name = 'Zamorak brew',
			herblore_level = 78,
			restore_type = 'zamorak_brew'
		},
		{
			name = 'Zamorak brew flask',
			herblore_level = 78,
			restore_type = 'zamorak_brew',
			doses = 6
		},
		{
			name = 'Super prayer',
			herblore_level = 94,
			restore_type = 'super_prayer'
		},
		{
			name = 'Super prayer flask',
			herblore_level = 94,
			restore_type = 'super_prayer',
			doses = 6
		},
		{
			name = 'Prayer renewal',
			herblore_level = 94,
			restore_type = 'renewal'
		},
		{
			name = 'Prayer renewal flask',
			herblore_level = 94,
			restore_type = 'renewal',
			doses = 6
		},
		{
			name = 'Replenishment potion',
			herblore_level = 87,
			restore_type = 'super_restore',
			doses = 6
		},
		{
			name = 'Enhanced replenishment potion',
			herblore_level = 90,
			restore_type = 'super_restore',
			doses = 6
		},
		{
			name = 'Brightfire potion',
			herblore_level = 94,
			restore_type = 'renewal',
			doses = 6
		},
		{
			name = 'Super prayer renewal potion',
			herblore_level = 96,
			restore_type = 'super_renewal',
			doses = 6
		},
		{
			name = 'Holy overload potion',
			herblore_level = 97,
			restore_type = 'renewal',
			doses = 6
		},
		{
			name = 'Overload salve',
			herblore_level = 97,
			restore_type = 'super_renewal',
			doses = 6
		},
		{
			name = 'Holy aggroverload',
			herblore_level = 98,
			restore_type = 'renewal',
			doses = 6
		},
		{
			name = 'Supreme overload salve',
			herblore_level = 99,
			restore_type = 'supreme_salve',
			doses = 6
		},
		{
			name = 'Elder overload salve',
			herblore_level = 107,
			restore_type = 'supreme_salve',
			doses = 6			
		},
		{
			name = 'Spiritual prayer potion',
			herblore_level = 110,
			restore_type = 'regular',
			doses = 6
		},
		{
			name = 'Extreme prayer',
			herblore_level = 117,
			restore_type = 'extreme_prayer'
		},
		{
			name = 'Extreme prayer flask',
			herblore_level = 117,
			restore_type = 'extreme_prayer',
			doses = 6
		},
		{
			name = 'Blessed flask',
			herblore_level = 118,
			restore_type = 'extreme_prayer',
			doses = 80
		}
	}
	
	local formula_ref = frame:extensionTag{
		name = 'ref',
		args = { group = 'n' },
		content = 'Prayer points need to be rounded down after using the formulas.'
	}
	
	local dose_ref = frame:extensionTag{
		name = 'ref',
		args = { group = 'n' },
		content = 'If a potion is untradeable the price of the ingredients is used instead.'
	}
	
	local t = mw.html.create('table')
		:addClass('wikitable sticky-header sortable align-center-1')
		:tag('tr')
			:tag('th'):attr('colspan', 2):wikitext('Potion'):done()
			:tag('th'):wikitext('Herblore level'):done()
			:tag('th'):wikitext('Points restored per dose' .. formula_ref):done()
			:tag('th'):wikitext('... at 99 Prayer'):done()
			:tag('th'):wikitext('Restored over time' .. formula_ref):done()
			:tag('th'):wikitext('... at 99 Prayer'):done()
			:tag('th'):wikitext('Overall points per item at 99 Prayer'):done()
			:tag('th'):wikitext('Price per dose' .. dose_ref):done()
			:tag('th'):wikitext('Price per instant prayer point'):done()
			:tag('th'):wikitext('Price per prayer point'):done()
		:done()
	
	for _, pot in ipairs(pots) do
		local row = t:tag('tr')

		local nan = 0 / 0

		local name = pot['name']
		local doses = pot['doses'] or 4
		
		local full_name
		if name == 'Blessed flask' then
        	full_name = name
    	else
        	full_name = name .. ' (' .. doses .. ')'
    	end
		local icon = '[[File:' .. full_name .. '.png|link=' .. full_name .. ']]'
		
		local restore_type = restore_types[pot['restore_type']]
		
		local instant_formula = restore_type['instant_formula'] or ''
		local overtime_formula = restore_type['overtime_formula'] or ''
		local inst_str = string.gsub(instant_formula, '%*', '×')
		local ovt_str = string.gsub(overtime_formula, '%*', '×')
		
		local instant_99 = restore_type['instant_99'] or nan
		local overtime_99 = restore_type['overtime_99'] or nan
		local overall_99 = ((restore_type['instant_99'] or 0) +
		                   (restore_type['overtime_99'] or 0)) * doses
		
		local price_per_dose
		if name == 'Blessed flask' then
        	price_per_dose = price('Extreme prayer (4)') / 4
    	else
        	price_per_dose = price(full_name) / doses
    	end
		
		local price_per_point = price_per_dose / instant_99
		
		local price_per_point_total = price_per_dose / (ifnan(instant_99, 0) + ifnan(overtime_99, 0))

		row:td(icon)
		row:td('[[' .. name .. ']]')
		row:td(pot['herblore_level'])
		row:IF(inst_str == ''):na():ELSE():td(inst_str):END()
		row:IF(isnan(instant_99)):na():ELSE():td(instant_99):END()
		row:IF(ovt_str == ''):na():ELSE():td(ovt_str):END()
		row:IF(isnan(overtime_99)):na():ELSE():td(overtime_99):END()
		row:td(lang:formatNum(overall_99))
		row:td(coins(price_per_dose))
		if isnan(price_per_point) then
			row:na()
		else
			row:td(coins(math.floor(price_per_point * 10) / 10))
		end
		row:td(coins(math.floor(price_per_point_total * 10) / 10))
	end
	
	return t
end

return p