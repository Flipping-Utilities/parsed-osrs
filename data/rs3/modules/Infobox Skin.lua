-- <nowiki>
--
-- Module for [[Template:Infobox Skin]]
--
-- Test changes at [[Module:Infobox Skin/sandbox]]
--

local p = {}

-- "imports"
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local paramtest = require('Module:Paramtest')
local recolours = require('Module:Recolours')._main
local onmain = require('Module:Mainonly').on_main
local cleanimg = require('Module:Clean image').clean
local lang = mw.language.getContentLanguage()

-- Currency used for purchases
local currencyMap = {
	['runecoins'] = 'RuneCoins',
	['runecoin'] = 'RuneCoins',
	['rc'] = 'RuneCoins',
	['oddments'] = 'Oddments',
	['oddment'] = 'Oddments',
	['odd'] = 'Oddments',
	['loyalty points'] = 'Loyalty Points',
	['loyalty point'] = 'Loyalty Points',
	['loyalty'] = 'Loyalty Points',
	['lp'] = 'Loyalty Points'
}

local defaultRecolours = {
	colour1 = '#181515',
	name1 = 'Dark grey',
	colour2 = '#333539',
	name2 = 'Slate grey',
	colour3 = '#9b938d',
	name3 = 'Silver',
	colour4 = '#f8e8d0',
	name4 = 'Ivory white',
	colour5 = '#d09038',
	name5 = 'Goldenrod',
	colour6 = '#a03800',
	name6 = 'Orange',
	colour7 = '#c07098',
	name7 = 'Pink',
	colour8 = '#981010',
	name8 = 'Red',
	colour9 = '#380088',
	name9 = 'Violet',
	colour10 = '#183038',
	name10 = 'Dark blue',
	colour11 = '#205878',
	name11 = 'Blue',
	colour12 = '#6888c0',
	name12 = 'Sky blue',
	colour13 = '#207870',
	name13 = 'Teal',
	colour14 = '#208830',
	name14 = 'Lawn green',
	colour15 = '#004008',
	name15 = 'Forest green',
	colour16 = '#281612',
	name16 = 'Brown'
}

function p.main(frame)
	-- Create Infobox ret
	local args = frame:getParent().args
	local ret = infobox.new(args)

	-- Parameters for the Infobox Skin Template
	ret:defineParams {
		{ name = 'name', func = 'name' },
		{ name = 'image', func = { name = imgarg, params = { 'image' }, flag = { 'd' } } },
		{ name = 'imagebackground', func = { name = imgback, params = { 'imagebackground' }, flag = { 'd' } }, dupes = true },
		{ name = 'release', func = 'release' },
		{ name = 'removal', func = 'removal' },
		{ name = 'removaldisp', func = { name = removaldisp, params = { 'removal' } }, dupes = true },
		{ name = 'update', func = 'update' },
		{ name = 'members', func = 'has_content' },
		{ name = 'components', func = 'components' },
		{ name = 'recolour', func = 'has_content' },
		{ name = 'recolourdisp', func = { name = recolourdisp, params = { 'recolour' }, flag = { 'd' } } },
		-- deprecated start
		{ name = 'currency', func = { name = currencyarg, params = { 'currency' }, flag = { 'd' } } },
		{ name = 'marketplace', func = 'has_content' },
		{ name = 'sgs', func = 'has_content' },
		{ name = 'freeprice', func = pricearg },
		{ name = 'memberprice', func = { name = memberpricearg, params = { 'freeprice', 'memberprice' }, flag = { 'd', 'p' } } },
		{ name = 'loyaltyprice', func = pricearg },
		-- deprecated end
		{ name = 'description', func = 'has_content' },
		{ name = 'pvp', func = { name = pvparg, params = { 'pvp' }, flag = { 'd' } } },
		-- IDs, Bucket data and Chisel links
		{ name = 'struct_id', func = { name = iddisp, params = { 'struct_id' }, flag = 'p' } },
		{ name = 'struct_id_bucket', func = { name = idbucket, params = { 'struct_id' }, flag = 'd' } },
		{ name = 'item_id', func = { name = iddisp, params = { 'item_id' }, flag = 'p' } },
		{ name = 'item_id_bucket', func = { name = idbucket, params = { 'item_id' }, flag = 'd' } },
		{ name = 'dbrow_id', func = { name = iddisp, params = { 'dbrow_id' }, flag = 'p' } },
		{ name = 'dbrow_id_bucket', func = { name = idbucket, params = { 'dbrow_id' }, flag = 'd' } },
		{ name = 'chisel_links', func = { name = make_chisel_links, params = { 'struct_id_bucket', 'dbrow_id_bucket', 'item_id_bucket' }, flag = 'd' } },
	}

	ret:create()
	ret:cleanParams()

	ret:linkParams {
		{ 'removal', 'removaldisp' },
		{ 'image', 'imagebackground' }
	}

	-- Set links for Module/Talk pages
	ret:defineLinks()

	ret:useBucket('dbrow', {
		dbrow_id_bucket = 'id'
	})
	ret:useBucket('struct_id', {
		struct_id_bucket = 'id'
	})
	ret:useBucket('item_id', {
		item_id_bucket = 'id'
	})

	-- Define Infobox name ({{Template:arg}})
	ret:defineName('Infobox Skin')
	ret:addClass('infobox-Skin')

	if onmain() then
		local a2 = ret:categoryData()
	end

	ret:addButtonsCaption()

	-- ~~~~~~~~~~ PARAMETERS ~~~~~~~~~~
	-- PARAMETER: name
	ret:addRow {
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' } }
		:pad(20)

	-- PARAMETER: image
	if yesno(ret:param('image')) ~= false then
		ret:addRow {
			{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' },
			meta = { addClass = ret:param('imagebackground', 'r') } }
			:pad(20)
	end
	mw.logObject(ret:param('image'))

	-- PARAMETER: release
	ret:addRow {
		{ tag = 'th', content = 'Release', colspan = '8' },
		{ tag = 'argd', content = 'release', colspan = '12' } }

	if ret:paramDefined('removal') then
		ret:addRow {
			{ tag = 'th', content = 'Removal', colspan = '8' },
			{ tag = 'argd', content = 'removal', colspan = '12' }
		}
	end

	-- PARAMETER: members
	ret:addRow {
		{ tag = 'th', content = '[[Members]]', colspan = '8' },
		{ tag = 'argd', content = 'members', colspan = '12' } }

	-- PARAMETER: components
	if ret:paramDefined('components') then
		ret:addRow {
			{ tag = 'th', content = 'Components', colspan = '8' },
			{ tag = 'argd', content = 'components', colspan = '12' } }
	end

	-- PARAMETER: recolour
	ret:addRow {
		{ tag = 'th', content = 'Recolourable', colspan = '8' },
		{ tag = 'argd', content = 'recolour', colspan = '12' } }
	if ret:paramDefined('recolour') then
		if yesno(ret:param('recolour')) == true then
			ret:pad(20)
			ret:addRow {
				{ tag = 'th', content = 'Available colours', class = 'infobox-subheader', colspan = '20' } }
			ret:addRow {
				{ tag = 'argd', content = 'recolourdisp', colspan = '20',
					css = { ['max-width'] = '300px', ['text-align'] = 'center' } } }
		end
	end

	-- PARAMETER: description
	if ret:paramDefined('description') then
		ret:pad(20)
		ret:addRow {
			{ tag = 'th', content = 'Description', class = 'infobox-subheader', colspan = '20' } }
		ret:addRow {
			{ tag = 'argd', content = 'description', colspan = '20',
				css = { ['max-width'] = '300px', ['text-align'] = 'center' } } }
	end

	-- PARAMETER: pvp
	ret:addRow {
		{ tag = 'argd', content = 'pvp', colspan = '20',
			css = { ['max-width'] = '300px', ['text-align'] = 'center' } } }

	if ret:paramDefined('currency') or ret:paramDefined('freeprice') or ret:paramDefined('memberprice') or ret:paramDefined('loyaltyprice') then
		ret:pad(20)
		ret:addRow {
			{ tag = 'th', content = 'Cost', class = 'infobox-subheader', colspan = '20' } }
		ret:pad(20)
	end

	-- PARAMETER: currency
	if ret:paramDefined('currency') then
		ret:addRow {
			{ tag = 'th', content = 'Purchasable with', colspan = '8' },
			{ tag = 'argd', content = 'currency', colspan = '12' },
			meta = { addClass = 'advanced-data' }
		}
	end

	-- PARAMETER: freeprice
	if ret:paramDefined('freeprice') then
		ret:addRow {
			{ tag = 'th', content = 'Free-to-play price', colspan = '8' },
			{ tag = 'argd', content = 'freeprice', colspan = '12' },
			meta = { addClass = 'advanced-data' }
		}
	end

	-- PARAMETER: memberprice
	if ret:paramDefined('memberprice') or ret:paramDefined('freeprice') then
		ret:addRow {
			{ tag = 'th', content = 'Members price', colspan = '8' },
			{ tag = 'argd', content = 'memberprice', colspan = '12' },
			meta = { addClass = 'advanced-data' }
		}
	end

	-- PARAMETER: loyaltyprice
	if ret:paramDefined('loyaltyprice') then
		ret:addRow {
			{ tag = 'th', content = '[[Loyalty Points]]', colspan = '8' },
			{ tag = 'argd', content = 'loyaltyprice', colspan = '12' },
			meta = { addClass = 'advanced-data' }
		}
	end

	ret:pad(20)

	ret:addRow {
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
		meta = { addClass = 'advanced-data' }
	}
		:pad(20, 'advanced-data')

	if ret:paramDefined('dbrow_id') then
		ret:addRow {
			{ tag = 'th', content = 'Dbrow ID', colspan = '8' },
			{ tag = 'argd', content = 'dbrow_id', colspan = '12' },
			meta = { addClass = 'advanced-data' }
		}
	end

	ret:addRow {
		{ tag = 'th', content = 'Struct ID', colspan = '8' },
		{ tag = 'argd', content = 'struct_id', colspan = '12' },
		meta = { addClass = 'advanced-data' }
	}

	if ret:paramDefined('item_id') then
		ret:addRow {
			{ tag = 'th', content = 'Item ID', colspan = '8' },
			{ tag = 'argd', content = 'item_id', colspan = '12' },
			meta = { addClass = 'advanced-data' }
		}
	end

	ret:addRow {
		{ tag = 'th', content = 'Links', colspan = '8' },
		{ tag = 'argd', content = 'chisel_links', colspan = '12' },
		meta = { addClass = 'advanced-data' }
	}
	:pad(20, 'advanced-data')

	-- Finalise template
	ret:finish()
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

-- Added check for multiple images so outfit sets can have all pieces displayed.
-- There is probably a better and more elegant way to achieve this.
function imgarg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	if yesno(arg) == false then
		return false
	end

	local str = ''

	for k, v in string.gmatch(arg, '([^,]+)') do
		str = str .. cleanimg { file = k, width = 300, height = 300 }
	end

	return str
end

function imgback(arg)
	if infobox.isDefined(arg) then
		if yesno(arg) then
			return 'infobox-imgbg'
		end
	end
	return nil
end

-- Shows if has a date
function removaldisp(arg)
	if string.find(arg or '', '%[%[') then
		return 'infobox-cell-shown'
	else
		return ''
	end
end

-- Calls the recolour modules _main function to display the default recolours.
function recolourdisp(arg)
	if infobox.isDefined(arg) then
		if yesno(arg) then
			return recolours(defaultRecolours)
		else
			return nil
		end
	end
end

-- Sets the currency used to purchase the cosmetic override.
function currencyarg(arg)
	if infobox.isDefined(arg) then
		local str = string.lower(arg)
		if currencyMap[str] then
			return '[[' .. currencyMap[str] .. ']]'
		end
	end
	return nil
end

-- If member price isn't entered it will take 10% off the free price.
function memberpricearg(freeprice, memberprice)
	if infobox.isDefined(freeprice) and not infobox.isDefined(memberprice) then
		-- Member prices are rounded down to favour the customer.
		return pricearg(math.floor(freeprice * 0.9))
	end
	return pricearg(memberprice)
end

-- Defaults to display that it will NOT override in PVP-enabled areas.
function pvparg(arg)
	local str = ' not '
	if yesno(arg) == true then
		str = ' '
	end
	return '<b>This cosmetic will' .. str .. 'display<br>in [[player versus player|PvP]]-enabled areas.</b>'
end

-- Add commas to numerical price values
function pricearg(arg)
	if infobox.isDefined(arg) then
		local num = tonumber(arg, 10)
		if num then
			return lang:formatNum(num)
		end
		return arg
	end
	return nil
end

function iddisp(id)
	if infobox.isDefined(id) then
		if id:lower() ~= 'no' then
			local r = string.gsub(id, ', *', ', ')
			return r
		elseif id:lower() == 'no' then
			return 'None'
		end
	end
	return nil
end

function idbucket(id)
	if infobox.isDefined(id) and id ~= "None" then
		local r = string.gsub(id, ', *', infobox.splitpoint)
		return r
	end
	return nil
end

function make_chisel_links(struct_id, dbrow_id, item_id)
	local link_structs = 'https://chisel.weirdgloop.org/structs_rs3/index.html?type=structs'
	local link_dbrows = 'https://chisel.weirdgloop.org/structs_rs3/index.html?type=dbrows'
	local link_items = 'https://chisel.weirdgloop.org/structs_rs3/index.html?type=items'
	local has_struct_id = infobox.isDefined(struct_id)
	local has_dbrow_id = infobox.isDefined(dbrow_id)
	local has_item_id = infobox.isDefined(item_id)
	if has_struct_id then
		link_structs = string.format('%s&id=%s', link_structs, struct_id)
	end
	if has_dbrow_id then
		link_dbrows = string.format('%s&id=%s', link_dbrows, dbrow_id)
	end
	if has_item_id then
		link_items = string.format('%s&id=%s', link_items, item_id)
	end
	local links
	if has_struct_id and has_dbrow_id then
		links = string.format('[%s Dbrows]&nbsp;&bull;&nbsp;[%s Structs]', link_dbrows, link_structs)
	elseif has_dbrow_id then
		links = string.format('[%s Dbrows]', link_dbrows)
	else
		links = string.format('[%s Structs]', link_structs)
	end
	if has_item_id then
		links = links .. string.format('&nbsp;&bull;&nbsp;[%s Items]', link_items)
	end
	return links
end

-- Categories
function addcategories(args, catargs)
	local ret = { 'Cosmetic overrides' }

	local cat_map = {
		-- Added if the parameter has content
		defined = {
			components = 'Set overrides'
		},
		-- Added if the parameter has no content
		notdefined = {
			image = 'Needs override image',
			members = 'Needs members status',
			release = 'Needs release date',
			update = 'Needs update added'
		}
	}

	-- Check if the cosmetic is purchasable on the marketplace
	if yesno(args.marketplace.d) == true then
		table.insert(ret, 'Marketplace')
	end

	-- Check if the cosmetic is purchasable on Solomon's
	if yesno(args.sgs.d) == true then
		table.insert(ret, 'Solomon\'s General Store')
	end

	-- Check if the cosmetic is recolourable
	if yesno(args.recolour.d) == true then
		table.insert(ret, 'Recolourable overrides')
	end

	-- struct ids
	if not catargs.struct_id.all_defined then
		table.insert(ret, 'Cosmetic overrides without ID')
	end

	-- dbrow ids
	if not catargs.dbrow_id.all_defined then
		table.insert(ret, 'Cosmetic overrides without ID')
	end

	-- item ids
	if not catargs.item_id.all_defined then
		table.insert(ret, 'Cosmetic overrides without ID')
	end

	-- Add defined categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret, v)
		end
	end

	-- Add undefined categories
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret, v)
		end
	end

	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end

	return table.concat(ret, '')
end

return p
-- </nowiki>