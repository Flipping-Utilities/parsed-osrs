local p = {}
local data = mw.loadData('Module:Skill calc/Archaeology/data')
local gemw = require('Module:Exchange')._price
local calcvalue = require('Module:Calcvalue')._get
local compcost = require('Module:Component costs')._price
local coins = require('Module:Currency')._amount
local commas = require('Module:Addcommas')._add
local sortedPairs = require('Module:TableTools').sortedPairsByValue
local arr = require('Module:Array')
local minmax = require('Module:MinMax')
local plinkt = require('Module:Plink')._plinkt
local plink = require('Module:Plink')._plink
require("Module:Mw.html extension")

function p.main()
	local all = mw.html.create('table')
	all:addClass('wikitable sticky-header sortable align-left-1'):css('text-align', 'right')
	:tag('tr')
		:tag('th'):attr('rowspan','2'):attr('colspan', '2'):wikitext('Collection or<br>Artefact'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Level'):done()
		:tag('th'):attr('rowspan','2'):wikitext('XP'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Materials cost'):done()
		:tag('th'):attr('colspan','4'):wikitext('Collector'):done()
		:tag('th'):attr('colspan','4'):wikitext('Museum donation bin'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Artefacts'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Profit/artefact'):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Chronotes'):done()
		:tag('th'):wikitext('Value (with extra)'):done()
		:tag('th'):wikitext('Profit'):done()
		:tag('th'):wikitext('Profit/XP'):done()
		:tag('th'):wikitext('Chronotes'):done()
		:tag('th'):wikitext('Value'):done()
		:tag('th'):wikitext('Profit'):done()
		:tag('th'):wikitext('Profit/XP'):done()
	:done()
	
	local art = mw.html.create('table')
	art:addClass('wikitable sticky-header sortable align-left-2'):css('text-align', 'right')
	:tag('tr')
		:tag('th'):attr('rowspan','2'):attr('colspan', '2'):wikitext('Artefact'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Level'):done()
		:tag('th'):attr('rowspan','2'):wikitext('XP'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Materials cost'):done()
		:tag('th'):attr('colspan','4'):wikitext('Collector'):done()
		:tag('th'):attr('colspan','4'):wikitext('Museum donation bin'):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Chronotes'):done()
		:tag('th'):wikitext('Value'):done()
		:tag('th'):wikitext('Profit'):done()
		:tag('th'):wikitext('Profit/XP'):done()
		:tag('th'):wikitext('Chronotes'):done()
		:tag('th'):wikitext('Value'):done()
		:tag('th'):wikitext('Profit'):done()
		:tag('th'):wikitext('Profit/XP'):done()
	:done()
	
	local col = mw.html.create('table')
	col:addClass('wikitable sticky-header sortable align-left-1'):css('text-align', 'right')
	:tag('tr')
		:tag('th'):wikitext('Collection'):done()
		:tag('th'):wikitext('Level'):done()
		:tag('th'):wikitext('XP'):done()
		:tag('th'):wikitext('Materials cost'):done()
		:tag('th'):wikitext('Chronotes'):done()
		:tag('th'):wikitext('Value (with extra)'):done()
		:tag('th'):wikitext('Profit'):done()
		:tag('th'):wikitext('Profit/XP'):done()
		:tag('th'):wikitext('Artefacts'):done()
		:tag('th'):wikitext('Profit/artefact')
	:done()
	
	local chroprice = gemw('Chronotes')
	local arts = {}
	
	for _, _, a in sortedPairs( data.artefacts, function(lhs, rhs) return lhs.level < rhs.level end ) do
		local totcost = 0
		for i,v in pairs(a.mats) do
			local found, cost = pcall(gemw, i)
			if not found then
				cost = 0
			end
			cost = cost * v
			totcost = totcost + cost
		end
		local cnotes = tonumber(a.chronotes) or 0
		local cnotesM = math.floor(cnotes * 0.4)
		local price = cnotes * chroprice
		local priceM = cnotesM * chroprice
		local profit = price - totcost
		local profitM = priceM - totcost
		local profxp = 0
		local profxpM = 0
		if tonumber(a.xp) then
			profxp = math.ceil( (profit/a.xp)*100 )/100
			profxpM = math.ceil( (profitM/a.xp)*100 )/100
		end
		local sortname = mw.ustring.gsub(a.name, '[^%a%d ]', '')
		
		arts[a.name] = { cost=totcost, cnotes=cnotes, level=a.level, xp=(a.xp or 1) }
		
		local row = mw.html.create('tr')
		row	:wikitext(plinkt(a.name, {sort = sortname})):css('text-align', 'left')
			:tag('td'):attr('data-sort-value',a.level):wikitext( a.level ):done()
			:tag('td'):attr('data-sort-value',a.xp):wikitext( commas(a.xp) ):done()
			:tag('td'):attr('data-sort-value',totcost):wikitext( coins(totcost,'coins') ):done()
			:tag('td'):attr('data-sort-value',cnotes):wikitext( commas(cnotes) ):done()
			:tag('td'):attr('data-sort-value',price):wikitext( coins(price,'coins') ):done()
			:tag('td'):attr('data-sort-value',profit):wikitext( coins(profit,'coins') ):done()
			:tag('td'):attr('data-sort-value',profxp):wikitext( coins(profxp,'coins') ):done()
			:tag('td'):attr('data-sort-value',cnotesM):wikitext( commas(cnotesM) ):done()
			:tag('td'):attr('data-sort-value',priceM):wikitext( coins(priceM,'coins') ):done()
			:tag('td'):attr('data-sort-value',profitM):wikitext( coins(profitM,'coins') ):done()
			:tag('td'):attr('data-sort-value',profxpM):wikitext( coins(profxpM,'coins') ):done()
		
		local rowstring = tostring(row)
		art:node(rowstring)
		if profit > 0 then
			row	:tag('td'):attr('data-sort-value','-1'):addClass('table-na nohighlight'):css('text-align', 'center'):wikitext( 'N/A' ):done()
				:tag('td'):attr('data-sort-value','-9999999999'):addClass('table-na nohighlight'):css('text-align', 'center'):wikitext( 'N/A' ):done()
	
			all:node(row)
		end
	end
	
	local function sortByMaxLevel(lhs, rhs)
		local _, lhsMaxLevel = arr.max_by(lhs.arts, function(x) return data.artefacts[x].level end )
		local _, rhsMaxLevel = arr.max_by(rhs.arts, function(x) return data.artefacts[x].level end )
		return lhsMaxLevel < rhsMaxLevel
	end
	
	for _, cnm, c in sortedPairs( data.collections, sortByMaxLevel ) do
		local totcost = 0
		local totcnotes = 0
		local totxp = 0
		local level = 1
		local artefacts = 0
		for _,a in ipairs(c.arts) do
			if arts[a] then
				artefacts = artefacts + 1
				totcost = totcost + arts[a].cost
				totcnotes = totcnotes + arts[a].cnotes
				totxp = totxp + arts[a].xp
				if tonumber(arts[a].level) and tonumber(arts[a].level) > level then
					level =  tonumber(arts[a].level)
				end
			end
		end
		
		if c.chronotes and tonumber(c.chronotes) then
			totcnotes = totcnotes + tonumber(c.chronotes)
		end
		
		local extraprice = 0
		if c.additional then
			for _,e in ipairs(c.additional) do
				local found, cval = pcall(calcvalue, e.item)
				if found then
					extraprice = extraprice + tonumber(e.qty) * cval
				end
			end
		end
		
		local price = totcnotes * chroprice + math.floor(extraprice+0.5)
		local profit = price - totcost
		local profxp = math.ceil( (profit/(tonumber(totxp)))*100 )/100
		local profarts = math.floor(profit/artefacts+0.5)
		local sortname = mw.ustring.gsub(cnm, '[^%a%d ]', '')
		
		if profit > 0 then
			all:tag('tr')
				:tag('td'):attr('colspan', '2'):attr('data-sort-value',sortname):wikitext( string.format('[[%s]]', cnm) ):done()
				:tag('td'):attr('data-sort-value',level):wikitext( level ):done()
				:tag('td'):attr('data-sort-value',totxp):wikitext( commas(totxp) ):done()
				:tag('td'):attr('data-sort-value',totcost):wikitext( coins(totcost,'coins') ):done()
				:tag('td'):attr('data-sort-value',totcnotes):wikitext( commas(totcnotes) ):done()
				:tag('td'):attr('data-sort-value',price):wikitext( coins(price,'coins') ):done()
				:tag('td'):attr('data-sort-value',profit):wikitext( coins(profit,'coins') ):done()
				:tag('td'):attr('data-sort-value',profxp):wikitext( coins(profxp,'coins') ):done()
				:tag('td'):attr('data-sort-value','-1'):addClass('table-na nohighlight'):css('text-align', 'center'):wikitext( 'N/A' ):done()
				:tag('td'):attr('data-sort-value','-1'):addClass('table-na nohighlight'):css('text-align', 'center'):wikitext( 'N/A' ):done()
				:tag('td'):attr('data-sort-value','-1'):addClass('table-na nohighlight'):css('text-align', 'center'):wikitext( 'N/A' ):done()
				:tag('td'):attr('data-sort-value','-9999999999'):addClass('table-na nohighlight'):css('text-align', 'center'):wikitext( 'N/A' ):done()
				:tag('td'):attr('data-sort-value',artefacts):wikitext( artefacts ):done()
				:tag('td'):attr('data-sort-value',profarts):wikitext( coins(profarts,'coins') ):done()
			:done()
		end
		
		col:tag('tr')
			:tag('td'):attr('data-sort-value',sortname):wikitext( string.format('[[%s]]', cnm) ):done()
			:tag('td'):attr('data-sort-value',level):wikitext( level ):done()
			:tag('td'):attr('data-sort-value',totxp):wikitext( commas(totxp) ):done()
			:tag('td'):attr('data-sort-value',totcost):wikitext( coins(totcost,'coins') ):done()
			:tag('td'):attr('data-sort-value',totcnotes):wikitext( commas(totcnotes) ):done()
			:tag('td'):attr('data-sort-value',price):wikitext( coins(price,'coins') ):done()
			:tag('td'):attr('data-sort-value',profit):wikitext( coins(profit,'coins') ):done()
			:tag('td'):attr('data-sort-value',profxp):wikitext( coins(profxp,'coins') ):done()
			:tag('td'):attr('data-sort-value',artefacts):wikitext( artefacts ):done()
			:tag('td'):attr('data-sort-value',profarts):wikitext( coins(profarts,'coins') ):done()
		:done()
	end
	
	return '==All profitable==\n' .. tostring(all) .. '\n==Artefacts==\n' .. tostring(art) .. '\n==Collections==\n' .. tostring(col)
end

function disassemblyCompVal()
	local compValsByCrate = {sm={},lg={},best={},listed={}}
	-- effective value when selling components by small or large crates, accounting for cost of auxiliary parts for making crates
	compValsByCrate.sm.classic=(gemw('Small crate (classic components)')-25*compcost('Padded parts')-1*compcost('Protective components'))/100
	compValsByCrate.lg.classic=(gemw('Large crate (classic components)')-100*compcost('Padded parts')-2*compcost('Protective components'))/1000
	compValsByCrate.sm.historic=(gemw('Small crate (historic components)')-25*compcost('Padded parts')-1*compcost('Protective components'))/100
	compValsByCrate.lg.historic=(gemw('Large crate (historic components)')-100*compcost('Padded parts')-2*compcost('Protective components'))/1000
	compValsByCrate.sm.timeworn=(gemw('Small crate (timeworn components)')-25*compcost('Padded parts')-1*compcost('Protective components'))/5
	compValsByCrate.lg.timeworn=(gemw('Large crate (timeworn components)')-100*compcost('Padded parts')-2*compcost('Protective components'))/25
	compValsByCrate.sm.vintage=(gemw('Small crate (vintage components)')-25*compcost('Padded parts')-1*compcost('Protective components'))/5
	compValsByCrate.lg.vintage=(gemw('Large crate (vintage components)')-100*compcost('Padded parts')-2*compcost('Protective components'))/25
	-- best effective value of components
	compValsByCrate.best.classic=math.max(compValsByCrate.sm.classic, compValsByCrate.lg.classic)
	compValsByCrate.best.historic=math.max(compValsByCrate.sm.historic, compValsByCrate.lg.historic)
	compValsByCrate.best.timeworn=math.max(compValsByCrate.sm.timeworn, compValsByCrate.lg.timeworn)
	compValsByCrate.best.vintage=math.max(compValsByCrate.sm.vintage, compValsByCrate.lg.vintage)
	-- listed value of components, based on buying and opening the cheaper crate
	compValsByCrate.listed.classic=compcost('classic components')
	compValsByCrate.listed.historic=compcost('historic components')
	compValsByCrate.listed.timeworn=compcost('timeworn components')
	compValsByCrate.listed.vintage=compcost('vintage components')
	
	-- Build a table for expected values based on artefact level, separated by different comp valuation types
	local artDisVal = {[1]={}, [71]={}, [91]={}, [111]={}}
	for _, valtype in ipairs({'sm','lg','best','listed'}) do
		artDisVal[1][valtype] = math.floor(0.8*20*compValsByCrate[valtype].historic + 0.18*5*compValsByCrate[valtype].classic + 0.01*compValsByCrate[valtype].timeworn + 0.01*compValsByCrate[valtype].vintage + 0.5)
		artDisVal[71][valtype] = math.floor(0.5*2*compValsByCrate[valtype].timeworn + 0.5*2*compValsByCrate[valtype].vintage + 0.5)
		artDisVal[91][valtype] = math.floor(0.5*4*compValsByCrate[valtype].timeworn + 0.5*4*compValsByCrate[valtype].vintage + 0.5)
		artDisVal[111][valtype] = math.floor(0.5*8*compValsByCrate[valtype].timeworn + 0.5*8*compValsByCrate[valtype].vintage + 0.5)
	end
	
	return artDisVal
end

function p.disassembly()
	local dis = mw.html.create('table')
	dis:addClass('wikitable sticky-header sortable align-left-2'):css('text-align', 'right')
	:tag('tr')
		:tag('th'):attr('rowspan','2'):attr('colspan', '2'):wikitext('Artefact'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Level'):done()
		:tag('th'):attr('rowspan','2'):wikitext('XP'):done()
		:tag('th'):attr('rowspan','2'):wikitext('Materials cost'):done()
		:tag('th'):attr('colspan','3'):wikitext('Disassembly'):done()
		:tag('th'):attr('colspan','2'):wikitext('Profit/artefact'):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Components value'):done()
		:tag('th'):wikitext('Selling small crates'):done()
		:tag('th'):wikitext('Selling large crates'):done()
		:tag('th'):wikitext('Profit (best price)'):done()
		:tag('th'):wikitext('Profit/XP (best price)'):done()
	:done()
	
	local artDisVal = disassemblyCompVal()
	
	for _, _, a in sortedPairs( data.artefacts, function(lhs, rhs) return lhs.level < rhs.level end ) do
		-- Ignore exceptional artefacts that don't disassemble, or don't give ancient comps for disassembly
		-- I think all of these exception either have digsite=="" or alignment=="" or "none"
		if (a.digsite ~= "") and (a.alignment ~= "") and (a.digsite:lower() ~= "none") and (a.alignment:lower() ~= "none") then
			
			local totcost = 0
			for i,v in pairs(a.mats) do
				local found, cost = pcall(gemw, i)
				if not found then
					cost = 0
				end
				cost = cost * v
				totcost = totcost + cost
			end
			local sortname = mw.ustring.gsub(a.name, '[^%a%d ]', '')
			
			local levelCutoff = 1
			if a.level < 71 then levelCutoff = 1
			elseif a.level < 91 then levelCutoff = 71
			elseif a.level < 111 then levelCutoff = 91
			else levelCutoff = 111 end
			
			local profitBest = artDisVal[levelCutoff]['best'] - totcost
			local profxpBest = math.ceil( (profitBest/(tonumber(a.xp)))*100 )/100
			
			dis:tag('tr')
				:wikitext(plinkt(a.name, {sort = sortname}))
				:tag('td'):attr('data-sort-value',a.level):wikitext( a.level ):done()
				:tag('td'):attr('data-sort-value',a.xp):wikitext( commas(a.xp) ):done()
				:tag('td'):attr('data-sort-value',totcost):wikitext( coins(totcost,'coins') ):done()
				:tag('td'):attr('data-sort-value',artDisVal[levelCutoff]['listed']):wikitext( coins(artDisVal[levelCutoff]['listed'],'coins') ):done()
				:tag('td'):attr('data-sort-value',artDisVal[levelCutoff]['sm']):wikitext( coins(artDisVal[levelCutoff]['sm'],'coins') ):done()
				:tag('td'):attr('data-sort-value',artDisVal[levelCutoff]['lg']):wikitext( coins(artDisVal[levelCutoff]['lg'],'coins') ):done()
				:tag('td'):attr('data-sort-value',profitBest):wikitext( coins(profitBest,'coins') ):done()
				:tag('td'):attr('data-sort-value',profxpBest):wikitext( coins(profxpBest,'coins') ):done()
			:done()
		end
	end	

	return '==Artefact disassembly==\n' .. tostring(dis)
end

function p.disassembly_by_hotspot()
	local dis = mw.html.create('table')
	dis:addClass('wikitable sticky-header sortable autosort=10,d align-left-1 align-left-4'):css('text-align', 'right')
	:tag('tr')
		:tag('th'):wikitext('Hotspot'):done()
		:tag('th'):wikitext('Level'):done()
		:tag('th'):wikitext('Hitpoints'):done()
		:tag('th'):wikitext('Artefacts'):done()
		:tag('th'):wikitext('XP'):done()
		:tag('th'):wikitext('Avg. material<br>cost'):done()
		:tag('th'):wikitext('Component<br>value'):done()
		:tag('th'):wikitext('Avg. profit<br>per artefact'):done()
		:tag('th'):wikitext('Avg. profit<br>per XP'):done()
		:tag('th'):wikitext('Avg. profit<br>per hitpoint'):done()
	:done()
	
	local artDisVal = disassemblyCompVal()
	
	for _, hname, h in sortedPairs( data.hotspots, function(lhs, rhs) return lhs.level < rhs.level end ) do
		local totcost = 0
		local artefactstr = ''
		local xp = 0
		local nrArtefacts = 0

		for _, t in ipairs(h.artefacts) do
			local name = t[1]:gsub(' ?%(damaged%)$', '')
			local a = data.artefacts[name]

			-- Ignore exceptional artefacts that don't disassemble, or don't give ancient comps for disassembly
			-- I think all of these exception either have digsite=="" or alignment=="" or "none"
			if (a.digsite == "") or (a.alignment == "") or (a.digsite:lower() == "none") or (a.alignment:lower() == "none") then
				totcost = -1
				break
			end
			
			nrArtefacts = nrArtefacts + 1
			artefactstr = artefactstr .. plink(t[1]) .. '<br>'
			xp = a.xp -- this is the same for all artefacts from a hotspot
			
			for i,v in pairs(a.mats) do
				local found, cost = pcall(gemw, i)
				if not found then
					cost = 0
				end
				cost = cost * v
				totcost = totcost + cost
			end
		end
		
		if totcost ~= -1 then
			local levelCutoff = 1
			if h.level < 71 then levelCutoff = 1
			elseif h.level < 91 then levelCutoff = 71
			elseif h.level < 111 then levelCutoff = 91
			else levelCutoff = 111 end

			local avgcost = totcost / nrArtefacts
			local compval = artDisVal[levelCutoff]['best']  -- slight error due to this being rounded already
			local profart = compval - avgcost
			local profxp = math.ceil(profart / xp * 100) / 100
			local profhp = h.hitpoints and math.ceil(profart / h.hitpoints * 100) / 100

			dis:tr()
				:td('[[' .. hname .. ']]')
				:td(h.level)
				:IF(h.hitpoints and h.hitpoints > 0)
					:td(h.hitpoints and h.hitpoints > 0 and commas(h.hitpoints) or nil)
				:ELSE()
					:na()
				:END()
				:td(artefactstr)
				:td(commas(xp))
				:td(coins(math.floor(avgcost + 0.5), 'coins'))
				:td(coins(compval, 'coins'))
				:td(coins(math.floor(profart + 0.5), 'coins'))
				:td(coins(profxp, 'coins'))
				:IF(h.hitpoints and h.hitpoints > 0)
					:td(h.hitpoints and h.hitpoints > 0 and coins(profhp, 'coins') or nil)
				:ELSE()
					:na()
				:END()
					
				
		end
	end	

	return tostring(dis:allDone())
end

return p