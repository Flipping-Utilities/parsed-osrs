require('strict')
require('Module:Mw.html extension')
local yn = require('Module:Yesno')
local lang = mw.getContentLanguage()

local p = {}

function p.main(frame)
	local args = frame.args
	local no_output = yn(args[1] or args.no_output)
	
	local params = p._main(frame)
	
	if not no_output then
		return mw.jsonEncode(params,mw.text.JSON_PRETTY)
	end

end

function p._main(frame)
	local args = frame.args
	local params = {}
	
	-- counting components
	local query =
[=[
{{#dpl:
|uses=Template:Infobox Material
|namespace=main
}}]=]
	local result = frame:preprocess(query)
	local _, number = mw.ustring.gsub(result,'<li>','')
	params.count_components = number
	
	local query =
[=[
{{#dpl:
|uses=Template:Infobox Material
|include={Infobox Material}:rarity
|includematch = 'Ancient'
|namespace=main
}}]=]
	local result = frame:preprocess(query)
	local _, number = mw.ustring.gsub(result,'Ancient','')
	params.count_ancient = number
	
	local query =
[=[
{{#dpl:
|uses=Template:Infobox Material
|include={Infobox Material}:rarity
|includematch = 'Other'
|namespace=main
}}]=]
	local result = frame:preprocess(query)
	local _, number = mw.ustring.gsub(result,'Other','')
	params.count_other = number
	
	-- available components
	params.N_ancient = params.count_components - params.count_other
	params.N_non_ancient = params.count_components - params.count_ancient - params.count_other
	
	--gizmo size and types
	params.size_ancient = 9
	params.types_ancient = 3
	params.size_non_ancient = 5
	params.types_non_ancient = 3
	
	--level ranges
	params.naive_level = 137
	params.level = math.floor(params.naive_level/2)+1
	params.reduction_level = ('%.2f'):format(100 - 100 * params.level / params.naive_level)
	
	-- naive approach
	params.naive_ancient = params.N_ancient ^ params.size_ancient
	params.naive_non_ancient = params.N_non_ancient ^ params.size_non_ancient
	params.naive = ( params.naive_ancient * params.types_ancient + params.naive_non_ancient * params.types_non_ancient ) * params.naive_level
	
	-- oh boy its combinatorics time!
	local function perm(a,b)
		if a<b then
			return nil
		elseif a==b then
			return 1
		else
			return a * perm(a-1,b)
		end
	end

	local function fact(a)
		return perm(a,0)
	end
	
	--non-ancient
	params.non_ancient = {}
	params.total_non_ancient = 0
	for N=1,params.size_non_ancient do
		params.non_ancient[N] = {}
		params.non_ancient[N].components = N
		params.non_ancient[N].permutations = perm(params.N_non_ancient,params.N_non_ancient-N)
		params.non_ancient[N].quantities = perm(params.size_non_ancient,params.size_non_ancient-N)/fact(N)
		params.total_non_ancient = params.total_non_ancient + params.non_ancient[N].permutations * params.non_ancient[N].quantities
		params.non_ancient[N].cumulative = params.total_non_ancient
	end
	params.reduction_non_ancient = ('%.2f'):format(100 - 100 * params.total_non_ancient / params.naive_non_ancient)
	
	--ancient
	params.ancient = {}
	params.total_ancient = 0
	for N=1,params.size_ancient do
		params.ancient[N] = {}
		params.ancient[N].components = N
		params.ancient[N].permutations = perm(params.N_ancient,params.N_ancient-N)
		params.ancient[N].quantities = perm(params.size_ancient,params.size_ancient-N)/fact(N)
		params.total_ancient = params.total_ancient + params.ancient[N].permutations * params.ancient[N].quantities
		params.ancient[N].cumulative = params.total_ancient
	end
	params.reduction_ancient = ('%.2f'):format(100 - 100 * params.total_ancient / params.naive_ancient)
	
	-- total
	params.total = ( params.total_ancient * params.types_ancient + params.total_non_ancient * params.types_non_ancient ) * params.level
	
	--define all parameters as wikitext variables
	local vardefines = ''
	for key,value in pairs(params) do
		if type(value)=='number' then
			vardefines = ('%s{{#vardefine:%s|%s}}'):format(vardefines,key,lang:formatNum(value))
		elseif type(value)=='string' then
			vardefines = ('%s{{#vardefine:%s|%s}}'):format(vardefines,key,value)
		end
	end
	frame:preprocess(vardefines)
	
	return params

end

function p.display_table(frame)
	local args = frame.args
	local ancient = yn(args[1] or args.ancient)
	local params = p._main(frame)
	
	return p._display_table(params,ancient)
	
end

function p._display_table(params,ancient)
	
	local captiontext = 'Ancient gizmo shell, component combinatorics'
	local items = params.ancient
	if not ancient then
		captiontext = 'Non-ancient gizmo shell, component combinatorics'
		items = params.non_ancient
	end
	
	local tab = mw.html.create('table')
		:addClass('wikitable')
		:tag('caption')
			:wikitext(captiontext)
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Number of<br>different components')
			:done()
			:tag('th')
				:wikitext('Number of choices<br>for which components')
			:done()
			:tag('th')
				:wikitext('Number of choices<br>for component quantity')
			:done()
			:tag('th')
				:wikitext('Total for this number<br>of different components')
			:done()
			:tag('th')
				:wikitext('Cumulative<br>total')
			:done()
		:done()
		
	for _,item in ipairs(items) do 
		tab:tag('tr')
			:tag('td')
				:attr('align','center')
				:wikitext(item.components)
			:done()
			:tag('td')
				:attr('align','right')
				:wikitext(lang:formatNum(item.permutations))
			:done()
			:tag('td')
				:attr('align','right')
				:wikitext(lang:formatNum(item.quantities))
			:done()
			:tag('td')
				:attr('align','right')
				:wikitext(lang:formatNum(item.permutations*item.quantities))
			:done()
			:tag('td')
				:attr('align','right')
				:wikitext(lang:formatNum(item.cumulative))
			:done()
		:done()
	end
	tab:done()
	
	return tab
	
end

function p.display_result(frame)
	local args = frame.args
	local params = p._main(frame)
	
	return p._display_result(params)
	
end

function p._display_result(params)
	
	local captiontext = 'Total combinatorics for maximum different components'
	local ancient = params.ancient
	local non_ancient = params.non_ancient
	
	local tab = mw.html.create('table')
		:addClass('wikitable')
		:tag('caption')
			:wikitext(captiontext)
		:done()
		:tag('tr')
			:tag('th')
				:wikitext('Maximum number of<br>different components')
			:done()
			:tag('th')
				:wikitext('Total gizmo possibilities<br>(excl. ancient)')
			:done()
			:tag('th')
				:wikitext('Total gizmo possibilities<br>(incl. ancient)')
			:done()
		:done()
		
	for i,_ in ipairs(ancient) do 
		
		local excl_ancient = ( (non_ancient[i] and non_ancient[i].cumulative or 0) * params.types_non_ancient ) * params.level
		local incl_ancient = ( (ancient[i] and ancient[i].cumulative or 0) * params.types_ancient + (non_ancient[i] and non_ancient[i].cumulative or 0) * params.types_non_ancient ) * params.level
		
		tab:tag('tr')
			:tag('td')
				:attr('align','center')
				:wikitext(i)
			:done()
			:tag('td')
				:attr('align','right')
				:addClassIf(excl_ancient<=0,'table-na')
				:wikitextIf(excl_ancient<=0,'-')
				:wikitextIf(excl_ancient>0,lang:formatNum(excl_ancient))
			:done()
			:tag('td')
				:attr('align','right')
				:addClassIf(incl_ancient<=0,'table-na')
				:wikitextIf(incl_ancient<=0,'-')
				:wikitextIf(incl_ancient>0,lang:formatNum(incl_ancient))
			:done()
		:done()
	end
	tab:done()
	
	return tab
	
end

return p