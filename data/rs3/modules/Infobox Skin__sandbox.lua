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
local recolours = require('Module:Recolours')
local onmain = require('Module:Mainonly').on_main
local cleanimg = require('Module:Clean image').clean

-- Currency used for purchases
local currencyMap = {
	['runecoins'] = 'RuneCoins', ['runecoin'] = 'RuneCoins', ['rc'] = 'RuneCoins',
	['oddments'] = 'Oddments', ['oddment'] = 'Oddments', ['odd'] = 'Oddments', 
	['loyalty points'] = 'Loyalty points', ['loyalty point'] = 'Loyalty points',
	['loyalty'] = 'Loyalty points', ['lp'] = 'Loyalty points'
}

local defaultRecolours = {
	colour1 = '#181515', name1 = 'Dark grey',
	colour2 = '#333539', name2 = 'Slate grey',
	colour3 = '#9b938d', name3 = 'Silver',
	colour4 = '#f8e8d0', name4 = 'Ivory white',
	colour5 = '#d09038', name5 = 'Goldenrod',
	colour6 = '#a03800', name6 = 'Orange',
	colour7 = '#c07098', name7 = 'Pink',
	colour8 = '#981010', name8 = 'Red',
	colour9 = '#380088', name9 = 'Violet',
	colour10 = '#183038', name10 = 'Dark blue',
	colour11 = '#205878', name11 = 'Blue',
	colour12 = '#6888c0', name12 = 'Sky blue',
	colour13 = '#207870', name13 = 'Teal',
	colour14 = '#208830', name14 = 'Lawn green',
	colour15 = '#004008', name15 = 'Forest green',
	colour16 = '#281612', name16 = 'Brown'
}

function p.main(frame)
	-- Create Infobox ret
	local args = frame:getParent().args
	local ret = infobox.new(args)

	-- Parameters for the Infobox Skin Template
	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'image', func = { name = imgarg, params = { 'image' }, flag = { 'd' } } },
		{ name = 'imagebackground', func = { name = imgback, params = { 'imagebackground' }, flag = { 'd' } }, dupes = true },
		{ name = 'vanchor', func = { name = 'has_content', params = { 'version' }, flag = 'p' } },
		{ name = 'release', func = 'release' },
		{ name = 'removal', func = 'removal' },
		{ name = 'update', func = 'update' },
		{ name = 'members', func = 'has_content' },
		{ name = 'components', func = 'components' },
		{ name = 'recolour', func = 'recolour' },
		{ name = 'recolourdisp', func = { name = recolourdisp, params = { 'recolour' }, flag = { 'd' } } },
		{ name = 'currency', func = { name = currencyarg, params = { 'currency' }, flag = { 'd' } } },
		{ name = 'marketplace', func = 'has_content' },
		{ name = 'sgs', func = 'has_content' },
		{ name = 'freeprice', func = 'has_content' },
		{ name = 'memberprice', func = { name = memberpricearg, params = { 'freeprice', 'memberprice' }, flag = { 'd', 'd' } } },
		{ name = 'loyaltyprice', func = 'loyaltyprice' },
		{ name = 'description', func = 'description' },
		{ name = 'pvp', func = { name = pvparg, params = { 'pvp' }, flag = { 'd' } } } ,
		-- not used; only for categories
		{ name = 'id', func = { name = iddisp,  params = { 'id' }, flag = 'p' } },
		{ name = 'id_smw', func = { name = idsmw, params = { 'id' }, flag = 'p' } },
		{ name = 'chisel_links', func = { name = make_chisel_links, params = { 'id_smw' }, flag = 'd' } },
	}
	
	ret:create()
	ret:cleanParams()
	
	ret:linkParams{
		image = 'imagebackground'}
	
	-- Set links for Module/Talk pages
	ret:defineLinks({
		links = {{ 'Template:%s', 'Infobox' },
		{ 'Template_talk:%s', 'Talk page' }}, colspan = 2 })

	-- Define Infobox name ({{Template:arg}})
	ret:defineName('Infobox Skin')
	ret:addClass('infobox-Skin')
	
	if onmain() then
		local a2 = ret:categoryData()
	end
	
	ret:addButtonsCaption()
	
	-- ~~~~~~~~~~ PARAMETERS ~~~~~~~~~~
	-- PARAMETER: image
	if yesno(ret:param('image')) ~= false then
		ret:addRow{
			{ tag = 'argd', content = 'image', class = 'infobox-image bordered-image', colspan = '2' },
			meta = { addClass = ret:param('imagebackground', 'r') }}
	end
	
	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '2' } }
	
	-- PARAMETER: release
	:addRow{ 
		{ tag = 'th', content = 'Release date' },
		{ tag = 'argd', content = 'release' } }
		
	-- PARAMETER: members
	ret:addRow{
		{ tag = 'th', content = '[[Members]]' },
		{ tag = 'argd', content = 'members' } }
	
	-- PARAMETER: components
	if ret:paramDefined('components') then
		ret:addRow{
			{ tag = 'th', content = 'Components' },
			{ tag = 'argd', content = 'components' } }
	end
	
	-- PARAMETER: currency
	if ret:paramDefined('currency') then
		ret:addRow{
			{ tag = 'th', content = 'Purchasable with' },
			{ tag = 'argd', content = 'currency' } }
	end
	
	-- PARAMETER: freeprice
	if ret:paramDefined('freeprice') then
		ret:addRow{
			{ tag = 'th', content = 'Free Player Price' },
			{ tag = 'argd', content = 'freeprice' } }
	end
	
	-- PARAMETER: memberprice
	if ret:paramDefined('memberprice') or ret:paramDefined('freeprice') then
		ret:addRow{
			{ tag = 'th', content = 'Member Price' },
			{ tag = 'argd', content = 'memberprice' } }
	end
	
	-- PARAMETER: loyaltyprice
	if ret:paramDefined('loyaltyprice') then
		ret:addRow{
			{ tag = 'th', content = '[[Loyalty points|Loyalty Points]]' },
			{ tag = 'argd', content = 'loyaltyprice' } }
	end
	
	-- PARAMETER: recolour
	ret:addRow{
		{ tag = 'th', content = 'Recolourable' },
		{ tag = 'argd', content = 'recolour' } }
	if ret:paramDefined('recolour') then
		if yesno(ret:param('recolour')) == true then
			ret:addRow{
				{ tag = 'th', content = 'Available colours', class = 'infobox-subheader', colspan = '2' } }
			ret:addRow{
				{ tag = 'argd', content = 'recolourdisp', colspan = '2',
				css = { ['max-width'] = '300px', ['text-align'] = 'center' } } }
		end
	end
	
	-- PARAMETER: description
	if ret:paramDefined('description') then
		ret:addRow{
			{ tag = 'th', content = 'Description', class = 'infobox-subheader', colspan = '2' } }
		ret:addRow{
			{ tag = 'argd', content = 'description', colspan = '2',
			css = { ['max-width'] = '300px', ['text-align'] = 'center' } } }
	end
	
	-- PARAMETER: pvp
	ret:addRow{
		{ tag = 'argd', content = 'pvp', colspan = '2',
		css = { ['max-width'] = '300px', ['text-align'] = 'center' } } }

	ret:addRow{
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '2' },
		meta = {addClass = 'advanced-data'}
	}

	:addRow{
		{ tag = 'th', content = 'Struct ID' },
		{ tag = 'argd', content = 'id' },
		meta = {addClass = 'advanced-data'}
	}

	:addRow{
		{ tag = 'th', content = 'Links' },
		{ tag = 'argd', content = 'chisel_links' },
		meta = {addClass = 'advanced-data'}
	}

	-- Finalise template
	ret:finish()
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1,a2))
	end
	return ret:tostring()
end

-- Added check for multiple images so outfit sets can have all pieces displayed.
-- There is probably a better and more elegant way to achieve this.
function imgarg(arg)
	if infobox.isDefined(arg) then
		local str = ''
		for k, v in string.gmatch(arg, '([^,]+)') do
			str = str .. cleanimg{ file = k, width = 300, height = 300 }
		end
		return str
	end
	return nil
end

function imgback(arg)
	if infobox.isDefined(arg) then
		if yesno(arg) then
			return 'infobox-imgbg'
		end
	end
	return nil
end

-- Calls the recolour modules _main function to display the default recolours.
function recolourdisp(arg)
	if infobox.isDefined(arg) then
		if yesno(arg) then
			return recolours._main(defaultRecolours)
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
function memberpricearg(arg1,arg2)
	if infobox.isDefined(arg1) and not infobox.isDefined(arg2) then
		-- Member prices are rounded down to favour the customer.
		return math.floor(arg1 * 0.9)
	end
	return arg2
end

-- Defaults to display that it will NOT override in PVP-enabled areas.
function pvparg(arg)
	local str = ' not '
	if yesno(arg) == true then
		str = ' '
	end
	return '<b>This cosmetic will' .. str .. 'display<br />in [[PvP]]-enabled areas.</b>'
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

function idsmw(id)
	if infobox.isDefined(id) then
		local r = string.gsub(id, ', *', infobox.splitpoint)
		return r
	end
	return nil
end

function make_chisel_links(id)
	local link = 'https://chisel.weirdgloop.org/structs_rs3/index.html?type=structs'
	if infobox.isDefined(id) then
		link = string.format('%s&id=%s', link, id)
	end
	return string.format('[%s Structs]', link)
end

-- Categories
function addcategories(args,catargs)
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

	-- ids
	if not catargs.id.all_defined then
		table.insert(ret, 'Needs ID')
	end

	-- Add defined categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret,v)
		end
	end
	
	-- Add undefined categories
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret,v)
		end
	end
	
	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]',v)
		end
	end

	return table.concat(ret,'')
end	

return p
-- </nowiki>