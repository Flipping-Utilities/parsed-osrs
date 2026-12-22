-- <nowiki>
local p = {}

function p._showdate(str, makelink)
	-- try to match one of three formats (possibly links with [[ ]]):
	--    dd month year / dd month / year
	-- matching is reasonably strict:
	--    no extra spaces allowed
	--    redundant [] are allowed
	--    will work for days starting with 0 (but link will be broken)
	local _, spaces = str:gsub(" ", " ")

	if spaces == 2 then
		local _,_,ddmonth,year = str:find("^%[*(%d%d? %a%a%a+)%]* %[*(%d%d%d%d)%]*$")
		if ddmonth then
			ddmonth = ddmonth:lower():gsub("%l", string.upper, 1)
			return makelink and "[["..ddmonth.."]] [["..year.."]]" or ddmonth.." "..year
		end
	elseif spaces == 1 then
		local _,_,ddmonth = str:find("^%[*(%d%d? %a%a%a+)%]*$")
		if ddmonth then
			ddmonth = ddmonth:lower():gsub("%l", string.upper, 1)
			return makelink and "[["..ddmonth.."]]" or ddmonth
		end
	else  -- spaces == 0 (or > 2 and match will fail)
		local _,_,year = str:find("^%[*(%d%d%d%d)%]*$")
		if year then
			return makelink and "[["..year.."]]" or year
		end
	end
	error("Wrong date format")
end

function p.showdate(frame)
	local args = frame:getParent().args
	return p._showdate(args[1], (args[2] == nil))
end

return p
-- </nowiki>