local getArgs = require("Module:Arguments").getArgs
local coins = require('Module:Currency')._amount
local parseTemplateParams = require("Module:TemplateUtil").parseTemplateParams

local p = {}

local ritual_site_coefficient = {
    ["um"] = 1.0,
    ["ungael"] = 1.2
}

local expr = mw.ext.ParserFunctions.expr;
local function parseMultiplier(multi)
	do
		local result = tonumber(multi)
		if result ~= nil then
			return result
		end
	end

    -- indicated someone is trying to pass an equation as a mulitplier
    -- known use cases are fractions, but pass it to #expr to make sure
    -- it's handled correctly
	if multi ~= nil and mw.ustring.find(multi, "[/*+-]") then
		return tonumber(expr(multi))
	end

	return nil;
end

local function json_decode(str)
    if str == nil then
        return nil
    end

    return mw.text.jsonDecode(str)
end

function p.price(frame)
	local args = getArgs(frame)
	local item = args[1]
	local multi = parseMultiplier(args[2]) or 1

    local coefficient = 1.0
	do
        local arg3 = args[3] or ''
		local coeffi_arg = tonumber(arg3)
		if coeffi_arg ~= nil then
			coefficient = coeffi_arg
		end

        local ritual_site_coeffi = ritual_site_coefficient[arg3:lower()]
		if ritual_site_coeffi ~= nil then
			coefficient = ritual_site_coeffi
		end
	end

	return p._get(item, false, multi, coefficient)
end

function p._get(item, img, multi, coefficient)
	local calcval
	local ritual_component_durability = 1

	local bucketData = bucket('infobox_item')
		.select('calculated_value', 'ritual_component.json')
		.join('ritual_component', 'page_name', 'ritual_component.page_name')
		.where('item_name', item)
		.limit(1)
		.run()
	if bucketData[1] then
		calcval = bucketData[1]['calculated_value']
		local ritual_component_json = json_decode(bucketData[1]['ritual_component.json'])
		if ritual_component_json then
			ritual_component_durability = math.floor(ritual_component_json.durability * coefficient)
		end
	end

	if not calcval then
		error('No calculated value could be found for: '..item)
	end

	local price = tonumber(calcval)
	if not price then
		local x = calcval
			:gsub('{{[Cc]alcvalue%|([^}]+)}}', p._get)
			:gsub("{{[Cc]VP%|([^}]+)}}", function (template)
				return p.price(parseTemplateParams(template))
			end)
			:gsub("{{[Cc]VTotal%|([^}]+)}}", function (template)
				return require("Module:CVTotal").simple(parseTemplateParams(template))
			end)
		price = mw.getCurrentFrame():preprocess("{{#expr: " ..x.." }}")
		price = tonumber(price)

		if not price then
			mw.logObject(
				{ calcval = calcval, x = x, price = price },
				"[[Module:Ritual component cost]]._get:"
			);
			error('Error preprocessing calculated value: '..calcval)
		end
	end

	if type(multi) == "number" then
		price = multi * price
	end

	local unit_price = price / ritual_component_durability
	unit_price = math.floor(unit_price * 100 + 0.5) / 100

	if img then
		return coins(unit_price, 'coins')
	end

	return unit_price
end

return p