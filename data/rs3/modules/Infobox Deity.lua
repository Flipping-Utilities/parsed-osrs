--------------------------
-- Module for [[Template:Infobox Deity]]
------------------------
local p = {}

-- "imports"
local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'vanchor', func = { name = 'has_content', params = { 'version' }, flag = 'p' } },
		{ name = 'symbol', func = 'has_content' },
		{ name = 'alignment', func = 'has_content' },
		{ name = 'ascension', func = 'has_content' },
		{ name = 'godhood', func = 'has_content' },
		{ name = 'avatars', func = 'has_content' },
		{ name = 'animal', func = 'has_content' },
		{ name = 'colours', func = 'has_content' },
		{ name = 'adjective', func = 'has_content' },
	}

	ret:setMaxButtons(4)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	
	ret:defineLinks({ hide = true })

	ret:defineName('Infobox Deity')
	ret:addClass('infobox-deity left-info')

	ret:addButtonsCaption()

	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', colspan = '3', class = 'infobox-header' }
	}
	ret:pad(3)
	
	-- PARAMETER: symbol
	:addRow{
		{ tag = 'th', content = 'Symbol' },
		{ tag = 'argd', content = 'symbol', colspan = '2' }
	}

	-- PARAMETER: alignment
	ret:addRow{
		{ tag = 'th', content = 'Alignment' },
		{ tag = 'argd', content = 'alignment', colspan = '2' }
	}
	
	-- PARAMETER: ascension
	if ret:paramDefined('ascension') then
		ret:addRow{
			{ tag = 'th', content = 'Ascended by' },
			{ tag = 'argd', content = 'ascension', colspan = '2' }
		}
	end
	
	-- PARAMETER: tier
	if ret:paramDefined('godhood') then
		ret:addRow{
			{ tag = 'th', content = 'Godhood' },
			{ tag = 'argd', content = 'godhood', colspan = '2' }
		}
	end
	
	-- PARAMETER: avatars
	if ret:paramDefined('avatars') then
		ret:addRow{
			{ tag = 'th', content = 'Avatars and<br />aspects' },
			{ tag = 'argd', content = 'avatars', colspan = '2' }
		}
	end
	
	-- PARAMETER: animal
	if ret:paramDefined('animal') then
		ret:addRow{
			{ tag = 'th', content = 'Animal aspect' },
			{ tag = 'argd', content = 'animal', colspan = '2' }
		}
	end
	
	-- PARAMETER: colours
	ret:addRow{
		{ tag = 'th', content = 'Colours' },
		{ tag = 'argd', content = 'colours', colspan = '2' }
	}
	
	-- PARAMETER: adjective
	:addRow{
		{ tag = 'th', content = 'Adjective' },
		{ tag = 'argd', content = 'adjective', colspan = '2' }
	}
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
	function is_def(x, y)
		y = y or 'd'
		if infobox.isDefined(x) then
			return infobox.isDefined(x[y])
		end
		return false
	end
	
	local ret = {}
	
	local cat_map = {
		-- Added if the parameter has content
		defined = {
		},
		-- Added if the parameter has no content
		notdefined = {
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