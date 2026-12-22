--------------------------
-- Module for [[Template:Infobox River]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local paramtest = require('Module:Paramtest')
local infobox = require('Module:Infobox')

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'source', func = 'has_content' },
		{ name = 'mouth', func = 'has_content' },
		{ name = 'falls', func = 'has_content' },
		{ name = 'crossings', func = 'has_content' },
		{ name = 'shortcuts', func = 'has_content' }
	}

	ret:setMaxButtons(4)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	
	ret:defineLinks({ hide = true })

	ret:defineName('Infobox River')
	ret:addClass('infobox-river left-info')

	ret:addButtonsCaption()

	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header',  colspan = '3' }
	}
	ret:pad(3)
	
	-- PARAMETER: source
	if ret:paramDefined('source') then
		ret:addRow{
			{ tag = 'th', content = 'Source' },
			{ tag = 'argd', content = 'source', colspan = '2' }
		}
	end
	
	-- PARAMETER: mouth
	if ret:paramDefined('mouth') then
		ret:addRow{
			{ tag = 'th', content = 'Mouth' },
			{ tag = 'argd', content = 'mouth', colspan = '2' }
		}
	end
	
	-- PARAMETER: falls
	if ret:paramDefined('falls') then
		ret:addRow{
			{ tag = 'th', content = '[[Waterfall]]s' },
			{ tag = 'argd', content = 'falls', colspan = '2' }
		}
	end
	
	-- PARAMETER: crossings
	if ret:paramDefined('crossings') then
		ret:addRow{
			{ tag = 'th', content = 'Crossings' },
			{ tag = 'argd', content = 'crossings', colspan = '2' }
		}
	end
	
	-- PARAMETER: shortcuts
	if ret:paramDefined('shortcuts') then
		ret:addRow{
			{ tag = 'th', content = '[[Shortcuts]]' },
			{ tag = 'argd', content = 'shortcuts', colspan = '2' }
		}
	end
	ret:pad(3)
	
	ret:finish()
	
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

function addcategories(args, catargs)
	local ret = { 'Rivers' }

	-- Add the associated category if the parameter doesn't have content
	local notdefined_args = {

	}
	
	for n, v in pairs(notdefined_args) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret, v)
		end
	end
	
	-- Add the associated category if the parameter does have content
	local defined_args = {
		
	}
	for n, v in pairs(defined_args) do
		if catargs[n] and catargs[n].one_defined then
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