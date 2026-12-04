--------------------------
-- Module for [[Template:Infobox Var]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local commas = require('Module:Addcommas')._add
local infobox = require('Module:Infobox')
local editbutton = require('Module:Edit button')
VariablesLua = mw.ext.VariablesLua

local bucketName = ''

local edit = editbutton('? (edit)')

function p._main(args)
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'type', func = type_arg },
		{ name = 'index', func = index_arg },
		{ name = 'index_plugin', func = { name = index_arg_plugin, params = { 'type', 'index' } } },
		{ name = 'name', func = { name = name_arg, params = { 'name', 'type', 'index' } } },
		{ name = 'base_var', func = page_arg },
		{ name = 'base_var_raw', func = { name = 'has_content', params = { 'base_var' }, flag = { 'p' } } },
		{ name = 'content', func = page_arg },
		{ name = 'content_raw', func = { name = 'has_content', params = { 'content' }, flag = { 'p' } } },
		{ name = 'class', func = 'has_content' },
        { name = 'usesinfobox', func = { name = tostring, params = { 'Var' }, flag = 'r' } },
	}

	ret:create()
	ret:cleanParams()
	
	local varType = ret:param('type')
	
	ret:defineName('Infobox Var')
	ret:addClass('infobox-var')

	ret:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header', colspan = '30' }
	}

	:pad(30)
	
	:addRow{
		{ tag = 'th', content = 'Type', colspan = '10' },
		{ tag = 'td', content = varType == '' and edit or string.format('[[%s]]', varType), colspan = '20' }
	}
	
	:addRow{
		{ tag = 'th', content = 'Index', colspan = '10' },
		{ tag = 'argd', content = 'index', colspan = '20' }
	}
	
	if varType == 'VarBit' then
		if ret:paramDefined('index') then
			ret:addRow{
				{ tag = 'th', content = 'Index ([[Plugin]])', colspan = '10' },
				{ tag = 'argd', content = 'index_plugin', colspan = '20' }
			}
		end
		
		ret:addRow{
			{ tag = 'th', content = 'Base Variable', colspan = '10' },
			{ tag = 'argd', content = 'base_var_raw', colspan = '20' }
		}
	end
	
	ret:addRow{
		{ tag = 'th', content = 'Content', colspan = '10' },
		{ tag = 'argd', content = 'content_raw', colspan = '20' }
	}
	:addRow{
		{ tag = 'th', content = 'Class', colspan = '10' },
		{ tag = 'argd', content = 'class', colspan = '20' }
	}

	ret:pad(30)
	
	local content = ret:param('content')
	local content_raw = ret:param('content_raw')
	VariablesLua.vardefine('content_var', content)
	VariablesLua.vardefine('content_raw', content_raw)
	
	local bucket_data = {
		content = 'content',
		name = 'name',
		index = 'index'
	}
	
	local varBucket = string.lower(varType)
	
	if varType == 'VarBit' then
		bucket_data.base_var = 'base_var'
	end
	
	ret:useBucket(varBucket, bucket_data)
	VariablesLua.vardefine('var_bucket', varBucket)

	local cats = {'[[Category:Var]]'}
	if varType == 'VarBit' and ret:param('base_var') == 'Unknown' then
		table.insert(cats, '[[Category:Vars with missing base variable]]')
	end
	if content == 'Unknown' then
		table.insert(cats, '[[Category:Vars with missing content]]')
	end
	
	return ret:tostring() .. table.concat(cats, '')
end

function p.main(frame)
	local args = frame:getParent().args
	
	local dt = frame:callParserFunction('DISPLAYTITLE', page_title_underscores(mw.title.getCurrentTitle().prefixedText))
	return p._main(args) .. dt
end

-- simple function to replace the config name in the page name with underscores
function page_title_underscores(title)
	local prefix, last = mw.ustring.match(title, '^(.*/)([^/]*)$')
    if not prefix then
        prefix, last = '', title
    end
    return prefix .. mw.ustring.gsub(last, ' ', '_')
end

function type_arg(arg)
	if infobox.isDefined(arg) then
		arg = string.lower(arg)
		if arg == 'varplayer' or arg == 'varp' then
			return 'VarPlayer'
		elseif arg == 'varbit' or arg == 'varb' then
			return 'VarBit'
		elseif arg == 'varclient' or arg == 'varc' then
			return 'VarClient'
		elseif arg == 'varclan' then
			return 'VarClan'
		elseif arg == 'varplayergroup' then
			return 'VarPlayerGroup'
		elseif arg == 'varclansettings' then
			return 'VarClanSettings'
		elseif arg == 'varnpc' or arg == 'varn' then
			return 'VarNPC'
		elseif arg == 'varobj' or arg == 'varo' then
			return 'VarObj'
		else
			return arg
		end
	else
		return ''
	end
end

function index_arg(ind)
	if infobox.isDefined(ind) then
		return ind or -1
	else
		return -1
	end
end

function index_arg_plugin(typ, ind)
	if infobox.isDefined(ind) then
		if infobox.isDefined(typ) and typ == 'VarBit' then
			return -(tonumber(ind) + 1) or -1
		else
			return ind or -1
		end
	else
		return -1
	end
end

function page_arg(arg)
	if infobox.isDefined(arg) then
		local s, _ = string.gsub(arg, '[%[%]]', '')
		return s
	else
		return 'Unknown'
	end
end

-- Create a name if no name param is provided.
-- Defaults to "Var[bit/player] X" if type and index are set.
-- Defaults to pagename minus namespace with /s replaced if either type or index are not set.
function name_arg(name, typ, ind)
	newname = name
	if not infobox.isDefined(name) then
		if infobox.isDefined(typ) and infobox.isDefined(ind) then
			newname = typ .. ' ' .. ind
		else
			newname = string.gsub(mw.title.getCurrentTitle().text, '/', ' ')
		end
	end
	bucketName = newname
	return newname
end

return p