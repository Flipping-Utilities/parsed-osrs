local p = {}

p.Bar = {
	{name = 'Bronze',       level = 1,  xp = 65},
	{name = 'Iron',         level = 10, xp = 100},
	{name = 'Steel',        level = 20, xp = 130},
	{name = 'Mithril',      level = 30, xp = 165},
	{name = 'Adamant',      level = 40, xp = 200},
	{name = 'Rune',         level = 50, xp = 230},
	{name = 'Orikalkum',    level = 60, xp = 265},
	{name = 'Necronium',    level = 70, xp = 330},
	{name = 'Bane',         level = 80, xp = 400},
	{name = 'Elder rune',   level = 90, xp = 530},
}
p.Bar_hr = 852

p.Memory = {
	{name = "Pale",			level = 1,  xp = 18.2},
	{name = "Flickering",	level = 10, xp = 27.5},
	{name = "Bright",		level = 20, xp = 35.0},
	{name = "Glowing",		level = 30, xp = 50.0},
	{name = "Sparkling",	level = 40, xp = 85.0},
	{name = "Gleaming",		level = 50, xp = 135.0},
	{name = "Vibrant",		level = 60, xp = 175.0},
	{name = "Lustrous",		level = 70, xp = 225.0},
	{name = "Elder",		level = 85, xp = 237.5}, -- The elder protean is level 85 even though the regular elder colony is level 75
	{name = "Brilliant",	level = 80, xp = 250.0},
	{name = "Radiant",		level = 85, xp = 270.0},
	{name = "Luminous",		level = 90, xp = 300.0},
	{name = "Incandescent",	level = 95, xp = 320.0}
}
p.Memory_hr = 857
p.Boon = 1.1

p.Cog = {
	{level = 1,  xp = 108},
	{level = 21, xp = 180},
	{level = 41, xp = 234},
	{level = 46, xp = 288},
	{level = 61, xp = 288},
	{level = 81, xp = 360},
	{level = 101, xp = 432}
}
p.Cog_hr = 850

p.Logs = {}
p.Logs.Fletch = {
	{level = 1,  xp = 18},
	{level = 10, xp = 37},
	{level = 20, xp = 61},
	{level = 25, xp = 92},
	{level = 35, xp = 111},
	{level = 40, xp = 138},
	{level = 50, xp = 167},
	{level = 55, xp = 194},
	{level = 65, xp = 225},
	{level = 70, xp = 250},
	{level = 80, xp = 278},
	{level = 85, xp = 305},
	{level = 90, xp = 337},
	{level = 95, xp = 388}
}
p.Logs_Fletch_hr = 750

p.Trap = {
	Bird_snare = {
		{name = "Crimson swift",    level = 1,  xp = 20  },
		{name = "Golden warbler",   level = 5,  xp = 39  },
		{name = "Copper longtail",  level = 9,  xp = 34  },
		{name = "Cerulean twitch",  level = 11, xp = 56  },
		{name = "Tropical wagtail", level = 19, xp = 170 },
		{name = "Wimpy bird",       level = 39, xp = 167 }
	}, Box_trap = {
		{name = "Ferret",                 level = 27, xp = 115.2 },
		{name = "Gecko",                  level = 27, xp = 100   },
		{name = "Raccoon",                level = 27, xp = 100   },
		{name = "Monkey",                 level = 27, xp = 100   },
		{name = "Cobalt skillchompa",     level = 27, xp = 121   },
		{name = "Viridian skillchompa",   level = 46, xp = 176   },
		{name = "Platypus",               level = 48, xp = 205   },
		{name = "Chinchompa",             level = 53, xp = 198.4 },
		{name = "Carnivorous chinchompa", level = 63, xp = 230.5 },
		{name = "Pawya",                  level = 66, xp = 400   },
		{name = "Azure skillchompa",      level = 68, xp = 199   },
		{name = "Polar kebbit",           level = 70, xp = 300, location = "Polar kebbit portal"},
		{name = "Grenwall",               level = 77, xp = 726   },
		{name = "Crimson skillchompa",    level = 89, xp = 309   },
		{name = "Crystal skillchompa",    level = 97, xp = 410   }
	}, Marasamaw_plant = {
		{name = "Common jadinko",      level = 70,  xp = 200 , location = "Herblore Habitat"},
		{name = "Igneous jadinko",     level = 74,  xp = 500 , location = "Herblore Habitat"},
		{name = "Cannibal jadinko",    level = 75,  xp = 510 , location = "Herblore Habitat"},
		{name = "Aquatic jadinko",     level = 76,  xp = 570 , location = "Herblore Habitat"},
		{name = "Amphibious jadinko",  level = 77,  xp = 450 , location = "Herblore Habitat"},
		{name = "Carrion jadinko",     level = 78,  xp = 635 , location = "Herblore Habitat"},
		{name = "Draconic jadinko",    level = 80,  xp = 554 , location = "Herblore Habitat"},
		{name = "Saradomin jadinko",   level = 81,  xp = 453 , location = "Herblore Habitat"},
		{name = "Guthix jadinko",      level = 81,  xp = 453 , location = "Herblore Habitat"},
		{name = "Zamorak jadinko",     level = 81,  xp = 453 , location = "Herblore Habitat"},
		{name = "Shadow jadinko",      level = 81,  xp = 473 , location = "Anachronia"},
		{name = "Diseased jadinko",    level = 88,  xp = 500 , location = "Anachronia"},
		{name = "Camouflaged jadinko", level = 89,  xp = 515 , location = "Anachronia"}
	}
}

p.Shake = {
	{name = "Protean attack", level = 1, xp = 64},
	{name = "Protean strength", level = 12, xp = 104},
	{name = "Protean restore", level = 26, xp = 176},
	{name = "Protean prayer", level = 38, xp = 232},
	{name = "Protean super strength", level = 55, xp = 328},
	{name = "Protean super restore", level = 63, xp = 368},
	{name = "Protean super ranging", level = 72, xp = 424},
	{name = "Protean saradomin brew", level = 81, xp = 480},
	{name = "Protean extreme attack", level = 88, xp = 600},
	{name = "Protean overload", level = 99, xp = 720},
	{name = "Protean elder overload", level = 107, xp = 840},
	{name = "Protean powerburst of feats", level = 118, xp = 960}
}
p.Shake_hr = 750

p.Essence = {
	{altar = "Air", level = 1, xp = 25, members = false},
	{altar = "Mind", level = 1, xp = 25, members = false},
	{altar = "Spirit", level = 1, xp = 25, members = true},
	{altar = "Water", level = 5, xp = 30, members = false},
	{altar = "Earth", level = 9, xp = 35, members = false},
	{altar = "Fire", level = 14, xp = 45, members = false},
	{altar = "Body", level = 20, xp = 55, members = false},
	{altar = "Bone", level = 20, xp = 55, members = true},
	{altar = "Cosmic", level = 27, xp = 70, members = true},
	{altar = "Chaos", level = 35, xp = 100, members = true},
	{altar = "Astral", level = 40, xp = 130, members = true},
	{altar = "Flesh", level = 40, xp = 130, members = true},
	{altar = "Nature", level = 44, xp = 160, members = true},
	{altar = "Law", level = 54, xp = 190, members = true},
	{altar = "Miasma", level = 60, xp = 210, members = true},
	{altar = "Death", level = 65, xp = 230, members = true},
	{altar = "Blood", level = 77, xp = 500, members = true},
	{altar = "Soul", level = 90, xp = 700, members = true}
}
p.Essence_hr = 750

p.Protein = {
	{food = "Protean shrimp", level = 1, xp = 65},
	{food = "Protean trout", level = 15, xp = 165},
	{food = "Protean salmon", level = 28, xp = 210},
	{food = "Protean lobster", level = 40, xp = 250},
	{food = "Protean monkfish", level = 63, xp = 300},
	{food = "Protean shark", level = 80, xp = 360},
	{food = "Protean rocktail", level = 93, xp = 500}
}
p.Protein_hr = 750

p.Plank = {
	{name = "Crude protean chair", level = 1, xp = 20},
	{name = "Protean larder", level = 10, xp = 35},
	{name = "Protean rocking chair", level = 20, xp = 50},
	{name = "Protean shelves", level = 30, xp = 70},
	{name = "Protean bookcase", level = 40, xp = 95},
	{name = "Protean table", level = 50, xp = 140},
	{name = "Protean dresser", level = 60, xp = 180},
	{name = "Protean cape rack", level = 70, xp = 230},
	{name = "Protean fancy dress box", level = 80, xp = 280},
	{name = "Protean toy box", level = 90, xp = 340},
}
p.Plank_hr = 750

p.Hide = {
	xp = {
		-- 1 to 10
		29.8, 32.2, 34.7, 37.0, 39.5, 42.0, 44.4, 46.9, 49.3, 51.8,
		
		-- 11 to 20
		54.3, 56.6, 59.1, 61.5, 64.0, 66.5, 68.8, 71.3, 73.7, 76.2,
		
		-- 21 to 30
		78.7, 81.1, 83.6, 85.9, 88.4, 90.9, 93.3, 95.8, 98.1, 100.6,
		
		-- 31 to 40
		103.0, 105.5, 108.0, 110.4, 112.9, 115.2, 117.7, 120.2, 122.6, 125.1,
		
		-- 41 to 50
		127.5, 130.0, 132.5, 134.8, 137.3, 139.7, 142.2, 144.7, 147.0, 149.5,
		
		-- 51 to 60
		151.9, 154.4, 156.8, 159.3, 161.8, 164.1, 166.6, 169.0, 171.5, 174.0,
		
		-- 61 to 70
		176.3, 178.8, 181.2, 183.7, 186.2, 188.6, 191.1, 193.4, 195.9, 198.4,
		
		-- 71 to 80
		200.8, 203.3, 205.6, 208.1, 210.5, 213.0, 215.5, 217.9, 220.4, 267.2,
		
		-- 81 to 90
		270.2, 273.2, 276.1, 279.1, 281.9, 285.0, 287.9, 290.8, 293.7, 296.6,
		
		-- 91 to 99
		299.5, 302.0, 305.4, 308.4, 311.2, 314.3, 317.2, 320.1, 323.0,
	},
	names = {
		{"Protean leather",			level = 1},
		{"Protean hard leather",	level = 25},
		{"Protean snakehide",		level = 45},
		{"Protean dragonhide",		level = 57},
	},
}
p.Hide_hr = 3600 / 3

return p