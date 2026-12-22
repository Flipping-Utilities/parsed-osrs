require("strict");
local getArgs = require("Module:Arguments").getArgs;
require("Module:Mw.html extension");

local p = {}

function p.main(frame)
	local lang = mw.getContentLanguage()
	local args = getArgs(frame);
	local enrage = tonumber(args.enrage)
	local teamsize = tonumber(args.teamsize)

	if (
		enrage == nil
		or not (enrage >= 0 and enrage <= 60000)
		or math.floor(enrage) ~= math.ceil(enrage)
	) then
		return error("Enrage must be an integer between 0 and 60000");
	end

	if (
		teamsize == nil
		or not (teamsize >= 1 and teamsize <= 5)
		or math.floor(teamsize) ~= math.ceil(teamsize)
	) then
		return error("Team size must be an integer between 1 and 5");
	end

	local phase_one_LP = math.floor(teamsize*math.min(300000+750*enrage, 1600000))
	local phase_two_LP = phase_one_LP * 0.84
	local phase_three_LP = phase_one_LP * 0.68
	local phase_four_LP = phase_one_LP * 0.52
	local phase_five_LP = phase_one_LP * 0.36
	local phase_six_LP = phase_one_LP * 0.2
	local phase_seven_LP = (enrage < 100) and "N/A" or math.floor(1000*teamsize*(100+(math.min(enrage,1000)-100)/6))
	local grey_LP = math.floor(teamsize*(75000+math.min(enrage,750)*100))
	local witch_LP = math.floor(33000+enrage*13.2)
	local demon_LP = math.min(math.floor(15000+37.5*enrage),70000)

	local t = mw.html.create('table'):newline();
	t	:addClass('wikitable')
		:tr()
			:th{ "Name", attr = { scope = "col" } }:done()
			:th{ "Life points",      attr = { scope = "col" } }:done()
		:done():newline()

		:tr()
			:th{ "Phase 1", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(phase_one_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Phase 2", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(phase_two_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Phase 3", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(phase_three_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Phase 4", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(phase_four_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Phase 5", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(phase_five_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Phase 6", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(phase_six_LP) }:done()
		:done():newline()

		:tr()
		    :th{ "Phase 7", attr = { scope = "row" } }:done()
		    :td{ type(phase_seven_LP) == "number" and lang:formatNum(phase_seven_LP) or phase_seven_LP }:done()
		:done():newline()

		:tr()
			:th{ "Grey/Red", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(grey_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Chaos witch", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(witch_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Chaos demon", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(demon_LP) }:done()
		:done():newline();

	return t
end

return p