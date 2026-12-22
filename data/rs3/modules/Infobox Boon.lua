--------------------------
-- Module for [[Template:Infobox Boon]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local paramtest = require('Module:Paramtest')
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean
local commas = require('Module:Addcommas')._add

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'image', func = { name = imgarg, params = { 'image' }, flag = { 'd' } } },
		{ name = 'name', func = 'name' },
		{ name = 'release', func = 'release' },
		{ name = 'removal', func = 'removal' },
		{ name = 'members', func = 'has_content' },
		{ name = 'points', func = { name = numargcommas, params = { 'points', 'points' }, flag = { 'd', 'r' } } },
	}

	ret:create()
	ret:cleanParams()

	ret:defineLinks()

	ret:defineName('Infobox Boon')
	ret:addButtonsCaption()
	
	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header',  colspan = '20' }
	}
	ret:pad(20)

	-- PARAMETER: image
	ret:addRow{
		{ tag = 'argd', content = 'image', class='infobox-image infobox-full-width-content', colspan = '20' }
	}
	ret:pad(20)

	-- PARAMETER: release
	ret:addRow{
		{ tag = 'th', content = 'Release', colspan = '8' },
		{ tag = 'argd', content = 'release', colspan = '12' }
	}
	
	-- PARAMETER: removal
	if ret:paramDefined('removal') then
		ret:addRow{ 
			{ tag = 'th', content = 'Removal', colspan = '8' },
			{ tag = 'argd', content = 'removal', colspan = '12' } 
		}
	end
	
	-- PARAMETER: members
	ret:addRow{
		{ tag = 'th', content = '[[Members]]', colspan = '8' },
		{ tag = 'argd', content = 'members', colspan = '12' }
	}
	
	-- PARAMETER: points
	ret:addRow{
		{ tag = 'th', content = 'Points', colspan = '8' },
		{ tag = 'argd', content = 'points', colspan = '12' }
	}
	:pad(20)
	
	ret:finish()
	
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg, width = 300, height = 300 }
	end
	return nil
end

-- For numbers (adds commas)
function numargcommas(arg,arg_name)
	local ret = numberargs(arg,arg_name)
	if type(ret) == 'number' then
		return commas(ret)
	else
		return ret
	end
end

function numberargs(arg,arg_name)
	local arg_v = (arg or ''):find('%S') and string.gsub(arg,',','') or -1
	local arg_i
	if arg_v == -1 then
		arg_i = nil
	elseif string.lower(arg_v) == 'n/a' then
		arg_i = 'N/A'
	elseif string.lower(arg_v) == 'free' then
		arg_i = 'Free'
	else
		arg_i = tonumber(arg_v:gsub(',',''),10)
		if not arg_i then
			arg_i = badarg(arg_name,'should be a single numerical value.')
		end
	end
	return arg_i
end

-- red ERR span with title hover for explanation
function badarg(argname, argmessage)
	argname =  argname or '(unknown)'
	argmessage =  argmessage or '(empty)'
	return '<span '..
			'title="The parameter «'..argname..'» '..argmessage..'" '..
			'style="color:red; font-weight:bold; cursor:help; border-bottom:1px dotted red;">'..
			'ERR</span>'
end

function addcategories(args, catargs)
	local ret = { 'Boons' }
	
	local cat_map = {
		-- Added if the parameter has content
		defined = {
			
		},
		-- Added if the parameter has no content
		notdefined = {
			image = 'Needs image',
			members = 'Needs members status',
			release = 'Needs release date'
		},
	}
	
	-- Run and add mapped categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret,v)
		end
	end
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret,v)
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