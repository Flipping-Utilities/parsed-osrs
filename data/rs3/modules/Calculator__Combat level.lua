--
-- Implements {{Template:Calculator/Combat level}}
--

local getArgs = require("Module:Arguments").getArgs;
local ceil = math.ceil;
local floor = math.floor;

local skill_caps = {
	attack       = { min =  1, max = 120 },
	strength     = { min =  1, max = 120 },
	defence      = { min =  1, max =  99 },
	ranged       = { min =  1, max = 120 },
	magic        = { min =  1, max = 120 },
	constitution = { min = 10, max =  99 },
	prayer       = { min =  1, max =  99 },
	summoning    = { min =  1, max =  99 },
	necromancy   = { min =  1, max = 120 }
}

local p = {}

local function clamp(n, low, high)
	return math.min(math.max(n, low), high);
end

function p.calc(frame)
	local args = getArgs(frame, {
		wrappers = {
			"Template:Calculator/Combat level",
		},
	});

	return p._calc({
		attack = tonumber(args.attack or skill_caps.attack.min),
		strength = tonumber(args.strength or skill_caps.strength.min),
		defence = tonumber(args.defence or skill_caps.defence.min),
		ranged = tonumber(args.ranged or skill_caps.ranged.min),
		magic = tonumber(args.magic or skill_caps.magic.min),
		constitution = tonumber(args.constitution or skill_caps.constitution.min),
		prayer = tonumber(args.prayer or skill_caps.prayer.min),
		summoning = tonumber(args.summoning or skill_caps.summoning.min),
		necromancy = tonumber(args.necromancy or skill_caps.necromancy.min),
	});
end

local function unpackCalcArgs(args, ...)
	if (select("#", ...) == 0 and type(args) == "table") then
		return args,
			args.attack, args.strength, args.defence,
			args.ranged, args.magic, args.constitution,
			args.prayer, args.summoning, args.necromancy;
	else
		return nil, args, ...;
	end
end

-- Calculates "unrestricted" combat level, which assumes that
-- skill levels can take on ANY integer value (not just 1-120 or so).
function p._combat_level_unr(...)
	local _,
		attack, strength, defence,
		ranged, magic, constitution,
		prayer, summoning, necromancy
		= unpackCalcArgs(...);

	local melee_part = attack + strength;
	local magic_part = 2 * magic;
	local ranged_part = 2 * ranged;
	local necromancy_part = 2 * necromancy;

	local combat_term = (13 / 10) * math.max(melee_part, magic_part, ranged_part, necromancy_part);
	local secondaries_term = defence + constitution + floor(prayer / 2) + floor(summoning / 2);

	local numerator = combat_term + secondaries_term;
	local denominator = 4;

	return floor(numerator / denominator);
end

p.max_combat_level = p._combat_level_unr(
	skill_caps.attack.max,
	skill_caps.strength.max,
	skill_caps.defence.max,
	skill_caps.ranged.max,
	skill_caps.magic.max,
	skill_caps.constitution.max,
	skill_caps.prayer.max,
	skill_caps.summoning.max,
	skill_caps.necromancy.max
);

-- Calculates "restricted" combat level, limited by each skill's minimum and maximum level.
function p._combat_level(...)
	local _,
		attack, strength, defence,
		ranged, magic, constitution,
		prayer, summoning, necromancy
		= unpackCalcArgs(...);

	-- Clamp all skills to their allowed range
	attack = clamp(attack, skill_caps.attack.min, skill_caps.attack.max);
	strength = clamp(strength, skill_caps.strength.min, skill_caps.strength.max);
	defence = clamp(defence, skill_caps.defence.min, skill_caps.defence.max);
	ranged = clamp(ranged, skill_caps.ranged.min, skill_caps.ranged.max);
	magic = clamp(magic, skill_caps.magic.min, skill_caps.magic.max);
	constitution = clamp(constitution, skill_caps.constitution.min, skill_caps.constitution.max);
	prayer = clamp(prayer, skill_caps.prayer.min, skill_caps.prayer.max);
	summoning = clamp(summoning, skill_caps.summoning.min, skill_caps.summoning.max);
	necromancy = clamp(necromancy, skill_caps.necromancy.min, skill_caps.necromancy.max);

	return p._combat_level_unr(
		attack, strength, defence,
		ranged, magic, constitution,
		prayer, summoning, necromancy
	)
end

function p._calc(...)
	local _,
		attack, strength, defence,
		ranged, magic, constitution,
		prayer, summoning, necromancy
		= unpackCalcArgs(...);

	-- The partial terms that determine which styles contribute to the combat level.
	-- An "array"-style table is used to iterate in the order written in source code.
	-- `name`: Text displayed to the user (so make it look nice).
	-- `value`: The individual arguments to max(...) in the formula's numerator.
	-- `to_dominate`: How much to add to `value` to make it the dominant style (calc'd later).
	local styles = {
		{ name = "melee",      value = attack + strength },
		{ name = "ranged",     value = 2 * ranged        },
		{ name = "magic",      value = 2 * magic         },
		{ name = "necromancy", value = 2 * necromancy    }
	};

	-- We call the styles that mathematically contribute to a player's
	-- combat level their "dominant styles", and determine them here.
	-- Note: the player might only have 1 dominant style (but never 0).
	local dominant_style_value = -math.huge;
	local dominant_styles = {};

	for _, tbl in ipairs(styles) do
		if tbl.value > dominant_style_value then -- New max, clear old ones
			dominant_style_value = tbl.value;
			dominant_styles = {tbl.name};
		elseif tbl.value == dominant_style_value then -- Equal to current max, add it
			table.insert(dominant_styles, tbl.name);
		end
	end

	-- For each non-dominant style, calculate how many levels the player
	-- would need to gain in that style for it to become dominant.
	for _, tbl in ipairs(styles) do
		tbl.to_dominate = dominant_style_value - tbl.value;

		-- Melee is special (because it's Attack + Strength), so ignore it.
		-- All other skills count 2x towards the dominant style term,
		-- and so must be halved here to account for that.
		if tbl.name ~= "melee" then
			tbl.to_dominate = floor(tbl.to_dominate / 2);
		end
	end

	-- Format the dominant style(s) as a phrase to be displayed to the user.
	-- Don't bother handling any cases where the dominant style is different
	-- when the player is F2P, that's too much work.
	local dominant_style_text;

	if #dominant_styles == 1 then
		-- e.g., "magic-based"
		dominant_style_text = dominant_styles[1] .. "-based";
	elseif #dominant_styles == #styles then
		dominant_style_text = "balanced";
	else
		-- e.g., "melee/ranged/necromancy hybrid"
		dominant_style_text = table.concat(dominant_styles, "/") .. " hybrid";
	end

	-- Start calculating the current combat level and the number of levels
	-- the player can gain in each combat skill to reach the next combat level.
	-- Any one of them might be more than what the player can possibly gain
	-- in that skill (it would take them past the cap), we'll handle that later.
	local numerator = ((13 / 10) * dominant_style_value)
		+ defence
		+ constitution
		+ floor(prayer / 2)
		+ floor(summoning / 2);
	local denominator = 4;

	-- Calculate the combat level in members (P2P) worlds.
	-- We already did most of the calculation above,
	-- so don't call the function just to repeat all the work.
	local p2p_combat_level = floor(numerator / denominator);

	-- Calculate the combat level in free (F2P) worlds.
	-- Weird things experimentally found about F2P combat level calculation:
	-- 1. Summoning is treated as a constant level 2 in F2P (even though it caps at 5 normally).
	-- 2. Necromancy still caps at 20 for combat level purposes, as expected.
	local f2p_combat_level = p._combat_level(
		attack, strength, defence,
		ranged, magic, constitution,
		prayer, 2, math.min(necromancy, 20)
	);

	-- Start formatting the final wikitext output
	local result_text = {
		"Your combat level is '''"
		.. p2p_combat_level
		.. "''', "
		.. dominant_style_text
		.. ". "
	};

	-- Easter egg:
	-- There is a "pay-to-lose" situation where, with certain stats,
	-- a free player can join a members world and LOSE a combat level because
	-- of how Summoning contributes to members' combat levels. Actual combat
	-- effectiveness is likely unchanged, since this is just a visual quirk.
	if p2p_combat_level ~= f2p_combat_level then
		table.insert(
			result_text,
			"In [[free-to-play]] worlds, it is '''"
			.. f2p_combat_level .. "'''. "
		)
	end

	-- If the player is already at max combat level, we're done
	if p2p_combat_level >= p.max_combat_level then
		table.insert(result_text, "\n\nYou have achieved the highest combat level possible. Congratulations!");
		return table.concat(result_text);
	end

	-- Otherwise, write tips on how the player can +1 their combat level
	table.insert(
		result_text,
		"\n\nFor combat level " .. (p2p_combat_level + 1)
		.. ", you need"
	);

	-- Amount to add to the numerator to reach the next multiple of the
	-- denominator (and therefore increase the final formula result by 1).
	-- Note: There can be floating-point imprecision with this. Seems okay?
	local k = denominator - (numerator % denominator);
	
	-- 2x (or Attack + Strength for melee) the number of levels in the dominant 
	-- style to increase the final quotient (the combat level) by 1.
	-- We account for the extra levels to make a style dominant later on.
	local dom_style_slack = k / (13 / 10);
	
	-- 1x the Defence + Constitution levels
	local def_con_slack = ceil(k);

	-- Simulate gaining levels in the skill until combat level increments.
	-- This is just the simplest technique to understand and implement here.
	local pray_summ_levels = function(lvl, max_lvl)
		local partial_numerator = numerator - floor(lvl / 2)
		
		-- Stop at 3*D for a greater margin of error compared to e.g., 2*D+1.
		local start = lvl + 1;
		local stop = math.min((3 * denominator) + start, max_lvl); -- 
		
		for new_lvl = start, stop do
			-- The combat level assuming this skill is `new_lvl`
			local cblvl = floor((partial_numerator + floor(new_lvl / 2)) / denominator);
			
			if cblvl > p2p_combat_level then -- A level was gained
				return new_lvl - lvl;
			end
		end
		
		-- Not possible to increase combat level by levelling this skill
		return math.huge;
	end

	-- `singular`: Text shown to the user if `levels` is 1.
	-- `plural`: Text shown to the user if `levels` is not 1.
	-- `levels`: The min number of levels the player must gain in that category.
	-- `gainable`: The number of levels the player could possibly gain in that
	--             category. If less than `levels`, combat level mathematically
	--             CAN'T be increased by training that category.
	local tip_data = {
		{
			singular = "[[Attack]] or [[Strength]] level",
			plural = "total [[Attack]] plus [[Strength]] levels",
			levels = ceil(dom_style_slack) + styles[1].to_dominate,
			gainable = skill_caps.attack.max - attack + skill_caps.strength.max - strength
		},
		{
			singular = "[[Ranged]] level",
			plural = "[[Ranged]] levels",
			levels = ceil(dom_style_slack / 2) + styles[2].to_dominate, -- Ranged counts 2x, so divide by 2 then add
			gainable = skill_caps.ranged.max - ranged
		},
		{
			singular = "[[Magic]] level",
			plural = "[[Magic]] levels",
			levels = ceil(dom_style_slack / 2) + styles[3].to_dominate, -- Magic counts 2x
			gainable = skill_caps.magic.max - magic
		},
		{
			singular = "[[Necromancy]] level",
			plural = "[[Necromancy]] levels",
			levels = ceil(dom_style_slack / 2) + styles[4].to_dominate, -- Necromancy counts 2x
			gainable = skill_caps.necromancy.max - necromancy
		},
		{
			singular = "[[Defence]] or [[Constitution]] level",
			plural = "total [[Defence]] plus [[Constitution]] levels",
			levels = def_con_slack,
			gainable = skill_caps.defence.max - defence + skill_caps.constitution.max - constitution
		},
		{
			singular = "[[Prayer]] level",
			plural = "[[Prayer]] levels",
			levels = pray_summ_levels(prayer, skill_caps.prayer.max),
			gainable = skill_caps.prayer.max - prayer
		},
		{
			singular = "[[Summoning]] level",
			plural = "[[Summoning]] levels",
			levels = pray_summ_levels(summoning, skill_caps.summoning.max),
			gainable = skill_caps.summoning.max - summoning
		},
	};

	-- Sort by levels needed (ascending), so skills with fewer levels needed are first
	table.sort(tip_data, function(a, b)
		return a.levels < b.levels;
	end);

	local tip_lines = {};

	-- Format each possible tip line
	for _, tbl in ipairs(tip_data) do
		if tbl.levels <= tbl.gainable then -- Player CAN gain enough levels
			local tip;

			-- Pluralize the tip if necessary
			if tbl.levels == 1 then
				tip = tbl.singular;
			else
				tip = tbl.plural;
			end

			table.insert(tip_lines, "* " .. tbl.levels .. " " .. tip);
		end
	end
	
	if #tip_lines == 0 then
		table.insert(
			result_text, 
			" to train multiple different skills. "
			.. "Raising your combat level by levelling up one skill is not possible for those stats"
		);
	elseif #tip_lines == 1 then
		table.insert(result_text, ":\n");
	else
		table.insert(result_text, " one of:\n");
	end

	table.insert(result_text, table.concat(tip_lines, "; or\n") .. ".");

	return table.concat(result_text);
end

return p