-- <pre>

local p = {}

local pics = {
	agility = {image='Dojo Mojo pet detail',link='Dojo Mojo'},
	archaeology = {image='Archie pet detail',link='Archie'},
	attack = {image='Sifu pet detail',link='Sifu'},
	constitution = {image='Morty pet detail',link='Morty'},
	construction = {image='Baby Yaga\'s House pet detail',link='Baby Yaga\'s House'},
	cooking = {image='Ramsay pet detail',link='Ramsay'},
	crafting = {image='Gemi pet detail',link='Gemi'},
	defence = {image='Wallace pet detail',link='Wallace'},
	divination = {image='Willow pet detail',link='Willow'},
	dungeoneering = {image='Gordie pet detail',link='Gordie'},
	farming = {image='Brains pet detail',link='Brains'},
	firemaking = {image='Bernie pet detail',link='Bernie'},
	fishing = {image='Bubbles pet detail',link='Bubbles'},
	fletching = {image='Flo pet detail',link='Flo'},
	herblore = {image='Herbert pet detail',link='Herbert'},
	hunter = {image='Ace pet detail',link='Ace'},
	invention = {image='Malcolm pet detail',link='Malcolm'},
	magic = {image='Newton pet detail',link='Newton'},
	mining = {image='Rocky pet detail',link='Rocky'},
	necromancy = {image='Omen pet detail',link='Omen'},
	prayer = {image='Ghostly pet detail',link='Ghostly'},
	ranged = {image='Sparky pet detail',link='Sparky'},
	runecrafting = {image='Rue pet detail',link='Rue'},
	slayer = {image='Crabbe pet detail',link='Crabbe'},
	smithing = {image='Smithy pet detail',link='Smithy'},
	strength = {image='Kangali pet detail',link='Kangali'},
	summoning = {image='Shamini pet detail',link='Shamini'},
	thieving = {image='Ralph pet detail',link='Ralph'},
	woodcutting = {image='Woody pet detail',link='Woody'}
}

function p.main(frame)
	local args = frame:getParent().args
	local skill = args[1] or ''

	return p._main(skill)
end

function p._main(skill)
	local file
	if type(skill) == 'string' and pics[skill:lower()] then
		file = pics[skill:lower()]
	end
	
	local ret
	if file then
		ret = '[[File:'..file.image..'.png|35x35px|link='..(file.link or '')..'|alt='..(file.link or '')..']]'
	else
		ret = '[[File:Statistics.png|link=Skilling pets]]'
	end
	
	return ret
end

return p