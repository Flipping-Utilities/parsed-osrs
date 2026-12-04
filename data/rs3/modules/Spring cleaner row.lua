local p = {}

local exchange = require("Module:Exchange")
local skillpic = require("Module:Skill clickpic")._main
local coins = require("Module:Coins")._amount
local round = require("Module:Round").round
require("Module:Mw.html extension")

local get_price = exchange._price
local get_value = exchange._value

-- number of decimal places to display in XP amounts
local NUM_XP_DECIMALS = 3

local function mat_price(matx)
	local has_exg, mat_p = pcall(get_price, matx)
	return has_exg and mat_p or 0
end

local function mattext(mat, qty)
	local text = "[[" .. mat .. "]]"
	if qty > 1 then
		text = qty .. "&nbsp;" .. text
	end
	return text
end

function p.main(frame)
	local args = frame:getParent().args
	local item = args.item or error("Missing item name")
	local itemqty = tonumber(args.itemn) or 1
	local has_exchange, value = pcall(get_value, item)
	local price = has_exchange and get_price(item, itemqty)

	local total_value = 0
	if value then
		total_value = value * itemqty
	elseif args.value then
		total_value = args.value * itemqty
	else
		error("Missing item value")
	end

	local materials = {}

	local i = 1
	while args["mat" .. i] do
		table.insert(materials, {
			name = args["mat" .. i],
			qty = tonumber(args["mat" .. i .. "n"]) or 1,
			price = mat_price(args["mat" .. i])
		})
		i = i + 1
	end

	local core
	if args.core then
		core = {
			name = args.core,
			qty = tonumber(args.coren) or 1,
			price = mat_price(args.core)
		}
	end

	local spring_p = get_price("Spring")
	local nat_p = get_price("Nature rune", itemqty)
	local high_alch = math.floor(total_value * .6)
	local other_mats = #materials > 0
	local total_cost = 0

	local core_item
	if core then
		total_cost = total_cost + core.price * core.qty
		core_item = mattext(core.name, core.qty)

		if other_mats then
			core_item = core_item .. "<br>"
		end
	end

	local mat_list = {}
	if other_mats then
		for i, v in ipairs(materials) do
			total_cost = total_cost + v.price * v.qty
			table.insert(mat_list, mattext(v.name, v.qty))
		end
	end

	local part_cost = 0
	if core and other_mats then
		part_cost = core.price * core.qty
	end

	local itemlink = mattext(item, itemqty)

	local ret = mw.html.create("tr")

	ret:td("[[File:" .. item .. ".png|link=" .. item .. "]]")
		:td(itemlink)

	if core then
		ret:td(core_item)
	end

	if other_mats then
		ret:td(table.concat(mat_list, "<br>"))
	end

	-- Full success/No core success
	ret:td(coins(total_cost - spring_p))
		:td(coins(total_cost - price - spring_p))
		:td(coins(total_cost - spring_p - high_alch + nat_p))

	if core and other_mats then
		-- Partial success
		ret:td(coins(part_cost - spring_p))
			:td(coins(part_cost - price - spring_p))
			:td(coins(part_cost - spring_p - high_alch + nat_p))
	end

	return ret:allDone()
end

local salvage_info = {
	metals = {
		bronze = { 13, 1 },
		iron = { 43, 1 },
		steel = { 160, 20 },
		mithril = { 400, 30 },
		adamant = { 1333, 40 },
		rune = { 5333, 50 },
		orikalkum = { 16666, 60 },
		necronium = { 66666, 70 }
	},
	size = {
		tiny = 1,
		small = 2,
		medium = 3,
		large = 4,
		huge = 5
	},
	necronium_size = {
		tiny = 1,
		small = 1.75,
		medium = 2.5,
		large = 3.25,
		huge = 4
	},
}

function p.salvage(frame)
	local args = frame:getParent().args
	local item = args.item
	local item_name_split = mw.text.split(string.lower(item), " ")
	local size_type = item_name_split[1]
	local metal_type = item_name_split[3]
	local metal_values = salvage_info.metals[metal_type]

	local alch
	if metal_type == "necronium" then
		alch = salvage_info.necronium_size[size_type] * metal_values[1]
	else
		alch = salvage_info.size[size_type] * metal_values[1]
	end
	local mats = salvage_info.size[size_type] * 3
	local price = get_price(item)
	local junk_base = metal_values[2] * 1.1                            -- no jr
	local junk_reduction_9 = 100 - math.floor(8 * (100 - junk_base)) / 10 -- jr9

	local spring_p = get_price("Spring")

	local common_mat_chance = 0.97
	local rare_mat_chance = 0.03

	local tr = mw.html.create("tr")
	tr:td(string.format("[[File:%s.png|link=%s]]", item, item))
	tr:td(string.format("[[%s]]", item))
	tr:td(coins(price / (junk_base * common_mat_chance * mats)))
	tr:td(coins(price / (junk_base * rare_mat_chance * mats)))
	tr:td(coins(price / (junk_reduction_9 * common_mat_chance * mats)))
	tr:td(coins(price / (junk_reduction_9 * rare_mat_chance * mats)))
	tr:td(coins(alch - spring_p))
	tr:td(coins(alch - spring_p - price))

	return tr
end

return p