local p = {}
local hc = require('Module:Paramtest').has_content

function p.main(frame)
	return p._main(frame:getParent().args)
end
function p._main(args)
	local cat = args.category
	local pref = args.prefix
	local music = bucket('music').select('page_name', 'json').orderBy('page_name','asc').limit(5000)
	if hc(cat) then
		cat = string.gsub(cat, '[%[%]]', '')
		if string.lower(string.sub(cat, 0, 9)) ~= 'category:' then
			cat = 'Category:'..cat
		end
		music.where(cat)
	end
	local prefs = nil
	if hc(pref) then
		prefs = {}
		for k in mw.text.gsplit(pref, ',') do
			local k2 = mw.text.trim(string.lower(k))
			if #k2 > 0 then
				k2 = string.gsub(k2, '_', ' ')
				if not prefs[#k2] then
					prefs[#k2] = {}
				end
				table.insert(prefs[#k2], k2)
			end
		end
	end
	music=music.run()
	local t = mw.html.create('table')
	t:addClass('wikitable lighttable sortable')
	t:tag('tr')
		:tag('th'):wikitext('Name'):done()
		:tag('th'):wikitext('Unlock details'):done()
		:tag('th'):wikitext('Duration'):done()
		:tag('th'):wikitext('Play track'):done()
		
	function matchesAPrefix(_txt)
		local txt = string.lower(mw.text.trim(_txt))
		for l,pr in pairs(prefs) do
			txtl = string.sub(txt, 0, l)
			for _,p in ipairs(pr) do
				if txtl == p then
					return true
				end
			end
		end
		return false
	end
	
	for i,v in ipairs(music) do
		local name = v.page_name
		local cont = true
		if prefs then
			cont = matchesAPrefix(name)
		end
		if cont then
			local data = mw.text.jsonDecode(v.json)
			local fn = ''
			if data.file then
				fn = '[[File:'..data.file..']]'
			end
			t:newline():tag('tr')
				:tag('td'):wikitext('[['..name..']]'):done()
				:tag('td'):wikitext(data.hint):done()
				:tag('td'):wikitext(data.duration):done()
				:tag('td'):wikitext(fn):done()
				
		end
	end
	return tostring(t)
end

return p