local p = {}

local rev_levels = {
	imp = 14,
	['goblin (level 16)'] = { 16, 'goblin#16|Revenant goblin (level 16)' },
	['goblin (level 19)'] = { 19, 'goblin#19|Revenant goblin (level 19)' },
	['goblin (level 22)'] = { 22, 'goblin#22|Revenant goblin (level 22)' },
	['goblin (level 28)'] = { 28, 'goblin#28|Revenant goblin (level 28)' },
	icefiend = 37,
	pyrefiend = 40,
	hobgoblin = 44,
	vampyre = 47,
	werewolf = 53,
	cyclops = 60,
	hellhound = 70,
	demon = 84,
	ork = 98,
	['dark beast'] = 112,
	knight = 119,
	dragon = 126
}

local rev_pet_num = {
	none = 0,
	imp = 1,
	goblin = 2,
	icefiend = 3,
	pyrefiend = 4,
	hobgoblin = 5,
	vampyre = 6,
	werewolf = 7,
	cyclops = 8,
	hellhound = 9,
	demon = 10,
	ork = 11,
	['dark beast'] = 12,
	knight = 13,
	dragon = 14,
	['show all'] = -1
}

local rev_order = {
	'imp',
	'goblin (level 16)',
	'goblin (level 19)',
	'goblin (level 22)',
	'goblin (level 28)',
	'icefiend',
	'pyrefiend',
	'hobgoblin',
	'vampyre',
	'werewolf',
	'cyclops',
	'hellhound',
	'demon',
	'ork',
	'dark beast',
	'knight',
	'dragon'
}


	
function getChance(rev, pets)
	local rev_level = rev_levels[rev] or rev_levels.imp
	local name = rev
	if type(rev_level) == 'table' then
		name = rev_level[2]
		rev_level = rev_level[1]
	end
	local base = (1+pets)*250
	local chance = math.floor(base * 150/rev_level)
	return name, rev_level, chance
end


function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	local rev = string.lower(args.rev or 'imp')
	local pets = rev_pet_num[string.lower(args.pet or '')] or 0
	
	if pets >= 14 then
		return 'Revenant dragon is the last revenant pet, and no more can be unlocked.'
	end
	
	if rev == 'all' then
		if pets == -1 then
			return makeAllAll(nil)
		end
		return makeAll(pets)
	end
	if pets == -1 then
		return makeAllAll(rev)
	end
	
	local name, rev_level, chance = getChance(rev, pets)
	
	local petsplural = 's'
	if pets == 1 then
		petsplural = ''
	end
	
	return string.format('Killing a [[revenant %s]], while owning %s pet%s already, has a 1/%s (%.4f%%) chance of dropping a revenant spirit.', name, pets, petsplural, chance, 100/chance)
end

function makeAll(pets)
	local ret = mw.html.create('table')
	
	ret:addClass('wikitable')
	:tag('tr')
		:tag('th')
			:wikitext('Revenant')
		:done()
		:tag('th')
			:wikitext('1/x chance')
		:done()
		:tag('th')
			:wikitext('% chance')
		:done()
	
	for i,v in ipairs(rev_order) do
		local name, rev_level, chance = getChance(v, pets)
		ret:tag('tr')
			:tag('td')
				:wikitext(string.format('[[Revenant %s]]', name))
			:done()
			:tag('td')
				:wikitext('1/'..chance)
			:done()
			:tag('td')
				:wikitext(string.format('%.4f%%', 100/chance))
			:done()
	end
	
	return string.format('The chance of obtaining a revenant spirit from each revenant, with %s pets already, is:\n%s', pets, tostring(ret))
end

function makeAllAll(rev)
	local ret = mw.html.create('table')
	
	ret:addClass('wikitable')
		:tag('th')
			:attr('rowspan',2)
			:wikitext('Revenant')
		:done()
		:tag('th')
			:attr('colspan',14)
			:wikitext('Number of pets already owned')
		:done()
	local header = ret:tag('tr')
	for i=0,13,1 do
		header:tag('th')
			:wikitext(i)
		:done()
	end
	local name, rev_level, chance
	for i,v in ipairs(rev_order) do
		if not (rev and v ~= rev) then
			local tr = ret:tag('tr')
			name, rev_level, chance = getChance(v, 0)
			tr:tag('td'):wikitext(string.format('[[Revenant %s]]', name))
			for pets=0,13,1 do
				name, rev_level, chance = getChance(v, pets)
				tr:tag('td')
						:wikitext('1/'..chance)
						:attr('title', string.format('%.4f%%', 100/chance))
					:done()
			end
		end
	end
	if rev then
		return string.format('The chance of obtaining a revenant spirit from a [[revenant %s]], for each number of pets already owned, is as follows (hover for percentage).\n%s', name, tostring(ret))
	end
	return string.format('The chance of obtaining a revenant spirit from each revenant, for each number of pets already owned, is as follows (hover for percentage).\n%s', tostring(ret))
end

return p