local tables = require('Module:Tables')

local p = {}

local accum_irl = { 0, 31, 31+29, 31+29+31, 31+29+31+30, 31+29+31+30+31, 31+29+31+30+31+30, 31+29+31+30+31+30+31, 31+29+31+30+31+30+31+31, 31+29+31+30+31+30+31+31+30, 31+29+31+30+31+30+31+31+30+31, 31+29+31+30+31+30+31+31+30+31+30, 31+29+31+30+31+30+31+31+30+31+30+31 }
local accum_gielinor = { 0, 39, 39+39, 39+39+32, 39+39+32+34, 39+39+32+34+38, 39+39+32+34+38+31, 39+39+32+34+38+31+38, 39+39+32+34+38+31+38+40, 39+39+32+34+38+31+38+40+39, 39+39+32+34+38+31+38+40+39+36 }

local months_irl = {
	['December'] = 12,
	['November'] = 11,
	['October'] = 10,
	['September'] = 9,
	['August'] = 8,
	['July'] = 7,
	['June'] = 6,
	['May'] = 5,
	['April'] = 4,
	['March'] = 3,
	['February'] = 2,
	['January'] = 1,
}

local months_gielinor = {
	['Rintra'] = 1,
	['Moevyng'] = 2,
	['Bennath'] = 3,
	['Raktuber'] = 4,
	['Pentember'] = 5,
	['Fentuary'] = 6,
	['Septober'] = 7,
	['Ire of Phyrrys'] = 8,
	['Novtumber'] = 9,
	['Wintumber'] = 10,
}

function p.invoke_main( frame, predef_args )
	local args = frame:getParent().args
	
	return p.main( args, predef_args )
end

function p.main( args, predef_args )
	local accum, months, new_accum, new_months = unpack(predef_args)
	local day = tonumber(args.day)
	local month = args.month
	local accumdays = accum[months[month]]
	local totaldays = day + accumdays
	local new_month, new_days
	for month, days in ipairs(new_accum) do
		if totaldays <= days then
			new_month = month-1
			new_days = new_accum[month-1]
			break
		end
	end
	for k,v in pairs(new_months) do
		if new_month == v then
			new_month = k
			break
		end
	end
	mw.log(totaldays, new_days)
	local new_day = totaldays - new_days
	
	return mw.html.create('div'):wikitext( tostring(day) .. " " .. month .. "<br />is equivalent to<br />" .. tostring(new_day) .. " " .. new_month)
end

function p.irl2gielinor( frame )
	local args = frame:getParent().args
	
	return p._irl2gielinor( args )
end

function p.gielinor2irl( frame )
	local args = frame:getParent().args
	
	return p._gielinor2irl( args )
end

function p._irl2gielinor( args )
	local predef_args = {
		accum_irl,
		months_irl,
		accum_gielinor,
		months_gielinor
	}
	return p.main( args, predef_args )
end

function p._gielinor2irl( args )
	local predef_args = {
		accum_gielinor,
		months_gielinor,
		accum_irl,
		months_irl
	}
	return p.main( args, predef_args )
end

return p