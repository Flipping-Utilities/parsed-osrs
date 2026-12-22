local data = mw.loadData('Module:MS Data')

local lang = mw.getContentLanguage() -- Number format helper function.
function fnum(x)
    if type(x) == 'number' then return lang:formatNum(x) end
return x end

function plink(name, opts)
    local file = name.. '.png'
    local link = name
    local text = name
    if type(opts) == 'table' then
        if opts.txt then
            text = opts.txt
        end
        if opts.img then
            file = opts.img
        end
    end
    if text ~= '' then
        text = string.format(' [[%s|%s]]', link, text)
    end

    return string.format('<span class="inventory-image">[[File:%s|link=%s]]</span>%s', file, link, text)
end
function plinkp(name, img)
    return plink(name, {img = img, txt = ''})
end

local p = {}

-- Table for Mining levelling benefits (Crit chance).
function p.CritChance(frame) 
	local t = mw.html.create('table')
	t:addClass('wikitable')
	:tag('tr')
	:tag('th')  :wikitext('Rock')                   :attr('rowspan', 2) :done()
	:tag('th')  :wikitext('Critical hit chance')    :attr('colspan', 3) :done()
	:done()
	:tag('tr')
	:tag('th')  :wikitext(data.crit_chance_base * 100 ..'%')    :done()
	:tag('th')  :wikitext(data.crit_chances[1] * 100 ..'%')     :done()
	:tag('th')  :wikitext(data.crit_chances[2] * 100 ..'%')     :done()
	:done()
	
	for index,i in ipairs(data.rocks) do
	    if i.core == 1 then
		    t:tag('tr')
		    :tag('td')  :wikitext(i.img..' '..i.name)                                               :done()
		    :tag('td')  :wikitext(i.level)                          :css('text-align', 'center')    :done()
		    :tag('td')  :wikitext(i.crit_chance_level[1])           :css('text-align', 'center')    :done()
		    :tag('td')  :wikitext(i.crit_chance_level[2] or '-')    :css('text-align', 'center')    :done()
		    :done()
	    end
	end
	return t
end

-- Table for Mining levelling benefits (Crit bonus).
function p.CritBonus(frame)
	local t = mw.html.create('table')
	t:addClass('wikitable')
	:tag('tr')
	:tag('th')  :wikitext('Mining level')		:done()
	:tag('th')  :wikitext('Critical hit bonus') :done()
	:done()
	
	for i = 1,21,1 do
	    t:tag('tr')
	    :tag('td')  :wikitext(data.crit_bonus_level[i]) :css('text-align', 'center')    :done()
	    :tag('td')  :wikitext(data.crit_bonus[i])       :css('text-align', 'center')    :done()
	    :done()
	end
	return t
end

-- Creation table for glorious bars (masterwork)
function p.mwGlorious(frame)
	local t = mw.html.create('table')
	t:addClass('wikitable')
	:tag('tr')
		:tag('th')	:wikitext('Input')	:done()
		:tag('th')	:wikitext('Ticks')	:done()
		:tag('th')	:wikitext('Output')	:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext(plink('Immaculate alloy bar'))							:done()
		:tag('td')	:wikitext(data.mw_bar_fold)			:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('Partially folded alloy bar (0)')									:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('Partially folded alloy bar (X)')									:done()
		:tag('td')	:wikitext(data.mw_bar_fold)			:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('Partially folded alloy bar (X+1)')									:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('Partially folded alloy bar (0)')											:done()
		:tag('td')	:wikitext(fnum(data.mw_bar_fold * 1000))	:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('Partially folded alloy bar (1000)')										:done()
	:done()
		:tag('td')	:wikitext('Partially folded alloy bar (1000)')									:done()
		:tag('td')	:wikitext(data.mw_bar_fold)				:css('text-align', 'center')	:done()
		:tag('td')	:wikitext(plink('Glorious bar'))										:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Total')									:done()
		:tag('th')	:wikitext(fnum(data.mw_bar_glorious))				:done()
		:tag('th')	:wikitext((data.mw_bar_glorious/100)..' (minutes)')	:done()
	:done()
	return t
end

-- Creation table for immaculate alloy bars (masterwork)
function p.mwImmaculate1(frame)
	local conc_string = ""		-- String for the concentrated alloy bar ingredient list
	for index,i in ipairs(data.metals) do
		if i.mw_req == 1 then
			conc_string = conc_string..'1 '..i.img..' '..i.name..'<br>'
		end
	end
	local t = mw.html.create('table')
	t:addClass('wikitable')
	:tag('tr')
		:tag('th')	:wikitext('Input')				:done()
		:tag('th')	:wikitext('Ticks')				:done()
		:tag('th')	:wikitext('Output')				:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext(conc_string)													:done()
		:tag('td')	:wikitext(data.mw_bar_conc)		:css('text-align', 'center')			:done()
		:tag('td')	:wikitext('1 '..plink('Concentrated alloy bar'))						:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext(data.mw_bar_enr_ing..plink('Concentrated alloy bar')..'s')	:done()
		:tag('td')	:wikitext(data.mw_bar_enr)			:css('text-align', 'center')		:done()
		:tag('td')	:wikitext('1 '..plink('Enriched alloy bar'))							:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext(data.mw_bar_imm_ing..plink('Enriched alloy bar')..'s')		:done()
		:tag('td')	:wikitext(data.mw_bar_imm)			:css('text-align', 'center')		:done()
		:tag('td')	:wikitext('1 '..plink('Immaculate alloy bar'))							:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Total')									:done()
		:tag('th')	:wikitext('244')				:done()
		:tag('th')	:wikitext('2.44 (minutes)')	:done()
	:done()
	return t
end

-- Creation table for masterwork pieces
function p.mwPieces(frame)
	local t = mw.html.create('table')
	t:addClass('wikitable')
	:tag('tr')
		:tag('th')	:wikitext('Input')		:done()
		:tag('th')	:wikitext('Progress')	:done()
		:tag('th')	:wikitext('Output')		:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('1 '..plink('Glorious bar'))								:done()
		:tag('td')	:wikitext('10,000')					:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('1 '..plink('Masterwork melee plate'))					:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('1 '..plink('Masterwork melee plate'))					:done()
		:tag('td')	:wikitext('10,000')					:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('1 '..plink('Curved masterwork melee plate'))				:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('1 '..plink('Curved masterwork melee plate'))				:done()
		:tag('td')	:wikitext('10,000')					:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('1 '..plink('Untempered masterwork melee armour piece'))	:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('1 '..plink('Untempered masterwork melee armour piece'))	:done()
		:tag('td')	:wikitext('1,000')					:css('text-align', 'center')	:done()
		:tag('td')	:wikitext('1 '..plink('Masterwork melee armour piece'))				:done()
	:done()
	:tag('tr')
		:tag('td')	:wikitext('1 '..plink('Masterwork melee armour piece')..'<br>1 '..plink('Leather'))	:done()
		:tag('td')	:wikitext('1')					:css('text-align', 'center')		:done()
		:tag('td')	:wikitext('1 '..plink('Lined masterwork melee armour piece'))		:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Total')									:done()
		:tag('th')	:wikitext('31,001')				:done()
		:tag('th')	:wikitext('31 (minutes)')	:done()
	:done()
	return t
end

-- Table for burial sets
function p.BurialSets(frame)
	local t = mw.html.create('table')
	t:addClass('wikitable')
	:tag('tr')
		:tag('th')	:wikitext('Level')				:attr('rowspan', 2)		:done()
		:tag('th')	:wikitext('Metal')				:attr('rowspan', 2)		:done()
		:tag('th')	:wikitext('Upgrade level to<br>start burial smithing')	:attr('rowspan', 2)		:done()
		:tag('th')	:wikitext('Progress required')	:attr('rowspan', 2)		:done()
		:tag('th')	:wikitext('XP for individually<br>burying a set')	:attr('rowspan', 2)		:done()
		:tag('th')	:wikitext('XP per burial set')	:attr('colspan', 6)		:done()
	:done()
	:tag('tr')
		:tag('th')	:wikitext('Base')				:done()
		:tag('th')	:wikitext('Solemn Smith I')		:done()
		:tag('th')	:wikitext('Solemn Smith II')	:done()
		:tag('th')	:wikitext('Solemn Smith III')	:done()
		:tag('th')	:wikitext('Solemn Smith IV')	:done()
		:tag('th')	:wikitext('Solemn Smith V')		:done()
	:done()
	for index,i in ipairs(data.metals) do
		if i.burial == 1 then
			local progress = ((data.progress_mult[i.max] * i.progress)/ 2) * data.burial_set
			local base = (data.bar_mult[i.max] * i.xp) * data.burial_set
			local xp_mult = 1 + data.burial_set_xp
			local xp_base = base * xp_mult
			local solemn = {}
			for x = 1,5,1 do
			solemn[x] = base * (xp_mult + (0.01 * x))
			end
		t:tag('tr')
			:tag('td')	:wikitext(i.level)			:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(i.img..' '..i.name)								:done()
			:tag('td')	:wikitext('+'..i.max)	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(progress))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(base))	:css('text-align', 'center')		:done()
			:tag('td')	:wikitext(fnum(xp_base))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(solemn[1]))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(solemn[2]))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(solemn[3]))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(solemn[4]))	:css('text-align', 'center')	:done()
			:tag('td')	:wikitext(fnum(solemn[5]))	:css('text-align', 'center')	:done()
		:done()
		end
	end
	return t
end

return p