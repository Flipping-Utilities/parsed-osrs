require("strict")
require('Module:Mw.html extension')
local lang = mw.getContentLanguage()
local hc = require('Module:Paramtest').has_content

local p = {}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	
	local item = args[1] or mw.title.getCurrentTitle().fullText
	if not hc(item) then 
		return "''No item specified''"
	end
	
	local query = bucket('money_making_guide')
		.select('page_name_sub','json')
		.limit(5000)
	
	local results = query.run()
	
	local parsed = {}
	for _,result in ipairs(results) do
		local temp = {}
		local parts = mw.text.split(result.page_name_sub,'#')
		temp.page = result.page_name_sub
		temp.page_name = parts[1]:gsub('Money making guide/','')
		temp.sub = parts[2]
		
		local decode = type(result.json)=='string' and mw.text.jsonDecode(result.json) or {}

		temp.activity = decode.activity
		temp.category = decode.category 
		temp.intensity = decode.intensity 
		temp.members = decode.members 
		
		temp.skill = decode.skill
		
		temp.kph = decode.prices and type(decode.prices)=='table' and decode.prices.default_kph
		
		if type(decode.outputs)=='table' then
			for _,out in ipairs(decode.outputs) do
				if out.name:lower() == item:lower() then
					temp.qty = out.qty
					temp.isph = out.isph
					temp.qtyph = not temp.isph and temp.kph and temp.qty and temp.kph * temp.qty or temp.qty
					table.insert(parsed,temp)
				end
			end
		end
	end
	mw.logObject(parsed)
	
	if #parsed==0 then
		return ("''No MMGs found for specified item: %s''"):format(item or '')
	end
	
	local out = mw.html.create('table')
		:addClass('wikitable sortable')
		:tag('tr')
			:tag('th')
				:wikitext('Method')
			:done()
			:tag('th')
				:wikitext('Quantity<br>per hour')
			:done()
			:tag('th')
				:wikitext('Skills')
			:done()
			:tag('th')
				:wikitext('Category')
			:done()
			:tag('th')
				:wikitext('Intensity')
			:done()
			:tag('th')
				:wikitext('Members')
			:done()
		:done()
		
		for _,result in ipairs(parsed) do
			out:tag('tr')
				:tag('td')
					:wikitextIf(result.sub,('[[%s|%s (%s)]]'):format(result.page or '',result.page_name or '',result.sub or ''))
					:wikitextIf(not result.sub,('[[%s|%s]]'):format(result.page or '',result.page_name or ''))
				:done()
				:tag('td')
					:wikitext(lang:formatNum(math.floor(result.qtyph*1000)/1000))
				:done()
				:tag('td')
					:addClass('no-list-style')
					:newline()
					:wikitext(result.skill)
				:done()
				:tag('td')
					:wikitext(result.category)
				:done()
				:tag('td')
					:wikitext(result.intensity)
				:done()
				:tag('td')
					:css('text-align', 'center')
					:wikitextIf(result.members,'[[File:P2P icon.png|20x20px|link=members]]')
					:wikitextIf(not result.members,'[[File:F2P icon.png|20x20px|link=Free-to-play]]')
				:done()
			:done()
		end
	
	return out
		
end

return p