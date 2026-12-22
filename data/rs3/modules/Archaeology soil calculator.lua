local archdata = mw.loadData('Module:Skill_calc/Archaeology/data')
local yn = require('Module:Yesno')
local exg = require('Module:ExchangeLite')
local coins = require('Module:Currency')._coins
local p = {}
local lang = mw.getContentLanguage()
local function sigfig(n, f)
	f = math.floor(f)
	if n<=0 then
		return n
	end
	local x = math.ceil(math.log10(n))
	local prec = f - x
	if prec <= 0 then 
		return 0
	end
	return string.format('%.' .. prec .. 'f', n)
end
local function fnum(x)
	return lang:formatNum(x)
end
local function round(num)
	if num >= 1000 then
		-- if over 1000, round to nearest int
		return lang:formatNum(math.floor(num+0.5))
	end
	return sigfig(num, 4)
end
local function roundbulk(num,soilnum)
	if soilnum > 10 then
		-- if soil amount over 10, round to nearest int
		return math.floor(num+0.5)
	end
	return num
end
local function gep(item)
	return exg.price(item) or 0
end

local function plink(item)
	return '[[File:'..item..'.png|link='..item..']]'
end

p.stat_random_success = function(level, outfit)
	local lowchance, highchance
	if level < 38 then
		lowchance, highchance = 31, 75
	elseif level < 71 then
		lowchance, highchance = 31, 88
	elseif level < 93 then
		lowchance, highchance = 31, 105
	elseif level < 111 then
		lowchance, highchance = 31, 140
	else
		lowchance, highchance = 31, 194
	end
	local x = lowchance + ((level - 1) * (highchance-lowchance)) / 98
	x = math.floor(x)
	x = x * 10000
	if outfit then
		x = x * 107
		x = x / 100
		x = math.floor(x)
	end
	return x / (255*10000)
end

p.soilxp = function(level)
	if level < 38 then
		return 1
	elseif level < 71 then
		return 3
	elseif level < 93 then
		return 5
	elseif level < 111 then
		return 12
	end
	return 20
end

p.soils = {
	['Ancient gravel'] = true,
	['Fiery brimstone'] = true,
	['Saltwater mud'] = true,
	['Mossy peat'] = true,
	['Aerated sediment'] = true,
	['Earthen clay'] = true,
	['Volcanic ash'] = true,
}
p.ignored_hotspots = {
	['Orthen rubble'] = true,
	['Dragonkin remains'] = true
}

p.main = function(frame)
	return p._main(frame.args)
end
p._main = function(args)
	local level = tonumber(args.level)
	local outfit = yn(args.outfit)
	local soil = args.soil
	local numsoil = tonumber(args.numsoil)
	if not numsoil or numsoil < 1 then
		numsoil = 1
	end
	
	if not p.soils[soil] then
		error('Input soil not recognised')
	end
	if not level then
		error('Input level is not a number')
	end
	if level > 150 then
		level = 150
	elseif level < 1 then
		level = 1
	end
	
	local hotspots = {}
	local materials = {}
	local artefacts = {}
	for name,data in pairs(archdata.hotspots) do
		if data.level and data.level <= level and data.soil == soil then
			table.insert(hotspots, {name, data})
			local matsum = 0
			for _, mat in ipairs(data.materials) do
				matsum = matsum + mat[2]
			end
			local artsum = 0
			for _, art in ipairs(data.artefacts) do
				artsum = artsum + art[2]
			end
			for _, mat in ipairs(data.materials) do
				
				if materials[mat[1]] == nil then
					materials[mat[1]] = {chance=mat[2]/matsum, spots=1}
				else
					local _x = materials[mat[1]]
					_x.chance = _x.chance + mat[2]/matsum
					_x.spots = _x.spots + 1
				end
			end
			for _, art in ipairs(data.artefacts) do
				if artefacts[art[1]] == nil then
					artefacts[art[1]] = {chance=art[2]/artsum, spots=1}
				else
					local _x = artefacts[art[1]]
					_x.chance = _x.chance + art[2]/artsum
					_x.spots = _x.spots + 1
				end
			end
		end
	end
	local base_success_chance = math.min(1, p.stat_random_success(level, outfit))
	local nothing_chance = 1 - base_success_chance
	local artefact_chance = base_success_chance * 1/1000
	local material_chance = math.min(1, base_success_chance - artefact_chance)
	local number_of_spots = #hotspots
	
	local out = {
		nothing = nothing_chance,
		combined_artefacts = artefact_chance,
		artefacts = {},
		materials = {},
		matnames = {}, --for sorting
		artnames = {}, --for sorting
		matvalue = 0,
		artrestorecost = 0,
		artrestoreexp = 0
	}
	for matname,matdata in pairs(materials) do
		local ch = matdata.chance * material_chance / number_of_spots
		out.materials[matname] = ch
		out.matvalue = out.matvalue + ch*gep(matname)
		table.insert(out.matnames, matname)
	end
	for artname,artdata in pairs(artefacts) do
		local ch = artdata.chance * artefact_chance / number_of_spots
		out.artefacts[artname] = {chance=ch}
		local restoredname = string.gsub(artname, '%(damaged%)', '')
		restoredname = mw.text.trim(restoredname)
		if archdata.artefacts[restoredname] then
			local artcost = 0
			for matname, matnum in pairs(archdata.artefacts[restoredname].mats) do
				artcost = artcost + gep(matname)*matnum
			end
			artcost = artcost * ch
			out.artrestorecost = out.artrestorecost + artcost
			out.artefacts[artname].expectedrestorecost = artcost
			out.artrestoreexp = out.artrestoreexp + (archdata.artefacts[restoredname].xp or 0)
		end
		table.insert(out.artnames, artname)
	end
	table.sort(out.matnames)
	table.sort(out.artnames)
	local soilgep = gep(soil)
	local screenmethod = 'at the screening station'
	if yn(args.siftsoilspell) then
		soilgep = soilgep + gep('Astral rune')
		screenmethod = 'with the [[Sift Soil]] spell'
	end
	local t = mw.html.create('table')
	t:addClass('wikitable sortable align-center-1 align-right-3 align-right-4 align-right-5'):newline()
		:tag('tr')
			:tag('th'):wikitext(''):addClass('unsortable'):done() -- img
			:tag('th'):wikitext('Item'):done()
			:tag('th'):wikitext('Chance'):done()
			:tag('th'):wikitext('Expected per '..numsoil):done()
			:tag('th'):wikitext('GE Price'):done()
	
	t:newline():tag('tr')
		:tag('td'):wikitext(''):done()
		:tag('td'):wikitext('Nothing'):attr('data-sort-value', ""):done() -- sort first
		:tag('td'):wikitext(round(nothing_chance * 100)..'%'):attr('data-sort-value', nothing_chance):done()
		:tag('td'):wikitext(round(nothing_chance * numsoil)):attr('data-sort-value', nothing_chance*numsoil):done()
		:tag('td'):wikitext('0'):attr('data-sort-value', '0'):done()
	
	for _,matname in ipairs(out.matnames) do
		local matchance = out.materials[matname]
		local price = gep(matname)
		local sortname = string.lower(matname)
		sortname = string.gsub(sortname, "'", '')
		t:newline():tag('tr')
			:tag('td'):wikitext(plink(matname)):done()
			:tag('td'):wikitext('[['..matname..']]'):attr('data-sort-value', sortname):done()
			:tag('td'):wikitext(round(matchance*100)..'%'):attr('data-sort-value', matchance):done()
			:tag('td'):wikitext(round(matchance * numsoil)):attr('data-sort-value', matchance*numsoil)
			:tag('td'):wikitext(coins(roundbulk((matchance * price)*numsoil,numsoil))):attr('data-sort-value', (matchance*price)*numsoil):done()
	end
	
	if yn(args.combinedartefacts) then
		t:newline():tag('tr')
			:tag('td'):wikitext('[[File:Archaeology-icon.png|link=Artefacts]]'):done()
			:tag('td'):wikitext('[[Artefacts]]'):attr({['data-sort-value']='zzz', ['title']='All artefacts combined'}):css('text-decoration', 'dashed underline'):done()
			:tag('td'):wikitext(round(artefact_chance*100)..'%'):attr('data-sort-value', artefact_chance):done()
			:tag('td'):wikitext(round(artefact_chance * numsoil)):attr('data-sort-value', artefact_chance*numsoil)
			:tag('td'):wikitext(coins(-roundbulk(out.artrestorecost*numsoil,numsoil))):attr({['data-sort-value']=out.artrestorecost, ['title']='Average total artefact restore cost'}):css('text-decoration', 'dashed underline'):done()
	else
		for _,artname in ipairs(out.artnames) do
			local artchance = out.artefacts[artname].chance
			local price = out.artefacts[artname].expectedrestorecost
			local sortname = string.lower(artname)
			sortname = string.gsub(sortname, "'", '')
			t:newline():tag('tr')
				:tag('td'):wikitext(plink(artname)):done()
				:tag('td'):wikitext('[['..artname..']]'):attr('data-sort-value', sortname):done()
				:tag('td'):wikitext(round(artchance*100)..'%'):attr('data-sort-value', artchance):done()
				:tag('td'):wikitext(round(artchance * numsoil)):attr('data-sort-value', artchance*numsoil)
				:tag('td'):wikitext(coins(-roundbulk(price*numsoil,numsoil))):attr('data-sort-value', price)
		end
	end
	local intro = string.format('Screening %s %s (%s) at level %s Archaeology (with%s the master outfit) should yield:\n* %s nothing\n* %s materials (at %s%% success rate) with an expected total value of %s at approximately %s per soil\n* %s artefacts with an expected total restore cost of %s\n* An overall profit of:\n** %s excluding artefacts at approximately %s per soil\n** %s after restoring artefacts at approximately %s per soil\n* %s experience from screening and %s from restoring artefacts\n',
			round(numsoil),
			soil,
			screenmethod,
			level,
			outfit and '' or 'out',
			round(nothing_chance*numsoil),
			round(material_chance*numsoil),
			round(material_chance)*100,
			coins(round(out.matvalue*numsoil)),
			coins(out.matvalue),
			round(artefact_chance*numsoil),
			coins(round(out.artrestorecost*numsoil)),
			coins(round((out.matvalue-soilgep)*numsoil)),
			coins(out.matvalue - soilgep),
			coins(round((out.matvalue-out.artrestorecost-soilgep)*numsoil)),
			coins(out.matvalue - out.artrestorecost - soilgep),
			round(p.soilxp(level)*numsoil),
			round(out.artrestoreexp)
		)
	
	return intro..tostring(t)
end

p.calc = function(frame)
	return p._calc(frame:getParent().args)
end
p._calc = function(args)
	local calc = require('Module:Form calculator')
	local soil = args.soil
	if not p.soils[soil] then
		soil = false
	end
	local p3type, p3def, p3ran
	if soil then
		p3type = 'hidden'
		p3def = soil
		p3ran = ''
	else
		p3type = 'select'
		p3def = 'Ancient gravel'
		p3ran = 'Ancient gravel,Fiery brimstone,Saltwater mud,Mossy peat,Aerated sediment,Earthen clay,Volcanic ash'
	end
	return calc._main({
		module = 'Archaeology soil calculator',
		modulefunc = 'main',
		form = 'soilcalc-form',
		result = 'soilcalc-result',
		outputtype = 'basic',
		name = 'Soil screening calculator',
		
		param1 = 'level',
		label1 = 'Archaeology level',
		type1 = 'int',
		default1 = '120',
		range1 = '1-128',
		
		param2 = 'outfit',
		label2 = 'Master archaeologist outfit worn?',
		type2 = 'check',
		default2 = 'false',
		range2 = 'true,false',
		
		param3 = 'soil',
		label3 = 'Soil',
		type3 = p3type,
		default3 = p3def,
		range3 = p3ran,
		
		param4 = 'numsoil',
		label4 = 'Amount of soil',
		type4 = 'int',
		default4 = '5000',
		range4 = '1-',
		
		param5 = 'siftsoilspell',
		label5 = 'Using Sift Soil spell?',
		type5 = 'check',
		default5 = 'false',
		range5 = 'true,false',
		
		param6 = 'combinedartefacts',
		label6 = 'Combine artefacts in display',
		type6 = 'check',
		default6 = 'false',
		range6 = 'true,false',
		help6 = 'Collapses all the artefacts in the output to a single row instead'
	})
end
return p