require("strict")
local p = {}
local plink = require("Module:Plink")._plink
local geprice = require('Module:ExchangeLite').price
local gevol = require("Module:Exchange")._volume
local commas = require('Module:Addcommas')._add
local skillpic = require('Module:Skill_clickpic')._main
local hc = require('Module:Paramtest').has_content
local yesno = require('Module:Yesno')
local purge = require('Module:Purge')._purge
local lang = mw.getContentLanguage()
local arr = require('Module:Array')

local function cleanName(name)
	local cleaned = string.gsub(name, "%p", "")

	if #cleaned then
		return cleaned
	end

	return name
end

local function stripWhitespace(name)
	local stripped = string.gsub(name, "^%s*", "")
	local stripped = string.gsub(stripped, "%s*$", "")

	if #stripped then
		return stripped
	end

	return name
end

local function askBucket(name)
	local records = bucket("recipe")
		.select("page_name", "production_json", "Category:Removed content", "Category:Pages using information from game APIs or cache")
		.where('production_output', name)
		.orderBy('page_name', 'asc')
		.run()
	
	if records == nil then
		return nil
	end

	local return_records = {}
	for _,r in ipairs(records) do
		r.production_json = mw.text.jsonDecode(r.production_json)
		table.insert(return_records, r)
	end

	return return_records
end

function p.main(frame)
	return p._main(frame:getParent())
end

local function findInRecipe(tbl, target)
	if tbl == nil then
		return nil
	end

	for _, item in ipairs(tbl) do
		if item.page == target then
			return item
		end
	end

	return nil
end

local function roundToInt(num)
	if num >= 0 then
		return math.floor(num + 0.5)
	end
	
	return math.ceil(num - 0.5)
end

local function geVolume(item, noCommas)
	local vol = nil

	if hc(item) then
		vol = gevol(item)
		if vol and not noCommas then
			vol = commas(vol)
		end
	end

	return vol
end

function p._main(frame)
	local args = frame.args
	
	local bucket_records = {}
	for _,item in ipairs(args) do
		local bucket_records_item = askBucket(stripWhitespace(item))
		for _,_item in ipairs(bucket_records_item) do
			table.insert(bucket_records,_item)
		end
	end

	return p.printTable(args, bucket_records)
	
end

local function editbtn(prodLink)
	return '[' .. tostring(mw.uri.fullUrl(prodLink, 'action=edit')) .. ' ' .. ('(edit)') .. ']'
end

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

local function printRow(t, recipe, hideGE, hideGEVolume, showprofit, historic, cacheOnly)
	local prow = t:tag('tr')

	local output = recipe.outputs[1]
	local namestr = itemDisplay(output)

	if namestr ~= '' then
		namestr = string.format('%s × %s', commas(output.quantity or 1), namestr)
	end

	if string.find(recipe.method or '', '%S') then
		namestr = namestr .. string.format('<br><small>(%s)</small>', recipe.method)
	end

	local improved = tonumber(recipe.improved) or 0
	if improved > 0 then
		namestr = namestr .. string.format('<br><small>(Improved +%s recipe)</small>', recipe.improved)
	end

	if historic then
		namestr = namestr .. '<span title="Previously used" style="cursor:help;"><small><b> †</b></small></span>'
		prow.addClass('products-hist')
	end
	if cacheOnly then
		namestr = namestr .. '<span title="From the game APIs or cache" style="cursor:help;"><small><b> ‡</b></small></span>'
	end

	local mats_table = mw.html.create('table')
	mats_table:addClass('products-materials')
		:attr{
			cellspacing = 0,
		}
		:css{
			margin = 0,
		}

	local mats_sort = 0
	local cost_raw = 0
	local found_material = false
	for _, mat_info in ipairs(recipe.materials) do
		local mat_tr = mats_table:tag('tr')

		local qty = string.gsub(mat_info.quantity, '%-', '–')

		local matpage = mat_info.page
		local matnm = mat_info.name
		local matnm_lc = matnm:lower()

		local product = string.format('%s × ', commas(qty))
		local matimg = itemImg(mat_info)

		mat_tr:tag('td')
			:css{
				['text-align'] = 'right',
				['white-space'] = 'pre',
			}
			:wikitext(product)
			:tag('td')
			:css{
				['text-align'] = 'center',
			}
			:wikitext(matimg)
			:tag('td')
			:css{
				['text-align'] = 'left',
				['white-space'] = 'pre',
				['width'] = '100%',
			}
			:wikitext('&nbsp;')
			:wikitext(itemDisplay(mat_info))
		local price = (matnm_lc == "coins" and 1) or geprice(matnm) or 0
		cost_raw = cost_raw + price * (qty or 1)
	end

	local price_raw, price_total
	if not hideGE or showprofit then
		price_raw = geprice(output.page or output.name)
		if price_raw then
			price_total = roundToInt(price_raw * (output.quantity or 1))
		end
	end

	local price_cell
	if not hideGE then
		price_cell = mw.html.create('td')

		if price_raw then
			price_cell:wikitext(commas(price_total))
				:attr('data-sort-value', price_total)
		else
			price_cell:wikitext('N/A')
				:addClass('table-na')
				:attr{ ['title'] = 'This item has no available Grand Exchange price.', ['data-sort-value'] = "0" }
		end
	end

	local volume_cell
	if not hideGEVolume then
		volume_cell = mw.html.create('td')
		local volume
	
		if price_raw then
			volume = geVolume(output.page or output.name)

			if volume then
				volume_cell:wikitext(volume)
			end
		end

		if not volume then
			volume_cell:wikitext('N/A')
				:addClass('table-na')
				:attr{ ['title'] = 'This item has no available Grand Exchange volume.', ['data-sort-value'] = "-1" }
		end
	end

	local memberstr
	local members = yesno(recipe.members, nil)
	if members == true then
		memberstr = "[[File:P2P icon.png|30px|link=Members|alt=Members]]"
	elseif members == false then
		memberstr = "[[File:F2P icon.png|30px|link=Free-to-play|alt=Free-to-play]]"
	else
		memberstr = '<small>Unknown</small><br>' .. editbtn(output.name)
	end

	local skills_cell = mw.html.create('td')
	skills_cell:addClass('plainlist')

	local skills_ul = skills_cell:tag('ul')
	skills_ul:addClass('skills-list')

	local experience_cell = mw.html.create('td')
	experience_cell:addClass('plainlist')

	local experience_ul = experience_cell:tag('ul')
	experience_ul:addClass('skills-list')

	if #recipe.skills == 0 then
		local skill_li = skills_ul:tag('li')
		skill_li:wikitext(string.format('None'))
		skills_cell:addClass('table-na'):css('text-align', 'center')

		local experience_li = experience_ul:tag('li')
		experience_li:wikitext(string.format('None'))
		experience_cell:addClass('table-na'):css('text-align', 'center')
	else
		for index, v in ipairs(recipe.skills) do
			local skill_li = skills_ul:tag('li')
			skill_li
				:attr('data-sort-value', index == 1 and v.level or '')
			if v.level == '?' or v.level == 'Varies' then
				skill_li:wikitext(v.level .. ' ' .. skillpic(lang:ucfirst(v.name)))
			else
				skill_li:wikitext(skillpic(lang:ucfirst(v.name), v.level))
			end
			local experience_li = experience_ul:tag('li')
			local experience = tonumber(string.gsub(v.experience, ',', ''), 10)
			experience_li
				:attr('data-sort-value', index == 1 and v.experience or '')
				:wikitext(experience ~= nil and skillpic(lang:ucfirst(v.name), experience) or v.experience)
		end
	end

	prow
	-- Item (image)
		:tag('td')
		:addClass('inventory-image')
		:wikitext(itemImg(output))
		:done()
		:tag('td')
		:attr('data-sort-value', cleanName(output.name))
		:wikitext(namestr)
		:done()
	-- Members
		:tag('td')
		:wikitext(memberstr)
		:done()

	prow
	-- Skills
		:node(skills_cell)
	-- Experience
		:node(experience_cell)
	-- Materials
		:tag('td')
		:attr('data-sort-value', mats_sort)
		:node(mats_table)
		:done()

	-- Grand Exchange price
	if not hideGE then
		prow:node(price_cell)
	end

	-- Grand Exchange volume
	if not hideGEVolume then
		prow:node(volume_cell)
	end

	-- Profit
	if showprofit then
		if price_raw then
			local profit1 = roundToInt(price_total - cost_raw)
			local profclass = profit1 >= 0 and 'text-green' or 'text-red'
			prow
				:tag('td')
				:wikitext(commas(profit1))
				:addClass(profclass)
				:attr('data-sort-value', profit1)
		else
			prow
				:tag('td')
				:wikitext('N/A')
				:addClass('table-na')
				:attr{ ['title'] = 'This item has no available GE price.', ['data-sort-value'] = 0 }
		end
	end
	return true
end

function p.printTable(args, bucket_data)
	local hideGE = yesno(args.hideGE or args.hidege) or false
	local hideGEVolume = yesno(args.hideGEVolume or args.hidegevolume) or false
	local showProfit = yesno(args.profit) or false

	if hideGE then
		hideGEVolume = true
	end

	local columns = 0
	local t = mw.html.create('table'):addClass('wikitable lighttable sortable products-list sticky-header')
	if hc(args.class) then
		t:addClass(args.class)
	end

	local ttlrow = t:tag('tr')
		:tag('th')
			:attr('colspan', '2')
			:wikitext('Product')
		:done()
		:tag('th')
			:wikitext('Members')
		:done()
		:tag('th')
			:wikitext('Skills')
		:done()
		:tag('th')
			:wikitext('Experience')
		:done()
		:tag('th')
			:wikitext('Materials')
		:done()

	if (not hideGE) then
		ttlrow:tag('th')
			:wikitext('GE price')
		:done()
	end

	if (not hideGEVolume) then
		ttlrow:tag('th')
			:wikitext('GE volume')
		:done()
	end

	if showProfit then
		ttlrow:tag('th')
			:wikitext('Profit')
		:done()
	end

	local rows = 0
	local hasHistoric = false
	local hasCacheOnly = false
	for _, bucket_item in ipairs(bucket_data) do
		local currentHistoric = bucket_item["Category:Removed content"]
		local currentCacheOnly = bucket_item["Category:Pages using information from game APIs or cache"]
		hasHistoric = hasHistoric or currentHistoric
		hasCacheOnly = hasCacheOnly or currentCacheOnly
		local row = printRow(t, bucket_item.production_json, hideGE, hideGEVolume, showProfit, currentHistoric, currentCacheOnly)
		if row ~= nil then
			rows = rows + 1
		end
	end

	if hasHistoric or hasCacheOnly then
		local captions = {}
		if hasHistoric then
			table.insert(captions, ('<small>† Denotes discontinued recipes that used [[%s]]</small>'):format('material'))
		end
		if hasCacheOnly then
			table.insert(captions, ('<small>‡ Denotes recipes that use [[%s]] but were obtained from the game [[Application programming interface|APIs]] or [[Jagex cache|cache]] and may not be available</small>'):format('material'))
		end
		t:tag('caption')
			:css('caption-side', 'bottom')
			:wikitext(table.concat(captions, '<br>'))
			:done()
	end

	if rows == 0 then
		return "''Could not find any of the specified items''"
	end

	return t
end

return p
--</pre>