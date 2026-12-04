local p = {}

-- imports
local gePrice = require('Module:Exchange')._price
local yn = require('Module:Yesno')
local round = require('Module:Number')._round
local _coins = require('Module:Currency')._amount
local vdf = mw.ext.VariablesLua.vardefine
local lang = mw.getContentLanguage()
local title = mw.title.getCurrentTitle()
local onmain = require('Module:Mainonly').on_main
local pagesWithCats = require('Module:PageListTools').pageswithcatsdpl
local interp = require('Module:Skilling success chart').interp

function expr(x)
	local e_g, e = pcall(mw.ext.ParserFunctions.expr, x)
	if e_g then
		return e
	end
	return nil
end

function sigfig(x, p)
	local x_sign = x < 0 and '-1' or '1'
	local x = math.abs(x)
	if x == 0 then
		return 0
	end
	local n = math.floor(math.log10(x)) + 1 - p
	return tonumber(x_sign) * math.pow(10,n) * round(x/math.pow(10, n), 0)
end

function autoround(x, f)
	x = tonumber(x) or 0
	local _x
	if x < 0.1 and x > -0.1 then
		_x = sigfig(x,2)
	elseif x >= 100 or x <= -100 then
		_x = round(x, 0)
	else
		_x = round(x, 2)
	end
	if f then
		return lang:formatNum(_x)
	end
	return _x
end

function xpAt(L) -- total xp to level
	local s = 0
	for l = 1, L - 1 do s = s + math.floor(l + 300 * 2 ^ (l / 7)) end
	return math.floor(s / 4)
end

function timeToNext(level, xph) -- time to next lvl
	if level >= 99 then return 'Max level' end
	if not xph or xph <= 0 then return 'N/A' end
	local h = (xpAt(level + 1) - xpAt(level)) / xph
	return h < 1 and math.ceil(h * 60)..' minutes' or autoround(h, true)..' hours'
end

function deduct_tax(name, val)
	local tax_excluded = false
	for _, v in ipairs(pagesWithCats({'Items exempt from Grand Exchange tax'})) do
		if type(v) == "table" then
			v = v[1]
		end
		local item = string.match(v, '%|(.*)]]$')
		if item == name then
			tax_excluded = true
		end
	end
	if not tax_excluded then
		return val - math.min(math.floor(val * 0.02), 5000000)
	end
	return val
end

-- Config constants, change as needed
MAX_INPUTS = 75
MAX_OUTPUTS = 75
MAX_XP = 75

function p.testskilltable(args)
	return p._skilltable(mw.getCurrentFrame(), args)
end

function p.skilltable(frame)
	local args = frame:getParent().args
	return p._skilltable(frame, args)
end

-- Create a skill guide table.
-- Frame is the frame the module was invoked from.
-- Args are the template arguments used when creating the table.
function p._skilltable(frame, args)
	local _ = args['Define variables'] -- Needs to be the first read param to make sure {{#vardefine:}} variables are set before they are needed by other params
	local rates = getRates(args)
	local parsedOutput = handleOutputs(args, rates)
	local parsedInput = handleInputs(args, rates)
	local parsedXP = handleXP(args)
	local is_per_kill = yn(args.isperkill)
	local ret = mw.html.create('')
	
	mw.logObject(parsedInput)
	mw.logObject(parsedOutput)
	mw.logObject(parsedXP)
	
	local profit = parsedOutput.value - parsedInput.value
	local totalXP = 0
	for _, s in ipairs(parsedXP.items) do totalXP = totalXP + (s.xp or rates.xp[s.skill] or 0) end

	ret:wikitext('Level '..rates.level) -- placeholder to show level
	local tbl = ret:tag('table'):addClass('wikitable skilltable-table')
			:cssText('width:100%;text-align:center;')
			:tag('caption')
				:wikitext(args['Activity'])
			:done()
			:tag('tr')
				:tag('th')
					:wikitext('Skill')
				:done()
				:tag('th')
					:wikitext('Experience per hour')
				:done()
				:tag('th')
					:wikitext('Time to next level')
				:done()
			:done()
	
	local a = {}
	for k, v in pairs(args) do a[k] = v end
	tbl:attr('data-skilltable-args', mw.text.jsonEncode(a))
		:attr('data-skilltable-template', frame:getParent() and frame:getParent():getTitle() or '')
		
	for _, s in ipairs(parsedXP.items) do
		tbl:tag('tr')
			:tag('td')
				:wikitext('[[File:'..s.skill..' icon.png|link='..s.skill..']] '..s.skill..(s.req and ' ('..s.req..'+)' or ''))
			:done()
			:tag('td')
				:wikitext(autoround(s.xp or rates.xp[s.skill] or 0, true))
			:done()
			:tag('td')
				:wikitext(timeToNext(s.level, s.xp or rates.xp[s.skill]))
			:done()
	end

	tbl:tag('tr')
			:tag('th')
				:wikitext('Profit')
			:done()
			:tag('td')
				:attr('colspan', '2')
				:wikitext(_coins(autoround(profit), 'coins')..', after [[Grand Exchange#Convenience fee and item sink|tax]]')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('GP/XP')
			:done()
			:tag('td')
				:attr('colspan', '2')
				:wikitext(totalXP > 0 and autoround(profit / totalXP, true) or 'N/A')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Required items')
			:done()
			:tag('td')
				:attr('colspan', '2')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Item'] or 'None') -- Can leave blank if no reqs.
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Optional items')
			:done()
			:tag('td')
				:attr('colspan', '2')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Optional'] or 'None')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Quest')
			:done()
			:tag('td')
				:attr('colspan', '2')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Quest'] or 'None') -- Can leave blank if no reqs
			:done()
		:done()

	local inputTD = tbl:tag('tr')
		:tag('th')
			:wikitext('Inputs (', _coins(autoround(parsedInput.value), 'coins'), ')')
		:done()
		:tag('td')
			:attr('colspan', '2')
	local outputTD = tbl:tag('tr')
		:tag('th')
			:wikitext('Outputs (', _coins(autoround(parsedOutput.value), 'coins'), ', after [[Grand Exchange#Convenience fee and item sink|tax]])')
		:done()
		:tag('td')
			:attr('colspan', '2')
	for i,v in ipairs(parsedInput.spans) do
		inputTD:node(v:css('display', 'block'))
	end
	for i,v in ipairs(parsedOutput.spans) do
		outputTD:node(v:css('display', 'block'))
	end
	
	local kph_text = args['kph name'] or 'Kills per hour'
	if is_per_kill then
		tbl:addClass('skilltable-isperkill')
			:attr('data-default-kph', tonumber(args.kph))
			:attr('data-default-kph-name', kph_text)
	end
	
	if not(yn(args.noexports)) then
		if is_per_kill then
			vdf('kph', string.format('<span class="skilltable-variable skilltable-kph">%s</span>', tonumber(args.kph)))
			vdf('default_kph', string.format("%d", args.kph))
			vdf('inputPH', string.format('<span class="skilltable-variable skilltable-input-ph" data-skilltable-cost-ph="%s">%s</span>', parsedInput.valueph, _coins(autoround(parsedInput.valueph), 'nocoins')))
			vdf('inputPK', string.format('<span class="skilltable-variable skilltable-input-pk" data-skilltable-cost-pk="%s">%s</span>', parsedInput.valuepk, _coins(autoround(parsedInput.valuepk), 'nocoins')))
			vdf('input', string.format('<span class="skilltable-variable skilltable-input" data-skilltable-cost-ph="%s", data-skilltable-cost-pk="%s">%s</span>', parsedInput.valueph, parsedInput.valuepk, _coins(autoround(parsedInput.value), 'nocoins')))
			vdf('outputPH', string.format('<span class="skilltable-variable skilltable-output-ph" data-skilltable-cost-ph="%s">%s</span>', parsedOutput.valueph, _coins(autoround(parsedOutput.valueph), 'nocoins')))
			vdf('outputPK', string.format('<span class="skilltable-variable skilltable-output-pk" data-skilltable-cost-pk="%s">%s</span>', parsedOutput.valuepk, _coins(autoround(parsedOutput.valuepk), 'nocoins')))
			vdf('output', string.format('<span class="skilltable-variable skilltable-varieswithkph skilltable-output" data-skilltable-cost-ph="%s", data-skilltable-cost-pk="%s">%s</span>', parsedOutput.valueph, parsedOutput.valuepk, _coins(autoround(parsedOutput.value), 'nocoins')))
			vdf('profitPH', string.format('<span class="skilltable-variable skilltable-profit-ph" data-skilltable-cost-ph="%s">%s</span>', parsedOutput.valueph-parsedInput.valueph, _coins(autoround(parsedOutput.valueph-parsedInput.valueph), 'nocoins')))
			vdf('profitPK', string.format('<span class="skilltable-variable skilltable-profit-pk" data-skilltable-cost-pk="%s">%s</span>', parsedOutput.valuepk-parsedInput.valuepk, _coins(autoround(parsedOutput.valuepk-parsedInput.valuepk), 'nocoins')))
			vdf('profit', string.format('<span class="skilltable-variable skilltable-varieswithkph skilltable-profit" data-skilltable-cost-ph="%s", data-skilltable-cost-pk="%s">%s</span>', parsedOutput.valueph-parsedInput.valueph, parsedOutput.valuepk-parsedInput.valuepk, _coins(autoround(parsedOutput.value-parsedInput.value), 'nocoins')))
		else
			vdf('input', string.format('<span class="skilltable-input">%s</span>', parsedInput.value, _coins(autoround(parsedInput.value), 'nocoins')))
			vdf('output', string.format('<span class="skilltable-input">%s</span>', parsedOutput.value, _coins(autoround(parsedOutput.value), 'nocoins')))
			vdf('profit', string.format('<span class="skilltable-input">%s</span>', parsedOutput.value-parsedInput.value, _coins(autoround(parsedOutput.value-parsedInput.value), 'nocoins')))
			vdf('input_raw', parsedInput.value)
			vdf('output_raw', parsedOutput.value)
			vdf('profit_raw', parsedOutput.value-parsedInput.value)
		end
	end
	
	frame:callParserFunction('DISPLAYTITLE', title.subpageText)
	frame:callParserFunction('DEFAULTSORT', title.subpageText)
	
	--[==[
	local cats = '[[Category:Money making guides]]'
	
	if args['Members'] == nil then
		cats = cats .. '[[Category:Money making guides without a membership status]]'
	elseif not(yn(args['Members'])) then
		cats = cats .. '[[Category:MMG/F2P]]'
	end
	
	local final_profit = parsedOutput.value - parsedInput.value
	
	local set_bucket = true
 	if final_profit <= 100000 and yn(args['Members']) then
		cats = cats .. '[[Category:Obsolete money making guides]]'
	elseif ((final_profit <= 20000) and (parsedInput.value>0) ) then
		cats = cats .. '[[Category:Obsolete money making guides]]'
	elseif final_profit <= 15000 then
		cats = cats .. '[[Category:Obsolete money making guides]]'
	elseif yn(args.Exclude) then
		cats = cats .. '[[Category:Obsolete money making guides]]'
	else
		cats = cats .. '[[Category:Worthwhile money making guides]]'
	end
	

	if args["Category"] then
		local mmgcat = ({
			["Combat/Low"] = "[[Category:MMG/Combat]]",
			["Combat/Mid"] = "[[Category:MMG/Combat]]",
			["Combat/High"] = "[[Category:MMG/Combat]]",
			["Combat"] = "[[Category:MMG/Combat]]",
			["Skilling"] = "[[Category:MMG/Skilling]]",
			["Processing"] = "[[Category:MMG/Processing]]",
			["Recurring"] = "[[Category:MMG/Recurring]]",
			["Collecting"] = "[[Category:MMG/Collecting]]",
			["Ironman"] = "[[Category:MMG/Ironman]]"
		})[args["Category"]]
		if mmgcat == nil then
			cats = cats .. '[[Category:Money making guides with an invalid category]]'
		else
			cats = cats .. mmgcat
		end
	else
		cats = cats .. '[[Category:Money making guides without a category]]'
	end

	
	if not onmain() then
		set_bucket = false
		cats = ''
	end
	

if set_bucket then
		local bucket_data = {
			members = yn(args.Members or 'yes', true),
			skill = args.Skill,
			quest = args.Quest,
			activity = args.Activity,
			category = args.Category,
			skillcategory = args.SkillCategory,
			intensity = args.Intensity,
			isperkill = is_per_kill,
			version = args.Version,
			inputs = parsedInput.list,
			outputs = parsedOutput.list
		}
		if is_per_kill then
			bucket_data.prices = {
				input_perhour=parsedInput.valueph,
				input_perkill=parsedInput.valuepk,
				output_perhour=parsedOutput.valueph,
				output_perkill=parsedOutput.valuepk,
				default_kph=tonumber(args.kph) or 1,
				kph_text=kph_text,
				default_value=parsedOutput.value - parsedInput.value,
			}
		else
			bucket_data.prices = {
				input=parsedInput.value,
				output=parsedOutput.value,
				value=parsedOutput.value - parsedInput.value
			}
		end
		bucket_data = mw.text.jsonEncode(bucket_data)
		
		bucket("money_making_guide").put({
			value = parsedOutput.value - parsedInput.value,
			recurring = false,
			json = bucket_data
		})
		for _, output in ipairs(parsedOutput.list) do
			local qty_per_hour = output.qty

			if is_per_kill and not output.isph then
				qty_per_hour = output.qty * (tonumber(args.kph) or 1)
			end

			bucket("mmg_output").put({
				item = output.name,
				qty_per_hour = qty_per_hour
			})
		end
	end
]==]

	return ret, cats
end


-- Calculate the profit and do nothing else.
function p.profit(frame)
	local frame = frame or mw.getCurrentFrame()
	local args = frame:getParent().args -- Template args, NOT #invoke args
	local _ = args['Define variables'] -- Needs to be the first read param to make sure {{#vardefine:}} variables are set before they are needed by other params
	
	return handleOutputs(args).value - handleInputs(args).value
end
-- using success rates/lvls to get outputs/xp per hour
function getRates(args)
	local level = tonumber(args.Level) or 99
	local actions = tonumber(args.Actions) or 0
	local cascade = yn(args.Cascade or 'yes')
	local qty, xp, total, remaining = {}, {}, 0, 1
	for i = 1, MAX_OUTPUTS do
		local pri = 'Output'..i
		if not args[pri] or args[pri] == '' then break end
		local chance = 0
		if level >= (tonumber(args[pri..'level']) or 1) then
			local low = tonumber(args[pri..'low'])
			local p = low and interp(low, tonumber(args[pri..'high']) or 0, level) or 1
			chance = cascade and remaining * p or p
			if cascade then remaining = remaining * (1 - p) end
		end
				qty[i] = tonumber(args[pri..'num']) or chance * actions
	total = total + qty[i]
		for j = 1, MAX_XP do
			local skill = args[pri..'skill'..j]
			if not skill then break end
			local x = tonumber((expr((args[pri..'xp'..j] or '0'):gsub('level', level)))) or 0
			xp[skill] = (xp[skill] or 0) + x * qty[i]
		end
	end
	return { qty = qty, xp = xp, outputs = total, actions = actions, level = level }
end

-- Implements handleInputs and handleOutputs
-- See those functions for further details
function handleIteratedArgs(args, prefix, max_iters, rates)
	local frame = mw.getCurrentFrame()
	local items = {}
	local total_item_value = 0
	local textlines = {}
	local is_per_kill = yn(args.isperkill)
	local defaultKPH = tonumber(args.kph) or 1
	local value_per_kill = 0
	local value_per_hour = 0
	
	for i=1,max_iters,1 do
		if not args[prefix..i] or args[prefix..i] == '' then break end
		local pri = prefix..i
		local span = mw.html.create('span')
		span:addClass('skilltable-itemline skilltable-'..prefix:lower())
		
		local name = args[pri]
		local qty_param = args[pri..'num']
		local actual_qty = nil
		local value_param = args[pri..'value']
		local actual_value = nil
		local is_per_hour = not is_per_kill
		if is_per_kill and yn(args[pri..'isph']) then
			is_per_hour = true
		end
		
		-- Keep track of sanity check states - we want to handle them gracefully later.
		local invalid_qty_present = false
		local invalid_value_present = false
		local failed_ge_lookup = false
		local pricetype = ''
		
		if qty_param then
			actual_qty = tonumber(qty_param) or expr(qty_param)
			invalid_qty_present = not actual_qty
			actual_qty = actual_qty or 1
			-- If the given quantity doesn't look like a number, we'll default to 1
			--   but we should probably alert the user
			--   since they might want to fix that
		else
			-- Default value of 1
			actual_qty = 1
		end
		
		if rates then
			local per = {action = rates.actions, output = rates.outputs, hour = 1}
			actual_qty = prefix == 'Output' and rates.qty[i] or actual_qty * (per[args[pri..'isper']] or 1)
		end
	
		if value_param then
			-- Again, if it was specified, it should be a number
			-- If it isn't, we pretend it wasn't specified
			--   but we alert the user because it's probably not what they want
			actual_value = tonumber(value_param) or expr(value_param)
			invalid_value_present = not actual_value
			pricetype = 'value'
		end
		
		-- If we got the value earlier, skip this part
		if not actual_value then
			-- Here we try to find an exchange price
			-- If we get here, and we can't get an exchange price
			-- we default to 0.
			-- This is almost certainly not what the user wants,
			-- so we warn them about it.
			local success, price = pcall(gePrice, name)
			actual_value = success and tonumber(price) -- This is awful but still pleasant somehow
			failed_ge_lookup = not actual_value
			actual_value = actual_value or 0
			
			-- GE takes 2% (rounding down) tax on items sold for > 49gp
			-- except for a few random ones (chisel, spade, etc)
			if prefix == 'Output' and actual_value > 49 then
				actual_value = deduct_tax(name, actual_value)
			end
			pricetype = 'gemw'
		end
	
		local this_item_value, this_item_qty, attrName
		local attrVal = actual_qty * actual_value
		if is_per_kill and not is_per_hour then
			span:addClass('skilltable-varieswithkph')
			this_item_qty = actual_qty * defaultKPH
			this_item_value = attrVal * defaultKPH
			value_per_kill = value_per_kill + attrVal
			attrName = 'data-skilltable-cost-pk'
		else
			this_item_qty = actual_qty
			this_item_value = attrVal
			value_per_hour = value_per_hour + attrVal
			attrName = 'data-skilltable-cost-ph'
		end
		total_item_value = total_item_value + this_item_value
		
		span:tag('span'):addClass('skilltable-quantity'):attr('data-skilltable-qty', actual_qty):wikitext(autoround(this_item_qty, true))
		if invalid_qty_present then
			span:node(warning('Could not interpret \''..qty_param..'\' as a number, defaulting to 1'))
		end
		span:wikitext(string.format(' × [[File:%s.png|link=%s]] [[%s]] (', name, name, name))
		span:tag('span'):addClass('skilltable-cost'):attr(attrName, attrVal):wikitext(_coins(autoround(this_item_value), 'nocoins'))
		span:wikitext(')')
		if invalid_value_present then
			span:node(warning('Could not interpret \''..value_param..'\' as a number, ignoring.'))
		end
		if failed_ge_lookup then
			span:node(warning('Could not find exchange price for item \''..name..'\', please double-check the spelling'))
			-- span:wikitext('[[Category:Money making guides with a failed GE lookup]]')
		end
		if args[pri..'note'] then
			span:tag('span'):addClass('skilltable-note'):wikitext(' ',args[pri..'note'])
		end
		
		table.insert(textlines, span)
			
			table.insert(items, {name = name, qty = actual_qty, value = actual_value, isph = is_per_hour, pricetype=pricetype})
		end
	
	return {value = total_item_value, valuepk = value_per_kill, valueph = value_per_hour, spans = textlines, list = items}
end

-- args are the args supplied to the template, (or a subset of them contining all input arguments)
-- Returns a table. The table has three keys: 'value', 'text', and 'as_table'
---- 'value' contains the total value of the inputs specified by args
---- 'text' contains a formatted string based on the inputs specified by args. This can be directly plugged into the HTML table.
---- 'list' contains all the inputs as a Lua list. Each input is represented by a table with the following keys
------ 'name' being the name of the item
------ 'value' being the value of the item in question
------ 'qty' being the quantity specified for the item
function handleInputs(args, rates)
	return handleIteratedArgs(args, 'Input', MAX_INPUTS, rates)
end

-- args are the args supplied to the template, (or a subset of them contining all output arguments)
-- Returns a table. The table has two keys: 'value', and 'text'
---- 'value' contains the total value of the outputs specified by args
---- 'text' contains a formatted string based on the outputs specified by args. This can be directly plugged into the HTML table.
---- 'list' contains all the outputs as a Lua list. Each output is represented by a table with the following keys
------ 'name' being the name of the item
------ 'value' being the value of the item in question
------ 'qty' being the quantity specified for the item
function handleOutputs(args, rates)
	return handleIteratedArgs(args, 'Output', MAX_OUTPUTS, rates)
end

-- picks xp/hr figure by selecting highest breakpoint where all lvls are met
function getBreakpoints(args, skills)
	local best, bestsum = {}, -1
	for n = 1, MAX_XP do
		local met, sum, xp, any = true, 0, {}, false
		for _, s in ipairs(skills) do
			local k = s.skill:lower()
			local lv = tonumber(args[k..'_level'..n])
			xp[s.skill] = tonumber(args[k..'_xp'..n])
			if lv then sum, met = sum + lv, met and s.level >= lv end
			any = any or lv ~= nil or xp[s.skill] ~= nil
		end
		if not any then break end
		if met and sum > bestsum then best, bestsum = xp, sum end
	end
	return best
end

function handleXP(args)
	local items = {}
	for i = 1, MAX_XP do
		local skill = args['Skill'..i]
		if not skill then break end
		table.insert(items, { skill = skill, req = args['Skill'..i..'requirement'], xp = tonumber(args['Skill'..i..'xp']),
			level = tonumber(args['Skill'..i..'level']) or tonumber(args.Level) or 99 })
	end
	local bp = getBreakpoints(args, items)
	for _, s in ipairs(items) do s.xp = s.xp or bp[s.skill] end
	return { items = items }
end

-- Creates a neat little warning message
function warning(msg)
	return mw.html.create('span')
				:addClass('skilltable-warning')
				:css({
					['border-bottom'] = '1px red dotted',
					color = 'red',
					cursor = 'help'
				})
				:attr('title', msg)
				:wikitext('*')
end
-- everything from here on is just for recurring mmgs. i think can reuse for recurring skilling tho
function p.recurringTable(frame)
	return p._recurringTable(frame, frame:getParent().args)	
end

function p._recurringTable(frame, args)
	local _ = args['Define variables'] -- Needs to be the first read param to make sure {{#vardefine:}} variables are set before they are needed by other params
	local parsedInput = handleInputs(args)
	local parsedOutput = handleOutputs(args)
	local timeAsString = nil
	local num_good, numMinutes = pcall(mw.ext.ParserFunctions.expr, args['Activity Time'])
	numMinutes = tonumber(numMinutes)
	if not num_good or not numMinutes then
		numMinutes = 1
	end
	if numMinutes < 1 then
		local seconds = numMinutes * 60
		timeAsString = seconds..' '..lang:plural(seconds, 'second', 'seconds')
	else
		timeAsString = numMinutes..' '..lang:plural(numMinutes, 'minute', 'minutes')
	end
	local tbl = mw.html.create('table')
	local inputTR = mw.html.create('tr')
	local inputTD = inputTR:tag('td')
	local outputTD = inputTR:tag('td')
	for i,v in ipairs(parsedInput.spans) do
		inputTD:node(v)
	end
	for i,v in ipairs(parsedOutput.spans) do
		outputTD:node(v)
	end

	
	-- This is one statement, defining a single variable. It goes on for 120 lines. I don't know how I feel about this tbh.
	 -- I mean how the heck would you even document this, for a start?
	tbl:addClass('wikitable') -- I guess it's pretty self-documenting if you know HTML
		:cssText('width:100%;text-align:center;') -- But like...
		:tag('tr')
			:tag('caption')
				:wikitext(args['Activity'])
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Profit per instance')
			:done()
			:tag('td')
				:attr('rowspan', '8')
				:wikitext(args['Image'])
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext(_coins(round(parsedOutput.value - parsedInput.value, 0), 'coins'), ' per instance, after [[Grand Exchange#Convenience fee and item sink|tax]]')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Activity time')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext(timeAsString)
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Minimum recurrence time')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext(args['Recurrence Time'])
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Effective profit')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext(_coins(tostring(parsedOutput.value - parsedInput.value)..' * 60 / ('..args['Activity Time']..') round 0', 'coins') .. ' per hour, after [[Grand Exchange#Convenience fee and item sink|tax]]') -- A bit messy but it should do the job. Assuming Activity Time is a well-behaved number, of course.
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Skill requirements')
			:done()
			:tag('th')
				:wikitext('Quest requirements')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Skill'] or 'None')
			:done()
			:tag('td')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Quest'] or 'None')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Item requirements')
			:done()
			:tag('th')
				:wikitext('Other requirements')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Item'] or 'None')
			:done()
			:tag('td')
				:addClass('plainlist')
				:newline()
				:wikitext(args['Other'] or 'None')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Experience gained')
			:done()
			:tag('th')
				:wikitext('Location')
			:done()
		:done()
		:tag('tr')
			:tag('td')
				:wikitext(args['Other Benefits'] or 'None')
			:done()
			:tag('td')
				:wikitext(args['Location'] or 'Anywhere') -- Sensible enough as a default
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Inputs')
				:wikitext(' (', _coins(round(parsedInput.value, 0), 'coins'), ')')
			:done()
			:tag('th')
				:wikitext('Outputs')
				:wikitext(' (', _coins(round(parsedOutput.value, 0), 'coins'), ', after [[Grand Exchange#Convenience fee and item sink|tax]])')
			:done()
		:done()
		:node(inputTR)
	:done()
	
	frame:callParserFunction('DISPLAYTITLE', title.subpageText)
	frame:callParserFunction('DEFAULTSORT', title.subpageText)
	
	local cats = '[[Category:Money making guides]][[Category:MMG/Recurring]]'
	
	local final_profit = parsedOutput.value - parsedInput.value
	
	local set_bucket = true
	if final_profit <= 0 then
		cats = cats .. '[[Category:Obsolete money making guides]]'
	elseif yn(args.Exclude) then
		cats = cats .. '[[Category:Obsolete money making guides]]'
	else
		cats = cats .. '[[Category:Worthwhile money making guides]]'
	end
	
	if not onmain() then
		set_bucket = false
		cats = ''
	end
	
	if set_bucket then
		local bucket_data = {
			members = yn(args.Members or 'yes', true),
			skill = args.Skill,
			quest = args.Quest,
			other = args.Other,
			activity = args.Activity,
			category = args.Category,
			version = args.Version,
			time = numMinutes,
			recurrence = args['Recurrence Time'],
			prices = {
				input=parsedInput.value,
				output=parsedOutput.value,
				value=parsedOutput.value - parsedInput.value
			},
			inputs = parsedInput.list,
			outputs = parsedOutput.list
		}
		bucket_data = mw.text.jsonEncode(bucket_data)
		
		bucket("money_making_guide").put({
			value = parsedOutput.value - parsedInput.value,
			recurring = true,
			json = bucket_data
		})
	end
	
	return tbl, cats
end

return p