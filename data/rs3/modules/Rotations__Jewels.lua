local rsrand = require('Module:Rotations/RsRandom')
local purge = require("Module:Purge")._purge
local lang = mw.language.getContentLanguage()

local p = {}

function p.main(frame)
	local currFormat = {
		[1] = 'None available today',
		[3] = 'None available today',
		[4] = 'None available today',
		[2] = '[[File:Apmeken amethyst detail.png|50x50px|frameless|link=Apmeken amethyst]]<br />[[Apmeken amethyst]]',
		[0] = '[[File:Scabarite crystal detail.png|50x50px|frameless|link=Scabarite crystal]]<br />[[Scabarite crystal]]',
	}
	
	local slot2Gem = {[0] = 'S', [2] = 'A'}
	local numtodisp = tonumber(frame:getParent().args.count) or 5
	local daysWithGems = { A = {}, S = {}}
	
	local runedate = rsrand.runeDate_today()
	local todayString = currFormat[rsrand.nextInt(runedate * 2^32, 5)]
	
	while #daysWithGems.A < numtodisp or #daysWithGems.S < numtodisp do
		local slot = rsrand.nextInt(runedate * 2^32, 5)
		local gem = slot2Gem[slot]
		if gem ~= nil then
			local dateString = lang:formatDate("j M Y", "27 February 2002 + " .. runedate .. " days")
			table.insert(daysWithGems[gem], dateString)
		end
		runedate = runedate + 1
	end

	local t = mw.html.create('table')
	t	:addClass('wikitable')
		:css('text-align', 'center')
		:tag('caption')
			:wikitext('Jewels of the Elid rotation')
		:done()
	t	:tag('tr')
			:tag('th')
				:wikitext("Today's date")
			:done()
			:tag('td')
				:wikitext(lang:formatDate('j F Y') .. ' ' .. purge('wrong?'))
	t	:tag('tr')
			:tag('th')
				:wikitext('Currently available')
			:done()
			:tag('td')
				:wikitext(todayString)
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:attr('colspan',2)
				:wikitext('Next '..numtodisp..' available')
			:done()
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('[[File:Apmeken amethyst.png|link=Apmeken amethyst]] [[Apmeken amethyst]]')
			:done()
			:tag('th')
				:wikitext('[[File:Scabarite crystal.png|link=Scabarite crystal]] [[Scabarite crystal]]')
			:done()
		:done()
	for i=1,numtodisp do
		t:tag('tr')
			:tag('td')
				:wikitext(daysWithGems.A[i])
			:done()
			:tag('td')
				:wikitext(daysWithGems.S[i])
			:done()
	end
	return t
end

return p