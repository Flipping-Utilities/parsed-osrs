local p = {}

local commas = require('Module:Addcommas')
local skillPic = require('Module:Skill clickpic')._main
local hc = require('Module:Paramtest').has_content
local yesNo = require('Module:Yesno')
local gePrice = require('Module:ExchangeLite').price
local lang = mw.getContentLanguage()

local function itemLink(item)
    local prodLink = item.page
    local prodVariant = item.variant

    local namestr = ""
	if prodVariant then
		namestr = string.format('%s#%s', prodLink, prodVariant)
	else
		namestr = string.format('%s', prodLink)
	end

    return namestr
end

local function itemDisplay(item)
    local prodLink = item.page
    local prodVariant = item.variant
    local prodName = item.name

    local namestr = ""
	if prodVariant and prodName then
		namestr = string.format('[[%s#%s|%s]]', prodLink, prodVariant, prodName)
	elseif prodVariant then
		namestr = string.format('[[%s#%s|%s]]', prodLink, prodVariant, prodLink)
	elseif prodName then
		namestr = string.format('[[%s|%s]]', prodLink, prodName)
	else
		namestr = string.format('[[%s]]', prodLink)
	end

    return namestr
end

local function itemImg(item)
    local mat_img_src = item.image
    if mat_img_src ~= nil and mat_img_src ~= "no" then
        return '[[File:' .. mat_img_src .. '|link=' .. itemLink(item) .. '|30x30px|frameless]]'
    else
        return ''
    end
end

function buildRow(recipe, process, hideGE, showProfit)
	local ret = mw.html.create('tr')

	-- Outputs
    local output = recipe.outputs[1]
	ret:tag('td'):addClass('inventory-image'):wikitext(itemImg(output))

	local namestr = itemDisplay(output)
    if namestr ~= '' then
        namestr = string.format('%s × %s', commas._add(output.quantity), namestr)
    end

	if string.find(recipe.method or '', '%S') then
		namestr = namestr .. string.format('<br/><small>(%s)</small>', recipe.method)
	end

	local improved = tonumber(recipe.improved) or 0
	if improved > 0 then
		namestr = namestr .. string.format('<br/><small>(Improved +%s recipe)</small>', recipe.improved)
	end

	ret:tag('td'):attr('data-sort-value', output.name):wikitext(namestr)

	-- Members
	if yesNo(recipe.members) then
		ret:tag('td'):wikitext("[[File:P2P icon.png|x19px|link=Members|Members]]")
	elseif not yesNo(recipe.members) then
		ret:tag('td'):wikitext("[[File:F2P icon.png|x19px|link=Free-to-play|Free-to-play]]")
	end

	--process
	local processList = mw.html.create('ul'):addClass('products-materials')
	local processes = mw.text.split(recipe.process, ",")
	for i, facil in ipairs(processes) do
		facil = mw.text.split(facil, '|')[1]
		processList:tag('li'):attr('data-sort-value', i == 1 and facil or ''):wikitext(facil) -- For highlighting _all_ processes --- :addClass('production-selected')
	end
	ret:tag('td'):addClass('plainlist'):node(processList)

	-- Skills (level)
	-- Skills (xp)
	local skillList = mw.html.create('ul'):addClass('skills-list')
	local xpList = mw.html.create('ul'):addClass('skills-list')

	if #recipe.skills == 0 then
		skillList:tag('li'):wikitext('None')
		xpList:tag('li'):wikitext('None')
		ret:tag('td'):addClass('table-na plainlist'):css('text-align', 'center'):node(skillList)
		ret:tag('td'):addClass('table-na plainlist'):css('text-align', 'center'):node(xpList)
	else
		for i, skill in ipairs(recipe.skills) do
			skillList:tag('li')
				:attr('data-sort-value', i == 1 and skill.level or '')
            if skill.level == '?' or skill.level == 'Varies' then
                skillList:wikitext(skill.level .. ' ' .. skillpic(lang:ucfirst(skill.name)))
            else
                skillList:wikitext(skillPic(lang:ucfirst(skill.name), skill.level))
            end
            local experience = tonumber(string.gsub(skill.experience, ',', ''), 10)
			xpList:tag('li')
				:attr('data-sort-value', i == 1 and skill.experience or '')
				:wikitext(experience ~= nil and skillPic(lang:ucfirst(skill.name), experience) or skill.experience)
		end
		ret:tag('td'):addClass('plainlist'):node(skillList)
		ret:tag('td'):addClass('plainlist'):node(xpList)
	end

	-- Inputs
	local mats_table = mw.html.create('table')
	mats_table:addClass('products-materials')
		:attr({
			cellspacing = 0
		})
		:css({
			margin = 0
		})
	local materialSortValue = 0
	local cost_raw = 0
	for _, mat_info in ipairs(recipe.materials or recipe.mats) do
		local mat_tr = mats_table:tag('tr')
		local qty = string.gsub(mat_info.quantity, '%-', '–')
		local matnm = mat_info.name
        local matimg = itemImg(mat_info)

		mat_tr:tag('td')
			:css({
				['text-align'] = 'right',
				['white-space'] = 'pre'
			})
			:wikitext(string.format("%s × ", commas._add(qty)))
			:tag('td')
			:css({
				['text-align'] = 'center'
			})
			:wikitext(matimg)
			:tag('td')
			:css({
				['text-align'] = 'left',
				['white-space'] = 'pre',
				['width'] = '100%'
			})
            :wikitext('&nbsp;')
			:wikitext(itemDisplay(mat_info))

		if showProfit then
			local matnm_lc = matnm:lower()
			local price = (matnm_lc == "coins" and 1) or gePrice(matnm) or 0
			cost_raw = cost_raw + price * (qty or 1)
		end
	end

	ret:tag('td'):addClass('plainlist'):attr('data-sort-value', materialSortValue):node(mats_table)

	local price_raw, price_total
	if not hideGE or showProfit then
		price_raw = gePrice((output or {}).name or recipe.product)
		if price_raw then
			price_total = price_raw * ((output or {}).quantity or 1)
		end
	end

	-- Grand Exchange price
	if not hideGE then
		local price_cell = mw.html.create('td')

		if price_raw then
			price_cell:wikitext(commas._add(math.floor(price_total * 100 + 0.5) / 100))
				:attr('data-sort-value', price_total)
		else
			price_cell:wikitext('N/A')
				:addClass('table-na')
				:attr({ ['title'] = 'This item has no available Grand Exchange price.', ['data-sort-value'] = 0 })
				:css('text-align', 'center')
		end

		ret:node(price_cell)
	end

	-- Profit
	if showProfit then
		if price_raw then
			local profit1 = price_total - cost_raw
			local profclass = 'text-green'
			if profit1 < 0 then
				profclass = 'text-red'
			end
			ret
				:tag('td')
				:wikitext(commas._add(math.floor(profit1 * 100 + 0.5) / 100))
				:addClass(profclass)
				:attr('data-sort-value', profit1)
		else
			ret
				:tag('td')
				:wikitext('N/A')
				:addClass('table-na')
				:attr({ ['title'] = 'This item has no available GE price.', ['data-sort-value'] = 0 })
				:css('text-align', 'center')
		end
	end

	return ret
end

function createHeader(class, hideGE, showProfit)
	local table = mw.html.create('table'):addClass('wikitable sortable sticky-header products-list align-center-1 align-center-3 align-right-5 align-right-6')
	if hc(class) then
		table:addClass(class)
	end

	local header = table:tag('tr')
	header
		:tag('th'):attr('colspan', '2'):wikitext('Product'):done()
		:tag('th'):wikitext('Members'):done()
		:tag('th'):wikitext('Process'):done()
		:tag('th'):attr('data-sort-type', 'number'):wikitext('Skills'):done()
		:tag('th'):attr('data-sort-type', 'number'):wikitext('XP'):done()
		:tag('th'):wikitext('Materials'):done()

	local columns = 7
	if (not hideGE) then
		header:tag('th')
			:wikitext('GE price')
			:done()
		columns = columns + 1
		table:addClass("align-right-" .. columns)
	end

	if showProfit then
		header:tag('th')
			:wikitext('Profit')
			:done()
		columns = columns + 1
		table:addClass("align-right-" .. columns)
	end

	return table
end

-- If both variables contain the same element as part of a list (or single string)
function bothContain(argOne, argTwo)
	if (argOne == nil) or (argOne == '') or (argTwo == nil) or (argTwo == '') then
		return false
	elseif ((type(argOne) == 'string') and (string.find(argOne, ',') == nil)) and ((type(argTwo) == 'string') and (string.find(argTwo, ',') == nil)) then
		return mw.text.trim(argOne) == mw.text.trim(argTwo)
	else
		if (type(argOne) == 'string') then
			argOne = mw.text.split(argOne, "%s*,%s*")
		end
		if (type(argTwo) == 'string') then
			argTwo = mw.text.split(argTwo, "%s*,%s*")
		end
		for i, v in ipairs(argOne) do
			for j, w in ipairs(argTwo) do
				if (mw.text.trim(w) == mw.text.trim(v)) then
					return true
				end
			end
		end
		return false
	end
end

function p.loadData(processes, limit, offset)
	local processesCond = {}
	for _, proc in pairs(processes) do
		table.insert(processesCond, { 'uses_process', proc })
	end
	local b = bucket('recipe')
		.select('page_name', 'production_json')
		.where(bucket.Or(processesCond))
		.limit(tonumber(limit))
		.offset(tonumber(offset))
		.orderBy('page_name', 'asc')

	local t1 = os.clock()
	local bucketData = b.run()
	local t2 = os.clock()

	mw.log(string.format('Uses tool list Bucket: entries %d, time elapsed: %.3f ms.', #bucketData, (t2 - t1) * 1000))

	local data = {}
	for _, v in ipairs(bucketData) do
		table.insert(data, mw.text.jsonDecode(v.production_json))
	end

	-- Sort table values by order of process input
	if #processes == 1 or #data == 1 then
		return data
	end

	local ret = {}
	-- This tracks the current position of where inserts should occur
	local processCountOffset = {}
	for _ = 1, #processes, 1 do
		table.insert(processCountOffset, 0)
	end

	for _, recipe in ipairs(data) do
		local pos = 0
		for j, facil in ipairs(processes) do
			pos = pos + processCountOffset[j]
			if bothContain(recipe.process, facil) then
				table.insert(ret, pos + 1, recipe)
				processCountOffset[j] = processCountOffset[j] + 1
				break
			end
		end
	end

	return ret
end

function p._main(args)
	local process = args ~= nil and args[1] or mw.title.getCurrentTitle().text

	local processes = {}
	if (string.find(process, ',') == nil) then
		table.insert(processes, mw.text.trim(process))
	else
		for _, facil in ipairs(mw.text.split(process, ",")) do
			table.insert(processes, mw.text.trim(facil))
		end
	end

	local data = p.loadData(processes, args.limit, args.offset)

	if data == nil then
		return 'Failed to find products using that process - ensure it is spelled correctly. (ERR: no results from Bucket)[[Category:Empty drop lists]]'
	end

	local hideGE = yesNo(args.hideGE or args.hidege) or false
	local showProfit = yesNo(args.profit) or false
	local ret = createHeader(args.class, hideGE, showProfit)
	for _, recipe in ipairs(data) do
		ret:node(buildRow(recipe, processes, hideGE, showProfit))
	end

	return tostring(ret)
end

--[[ DEBUG
= p._main({'Anvil'})
= p._main({'Crafting table 1, Crafting table 2'})
--]]

function p.main(frame)
	--mw.logObject(frame)
	local args = frame:getParent().args
	return p._main(args)
end

return p