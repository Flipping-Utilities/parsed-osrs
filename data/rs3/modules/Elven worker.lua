local p = {}

local _data = {
	Amlodd = { icon = '[[File:Amlodd Clan.png|center|18px]]', level = 94, xp = 140, vos = 168 },
	Cadarn = { icon = '[[File:Cadarn Clan.png|center|18px]]', level = 93, xp = 135, vos = 162 },
	Crwys = { icon = '[[File:Crwys Clan.png|center|18px]]', level = 97, xp = 155, vos = 186 },
	Hefin = { icon = '[[File:Hefin Clan.png|center|18px]]', level = 96, xp = 150, vos = 180 },
	Iorwerth = { icon = '[[File:Iorwerth Clan.png|center|18px]]', level = 91, xp = 125, vos = 150 },
	Ithell = { icon = '[[File:Ithell Clan.png|center|18px]]', level = 92, xp = 130, vos = 156 },
	Meilyr = { icon = '[[File:Meilyr Clan.png|center|18px]]', level = 98, xp = 170, vos = 204 },
	Trahaearn = { icon = '[[File:Trahaearn Clan.png|center|18px]]', level = 95, xp = 145, vos = 174 },
}

function p.main(frame)
	local args = frame:getParent().args

	local vos
		if args.current == 'true' then
	    	vos = mw.text.split(args.vos, ',')
		else
	    	vos = {args.vos1, args.vos2}
	end
	
	local level = tonumber(args.level) or 1
	local boost = tostring(args.boost) == 'Yes'
	
	if level < 98 and boost then
		level = level + 4
		boost = true
	else
		boost = false
	end

	if level < 91 then
		return 'You do not have a high enough Thieving level to pickpocket any worker.'
	end

	local xptable = {}

	for w, v in pairs(_data) do
		if level >= v.level then
			local _add = {}
			_add.n = w
			_add.icon = v.icon
			_add.level = v.level
			if vos[1] == w or vos[2] == w then
				_add.xp = v.vos
				_add.vos = true
			else
				_add.xp = v.xp
			end
			table.insert(xptable,_add)
		end
	end

	table.sort(xptable, function(a,b) return a.xp > b.xp end)

	local ret = mw.html.create('table')
				:addClass('wikitable')
				:addClass('sortable')
				:tag('tr')
				    :tag('th')
				    :addClass('unsortable')
				        :wikitext('Icon')
				    :done()
					:tag('th')
					:addClass('unsortable')
						:wikitext('Clan')
					:done()
					:tag('th')
						:wikitext('Level')
					:done()
					:tag('th')
						:wikitext('XP')
					:done()
				:done()
	for _, v in ipairs(xptable) do
		local row = ret:tag('tr')

		if v.vos then
			row :addClass('table-bg-grey')
		end

		row	:tag('td')
		        :wikitext(v.icon)
		    :done()
		    :tag('td')
				:wikitext(v.n)
			:done()
			:tag('td')
				:wikitext(v.level)
			:done()
			:tag('td')
				:wikitext(v.xp)
			:done()
		:done()
	end

	ret:done()
	ret:wikitext('Highlights indicate the clan has the Voice of Seren in effect.')
	if boost then
		ret:wikitext('<br>To thieve from every clan listed, you will need the [[Abyssal lurker]]\'s scroll for its +4 thieving boost.')
	end

	return ret
end

return p