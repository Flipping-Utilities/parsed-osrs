--------------------------
-- Module for [[Template:Infobox Buff details]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local htmllist = require('Module:List wikitext to html').do_list
local addcategories

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)
	local categories = {}

	ret:defineParams{
		{ name = 'vanchor', func = { name = 'has_content', params = { 'version' }, flag = 'p' } },
		{ name = 'trigger', func = listcontent },
		{ name = 'duration', func = listcontent },
		{ name = 'effects', func = listcontent },
		{ name = 'bucketarg', func = { name = bucketarg, params = {
				'version', 'trigger', 'duration', 'effects'
			}, flag = 'd' } }
	}
	
	ret:useBucket('infobox_buff_details', {
		bucketarg = 'json',
	})
	
	ret:setMaxButtons(4)
	ret:setAddRSWDataboxClass(true)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	
	ret:defineLinks({ hide = true })

	ret:defineName('Infobox Buff details')
	ret:addClass('wikitable')
	
	ret:addButtonsCaption()

	ret:addRow{
		{ tag = 'th', content = 'Trigger', css = {['text-align'] = 'center', ['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'trigger' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Duration', css = {['text-align'] = 'center', ['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'duration' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Effects', css = {['text-align'] = 'center', ['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'effects' }
	}
	
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end

	return ret:tostring()

end

function listcontent(arg)
	if infobox.isDefined(arg) then
		arg = mw.text.trim(arg)
		if string.find(arg, '%*') then
			return tostring(htmllist(arg))
		else
			return arg
		end
	end
	return nil
end

-- bucket JSON
function bucketarg(version, trigger, duration, effects)
	local toJSON = {
		version = version,
		trigger = trigger,
		duration = duration,
		effects = effects
	}

	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		end
	end
	return mw.text.jsonEncode(toJSON)
end

function addcategories(args, catargs)

	local ret = {}
	local cat_map = {
		-- Added if the parameter has no content
		notdefined = {
			trigger = 'Status effects missing details',
			duration = 'Status effects missing details',
			effects = 'Status effects missing details',
		},
	}
	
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