require("strict")
require("Module:Mw.html extension")
local hc = require('Module:Paramtest').has_content
local tt = require('Module:TableTools')
local lang = mw.language.getContentLanguage()

local p = {}

local valid_styles = {
	'melee',
	'ranged',
	'magic',
	'necromancy',
	'hybrid',
	'none',
}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	
	local style = args.style:lower()
	if style=='none' then
		style = 'hybrid'
	end
	
	local data = p.parse_args(args,style)
	
	local formatted_data = p.format_results(data,style)
	
	local out = p.make_table(formatted_data,style)
	
	return out
--	return mw.text.jsonEncode(formatted_data,mw.text.JSON_PRETTY)
--	return mw.text.jsonEncode(args)
	
end

function p.parse_args(args,style)
	
	local data = {}
	local valid_style = tt.any(valid_styles,function(v,k) return v==style end)
	if not valid_style then
		return 'Invalid style provided'
	end
	
	for _,arg in ipairs(args) do
		
		local parse = {}
		
		local semicolon_split = mw.text.split(arg:gsub("^%s*(.-)%s*$", "%1"),';')
		parse.set = semicolon_split[1]
		parse.items = semicolon_split[2]
		parse.note = semicolon_split[3]
		
		if hc(parse.items) then
			parse.items = mw.text.split(parse.items,',')
		end
		
		if hc(arg) then
			table.insert(data,parse)
		end
		
	end

	return data
	
end

function p.format_results(data,style)
	
	local formatted = tt.deepCopy(data)
	
	for _,set in ipairs(formatted) do
		
		for _,item in ipairs(set.items) do
			
			local query = bucket('infobox_bonuses')
				.where(bucket.Or({'page_name_sub',item},{'page_name',item}))
				.where(bucket.Or({'equipment_slot','torso'},{'equipment_slot','legs'},{'equipment_slot','hands'},{'equipment_slot','feet'},{'equipment_slot','head'}))
			if style=='hybrid' then
				query.where(bucket.Or({'combat_class','hybrid'},{'combat_class','none'}))
			else
				query.where({'combat_class',style})
			end
			query.limit(1)
				.select('json','equipment_slot')
				.join('infobox_item','page_name','infobox_item.page_name')
				.select('infobox_item.image','infobox_item.is_members_only')
				.join('usage_cost','page_name','usage_cost.page_name')
				.select('usage_cost.json')
				
			local result = query.run()
			
			if #result==1 then
				local decode = mw.text.jsonDecode(result[1].json)
				
				set[result[1].equipment_slot] = item
				set[result[1].equipment_slot..'_image'] = result[1]['infobox_item.image'][1]
				
				set.requirements = set.requirements or decode.requirements
				set.tier = set.tier or decode.tier
				set.type = set.type or decode.type
				set.is_members_only = set.is_members_only or result[1]['infobox_item.is_members_only']
				
				set.armour = set.armour and decode.armour and set.armour + decode.armour or tonumber(decode.armour) or 0
				set.lp = set.lp and decode.lp and set.lp + decode.lp or decode.lp or 0
				set.prayer = set.prayer and decode.prayer and set.prayer + decode.prayer or decode.prayer or 0
				
				set.melee = set.melee and decode.strength and set.melee + decode.strength or decode.strength or 0
				set.ranged = set.ranged and decode.ranged and set.ranged + decode.ranged or decode.ranged or 0
				set.magic = set.magic and decode.magic and set.magic + decode.magic or decode.magic or 0
				set.necromancy = set.necromancy and decode.necromancy and set.necromancy + decode.necromancy or decode.necromancy or 0
				
				local usage_decode
				if result[1]['usage_cost.json'] then
					usage_decode = mw.text.jsonDecode(result[1]['usage_cost.json'])
					if usage_decode.type=='FixedDuration' then
						usage_decode = usage_decode.methods[1].duration and tostring(usage_decode.methods[1].duration*60)..' minutes' or 'err'
					elseif usage_decode.type=='CombatCharge' then
						usage_decode = usage_decode.charges and lang:formatNum(usage_decode.charges or 0)..' charges' or 'err'
					end
				end
				set.degrade = set.degrade or usage_decode
				
			end
			
		end
		
		set.bonus = style=='hybrid' and set.melee or set[style]
		set.type = style=='hybrid' and 'Hybrid' or set.type
		set.type = set.type and set.type:gsub(' armour','')
		set.type = set.type and set.type:gsub(' Armour','')
		
	end
	
	local function tabsort(seta,setb)
		if seta.tier==nil then -- first sort by tier
			return setb.tier~=nil
		elseif setb.tier==nil then
			return true
		elseif seta.tier~=setb.tier then 
			return seta.tier<setb.tier
		elseif seta.requirements~=setb.requirements then --then by requirements (power before tank)
			return seta.requirements<setb.requirements
		elseif seta.armour~=setb.armour then --then by armour bonus
			return seta.armour<setb.armour
		elseif seta.type~=setb.type then --then by type (power before tank)
			return seta.type>setb.type
		else --lastly by set name (alphabetic)
			return seta.set<setb.set
		end
	end
	
	data = table.sort(formatted,tabsort)
	
	return formatted
	
end

local function formatSetName(name)
	local link = name
	local title = name
	local spl = mw.text.split(name, '#')
	if #spl > 1 then
		title = spl[1] .. ' <span style="font-size:smaller; font-style:italic;">'..spl[2]..'</span>'
	end
	return '[['..link..'|'..title..']]'
end

function p.make_table(data,style)
	
	local style_icon = style..'-icon'
	if style=='hybrid' then
		style_icon = 'Combat swords'
	end
	
	local out = mw.html.create('table')
		:addClass('wikitable sortable sticky-header')
		
		:tag('tr')
			:tag('th')
				:wikitext('Type')
			:done()
			:tag('th')
				:wikitext('Tier')
			:done()
			:tag('th')
				:wikitext('Requirements')
			:done()
			:tag('th')
				:wikitext('Set')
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
				:wikitext(('[[File:%s.png|32x32px|link=%s]]<br>bonus'):format(style_icon,style))
			:done()
			:tag('th')
				:wikitext('[[File:Head slot.png|32x32px|link=Head slot]]')
			:done()
			:tag('th')
				:wikitext('[[File:Torso slot.png|32x32px|link=Torso slot]]')
			:done()
			:tag('th')
				:wikitext('[[File:Legs slot.png|32x32px|link=Legs slot]]')
			:done()
			:tag('th')
				:wikitext('[[File:Hands slot.png|32x32px|link=Hands slot]]')
			:done()
			:tag('th')
				:wikitext('[[File:Feet slot.png|32x32px|link=Feet slot]]')
			:done()
			:tag('th')
				:wikitext('[[File:P2P-F2P icon.png|32x32px|link=Membership subscription]]')
			:done()
			:tag('th')
				:wikitext('Degrades')
			:done()
			:tag('th')
				:wikitext('Notes')
			:done()
		:done()
	
	for _,set in ipairs(data) do

		out:tag('tr')
			:tag('td')
				:wikitext(set.type)
			:done()
			:tag('td')
				:wikitext(set.tier)
			:done()
			:tag('td')
				:wikitext(set.requirements)
			:done()
			:tag('td')
				:wikitext(formatSetName(set.set))
			:done()
			:tag('td')
				:wikitext(set.armour)
			:done()
			:tag('td')
				:wikitext(set.lp)
			:done()
			:tag('td')
				:wikitext(set.prayer)
			:done()
			:tag('td')
				:wikitext(set.bonus)
			:done()
			:tag('td')
				:IF(set.head)
					:attr('sort-by',set.head)
					:css{ ['text-align'] = 'center' }
					:wikitext(('[[%s|24x24px|link=%s]]'):format(set.head_image or '',set.head or ''))
				:ELSE()
					:addClass('table-na')
					:wikitext('-')
				:END()
			:done()
			:tag('td')
				:IF(set.torso)
					:attr('sort-by',set.torso)
					:css{ ['text-align'] = 'center' }
					:wikitext(('[[%s|24x24px|link=%s]]'):format(set.torso_image or '',set.torso or ''))
				:ELSE()
					:addClass('table-na')
					:wikitext('-')
				:END()
			:done()
			:tag('td')
				:IF(set.legs)
					:attr('sort-by',set.legs)
					:css{ ['text-align'] = 'center' }
					:wikitext(('[[%s|24x24px|link=%s]]'):format(set.legs_image or '',set.legs or ''))
				:ELSE()
					:addClass('table-na')
					:wikitext('-')
				:END()
			:done()
			:tag('td')
				:IF(set.hands)
					:attr('sort-by',set.hands)
					:css{ ['text-align'] = 'center' }
					:wikitext(('[[%s|24x24px|link=%s]]'):format(set.hands_image or '',set.hands or ''))
				:ELSE()
					:addClass('table-na')
					:wikitext('-')
				:END()
			:done()
			:tag('td')
				:IF(set.feet)
					:attr('sort-by',set.feet)
					:css{ ['text-align'] = 'center' }
					:wikitext(('[[%s|24x24px|link=%s]]'):format(set.feet_image or '',set.feet or ''))
				:ELSE()
					:addClass('table-na')
					:wikitext('-')
				:END()
			:done()
			:tag('td')
				:IF(set.is_members_only)
					:css{ ['text-align'] = 'center' }
					:wikitext('[[File:P2P icon.png|32x32px|link=Members|Members]]')
				:ELSE()
					:css{ ['text-align'] = 'center' }
					:wikitext('[[File:F2P icon.png|32x32px|link=Free-to-play|Free-to-play]]')
				:END()
			:done()
			:tag('td')
				:IF(set.degrade)
					:wikitext(set.degrade)
				:ELSE()
					:wikitext('No')
				:END()
			:done()
			:tag('td')
				:IF(set.note)
					:wikitext(set.note)
				:ELSE()
					:addClass('table-na')
				:END()
			:done()
		:done()
	end
	
	return out
	
end

return p