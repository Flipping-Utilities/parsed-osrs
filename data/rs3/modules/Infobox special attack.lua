--------------------------
-- Module for [[Template:Special attack]]
------------------------
local p = {}

local infobox = require('Module:Infobox')
local htmllist = require('Module:List wikitext to html').do_list
local paramtest = require('Module:Paramtest')

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)
	local categories = {}

	ret:defineParams{
		{ name = 'vanchor', func = { name = 'has_content', params = { 'version' }, flag = 'p' } },
		{ name = 'name', func = 'has_content' },
		{ name = 'description', func = listcontent },
		{ name = 'damage', func = listcontent },
		{ name = 'adrenaline', func = 'has_content' },
		{ name = 'averagedamage', func = 'has_content' },
		{ name = 'cooldown', func = 'has_content' },
		{ name = 'style', func = 'has_content' },
		{ name = 'weapon', func = 'has_content' },
		{ name = 'sfx', func = { name = sfxarg, params = { 'sfx' }, flag = { 'p' } } },
		{ name = 'image', func = { name = imagearg, params = {'image', 'name'}, flag={'p','d'} } }
	}
	
	ret:setMaxButtons(4)
	ret:setAddRSWDataboxClass(true)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	
	ret:defineLinks({ hide = true })

	ret:defineName('Infobox special attack')
	ret:addClass('wikitable')
	ret:css('max-width', '510px')
	
	ret:addButtonsCaption()

	ret:addRow{
		{ tag = 'argh', content = 'name', colspan=2, css={['text-align']='center'}}
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Adrenaline', title='Special Attack Energy in legacy mode', css = {['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'adrenaline' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Damage range', css = {['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'damage' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Average damage<sup class="hover-text noprint" style="border:0;" title="Average ability damage without any modifiers against a single target, including critical strikes where appropriate">[?]</sup>', css = {['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'averagedamage' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Cooldown', css = {['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'cooldown' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Description', css = {['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'description' }
	}
	
	ret:addRow{
		{ tag = 'th', content = 'Style', css = {['vertical-align'] = 'middle'}},
		{ tag = 'argd', content = 'style' }
	}
	
	if ret:paramDefined('sfx') then
		ret:addRow{
			{ tag = 'th', content = 'Sound effect', title = 'Sound effect of ' .. (args.name or 'special attack'), css = {['vertical-align'] = 'middle'}},
			{ tag = 'argd', content = 'sfx' }
		}
	end

	if infobox.isDefined(ret:param('image', 'r')) then
		ret:addRow{
			{ tag = 'argd', content = 'image', colspan=2 }
		}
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

function sfxarg(arg)
	if string.match(arg, "(%.ogg)$") or string.match(arg, "(%.mp3)$") then
		local frame = mw.getCurrentFrame()
		return frame:expandTemplate{ title = 'Listen inline', args = { filename = arg } }
	end
end

function imagearg(f, name)
	local height, width = 200, 200
	if paramtest.is_empty(f) then
		return nil
	end
	f = tostring(f)
	if string.lower(f) == 'no' then
		return nil
	end
	f = f:gsub('[Ff]ile:',''):gsub('{{!}}','|')
	f = mw.text.split(f, '|')
	f = f[1]

	return mw.ustring.format('[[File:%s|%sx%spx|frameless|center|alt=%s: The special attack of %s, %s]]', f, width, height, f, mw.title.getCurrentTitle().text, name)
end


return p