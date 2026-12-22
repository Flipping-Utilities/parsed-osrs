require("strict")
require("Module:Mw.html extension")
local hc = require('Module:Paramtest').has_content
local tt = require('Module:TableTools')
local lang = mw.language.getContentLanguage()

local p = {}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	
	local data = p.parse_args(args)
	
	local formatted_data = p.format_results(data)
	
	local out = p.make_table(formatted_data)
	
	return out
	
end

function p.parse_args(args)

	local data = {}
	
	for _,arg in ipairs(args) do
		
		local parse = {}
		
		local semicolon_splits = mw.text.split(arg:gsub("^%s*(.-)%s*$", "%1"),';')
		
		for _,semicolon_split in ipairs(semicolon_splits) do
			
			local colon_splits = mw.text.split(semicolon_split:gsub("^%s*(.-)%s*$", "%1"),':')
			
			if hc(colon_splits[1]) and hc(colon_splits[2]) then
				parse[colon_splits[1]] = colon_splits[2]
			end
			
		end
			
		if hc(parse.pic) then
			local splits = mw.text.split(parse.pic:gsub("^%s*(.-)%s*$", "%1"),',')
			--return any commas which had to be replaced by 'COMMA'
			parse.pic = {}
			for _,pic in ipairs(splits) do
				local commasub = pic:gsub('COMMA',',')
				table.insert(parse.pic,commasub)
			end
		end
		
		if hc(parse.item) then
			table.insert(data,parse)
		end
		
	end

	return data
	
end

function p.format_results(data)
	
	for _,item in ipairs(data) do
		
		local query = bucket('infobox_bonuses')
			.join('infobox_item','page_name','infobox_item.page_name')
			.where(bucket.Or({'page_name_sub',item.item},{'page_name',item.item}))
			.where({'equipment_slot','back'})
			.select('page_name','json','infobox_item.image','infobox_item.is_members_only')
			.limit(1)

		local result = query.run()
		
		if #result==1 then
			local decode = mw.text.jsonDecode(result[1].json)
			
			item.page_name = result[1]['page_name']
			item.image = result[1]['infobox_item.image'] and result[1]['infobox_item.image'][1]
			item.is_members_only = item.is_members_only or result[1]['infobox_item.is_members_only']
			
			item.tier = item.tier or decode.tier
			
			item.armour = decode.armour or 0
			item.lp = decode.lp or 0
			item.prayer = decode.prayer or 0
			
			item.melee = decode.strength or 0
			item.ranged = decode.ranged or 0
			item.magic = decode.magic or 0
			item.necromancy = decode.necromancy or 0
			
		end
		
		-- overwrite bucket-provided parameters with template-provided parameter if present
		item.page_name = item.link or item.page_name or ''
		item.name = item.text or item.item or ''
		
		local pic_pre = '[[File:'
		local pic_post = ('.png|32x32px|link=%s]]'):format(item.page_name)
		if item.pic and type(item.pic)=='table' then
			item.pic = pic_pre..table.concat(item.pic,pic_post..pic_pre)..pic_post
		end
		item.image = item.pic or item.image and ('[[%s|32x32px|link=%s]]'):format(item.image,item.page_name)
		
	end
	
	return data
	
end

function p.make_table(data)
	
	local out = mw.html.create('table')
		:addClass('wikitable sortable sticky-header')
		
		:tag('tr')
			:tag('th')
				:attr{colspan='2'}
				:wikitext('Cape')
			:done()
			:tag('th')
				:wikitext('Tier')
			:done()
			:tag('th')
				:wikitext('Acquisition')
			:done()
			:tag('th')
				:wikitext('[[File:P2P-F2P icon.png|32x32px|link=Membership subscription]]')
			:done()
			:tag('th')
				:wikitext('[[File:Defence-icon.png|32x32px|link=Hit chance#Armour rating]]<br>bonus')
			:done()
			:tag('th')
				:wikitext('[[File:Constitution-icon.png|32x32px|link=Life points]]<br>bonus')
			:done()
			:tag('th')
				:wikitext('[[File:Prayer-icon.png|32x32px|link=Prayer#Prayer_bonus]]<br>bonus')
			:done()
			:tag('th')
				:wikitext('[[File:Melee-icon.png|32x32px|link=Melee]]<br>bonus')
			:done()
			:tag('th')
				:wikitext('[[File:Ranged-icon.png|32x32px|link=Ranged]]<br>bonus')
			:done()
			:tag('th')
				:wikitext('[[File:Magic-icon.png|32x32px|link=Magic]]<br>bonus')
			:done()
			:tag('th')
				:wikitext('[[File:Necromancy-icon.png|32x32px|link=Necromancy]]<br>bonus')
			:done()
		:done()
	
	for _,item in ipairs(data) do

		out:tag('tr')
			:tag('td')
				:attr{ ['data-sort-value'] = item.name }
				:css{ ['text-align'] = 'center' }
				:css{ ['width'] = '150px' }
				:css{ ['padding'] = '0.2em' }
				:css{ ['border-right'] = 'none' }
				:wikitext(item.image)
			:done()
			:tag('td')
				:attr{ ['data-sort-value'] = item.name }
				:addClass('plinkt-link no-border')
				:wikitext(('[[%s|%s]]'):format(item.page_name,item.name))
			:done()
			:tag('td')
				:wikitext(item.tier)
			:done()
			:tag('td')
				:wikitext(item.desc)
			:done()
			:tag('td')
				:IF(item.is_members_only)
					:css{ ['text-align'] = 'center' }
					:wikitext('[[File:P2P icon.png|32x32px|link=Members|Members]]')
				:ELSE()
					:css{ ['text-align'] = 'center' }
					:wikitext('[[File:F2P icon.png|32x32px|link=Free-to-play|Free-to-play]]')
				:END()
			:done()
			:tag('td')
				:wikitext(item.armour)
			:done()
			:tag('td')
				:wikitext(item.lp)
			:done()
			:tag('td')
				:wikitext(item.prayer)
			:done()
			:tag('td')
				:wikitext(item.melee)
			:done()
			:tag('td')
				:wikitext(item.ranged)
			:done()
			:tag('td')
				:wikitext(item.magic)
			:done()
			:tag('td')
				:wikitext(item.necromancy)
			:done()
		:done()
	end
	
	return out
	
end

return p