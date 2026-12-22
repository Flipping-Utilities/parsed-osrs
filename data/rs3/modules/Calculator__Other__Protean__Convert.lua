local formcalc = require("Module:Form calculator")._main
local plink = require("Module:Plink")._plink
local p = {}

local ITEMS = {
	-- item name suffix, plural form
	{"bar", "Bars"},
	{"cog", "Cogs"},
	{"essence", "Essence"},
	{"hide", "Hides"},
	{"logs", "Logs"},
	{"memory", "Memories"},
	{"plank", "Planks"},
	{"protein", "Proteins"},
	{"trap", "Traps"},
	{"shake", "Shakes"},
}
local PACKS = {
	-- size, num. items
	{"tiny", 10},
	{"small", 75},
	{"medium", 150},
	{"large", 300},
	{"huge", 1000},
}

function p.gen_calc(frame)
	local args = {
		page = mw.title.getCurrentTitle().prefixedText,
		module = "Calculator/Other/Protean/Convert",
		modulefunc = "do_calc",
		form = "protConvert",
		result = "protConvertResult",
		outputtype = "verticaltable",
	}
	local i = 1
	local lang = mw.getContentLanguage()

	-- Target item selection
	local opts = {}
	local params = {}
	for _, item in ipairs(ITEMS) do
		table.insert(opts, lang:ucfirst(item[1]))
		table.insert(params, item[1])
	end
	args["param"..i] = "target"
	args["label"..i] = "Target protean item"
	args["type"..i] = "select"
	args["range"..i] = "(Select)," .. table.concat(opts, ",")
	i = i + 1
	
	-- Components
	args["param"..i] = "comps"
	args["label"..i] = "Existing components"
	args["type"..i] = "group"
	args["range"..i] = table.concat(params, ",")
	i = i + 1
	
	for _, item in ipairs(ITEMS) do
		args["param"..i] = item[1]
		args["label"..i] = plink("Protean " .. item[1], {txt = item[2]})
		args["type"..i] = "number"
		args["help"..i] = "Enter the number of protean " .. string.lower(item[2]) .. " you currently have"
		i = i + 1
	end
	
	-- Packs
	params = {}
	for _, pack in ipairs(PACKS) do
		table.insert(params, pack[1])
	end
	args["param"..i] = "packs"
	args["label"..i] = "Packs"
	args["type"..i] = "group"
	args["range"..i] = table.concat(params, ",")
	i = i + 1
	
	for _, pack in ipairs(PACKS) do
		local name = lang:ucfirst(pack[1])
		args["param"..i] = pack[1]
		args["label"..i] = plink(name .. " protean pack", {txt = name})
		args["type"..i] = "number"
		args["help"..i] = "Enter the number of " .. pack[1] .. " protean packs you currently have"
		i = i + 1
	end
	
	return formcalc(args)
end

function p.do_calc(frame)
	local args = frame.args
	local target = (args.target and string.lower(args.target)) or error("Error: No target item specified")
	local sum = 0

	local target_found = false
	local remainders = {}
	local has_remainders = false
	for _, item in ipairs(ITEMS) do
		local name = item[1]
		local qty = tonumber(args[name]) or 0
		if name == target then
			-- no conversion necessary; add full quantity to sum
			sum = sum + qty
			target_found = true
		else
			-- item can be converted in batches of 3 into 2 of the desired type
			local num_used = math.floor(qty * 1/3)
			if qty % 3 > 0 then
				-- can't convert partial batch; remaining will be left unconverted
				has_remainders = true
				remainders[name] = qty % 3
			end
			sum = sum + num_used * 2
		end
	end
	
	if not target_found then
		-- someone broke the calc and the target item didn't match anything in ITEMS above
		return error("Error: Invalid target item specified")
	end
	
	for _, pack in ipairs(PACKS) do
		-- consume all packs, converting all of their items into target type
		local name, num = pack[1], pack[2]
		local qty = tonumber(args[name]) or 0
		sum = sum + qty * num
	end
	
	local ret = string.format(
		"The above items will yield a total of '''%s''' of the targeted protean item.",
		frame:callParserFunction("formatnum", sum)
	)
	if has_remainders then
		local list = {}
		for name, num in pairs(remainders) do
			table.insert(list, string.format("* %d × %s", num, plink("Protean " .. name)))	
		end
		ret = ret .. "\n\nThe following components will be left over after conversion:\n" .. table.concat(list, "\n")
	end

	return ret
end

return p