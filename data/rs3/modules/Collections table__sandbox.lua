-- <nowiki>
local Skillpic = require( 'Module:Skill clickpic' )
local commas   = require('Module:Addcommas')._add
local exchange = require( 'Module:Exchange' )
local currency = require( 'Module:Currency short' )._amount
local data = mw.loadData('Module:Collections table/data')

local p = {}

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

function p._main(args)
	local collection_data = data.collections[args[1]]
	local mode
	local chronote_arg = args.collectionCompletionChronotesBonus or args.collectioncompletionchronotesbonus
	if collection_data then
		mode = 'collection'
	elseif chronote_arg ~= nil then
		mode = 'listartefacts'
	else
		error('No collection found, make sure it is spelled correctly with correct capitalisation')
	end
	local ret = mw.html.create('table')
	ret:addClass('wikitable lighttable')
		:tag('tr')
			:tag('th'):wikitext('Artefact'):done()
			:tag('th'):wikitext(Skillpic._main("Archaeology") .. " Level"):done()
			:tag('th'):wikitext(Skillpic._main("Archaeology") .. " XP"):done()
			:tag('th'):wikitext('Chronotes'):done()
			:tag('th'):wikitext('Hotspot'):done()
			:tag('th'):wikitext('Materials'):done()
			:tag('th'):wikitext('Material costs'):done()
		:done()
	
	local totmats = {}
	local totchro = 0
	local totxp = 0
	local tot_price = 0
	local collectioncompletionchronotesbonus, arts
	local no_intro = true
	if mode == 'collection' then
		arts = collection_data.artefacts
		collectioncompletionchronotesbonus = collection_data.reward.Chronotes or 0
		no_intro = args.nointro
	elseif mode == 'listartefacts' then
		collectioncompletionchronotesbonus = chronote_arg
		arts = {}
		for i,v in ipairs(args) do
			table.insert(arts, v)
		end
	end
	
	for _,i in ipairs(arts) do
		i = mw.text.trim(i)
		local art_data = data.artefacts[i]
		local chronotes = art_data.chronotes or '?'
		if tonumber(chronotes, 10) then
			totchro = totchro + tonumber(chronotes, 10)
		end
		local mats = {string.format('1 × [[File:%s.png|link=%s]] [[%s]]', art_data.damaged, art_data.damaged, art_data.damaged)}
		local level = art_data.level
		local xp = art_data.xp
		totxp = totxp + xp
		local price = 0
		
		for _, mat_info in ipairs(art_data.materials) do
			local qty = string.gsub(mat_info.qty, '%-', '–')
			qty = tonumber(qty, 10) or 1
			local matnm = mat_info.mat
			if totmats[matnm] then
				totmats[matnm] = totmats[matnm] + qty
			else
				totmats[matnm] = qty
			end
			local mat_price = exchange._price(matnm,1,nil,nil,0)
			price = price + (mat_price*qty)
			
			table.insert(mats, string.format('%s × [[File:%s.png|link=%s]] [[%s]]', qty,matnm,matnm,matnm) )
			
			tot_price = tot_price + price
		end
			
		local dmgname = art_data.damaged
		local source = '[['..art_data.hotspot..']] ([['..art_data.digsite..']])'
		
		ret:tag('tr')
			:tag('td'):wikitext( string.format('[[File:%s.png|link=%s]] [[%s]]', i,i,i) ):done()
			:tag('td'):wikitext( level ):done()
			:tag('td'):attr('data-sort-value', xp):wikitext( commas(xp) ):done()
			:tag('td'):attr('data-sort-value', chronotes):wikitext( commas(chronotes) ):done()
			:tag('td'):wikitext( source ):done()
			:tag('td'):wikitext( table.concat(mats, '<br>') ):done()
			:tag('td'):attr('data-sort-value', price):wikitext( currency(price, 'coins', true) ):done()
		:done()
	end
	
	local mats = {}
	for m,n in pairs(totmats) do
		table.insert(mats, string.format('%s × [[File:%s.png|link=%s]] [[%s]]', n,m,m,m) )
	end
	
	local chronotes_price = exchange._price('Chronotes',1,nil,nil,0)
	
	local total_chronotes_price = chronotes_price * (totchro + collectioncompletionchronotesbonus)
	
	ret:tag('tr'):addClass('nohighlight')
		:tag('th'):attr("colspan", "2"):wikitext('Totals (XP and chronotes):'):css('font-weight', 'bold'):done()
		:tag('td'):attr('data-sort-value', totxp):wikitext( commas(totxp) ):done()
		:tag('td'):attr('data-sort-value', totchro):wikitext( commas(totchro)..' + '..commas(collectioncompletionchronotesbonus)..'<br><span style="white-space:nowrap">('..currency(total_chronotes_price, 'coins', true)..')</span>' ):done()
		:tag('th'):wikitext('Total materials:'):css('font-weight', 'bold'):done()
		:tag('td'):wikitext( table.concat(mats, '<br>') ):done()
		:tag('td'):attr('data-sort-value', tot_price):wikitext( currency(tot_price, 'coins', true) ):done()
	:done()
	
	if not no_intro then
		local onetime_str = 'N/A'
		if collection_data.reward.oneoff then
			onetime_str = '[['..collection_data.reward.oneoff..']]'
		end
		local every_str = ''
		if collection_data.reward.item then
			every_str = '[['..collection_data.reward.item..']]'
			if collection_data.reward.qty and collection_data.reward.qty ~= 1 then
				every_str = collection_data.reward.qty..' '..every_str
			end
			every_str = every_str .. ' and '
		end
		if collection_data.reward.Chronotes then
			every_str = every_str .. collection_data.reward.Chronotes..' [[chronote]]s'
		end
		if every_str == '' then
			every_str = 'N/A'
		end
		return string.format("[[File:Archaeology-icon.png|link=Archaeology]] [[Archaeology]] level: %s<br>One-time reward: %s<br>Every time reward: %s\n%s", collection_data.level, onetime_str, every_str, tostring(ret))
	end
	
	return tostring(ret)
end

return p
-- </nowiki>