-- <nowiki>
--
-- Implements [[Template:Ability clickpic]]
--

local p = {}

local abilities = mw.loadData('Module:Abilities/data')
local arr = require('Module:Array')

function p.main(frame)
	local args = frame:getParent().args
	local lowered = arr.map(args, string.lower)
	local exists = arr.filter(lowered, function (arg) return abilities[arg] ~= nil end)
	return p._main(exists)
end

local function param_name(name)
    return string.gsub(" "..name, "%s%l", string.upper):sub(2)
end

local function get_file_and_link(param)
	if abilities[param] then
		return {abilities[param].image or abilities[param].link, abilities[param].link}
	end
	return {param_name(param), param_name(param)}
end

local base_str = '[[File:%s.png|30x30px|frameless|link=%s]]'
local function get_string(file_link)
	return string.format(base_str, file_link[1], file_link[2])
end

function p._main(params)
	local file_links = arr.map(params, get_file_and_link)
	local wikitexts = arr.map(file_links, get_string)
	local wikitext = table.concat(wikitexts, " ")
	return mw.html.create('span'):addClass('clickpic'):wikitext(wikitext)
end

return p
-- </nowiki>