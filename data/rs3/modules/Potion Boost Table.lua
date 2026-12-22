--------------------------------------------------------------------------------
-- Lua module implementing {{Combat Potion Boost Table}}.
--
-- @module potionBoostTable
-- @alias  p
-- @author [[User:ExE Boss]]
-- @require [[Module:Arguments]]
-- @require [[Module:Yesno]]
-- @require [[Module:Paramtest]]
--------------------------------------------------------------------------------
require("strict");

local getArgs = require("Module:Arguments").getArgs;
local yn = require("Module:Yesno");
local dt = require("Module:Paramtest").default_to;

local p = {};

--------------------------------------------------------------------------------
-- Computes level boosts using the formula `level * percent / 100 + constant`
--------------------------------------------------------------------------------
function p.fromLevel(frame)
	local args = getArgs(frame);

	local constant = tonumber(args.constant);
	local percent  = tonumber(args.percent) / 100;
	local is120    = yn(args["is120"]) or false;
	local is110    = yn(args["is110"]) or false;
	local label    = dt(args.label, "Boost");

	local t = mw.html.create("table")
		:addClass("wikitable mw-collapsible mw-collapsed")
		:addClass(args.class)
		:newline():wikitext("\t")
		:tag("tr")
			:newline():wikitext("\t\t")
			:tag("th")
				:attr("scope", "col")
				:wikitext("Skill level")
			:done()
			:newline():wikitext("\t\t")
			:tag("th")
				:attr("scope", "col")
				:wikitext(label)
			:done()
			:newline():wikitext("\t")
		:done()
		:newline();

	local lastBoost = 0;
	local lastLevel, lastLevelCell;
	local maxLevel = (
		is120 and 120 or
		is110 and 110 or
		99
	);
	for level = 1, maxLevel do
		local boost = math.floor(level * percent + constant);
		if (boost > lastBoost) then
			if (lastLevelCell ~= nil and lastLevel < level - 1) then
				lastLevelCell:wikitext("–", level - 1);
			end

			lastBoost = boost;
			lastLevel = level;
			local tr = t:wikitext("\t")
				:tag("tr")
			lastLevelCell = tr
					:tag("td")
						:wikitext(level); tr
					:tag("td")
						:wikitext(boost)
					:done()
				:done()
				:newline();
		end
	end

	if (lastLevelCell ~= nil and lastLevel < maxLevel) then
		lastLevelCell:wikitext("–", maxLevel);
	end

	return t;
end

return p;