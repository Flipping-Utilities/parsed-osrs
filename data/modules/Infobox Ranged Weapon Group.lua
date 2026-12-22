-- Module for [[Template:Infobox Ranged Weapon Group]]

local p = {}

local infobox = require('Module:Infobox')

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'images', func = 'has_content' },
		{ name = 'type', func = typearg },
		{ name = 'ammunition', func = 'has_content' },
		{ name = 'twohanded', func = 'has_content' },
		{ name = 'speed', func = attackspeedarg },
		{ name = 'speed_rapid', func = attackspeedarg },
		{ name = 'attackrange', func = rangearg },
		{ name = 'attackrange_long', func = rangearg },
	}

	ret:defineLinks({ hide = true })

	ret:create()
	ret:cleanParams()

	ret:defineName('Infobox Ranged Weapon Group')

	ret:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header', colspan = '20' }
	}
	ret:pad(20)
	ret:addRow{
		{ tag = 'argd', content = 'images', class='infobox-image', colspan = '20' }
	}
	ret:pad(20)
	ret:addRow{
		{ tag = 'th', content = '[[Attack_types|Type]]', colspan = '7' },
		{ tag = 'argd', content = 'type', colspan = '13' }
	}
	ret:addRow{
		{ tag = 'th', content = '[[Ammunition]]', colspan = '7' },
		{ tag = 'argd', content = 'ammunition', colspan = '13' }
	}
	ret:addRow{
		{ tag = 'th', content = 'Two handed', colspan = '7' },
		{ tag = 'argd', content = 'twohanded', colspan = '13' }
	}
	ret:pad(20)
	ret:addRow{
		{ tag = 'th', content = '[[Attack speed]]', class = 'infobox-subheader', colspan = '20' }
	}
	ret:pad(20)
	ret:addRow{
		{ tag = 'th', content = 'Base', colspan = '7' },
		{ tag = 'argd', content = 'speed', colspan = '13' }
	}
	ret:addRow{
		{ tag = 'th', content = '[[Combat_Options#Rapid|Rapid]]', colspan = '7' },
		{ tag = 'argd', content = 'speed_rapid', colspan = '13' }
	}
	ret:pad(20)
	if ret:paramDefined('attackrange', 'all') then
			ret:addRow{
			{ tag = 'th', content = '[[Attack range]]', class = 'infobox-subheader', colspan = '20' }
		}
		ret:pad(20)
		ret:addRow{
			{ tag = 'th', content = 'Base', colspan = '7' },
			{ tag = 'argd', content = 'attackrange', colspan = '13' }
		}
		ret:addRow{
			{ tag = 'th', content = '[[Combat_Options#Longrange|Longrange]]', colspan = '7' },
			{ tag = 'argd', content = 'attackrange_long', colspan = '13' }
		}
		ret:pad(20)
	end
	return ret:tostring()
end

function attackspeedarg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	local lowarg = string.lower(arg)
	local numarg = tonumber(arg)
	
	if lowarg == 'no' or lowarg == 'n/a' then
		return 'N/A'
	elseif lowarg == 'varies' or lowarg == 'random' then
		return '<span title="Weapons in this group have a variable attack speed." style="cursor:help; border-bottom:1px dotted;">Variable</span>'
	end
	
	if numarg ~= nil then
		return string.format('%s %s (%.1f seconds)', numarg, (numarg > 1) and 'ticks' or 'tick', numarg * 0.6)
	end	
end

function typearg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	local lowarg = string.lower(arg)
	
	if lowarg == 'light' then
		return '[[Attack_types#Light|Light]]'
	elseif lowarg == 'standard' then
		return '[[Attack_types#Standard|Standard]]'
	elseif lowarg == 'heavy' then
		return '[[Attack_types#Heavy|Heavy]]'
	else return arg
	end
end

function rangearg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	local numarg = tonumber(arg)
	
	if numarg ~= nil then
		return string.format('%s %s', numarg, (numarg > 1) and 'tiles' or 'tile')
	end	
	return arg
end

return p