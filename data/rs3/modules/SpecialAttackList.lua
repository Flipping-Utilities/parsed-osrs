require('strict')
require('Module:mw.html extension')
local plink = require('Module:Plink')._plink

local p = {}


function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local style = args[1] or ''
	
	local valid_style = {
		['Melee'] = true,
		['Ranged'] = true,
		['Magic'] = true,
		['Necromancy'] = true,
		['Removed'] = true,
	}
	
	if not valid_style[style] then
		return "''Invalid style. Please choose from: Melee, Ranged, Magic, Necromancy, or Removed.''"
	end
	
	local results = p.get_data(style)
	
	p.format_results(results)
	
	return p.create_output(results)
	
end
	
function p.get_data(style)
	
	local query = bucket('infobox_weapon_special_attack')
		.select('name','page_name','weapon','json')
		.orderBy('name','asc')
		.limit(5000)
		
	if style=='Removed' then
		query.where({'Category:Removed content'})
	else
		query.where(bucket.Not({'Category:Removed content'}))
			.where({'style',style})
	end
	
	return query.run()
	
end

function p.format_results(results)
	
	for _,result in ipairs(results) do
		
		result.json_contents = mw.text.jsonDecode(result.json)
		
		result.weapon_display = ''
		for _,weapon in ipairs(result.weapon) do
			result.weapon_display = result.weapon_display .. plink(weapon)..'<br>'
		end
		result.weapon_display = string.gsub(result.weapon_display,'<br>$','')
		
		if result.json_contents.cooldown == '[[File:Ability timer.png|20px]]0 seconds (0 ticks)' then
			result.json_contents.cooldown = 'none'
		end
		
		result.json_contents.description = result.json_contents.description:gsub('*','\n*',1)
		
	end
	
end

function p.create_output(results)
	
	local out = mw.html.create('table')
		:addClass('wikitable sortable sticky-header')
		
		:tag('tr')
			:tag('th')
				:wikitext('Special attack')
			:done()
			:tag('th')
				:wikitext('Weapon(s)')
			:done()
			:tag('th')
				:wikitext('Adrenaline')
			:done()
			:tag('th')
				:wikitext('Damage<sup class="hover-text noprint" style="border: 0;" title="Average ability damage without any modifiers against a single target">[?]</sup>')
			:done()
			:tag('th')
				:wikitext('Target')
			:done()
			:tag('th')
				:wikitext('Cooldown')
			:done()
			:tag('th')
				:wikitext('Description')
			:done()
		:done()
	
	for _,result in ipairs(results) do
		out:tag('tr')
			:tag('td')
				:wikitext(('[[%s|%s]]'):format(result.page_name or '',result.name or result.page_name or ''))
			:done()
			:tag('td')
				:wikitext(result.weapon_display)
			:done()
			:tag('td')
				:attr('align','center')
				:wikitext(result.json_contents.adrenaline)
			:done()
			:tag('td')
				:attr('align','center')
				:addClassIf(result.json_contents.damage=='0%','table-na')
				:attrIf(result.json_contents.damage=='0%','table-sort','0')
				:wikitext(result.json_contents.damage)
			:done()
			:tag('td')
				:attr('align','center')
				:wikitext(result.json_contents.target)
			:done()
			:tag('td')
				:attr('align','center')
				:addClassIf(result.json_contents.cooldown=='none','table-na')
				:attrIf(result.json_contents.cooldown=='none','table-sort','0')
				:wikitext(result.json_contents.cooldown)
			:done()
			:tag('td')
				:wikitext(result.json_contents.description)
			:done()
		:done()
	end
	
	return out
	
end

return p