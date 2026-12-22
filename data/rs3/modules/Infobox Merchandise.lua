--<nowiki>
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean

local collections = {
	['apparel'] = 'Apparel merchandise',
	['home and gift'] = 'Home and Gift merchandise',
	['home & gift'] = 'Home and Gift merchandise',
	['angels scapes'] = 'Angels Scapes merchandise',
	['angelsscapes'] = 'Angels Scapes merchandise',
	['other'] = 'Other merchandise'
}

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'vanchor', func = { name = 'has_content', params = { 'version' }, flag = 'p' } },
		{ name = 'name', func = 'has_content' }, 
		{ name = 'image', func = imgarg },
		{ name = 'release', func = { name = releaseUpdate, params = { 'release', 'update' }, flag = 'p' } },
		{ name = 'shipped', func = 'has_content' },
		{ name = 'price', func = 'has_content' },
		{ name = 'quantity', func = 'has_content' },
		{ name = 'collection', func = formatCollection },
		{ name = 'link', func = 'has_content' },
		{ name = 'linkdisp', func = { name = formatLink, params = { 'link' }, flag = 'p' } },
		{ name = 'sku', func = 'has_content' },
		{ name = 'discontinued', func = yesnoParam },
		{ name = 'bucketarg', func = { name = bucketarg, params = {
				'name', 'version', 'image', 'release', 'shipped', 'price', 'quantity', 'collection', 'link', 'sku', 'discontinued'
			}, flag = 'd' } }
	}

	ret:useBucket('infobox_merchandise', {
		vanchor = 'version_anchor',
		name = 'name',
		quantity = 'quantity',
		sku = 'sku',
		bucketarg = 'json'
	})
	
	ret:setMaxButtons(6)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	
	ret:defineLinks()
		
	ret:defineName('Infobox Merchandise')
	ret:addClass('infobox-merchandise')
	ret:addButtonsCaption()

	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
	}

	-- PARAMETER: image
	ret:addRow{
		{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' }
	}
	:pad(20)

	-- PARAMETER: release
	ret:addRow{
		{ tag = 'th', content = 'Release date', colspan = '8' },
		{ tag = 'argd', content = 'release', colspan = '12' }
	}
	
	-- PARAMETER: shipped
	if ret:paramDefined('shipped') then
		ret:addRow{
			{ tag = 'th', content = 'Shipped', colspan = '8' },
			{ tag = 'argd', content = 'shipped', colspan = '12' }
		}
	end
	
	-- PARAMETER: price
	ret:addRow{
		{ tag = 'th', content = 'Price', colspan = '8' },
		{ tag = 'argd', content = 'price', colspan = '12' }
	}
	
	-- PARAMETER: quantity
	if ret:paramDefined('quantity') then
		ret:addRow{
			{ tag = 'th', content = 'Limited quantity', colspan = '8' },
			{ tag = 'argd', content = 'quantity', colspan = '12' }
		}
	end
	
	-- PARAMETER: collection
	ret:addRow{
		{ tag = 'th', content = 'Collection', colspan = '8' },
		{ tag = 'argd', content = 'collection', colspan = '12' }
	}
	
	-- PARAMETER: link
	ret:addRow{
		{ tag = 'th', content = 'Link', colspan = '8' },
		{ tag = 'argd', content = 'linkdisp', colspan = '12' }
	}
	
	-- PARAMETER: sku
	ret:addRow{
		{ tag = 'th', content = 'SKU', colspan = '8' },
		{ tag = 'argd', content = 'sku', colspan = '12' }
	}
	
	-- PARAMETER: discontinued
	if ret:paramDefined('discontinued') then
		ret:addRow{
			{ tag = 'th', content = 'Discontinued', colspan = '8' },
			{ tag = 'argd', content = 'discontinued', colspan = '12' }
		}
	end
	
	ret:pad(20)
	ret:finish()
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

-- return a nicely-formatted version of the collection name shown on Backstreetmerch.com
-- if it exists; otherwise, return whatever the user entered
function formatCollection(arg)
	if infobox.isDefined(arg) then
		for k, v in pairs(collections) do
			if arg == k then
				return collections[string.lower(arg)]
			end
		end
		return arg
	end
	return nil
end

function formatLink(link)
	if infobox.isDefined(link) then
		return string.format('[%s Merch store link]', link)
	end
	return nil
end

function formatPrice(price)
	if infobox.isDefined(price) then
		local firstChar = price:sub(1, 2)
		if firstChar == '£' then
			return price
		else
			return '£' .. price
		end
	end
	return nil
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg, width = 300, height = 300 }
	end
	return nil
end

function releaseUpdate(release, update)
	if not infobox.isDefined(release) then
		return nil
	end
	if string.lower(release) == 'no' then
		return 'N/A'
	end
	if not infobox.isDefined(update) or string.lower(update) == 'no' then
		return release
	end
	return string.format('%s ([[Update:%s|Update]])', release, update)
end

function yesnoParam(p)
	if infobox.isDefined(p) then
		local b = yesno(p)
		if b then
			return 'Yes'
		elseif not b then
			return 'No'
		else
			return nil
		end
	end
	return nil
end

function addcategories(args, catargs)
	local ret = { 'Merchandise' }

	-- Add base category by default
	table.insert(ret, 'Merchandise')
	
	local cat_map = {
		-- Added if the parameter has content
		defined = {},
		-- Added if the parameter has no content
		notdefined = {
			image = 'Needs merchandise image',
			release = 'Needs release date',
			price = 'Needs merchandise price',
			collection = 'Needs merchandise collection',
			link = 'Needs merchandise link'
		}
	}

	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret, v)
		end
	end
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret, v)
		end
	end
	
	-- Add merchandise collection category if it exists - the parameter should
	-- already have the proper category naming from formatCollection()
	if args['collection'] then
		for _, v in pairs(collections) do
			if args['collection'].d == v then
				table.insert(ret, args['collection'].d)
			end
		end
	end
	
	-- Add discontinued category
	if args['discontinued'] then
		local cat = string.lower(args['discontinued'].d)
		if cat == 'yes' then
			table.insert(ret, 'Discontinued merchandise')
		end
	end

	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end
	
	return table.concat(ret, '')
end

-- bucket JSON
function bucketarg(name, version, image, release, shipped, price, quantity, collection, link, sku, discontinued)
	local toJSON = {
		name = name,
		version = version,
		image = image,
		release = release,
		shipped = shipped,
		price = price,
		quantity = quantity,
		collection = collection,
		link = link,
		sku = sku,
		discontinued = discontinued
	}
	
	mw.logObject(toJSON)

	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		end
	end
	return mw.text.jsonEncode(toJSON)
end

return p
--</nowiki>