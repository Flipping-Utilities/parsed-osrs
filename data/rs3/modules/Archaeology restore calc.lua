-- <nowiki>
local p = {}
local data = mw.loadData('Module:Skill calc/Archaeology/data')
local gemw = require('Module:Exchange')._price
local coins = require('Module:Currency')._amount
local curimg = require('Module:Currency Image')
local commas = require('Module:Addcommas')._add

function p.main(frame)
	local args = frame:getParent().args
	local method = args.method or 'Artefacts'

	local outfit_bonus = 1
	if (args.outfit ~= nil) then
		if tonumber(args.outfit) == 5 then
			outfit_bonus = 1.06
		elseif tonumber(args.outfit) then
			outfit_bonus = 1 + ( tonumber(args.outfit)/100 )
		end
	end

	local matT = mw.html.create('table')
	matT:addClass('wikitable sortable')
	:tag('tr')
		:tag('th'):wikitext('Material'):done()
		:tag('th'):wikitext('Number'):done()
		:tag('th'):wikitext('Cost/Material'):done()
		:tag('th'):wikitext('Cost'):done()
	:done()

	local artT = mw.html.create('table')
	artT:addClass('wikitable sortable')
	:tag('tr')
		:tag('th'):wikitext('Artefact'):done()
		:tag('th'):wikitext('Number'):done()
		:tag('th'):wikitext('Base XP/Artefact'):done()
		:tag('th'):wikitext('Total XP<br>(w bonuses)'):done()
		:tag('th'):wikitext('Chronotes'):done()
		:tag('th'):wikitext('GE Value<br>(chronotes)'):done()
	:done()

	local artefs = {}
	local colcnotes = 0
	if method == 'Collections' then
		local colnum = tonumber(args.numcols) or 1
		for i=1,colnum do
			local collect = args['col'..i] or 'Armadylean I '
			local amt = args['col'..i..'amt']
			if data.collections[collect] then
				for _,j in ipairs(data.collections[collect].arts) do
					table.insert(artefs, {name=j, amt=amt})
				end
				if data.collections[collect].chronotes and tonumber(data.collections[collect].chronotes) then
					local  cnotes = tonumber(amt) or 1
					cnotes = cnotes * tonumber(data.collections[collect].chronotes)
					colcnotes = colcnotes + cnotes
				end
			end
		end
	else
		local artnum = tonumber(args.numarts) or 1
		for i=1,artnum do
			local artef = args['art'..i]
			local amt = args['art'..i..'amt']
			table.insert(artefs, {name=artef, amt=amt})
		end
	end

	local cnoteprice = gemw('Chronotes')

	local totxp = 0
	local totcnotes = 0
	local mats = {}
	for _,i in ipairs(artefs) do
		local artef = i.name
		local amt = i.amt

		local artinf = false
		if data.artefacts[artef] then
			artinf = data.artefacts[artef]
		else
			for _,v in pairs(data.artefacts) do
				if v.alias == artef then
					artinf = v
					break
				end
			end
		end

		if artinf then
			local xpe = artinf.xp or 0
			local xp = (xpe * amt) * outfit_bonus
			xp = math.floor(xp * 10)/10
			totxp = totxp + xp
			local sortname = mw.ustring.gsub(artinf.name, '[^%a%d ]', '')
			local cnotes = 0
			if artinf.chronotes then
				cnotes = artinf.chronotes * amt
			end
			local cnoteval = cnotes * cnoteprice
			totcnotes = totcnotes + cnotes
			artT:tag('tr')
				:tag('td'):attr('data-sort-value',sortname)
				:wikitext( string.format('[[File:%s.png|link=%s]] [[%s]]', artinf.name, artinf.name, artinf.name) ):done()
				:tag('td'):attr('data-sort-value',amt):wikitext( commas(amt) ):done()
				:tag('td'):attr('data-sort-value',xpe):wikitext( commas(xpe) ):done()
				:tag('td'):attr('data-sort-value',xp):wikitext( commas(xp) ):done()
				:tag('td'):attr('data-sort-value', cnotes)
				:wikitext( '[[File:'..curimg('chronotes', cnotes)..'|link=]] '..commas(cnotes) ):done()
				:tag('td'):attr('data-sort-value', cnoteval):wikitext( coins(cnoteval,'coins') ):done()
			:done()

			for j,k in pairs(artinf.mats) do
				if not string.find(j, 'damage') then
					if mats[j] then
						mats[j] = mats[j] + k * amt
					else
						mats[j] = k * amt
					end
				end
			end
		end
	end

	local totcnoteval = totcnotes * cnoteprice
	local total_value = totcnoteval
	artT:tag('tr')
		:addClass('sortbottom')
		:tag('th'):attr('colspan','3'):wikitext('Totals'):done()
		:tag('td'):wikitext( commas(totxp) ):done()
		:tag('td'):wikitext( '[[File:'..curimg('chronotes', totcnotes)..'|link=]] '..commas(totcnotes) ):done()
		:tag('td'):wikitext( coins(totcnoteval,'coins') ):done()
	:done()

	if colcnotes > 0 then
		local colval = colcnotes * cnoteprice
		local gtot = colcnotes + totcnotes
		local gtotval = gtot * cnoteprice
		total_value = gtotval
		artT:tag('tr')
			:addClass('sortbottom')
			:tag('td'):attr('colspan','4'):css('text-align','right'):wikitext('Chronotes from completing collections'):done()
			:tag('td'):wikitext( '[[File:'..curimg('chronotes', colcnotes)..'|link=]] '..commas(colcnotes) ):done()
			:tag('td'):wikitext( coins(colval,'coins') ):done()
		:done()
		:tag('tr')
			:addClass('sortbottom')
			:tag('th'):attr('colspan','4'):wikitext('Total chronotes with collections'):done()
			:tag('td'):wikitext( '[[File:'..curimg('chronotes', gtot)..'|link=]] '..commas(gtot) ):done()
			:tag('td'):wikitext( coins(gtotval,'coins') ):done()
		:done()
	end

	local totcost = 0
	for j,k in pairs(mats) do
		local found, price = pcall(gemw, j)
		if not found then
			price = 0
		end
		local totprice = price * k
		totcost = totcost + totprice
		local sortname = mw.ustring.gsub(j, '[^%a%d ]', '')
		local row = matT:tag('tr')
		row	:tag('td'):attr('data-sort-value', sortname)
			:wikitext( string.format('[[File:%s.png|link=%s]] [[%s]]', j,j,j) ):done()
			:tag('td'):attr('data-sort-value', k):wikitext( commas(k) ):done()

		if price > 0 then
			row:tag('td'):attr('data-sort-value', price):wikitext( coins(price,'coins') ):done()
			:tag('td'):attr('data-sort-value', totprice):wikitext( coins(totprice,'coins') ):done()
		else
			row:tag('td'):attr('data-sort-value', '0'):wikitext( '-' ):done()
			:tag('td'):attr('data-sort-value', '0'):wikitext( '-' ):done()
		end
		row:done()
	end

	matT:tag('tr')
		:addClass('sortbottom')
		:tag('th'):attr('colspan','3'):wikitext('Total cost'):done()
		:tag('td'):wikitext( coins(totcost,'coins') ):done()
	:done()

	local profit = total_value - totcost
	local valxp = math.ceil( (total_value / totxp)*100 )/100
	local costxp = math.ceil( (totcost / totxp)*100 )/100
	local profxp = math.ceil( (profit / totxp)*100 )/100
	local totT = mw.html.create('table')
	totT:addClass('wikitable')
	:tag('tr')
		:tag('th'):attr('colspan', 3):wikitext('Grand totals'):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Total XP'):done()
		:tag('td'):wikitext( commas(totxp) ):done()
		:tag('th'):wikitext('per XP'):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Total chronote value'):done()
		:tag('td'):wikitext( coins(total_value,'coins') ):done()
		:tag('td'):wikitext( coins(valxp,'coins') ):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Total material cost'):done()
		:tag('td'):wikitext( coins(totcost,'coins') ):done()
		:tag('td'):wikitext( coins(costxp,'coins') ):done()
	:done()
	:tag('tr')
		:tag('th'):wikitext('Total profit/loss'):done()
		:tag('td'):wikitext( coins(profit,'coins') ):done()
		:tag('td'):wikitext( coins(profxp,'coins') ):done()
	:done()

	return tostring(totT) .. tostring(artT) .. tostring(matT)
end

function p.listArtefactsFormRange()
	local arts = {};
	for name, artinf in pairs(data.artefacts) do
		local key = artinf.alias or name;
		table.insert(arts, key);
	end
	table.sort(arts);
	return "None," .. table.concat(arts, ",");
end

function p.listCollectionsFormRange()
	local collections = {};
	for name, _ in pairs(data.collections) do
		table.insert(collections, name);
	end
	table.sort(collections);
	return "None," .. table.concat(collections, ",");
end

return p
-- </nowiki>