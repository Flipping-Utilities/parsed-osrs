p = {}

local lang = mw.getContentLanguage()

local item_exp = {0,1160,2607,5176,8285,11760,15835,21152,28761,40120,57095,81960,117397,166496,232755,320080,432785,575592,753631,972440}
local mult = {0,9000,27000,54000,108000,144000,198000,270000,378000,540000,540000,540000,540000,540000,540000,540000,540000,540000,540000,540000}

function p.main(frame)
	
	local args = frame:getParent().args
	local tier = args['tier'] or 80
	
	local lv = (3*tier-40)/200
	
	local t = {}
	
	for i=2,12 do
		t[i] = {}
		t[i]['level'] = i
		t[i]['item_exp'] = item_exp[i]
		t[i]['disassembly_exp'] = mult[i]*lv
		t[i]['disassembly_ratio'] = (mult[i]*lv)/item_exp[i]

		if i>=4 then
			t[i]['siphon_exp'] = mult[i-2]*lv
			t[i]['siphon_ratio'] = (mult[i-2]*lv)/item_exp[i]
		else
			t[i]['siphon_exp'] = 0
			t[i]['siphon_ratio'] = 0
		end
	end
	
	local highest_disassembly_ratio = 0
	local highest_disassembly_ratio_pos = nil
	
	for i=2,12 do
		if t[i]['disassembly_ratio'] > highest_disassembly_ratio then
			highest_disassembly_ratio = t[i]['disassembly_ratio']
			highest_disassembly_ratio_pos = i
		end
	end
	
	local highest_siphon_ratio = 0
	local highest_siphon_ratio_pos = nil
	
	for i=2,12 do
		if t[i]['siphon_ratio'] > highest_siphon_ratio then
			highest_siphon_ratio = t[i]['siphon_ratio']
			highest_siphon_ratio_pos = i
		end
	end
	
	local ret = mw.html.create('table')
	:addClass('wikitable')
	:tag('th')	:wikitext('Augmented<br/>item level')	:done()
	:tag('th')	:wikitext('Item<br/>experience')	:done()
	:tag('th')	:wikitext('Disassembly<br/>experience')	:done()
	:tag('th')	:wikitext('Disassembly<br/>ratio')	:done()
	:tag('th')	:wikitext('Siphoning<br/>experience')	:done()
	:tag('th')	:wikitext('Siphoning<br/>ratio')	:done()
	:done()
	
	for i=2,12 do
		local row = ret:tag('tr')
		row:tag('td')	:wikitext(lang:formatNum(t[i]['level']))	:done()
		row:tag('td')	:wikitext(lang:formatNum(t[i]['item_exp']))	:done()
		row:tag('td')	:wikitext(lang:formatNum(t[i]['disassembly_exp']))	:done()
		cell = row:tag('td')	:wikitext(lang:formatNum(rnd(t[i]['disassembly_ratio'], 2)))
		if i == highest_disassembly_ratio_pos then
			cell:addClass('table-bg-green')
		end
		row:done()
		row:tag('td')	:wikitext(lang:formatNum(t[i]['siphon_exp']))	:done()
		cell = row:tag('td')	:wikitext(lang:formatNum(rnd(t[i]['siphon_ratio'], 2)))
		if i == highest_siphon_ratio_pos then
			cell:addClass('table-bg-green')
		end
		row:done()
		row:done()
	end
	
	ret:done()
	return ret
end

function rnd(num, decplaces)
  local m = math.pow(10, decplaces)
  return math.floor(num * m + 0.5) / m
end

return p