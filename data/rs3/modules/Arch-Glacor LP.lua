require("strict");
local getArgs = require("Module:Arguments").getArgs;
local userError = require("Module:User error");
require("Module:Mw.html extension");

local p = {}

function p.main(frame)
	local lang = mw.getContentLanguage()
	local args = getArgs(frame);
	local enrage = tonumber(args.enrage)

	if (
		enrage == nil
		or not (enrage >= 0 and enrage <= 4000)
		or math.floor(enrage) ~= math.ceil(enrage)
	) then
		return userError("Enrage must be an integer between 0 and 4000");
	end

	local arch_glacor_LP = 370000 + math.max(0, 3700*math.floor(enrage/5))
	local arms_LP = 32500
	local minions_LP = 13500
	local bolstered_LP = 27000

	if (enrage >= 2500) then
		local add_enrage = enrage-2500
		arms_LP = arms_LP + 325 * math.floor(add_enrage / 3.33)
		minions_LP = minions_LP + 135 * math.floor(add_enrage / 2.5)
		bolstered_LP = minions_LP*2
	end

	local t = mw.html.create('table'):newline();
	t	:addClass('wikitable')
		:tr()
			:th{ "Monster", attr = { scope = "col" } }:done()
			:th{ "LP",      attr = { scope = "col" } }:done()
		:done():newline()

		:tr()
			:th{ "Arch-Glacor", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(arch_glacor_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Icy Arms", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(arms_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Glacyte Minions", attr = { scope = "row" } }:done()
			:td{ lang:formatNum(minions_LP) }:done()
		:done():newline()

		:tr()
			:th{ "Bolstered Glacyte", attr = { scope = "row" } }:done()
			:IF(enrage >= 250)
				:td{ lang:formatNum(bolstered_LP) }:done()
			:ELSE()
				:na():done()
			:END()
		:done():newline();

	return t
end

return p