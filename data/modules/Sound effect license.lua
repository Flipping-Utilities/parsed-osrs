require('strict')

local params = require('Module:Paramtest')
local p = {}

local function lookup(filename)
	local base = filename:gsub('%.[^%.]+$', ''):lower():gsub(' ', '_')
	local field = tonumber(base) and 'id' or 'name'
	local res = bucket('sound_effect')
	    .select('id', 'name')
	    .where(field, base)
	    .limit(1)
	    .run()
	
	return res and res[1] or {}
end

local function buildSubst(name, id)
	local tempintro = { '{{Sound effect license' }
	if name then table.insert(tempintro, 'name=' .. name) end
	if id then table.insert(tempintro, 'id=' .. id) end
	return table.concat(tempintro, '|') .. '}}'
end

local function buildTemp(frame, name, id)
	local lines = { "The file is subject to [[Jagex]]'s copyright and is used with permission." }
	if name then
		local label = (name:lower() == 'no') and "''No official name''" or ('<code>' .. name .. '</code>')
		table.insert(lines, "'''Name:''' " .. label)
	end
	if id then
		table.insert(lines, "'''ID:''' " .. id)
	end
	
	return frame:expandTemplate{
		title = 'MessageBox',
		args = {
			class = 'info',
			img = '[[File:Copyright.svg|40px|centre|link=]]',
			['1'] = "This [[sound effects|sound effect]], obtained from ''Old School RuneScape'', is classified as [[Wikipedia:Free content|non-free audio]].",
			['2'] = table.concat(lines, '<br>'),
			imgright = '[[File:Audio options icon.png|20px|centre|link=]]',
		}
	}
end
	
function p.main(frame)
	local args = frame:getParent().args
	local name = params.default_to(args.name, nil)
	local id = params.default_to(args.id, nil)
	local title = mw.title.getCurrentTitle()
	
	if mw.isSubsting() then
		if not name or not id then
			local match = lookup(title.text)
			name = name or params.default_to(match.name, nil)
			id = id or params.default_to(match.id and tostring(match.id), nil)
		end
		return buildSubst(name, id)
	end
		
	local out = buildTemp(frame, name, id)
	
	if title.namespace == 6 then
		local cats = { '[[Category:Sound effect files]]', '[[Category:Audio files]]' }
		if not name then table.insert(cats, '[[Category:Sound effects with an invalid cache name]]') end
		if not id or not tonumber(id) then table.insert(cats, '[[Category:Sound effects with an invalid cache ID]]') end
		out = out .. table.concat(cats)
		
		if name or id then
			bucket('sound_effect').put({name = name, id = id})
		end
		
	end
	return out
end
	
return p