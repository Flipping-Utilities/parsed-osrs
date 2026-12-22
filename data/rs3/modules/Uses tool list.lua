local p = {}

local commas = require('Module:Addcommas')
local skillPic = require('Module:Skill clickpic')._main
local yesNo = require('Module:Yesno')
local purge = require('Module:Purge')._purge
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

function buildRow(recipe, tool)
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

	--Tools
	local toolList = mw.html.create('ul'):addClass('products-materials')
	local tools = mw.text.split(recipe.tool or '', '%s*,%s*')
	for i, toolV in ipairs(tools) do
		local toolListItem = toolList:tag('li'):attr('data-sort-value', i == 1 and toolV or '')
		if toolV:lower() == tool:lower() then
			toolListItem:wikitext(toolV) -- For highlighting _all_ tools --- :addClass('production-selected')
		else
			toolListItem:wikitext(string.format('[[%s]]', toolV))
		end
	end
	ret:tag('td'):addClass('plainlist'):node(toolList)

	-- Skills (level)
	-- Skills (xp)
	local skillList = mw.html.create('ul'):addClass('skills-list')
	local xpList = mw.html.create('ul'):addClass('skills-list')

	if (#recipe.skills == 0) then
		skillList:tag('li'):wikitext('None')
		xpList:tag('li'):wikitext('None')
		ret:tag('td'):addClass('table-na plainlist'):css('text-align', 'center'):node(skillList)
		ret:tag('td'):addClass('table-na plainlist'):css('text-align', 'center'):node(xpList)
	else
		for i, skill in ipairs(recipe.skills) do
			skillList:tag('li')
				:attr('data-sort-value', i == 1 and skill.level or '')
			if skill.level == '?' or skill.level == 'Varies' then
				skillList:wikitext(skill.level .. ' ' .. skillPic(lang:ucfirst(skill.name)))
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
		:attr { cellspacing = 0 }
		:css { margin = 0 }

	local materialSortValue = nil
	for _, mat in ipairs(recipe.materials) do
		local quantity = string.gsub(mat.quantity, '%-', '–')
		if (materialSortValue == nil) then
			materialSortValue = quantity
		end
		local mat_tr = mats_table:tag('tr')
        local matimg = itemImg(mat)
		mat_tr:tag('td')
			:css {
				['text-align'] = 'right',
				['white-space'] = 'pre',
			}
			:wikitext(string.format("%s × ", commas._add(quantity)))
			:tag('td')
			:addClass('inventory-image')
			:css {
				['text-align'] = 'center',
			}
			:wikitext(matimg)
			:tag('td')
			:css {
				['text-align'] = 'left',
				['white-space'] = 'pre',
				['width'] = '100%',
			}
            :wikitext('&nbsp;')
			:wikitext(itemDisplay(mat))
	end
	ret:tag('td'):addClass('plainlist'):attr('data-sort-value', materialSortValue):node(mats_table)

	return ret
end

function createHeader(collapsed)
	local header = mw.html.create('table'):addClass('wikitable sortable products-list align-center-1 align-center-3 align-right-5 align-right-6 mw-collapsible')
	if (yesNo(collapsed)) then
		header:addClass('mw-collapsed')
	end
	header:done()
	header:tag('tr'):tag('th'):attr('colspan', '2'):wikitext('Product'):done()
		:tag('th'):wikitext('Members'):done()
		:tag('th'):wikitext('Tool'):done()
		:tag('th'):attr('data-sort-type', 'number'):wikitext('Skills'):done()
		:tag('th'):attr('data-sort-type', 'number'):wikitext('XP'):done()
		:tag('th'):wikitext('Materials'):done()
	return header
end

-- If both variables contain the same element as part of a list (or single string)
function bothContain(argOne, argTwo)
	if argOne == nil or argOne == '' or argTwo == nil or argTwo == '' then
		return false
	elseif (type(argOne) == 'string' and string.find(argOne, ',') == nil) and
		(type(argTwo) == 'string' and string.find(argTwo, ',') == nil) then
		return mw.text.trim(argOne) == mw.text.trim(argTwo)
	else
		if type(argOne) == 'string' then
			argOne = mw.text.split(argOne, "%s*,%s*")
		end
		if type(argTwo) == 'string' then
			argTwo = mw.text.split(argTwo, "%s*,%s*")
		end
		for _, v in ipairs(argOne) do
			for _, w in ipairs(argTwo) do
				if (mw.text.trim(w) == mw.text.trim(v)) then
					return true
				end
			end
		end
		return false
	end
end

function p.loadRecipes(tools, limit, offset)
	local toolsCond = {}
	for _, tool in pairs(tools) do
		table.insert(toolsCond, { 'uses_tool', tool })
	end
	local b = bucket('recipe')
		.select('page_name', 'production_json')
		.where(bucket.Or(toolsCond))
		.where('production_output', '!=', bucket.Null())
		.limit(tonumber(limit))
		.offset(tonumber(offset))
		.orderBy('page_name', 'asc')

	local t1 = os.clock()
	local bucketData = b.run()
	local t2 = os.clock()

	mw.log(string.format('Uses tool list Bucket: entries %d, time elapsed: %.3f ms.', #bucketData, (t2 - t1) * 1000))

	if #bucketData == 0 then
		return nil
	end

	local data = {}
	for _, v in ipairs(bucketData) do
		table.insert(data, mw.text.jsonDecode(v.production_json))
	end

	-- Sort table values by order of tool input
	if #tools == 1 then -- or (#data == 1)
		return data
	else
		local ret = {}
		-- This tracks the current position of where inserts should occur
		local toolCountOffset = {}
		for _ = 1, #tools, 1 do
			table.insert(toolCountOffset, 0)
		end
		for _, recipe in ipairs(data) do
			local pos = 0
			for j, tool in ipairs(tools) do
				pos = pos + toolCountOffset[j]
				if bothContain(recipe.tool, tool) then
					table.insert(ret, pos + 1, recipe)
					toolCountOffset[j] = toolCountOffset[j] + 1
					break
				end
			end
		end
		return ret
	end
end

function p._main(args)
	local tool = args ~= nil and args[1] or mw.title.getCurrentTitle().text

	local tools = {}
	if string.find(tool, ',') == nil then
		table.insert(tools, mw.text.trim(tool))
	else
		for _, toolV in ipairs(mw.text.split(tool, ",")) do
			table.insert(tools, mw.text.trim(toolV))
		end
	end

	local limit = args.limit or 20
	local recipes = p.loadRecipes(tools, limit, args.offset)

	if recipes == nil then
		return 'Failed to find products using that tool - ensure it is spelled correctly. (ERR: no results from Bucket)[[Category:Empty drop lists]]'
	end

	local intro = string.format(
		"<div class='seealso prodlistintro'>This is an auto-generated list (%s), and shows the first %s items alphabetically. For all items, click <span class='plainlinks'>[%s here]</span>.</div>",
		purge('Products', 'update now', 'span'), (limit or 50),
		tostring(mw.uri.fullUrl('RuneScape:Autolists/full')) ..
		'#' .. mw.uri.buildQueryString { type = 'tools', page = tools })

	local ret = createHeader(args['collapsed'])
	for _, recipe in ipairs(recipes) do
		ret:node(buildRow(recipe, tool))
	end

	return intro .. '\n' .. tostring(ret)
end

--[[ DEBUG
= p._main{'Hammer'}
= p._main{'Hammer, Pickaxe'}
--]]

function p.main(frame)
	--mw.logObject(frame)
	local args = frame:getParent().args
	return p._main(args)
end

return p