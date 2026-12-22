local raw_data = {
	{
		name = 'aberrant spectres',
		aliases = { 'aberrant spectre' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 25 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 150, 250 }, weight = 10 }
		}
	},
	{
		name = 'abyssal demons',
		aliases = { 'abyssal demon' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 15 },
			['kuradal'] = { qty = { 150, 250 }, weight = 12 },
			['morvran'] = { qty = { 180, 300 }, weight = 10 },
			['laniakea'] = { qty = { 180, 300 }, weight = 10 },
			['mandrith'] = { qty = { 103, 132 }, weight = '?' }
		}
	},
	{
		name = 'acheron mammoths',
		aliases = { 'acheron mammoth', 'mammoth', 'mammoths' },
		masters = {
			['kuradal'] = { qty = { 20, 45 }, weight = 8 },
			['morvran'] = { qty = { 30, 55 }, weight = 8 },
			['laniakea'] = { qty = { 30, 55 }, weight = 8 }
		}
	},
	{
		name = 'adamant dragons',
		aliases = { 'adamant dragon' },
		masters = {
			['kuradal'] = { qty = { 40, 50 }, weight = 8 },
			['morvran'] = { qty = { 40, 60 }, weight = 8 },
			['laniakea'] = { qty = { 40, 60 }, weight = 8 }
		}
	},
	{
		name = 'airut',
		aliases = { 'airuts' },
		masters = {
			['duradel'] = { qty = { 125, 150 }, weight = 12 },
			['kuradal'] = { qty = { 125, 150 }, weight = 10 },
			['morvran'] = { qty = { 150, 180 }, weight = 10 },
			['laniakea'] = { qty = { 150, 180 }, weight = 10 }
		}
	},
	{
		name = 'ankou',
		aliases = { 'ankous' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'aquanites',
		aliases = { 'aquanite' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 9 },
			['kuradal'] = { qty = { 160, 200 }, weight = 10 },
			['morvran'] = { qty = { 195, 240 }, weight = 10 },
			['laniakea'] = { qty = { 195, 240 }, weight = 10 }
		}
	},
	{
		name = 'Ascension members',
		aliases = { 'ascension members', 'order of Ascension members', 'order of ascension members' },
		masters = {
			['duradel'] = { qty = { 100, 125 }, weight = 8 },
			['kuradal'] = { qty = { 100, 125 }, weight = 10 },
			['morvran'] = { qty = { 120, 150 }, weight = 10 },
			['laniakea'] = { qty = { 120, 150 }, weight = 10 }
		}
	},
	{
		name = "Cres' creations",
		aliases = { "cres creations", 'automatons', 'automaton' },
		masters = {
			['sumona'] = { qty = { 64, 80 }, weight = 8 },
			['duradel'] = { qty = { 65, 80 }, weight = 8 },
			['kuradal'] = { qty = { 65, 80 }, weight = 8 },
			['morvran'] = { qty = { 80, 100 }, weight = 8 },
			['laniakea'] = { qty = { 80, 100 }, weight = 8 }
		}
	},
	{
		name = 'aviansie',
		aliases = { 'aviantese' },
		masters = {
			['sumona'] = { qty = { 100, 125 }, weight = 8 },
			['duradel'] = { qty = { 100, 125 }, weight = 8 },
			['kuradal'] = { qty = { 125, 150 }, weight = 9 },
			['morvran'] = { qty = { 150, 180 }, weight = 9 },
			['laniakea'] = { qty = { 150, 180 }, weight = 9 }
		}
	},
	{
		name = 'banshees',
		aliases = { 'banshee' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 30 },
			['mazchna'] = { qty = { 40, 70 }, weight = 20 },
			['vannaka'] = { qty = { 60, 120 }, weight = 15 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 5 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 }
		}
    },
	{
		name = 'basilisks',
		aliases = { 'basilisk' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 15 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 }
		}
	},
	{
		name = 'bats',
		aliases = { 'bat' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'bears',
		aliases = { 'bear' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'birds',
		aliases = { 'bird' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'black demons',
		aliases = { 'black demon' },
		masters = {
			['sumona'] = { qty = { 119, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 190, 250 }, weight = 10 },
			['morvran'] = { qty = { 230, 300 }, weight = 10 },
			['morvran'] = { qty = { 230, 300 }, weight = 10 },
			['mandrith'] = { qty = { 120, 120 }, weight = '?' }
		}
	},
	{
		name = 'black dragons',
		aliases = { 'black dragon' },
		masters = {
			['duradel'] = { qty = { 40, 80 }, weight = 9 },
			['kuradal'] = { qty = { 40, 90 }, weight = 5 },
			['morvran'] = { qty = { 50, 110 }, weight = 5 },
			['laniakea'] = { qty = { 50, 110 }, weight = 5 }
		}
	},
	{
		name = 'bloodveld',
		aliases = { },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 20 },
			['kuradal'] = { qty = { 180, 250 }, weight = 10 }
		}
	},
	{
		name = 'blue dragons',
		aliases = { 'blue dragon' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 },
			['sumona'] = { qty = { 120, 189 }, weight = 8 },
			['kuradal'] = { qty = { 120, 200 }, weight = 7 },
			['mandrith'] = { qty = { 63, 98 }, weight = '?' }
		}
	},
	{
		name = 'brine rats',
		aliases = { 'brine rat' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 }
		}
	},
	{
		name = 'bronze dragons',
		aliases = { 'bronze dragon' },
		masters = {
			['chaeldar'] = { qty = { 30, 60 }, weight = 10 }
		}
	},
	{
		name = 'camel warriors',
		aliases = { 'camel warrior' },
		masters = {
			['kuradal'] = { qty = { 25, 45 }, weight = 8 },
			['morvran'] = { qty = { 35, 55 }, weight = 8 },
			['laniakea'] = { qty = { 35, 55 }, weight = 8 }
		}
	},
	{
		name = 'catablepon',
		aliases = { },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 }
		}
	},
	{
		name = 'cave bugs',
		aliases = { 'cave bug' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'cave slime',
		aliases = { },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 30 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'cave crawlers',
		aliases = { 'cave crawler' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 5 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 }
		}
	},
	{
		name = 'cave horrors',
		aliases = { 'cave horror' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 }
		}
	},
	{
		name = 'celestial dragons',
		aliases = { 'celestial dragon' },
		masters = {
			['duradel'] = { qty = { 125, 135 }, weight = 12 },
			['kuradal'] = { qty = { 125, 150 }, weight = 16 },
			['morvran'] = { qty = { 150, 180 }, weight = 10 },
			['laniakea'] = { qty = { 150, 180 }, weight = 10 }
		}
	},
	{
		name = 'chaos giants',
		aliases = { 'chaos giant' },
		masters = {
			['kuradal'] = { qty = { 60, 100 }, weight = 8 },
			['morvran'] = { qty = { 80, 120 }, weight = 8 },
			['laniakea'] = { qty = { 80, 120 }, weight = 8 }
		}
	},
	{
		name = 'cockatrice',
		aliases = { },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 20 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'corrupted creatures',
		aliases = { 'corrupted creature' },
		masters = {
			['sumona'] = { qty = { 150, 299 }, weight = 15 },
			['kuradal'] = { qty = { 150, 250 }, weight = 8 },
			['morvran'] = { qty = { 150, 250 }, weight = 10 },
			['laniakea'] = { qty = { 150, 250 }, weight = 10 }
		}
	},
	{
		name = 'cows',
		aliases = { 'cow' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'crawling hands',
		aliases = { 'crawling hand' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 30 },
			['mazchna'] = { qty = { 40, 70 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 5 }
		}
	},
	{
		name = 'crocodiles',
		aliases = { 'crocodile' },
		masters = {
			['vannaka'] = { qty = { 30, 60 }, weight = 10 }
		}
	},
	{
		name = 'crystal shapeshifters',
		aliases = { 'crystal shapeshifter' },
		masters = {
			['morvran'] = { qty = { 110, 150 }, weight = 12 },
			['laniakea'] = { qty = { 110, 150 }, weight = 12 }
		}
	},
	{
		name = 'cyclopes',
		aliases = { 'cyclops' },
		masters = {
			['mazchna'] = { qty = { 30, 60 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'dagannoth',
		aliases = { 'daggannoth', 'daganoth', 'dagganoth' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 },
			['sumona'] = { qty = { 120, 192 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 170, 240 }, weight = 10 },
			['morvran'] = { qty = { 205, 290 }, weight = 10 },
			['laniakea'] = { qty = { 205, 290 }, weight = 10 }
		}
	},
	{
		name = 'dark beasts',
		aliases = { 'dark beast' },
		masters = {
			['duradel'] = { qty = { 130, 200 }, weight = 15 },
			['kuradal'] = { qty = { 150, 250 }, weight = 12 },
			['morvran'] = { qty = { 180, 300 }, weight = 12 },
			['laniakea'] = { qty = { 180, 300 }, weight = 12 }
		}
	},
	{
		name = 'desert lizards',
		aliases = { 'desert lizard' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 30 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'desert strykewyrms',
		aliases = { 'desert strykewyrm' },
		masters = {
			['sumona'] = { qty = { 90, 110 }, weight = 14 },
			['duradel'] = { qty = { 90, 140 }, weight = 11 },
			['kuradal'] = { qty = { 90, 160 }, weight = 9 },
			['morvran'] = { qty = { 110, 190 }, weight = 7 },
		}
	},
	{
		name = 'dinosaurs',
		aliases = { 'dinosaur' },
		masters = {
			['laniakea'] = { qty = { 70, 110 }, weight = 9 }
		}
	},
	{
		name = 'dogs',
		aliases = { 'dog' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 15 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 }
		}
	},
	{
		name = 'dust devils',
		aliases = { 'dust devil' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 25 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 150, 250 }, weight = 10 }
		}
	},
	{
		name = 'dwarves',
		aliases = { 'dwarf' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'earth warriors',
		aliases = { 'earth warrior' },
		masters = {
			['vannaka'] = { qty = { 30, 60 }, weight = 15 }
		}
	},
	{
		name = 'edimmu',
		aliases = { 'eddimmu', 'eddimu', 'edimu' },
		masters = {
			['duradel'] = { qty = { 196, 196 }, weight = '?' },
			['kuradal'] = { qty = { 150, 250 }, weight = 10 },
			['morvran'] = { qty = { 170, 265 }, weight = 10 },
			['laniakea'] = { qty = { 170, 265 }, weight = 10 }
		}
	},
	{
		name = 'elves',
		aliases = { 'elf' },
		masters = {
			['chaeldar'] = { qty = { 60, 150 }, weight = 10 },
			['sumona'] = { qty = { 60, 90 }, weight = 10 },
			['kuradal'] = { qty = { 120, 150 }, weight = 10 },
			['morvran'] = { qty = { 150, 180 }, weight = 12 },
			['laniakea'] = { qty = { 150, 180 }, weight = 12 }
		}
	},
	{
		name = 'fever spiders',
		aliases = { 'fever spider' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 }
		}
	},
	{
		name = 'fire giants',
		aliases = { 'fire giant' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 },
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 170, 250 }, weight = 10 },
			['mandrith'] = { qty = { 101, 117 }, weight = '?' }
		}
	},
	{
		name = 'flesh crawlers',
		aliases = { 'flesh crawler' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 }
		}
	},
	{
		name = 'frogs',
		aliases = { 'frog' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = '?' },
			['mazchna'] = { qty = { 40, 70 }, weight = '?' },
			['vannaka'] = { qty = { 30, 60 }, weight = '?' },
		}
	},
	{
		name = 'fungal magi',
		aliases = { 'fungal mages', 'fungal mage' },
		masters = {
			['chaeldar'] = { qty = { 83, 136 }, weight = 10 },
			['sumona'] = { qty = { 90, 150 }, weight = 10 },
			['duradel'] = { qty = { 100, 200 }, weight = 8 }
		}
	},
	{
		name = 'ganodermic creatures',
		aliases = { 'ganodermic creature' },
		masters = {
			['duradel'] = { qty = { 55, 70 }, weight = 6 },
			['kuradal'] = { qty = { 70, 90 }, weight = 7 },
			['morvran'] = { qty = { 85, 110 }, weight = 7 },
			['laniakea'] = { qty = { 85, 110 }, weight = 7 }
		}
	},
	{
		name = 'gargoyles',
		aliases = { 'gargoyle' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 195 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 150, 250 }, weight = 12 },
			['morvran'] = { qty = { 180, 300 }, weight = 8 },
			['laniakea'] = { qty = { 180, 300 }, weight = 8 },
			['mandrith'] = { qty = { 119, 147 }, weight = '?' }
		}
	},
	{
		name = 'gelatinous abominations',
		aliases = { 'gelationous abomination' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'gemstone dragons',
		aliases = { 'gemstone dragon' },
		masters = {
			['kuradal'] = { qty = { 60, 100 }, weight = 10 },
			['morvran'] = { qty = { 80, 130 }, weight = 10 },
			['laniakea'] = { qty = { 80, 130 }, weight = 10 }
		}
	},
	{
		name = 'ghouls',
		aliases = { 'ghoul' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'ghosts',
		aliases = { 'ghost' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 15 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'glacors',
		aliases = { 'glacor' },
		masters = {
			['kuradal'] = { qty = { 50, 70 }, weight = 8 },
			['morvran'] = { qty = { 60, 85 }, weight = 8 },
			['laniakea'] = { qty = { 60, 85 }, weight = 8 }
		}
	},
	{
		name = 'goblins',
		aliases = { 'goblin' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'goraks',
		aliases = { 'gorak' },
		masters = {
			['duradel'] = { qty = { 40, 80 }, weight = 5 }
		}
	},
	{
		name = 'greater demons',
		aliases = { 'greater demon' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 11 },
			['kuradal'] = { qty = { 150, 250 }, weight = 11 },
			['morvran'] = { qty = { 180, 300 }, weight = 11 },
			['laniakea'] = { qty = { 180, 300 }, weight = 11 },
			['mandrith'] = { qty = { 91, 127 }, weight = '?' }
		}
	},
	{
		name = 'green dragons',
		aliases = { 'green dragon' },
		masters = {
			['vannaka'] = { qty = { 30, 60 }, weight = 10 },
			['mandrith'] = { qty = { 30, 59 }, weight = '?' }
		}
	},
	{
		name = 'grifolapines',
		aliases = { 'grifolapine' },
		masters = {
			['chaeldar'] = { qty = { 62, 62 }, weight = 8 },
			['sumona'] = { qty = { 55, 75 }, weight = 8 },
			['duradel'] = { qty = { 65, 80 }, weight = 10 },
			['kuradal'] = { qty = { 65, 80 }, weight = 8 }
		}
	},
	{
		name = 'grifolaroos',
		aliases = { 'grifolaroo' },
		masters = {
			['chaeldar'] = { qty = { 62, 62 }, weight = 8 },
			['sumona'] = { qty = { 55, 75 }, weight = 8 },
			['duradel'] = { qty = { 63, 80 }, weight = 10 },
			['kuradal'] = { qty = { 65, 80 }, weight = 8 }
		}
	},
	{
		name = 'grotworms',
		aliases = { 'grotworm' },
		masters = {
			['tureal'] = { qty = { 15, 30 }, weight = 15 },
			['mazchna'] = { qty = { 20, 40 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 15 },
			['chaeldar'] = { qty = { 72, 109 }, weight = 15 },
			['sumona'] = { qty = { 70, 115 }, weight = 15 },
			['duradel'] = { qty = { 80, 120 }, weight = 10 },
			['kuradal'] = { qty = { 80, 150 }, weight = 10 },
			['morvran'] = { qty = { 100, 180 }, weight = 10 }
		}
	},
	{
		name = 'harpie bug swarms',
		aliases = { 'harpie bug swarm' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 20 }
		}
	},
	{
		name = 'hellhounds',
		aliases = { 'hellhound' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 9 },
			['kuradal'] = { qty = { 130, 220 }, weight = 10 },
			['mandrith'] = { qty = { 65, 103 }, weight = '?' }
		}
	},
	{
		name = 'hill giants',
		aliases = { 'hill giant' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'hobgoblins',
		aliases = { 'hobgoblin' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 }
		}
	},
	{
		name = 'ice giants',
		aliases = { 'ice giant' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'ice strykewyrms',
		aliases = { 'ice strykewyrm' },
		masters = {
			['duradel'] = { qty = { 100, 200 }, weight = 8 },
			['kuradal'] = { qty = { 100, 200 }, weight = 12 },
			['morvran'] = { qty = { 120, 240 }, weight = 8 },
			['laniakea'] = { qty = { 120, 240 }, weight = 8 },
			['mandrith'] = { qty = { 94, 96 }, weight = '?' },
		}
	},
	{
		name = 'ice warriors',
		aliases = { 'ice warrior' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'icefiends',
		aliases = { 'icefiend' },
		masters = {
			['tureal'] = { qty = { 10, 20 }, weight = 10 }
		}
	},
	{
		name = 'infernal magi',
		aliases = { 'infernal mages', 'infernal mage' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 }
		}
	},
	{
		name = 'iron dragons',
		aliases = { 'iron dragon' },
		masters = {
			['sumona'] = { qty = { 30, 85 }, weight = 7 },
			['duradel'] = { qty = { 40, 80 }, weight = 9 },
			['kuradal'] = { qty = { 60, 110 }, weight = 9 },
			['morvran'] = { qty = { 75, 130 }, weight = 7 },
			['laniakea'] = { qty = { 75, 130 }, weight = 7 }
		}
	},
	{
		name = 'jellies',
		aliases = { 'jelly' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 }
		}
	},
	{
		name = 'jungle horrors',
		aliases = { 'jungle horror' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 }
		}
	},
	{
		name = 'jungle strykewyrms',
		aliases = { 'jungle strykewyrm' },
		masters = {
            ['chaeldar'] = { qty = { 80, 110 }, weight = 12 },
			['sumona'] = { qty = { 90, 120 }, weight = 12 },
			['duradel'] = { qty = { 90, 120 }, weight = 10 },
			['kuradal'] = { qty = { 90, 130 }, weight = 8 }
		}
	},
	{
		name = "Kal'gerion demons",
		aliases = { "kal'gerion demons", "kal'gerion demon", 'kalgerion demons', 'kalgerion demon' },
		masters = {
			['kuradal'] = { qty = { 50, 100 }, weight = 5 },
			['morvran'] = { qty = { 60, 120 }, weight = 5 },
			['laniakea'] = { qty = { 60, 120 }, weight = 5 },
			['mandrith'] = { qty = { 34, 46 }, weight = '?' }
		}
	},
	{
		name = 'kalphites',
		aliases = { 'kalphite' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 },
			['sumona'] = { qty = { 120, 189 }, weight = 10 },
			['duradel'] = { qty = { 146, 250 }, weight = 10 },
			['kuradal'] = { qty = { 170, 250 }, weight = 5 },
			['morvran'] = { qty = { 205, 300 }, weight = 5 },
			['laniakea'] = { qty = { 205, 300 }, weight = 5 }
		}
	},
	{
		name = 'killerwatts',
		aliases = { 'killerwatt' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 20 }
		}
	},
	{
		name = 'kurasks',
		aliases = { 'kurask' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 }
		}
	},
	{
		name = 'lava strykewyrms',
		aliases = { 'lava strykewyrm' },
		masters = {
			['kuradal'] = { qty = { 50, 100 }, weight = 12 },
			['morvran'] = { qty = { 60, 120 }, weight = 8 },
			['laniakea'] = { qty = { 60, 120 }, weight = 8 },
			['mandrith'] = { qty = { 30, 58 }, weight = '?' },
		}
	},
	{
		name = 'lesser demons',
		aliases = { 'lesser demon' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 }
		}
	},
	{
		name = 'living rock creatures',
		aliases = { 'living rock creature' },
		masters = {
			['kuradal'] = { qty = { 120, 170 }, weight = 10 }
		}
	},
	{
		name = 'living wyverns',
		aliases = { 'living wyvern', 'wyvern' },
		masters = {
			['kuradal'] = { qty = { 30, 55 }, weight = 8 },
			['morvran'] = { qty = { 40, 65 }, weight = 8 },
			['laniakea'] = { qty = { 40, 65 }, weight = 8 }
		}
	},
	{
		name = 'Lost Grove creatures',
		aliases = { 'lost grove creatures', 'lost grove creature' },
		masters = {
			['morvran'] = { qty = { 100, 120 }, weight = 12 },
			['laniakea'] = { qty = { 100, 120 }, weight = 12 }
		}
	},
	{
		name = 'minotaurs',
		aliases = { 'minotaur' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'mithril dragons',
		aliases = { 'mithril dragon' },
		masters = {
			['duradel'] = { qty = { 4, 11 }, weight = 7 },
			['kuradal'] = { qty = { 30, 35 }, weight = 8 },
			['morvran'] = { qty = { 30, 50 }, weight = 8 },
			['laniakea'] = { qty = { 30, 50 }, weight = 8 }
		}
	},
	{
		name = 'mogres',
		aliases = { 'mogre' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'molanisks',
		aliases = { 'molanisk' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'monkeys',
		aliases = { 'monkey' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'moss giants',
		aliases = { 'moss giant' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'muspah',
		aliases = { 'muspahs' },
		masters = {
			['kuradal'] = { qty = { 125, 150 }, weight = 16 },
			['morvran'] = { qty = { 150, 180 }, weight = 10 },
			['laniakea'] = { qty = { 150, 180 }, weight = 10 }
		}
	},
	{
		name = 'mutated jadinkos',
		aliases = { 'mutated jadinko' },
		masters = {
			['sumona'] = { qty = { 80, 130 }, weight = 10 },
			['duradel'] = { qty = { 120, 200 }, weight = 8 },
			['kuradal'] = { qty = { 160, 220 }, weight = 8 },
			['morvran'] = { qty = { 195, 265 }, weight = 8 },
			['laniakea'] = { qty = { 195, 265 }, weight = 8 }
		}
	},
	{
		name = 'mutated zygomites',
		aliases = { 'mutated zygomite' },
		masters = {
			['chaeldar'] = { qty = { 30, 60 }, weight = 10 }
		}
	},
	{
		name = 'nechryaels',
		aliases = { 'nechryael', 'nechryeals', 'nechryeal' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 140, 220 }, weight = 10 },
			['morvran'] = { qty = { 170, 265 }, weight = 10 }
		}
	},
	{
		name = 'nightmare creatures',
		aliases = { 'nightmare creature', 'nightmares', 'nightmare' },
		masters = {
			['kuradal'] = { qty = { 100, 120 }, weight = 8 },
			['morvran'] = { qty = { 110, 160 }, weight = 8 },
			['laniakea'] = { qty = { 110, 160 }, weight = 8 }
		}
	},
	{
		name = 'nihil',
		aliases = { 'nihils' },
		masters = {
			['kuradal'] = { qty = { 40, 90 }, weight = 16 },
			['morvran'] = { qty = { 50, 110 }, weight = 10 },
			['laniakea'] = { qty = { 50, 110 }, weight = 10 }
		}
	},
	{
		name = 'ogres',
		aliases = { 'ogre' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'otherworldly beings',
		aliases = { 'otherworldly being' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'pigs',
		aliases = { 'pig' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'pyrefiends',
		aliases = { 'pyrefiend' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 20 },
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
		}
	},
	{
		name = 'red dragons',
		aliases = { 'red dragon' },
		masters = {
			['sumona'] = { qty = { 30, 79 }, weight = 5 }
		}
	},
	{
		name = 'revenants',
		aliases = { 'revenant' },
		masters = {
			['mandrith'] = { qty = { 30, 59 }, weight = '?' }
		}
	},
	{
		name = 'ripper demons',
		aliases = { 'ripper demon' },
		masters = {
			['kuradal'] = { qty = { 50, 75 }, weight = 8 },
			['morvran'] = { qty = { 60, 85 }, weight = 8 },
			['laniakea'] = { qty = { 60, 85 }, weight = 8 }
		}
	},
	{
		name = 'rock slugs',
		aliases = { 'rock slug' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 15 }
		}
	},
	{
		name = 'rune dragons',
		aliases = { 'rune dragon' },
		masters = {
			['morvran'] = { qty = { 50, 75 }, weight = 8 },
			['laniakea'] = { qty = { 50, 75 }, weight = 8 }
		}
	},
	{
		name = 'scabarites',
		aliases = { 'scabarite' },
		masters = {
			['sumona'] = { qty = { 30, 60 }, weight = 5 },
			['duradel'] = { qty = { 40, 80 }, weight = 10 }
		}
	},
	{
		name = 'scorpions',
		aliases = { 'scorpion' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'sea snakes',
		aliases = { 'sea snake' },
		masters = {
			['vannaka'] = { qty = { 30, 60 }, weight = 10 }
		}
	},
	{
		name = 'shades',
		aliases = { 'shade' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'shadow creatures',
		aliases = { 'shadow creature' },
		masters = {
			['morvran'] = { qty = { 100, 150 }, weight = 10 },
			['laniakea'] = { qty = { 100, 150 }, weight = 10 }
		}
	},
	{
		name = 'shadow warriors',
		aliases = { 'shadow warrior' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 }
		}
	},
	{
		name = 'skeletal wyverns',
		aliases = { 'skeletal wyvern' },
		masters = {
			['duradel'] = { qty = { 40, 80 }, weight = 5 },
			['kuradal'] = { qty = { 40, 90 }, weight = 5 }
		}
	},
	{
		name = 'skeletons',
		aliases = { 'skeleton' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 15 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'soul devourers',
		aliases = { 'soul devourer', 'akhs', 'akh' },
		masters = {
			['sumona'] = { qty = { 150, 299 }, weight = 15 },
			['kuradal'] = { qty = { 150, 250 }, weight = 8 },
			['morvran'] = { qty = { 150, 250 }, weight = 12 },
			['laniakea'] = { qty = { 150, 250 }, weight = 12 }
		}
	},
	{
		name = 'spiders',
		aliases = { 'spider' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 }
		}
	},
	{
		name = 'spiritual magi',
		aliases = { 'spiritual mages', 'spiritual mage' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 150, 240 }, weight = 10 }
		}
	},
	{
		name = 'spiritual rangers',
		aliases = { 'spiritual ranger' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 }
		}
	},
	{
		name = 'spiritual warriors',
		aliases = { 'spiritual warrior' },
		masters = {
			['sumona'] = { qty = { 120, 185 }, weight = 10 }
		}
	},
	{
		name = 'stalker creatures',
		aliases = { 'stalker creature' },
		masters = {
			['kuradal'] = { qty = { 120, 170 }, weight = 8 },
			['morvran'] = { qty = { 140, 190 }, weight = 8 },
			['laniakea'] = { qty = { 140, 190 }, weight = 8 }
		}
	},
	{
		name = 'steel dragons',
		aliases = { 'steel dragon' },
		masters = {
			['duradel'] = { qty = { 40, 80 }, weight = 7 },
			['kuradal'] = { qty = { 40, 100 }, weight = 9 },
			['morvran'] = { qty = { 50, 125 }, weight = 9 },
			['laniakea'] = { qty = { 50, 125 }, weight = 9 }
		}
	},
	{
		name = 'suqah',
		aliases = { 'suqahs' },
		masters = {
			['duradel'] = { qty = { 40, 80 }, weight = 5 },
			['kuradal'] = { qty = { 50, 100 }, weight = 5 }
		}
	},
	{
		name = 'terror dogs',
		aliases = { 'terror dog' },
		masters = {
			['sumona'] = { qty = { 30, 60 }, weight = 10 },
			['kuradal'] = { qty = { 60, 70 }, weight = 6 }
		}
	},
	{
		name = 'tormented demons',
		aliases = { 'tormented demon' },
		masters = {
			['kuradal'] = { qty = { 40, 60 }, weight = 8 },
			['morvran'] = { qty = { 50, 75 }, weight = 8 },
			['laniakea'] = { qty = { 50, 75 }, weight = 8 }
		}
	},
	{
		name = 'trolls',
		aliases = { 'troll' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 },
			['sumona'] = { qty = { 120, 191 }, weight = 10 }
		}
	},
	{
		name = 'turoths',
		aliases = { 'turoth' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 20 },
			['chaeldar'] = { qty = { 110, 170 }, weight = 15 },
			['sumona'] = { qty = { 120, 185 }, weight = 15 }
		}
	},
	{
		name = 'TzHaar',
		aliases = { 'tzhaar', 'tzhaars' },
		masters = {
			['kuradal'] = { qty = { 80, 110 }, weight = 7 },
			['morvran'] = { qty = { 95, 130 }, weight = 8 }
		}
	},
	{
		name = 'vampyres',
		aliases = { 'vampyre', 'feral vampyres', 'feral vampyre' },
		masters = {
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
			['vannaka'] = { qty = { 60, 120 }, weight = 15 }
		}
	},
	{
		name = 'vile blooms',
		aliases = { 'vile bloom' },
		masters = {
			['laniakea'] = { qty = { 70, 110 }, weight = 9 }
		}
	},
	{
		name = 'vyrewatch',
		aliases = { },
		masters = {
			['chaeldar'] = { qty = { 89, 106 }, weight = 10 },
			['sumona'] = { qty = { 96, 105 }, weight = 10 },
			['duradel'] = { qty = { 98, 118 }, weight = 5 },
			['kuradal'] = { qty = { 90, 130 }, weight = 8 },
			['morvran'] = { qty = { 110, 155 }, weight = 7 },
			['laniakea'] = { qty = { 110, 155 }, weight = 7 }
		}
	},
	{
		name = 'wall beasts',
		aliases = { 'wall beast' },
		masters = {
			['mazchna'] = { qty = { 10, 20 }, weight = 15 }
		}
	},
	{
		name = 'warped terrorbirds',
		aliases = { 'warped terrorbird' },
		masters = {
			['duradel'] = { qty = { 130, 200 }, weight = 9 }
		}
	},
	{
		name = 'warped tortoises',
		aliases = { 'warped tortoise' },
		masters = {
			['chaeldar'] = { qty = { 110, 170 }, weight = 10 },
			['sumona'] = { qty = { 120, 185 }, weight = 10 },
			['kuradal'] = { qty = { 150, 240 }, weight = 8 }
		}
	},
	{
		name = 'waterfiends',
		aliases = { 'waterfiend' },
		masters = {
			['duradel'] = { qty = { 130, 200 }, weight = 10 },
			['kuradal'] = { qty = { 170, 250 }, weight = 9 },
			['morvran'] = { qty = { 205, 300 }, weight = 9 },
			['mandrith'] = { qty = { 107, 114 }, weight = '?' }
		}
	},
	{
		name = 'werewolves',
		aliases = { 'werewolf' },
		masters = {
			['vannaka'] = { qty = { 60, 120 }, weight = 10 }
		}
	},
	{
		name = 'wights',
		aliases = { 'wight' },
		masters = {
			['kuradal'] = { qty = { 120, 150 }, weight = 8 }
		}
	},
	{
		name = 'wolves',
		aliases = { 'wolf' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 15 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
	{
		name = 'zombies',
		aliases = { 'zombie' },
		masters = {
			['tureal'] = { qty = { 15, 50 }, weight = 10 },
			['mazchna'] = { qty = { 40, 70 }, weight = 10 },
		}
	},
}


-- define clusters here, info automatically added into the above objects
-- clusters are defined as applying to multiple other slayer tasks
-- this means that things like `gemstone dragons` is not a cluster, as `dragonstone dragons` is not a slayer task
-- extra param for things that can be killed for the cluster that are not a slayer task of their own
local cluster_data = {
	{
        cluster_of = { "kal'gerion demons", 'stalker creatures', 'edimmu' },
        extra = { 'frost dragons' },
		name = 'creatures of Daemonheim',
		aliases = { 'daemonheim creatures', 'creatures of daemonheim' },
		masters = {
			['laniakea'] = { qty = { 101, 150 }, weight = 4 }
		}
	},
	{
		cluster_of = { 'lesser demons', 'greater demons', 'black demons', "kal'gerion demons", 'abyssal demons', 'ripper demons', 'tormented demons' }, -- hellhounds, gargoyles, imps
		name = 'demons',
		aliases = { 'demon' },
		masters = {
			['laniakea'] = { qty = { 101, 150 }, weight = 4 }
		}
	},
	{
		cluster_of = { 'green dragons', 'blue dragons', 'red dragons', 'black dragons', 'bronze dragons', 'iron dragons', 'steel dragons', 'mithril dragons', 'adamant dragons', 'rune dragons', 'gemstone dragons', 'celestial dragons' },
        extra = { 'frost dragons' },
		name = 'dragons',
		aliases = { 'dragon' },
		masters = {
			['laniakea'] = { qty = { 101, 150 }, weight = 4 }
		}
	},
	{
		cluster_of = { 'jungle strykewyrms', 'desert strykewyrms', 'ice strykewyrms', 'lava strykewyrms' },
		name = 'strykewyrms',
		aliases = { 'strykewyrm' },
		masters = {
			['laniakea'] = { qty = { 101, 150 }, weight = 4 }
		}
	},
}

-- turn the raw data into a single table
-- apply aliases and clusters
local data = {}
local raw_tasks = {}
-- aliases for raw data
for i,v in ipairs(raw_data) do
	data[v.name] = v
	table.insert(raw_tasks, v.name)
	for j, u in ipairs(v.aliases or {}) do
		data[u] = v
	end
end

-- clusters: aliases, insert into the normal tasks
for i,v in ipairs(cluster_data) do
	data[v.name] = v
	for j, u in ipairs(v.aliases or {}) do
		data[u] = v
	end
	for j, u in ipairs(v.cluster_of or {}) do
		if not data[u].part_of_cluster then
			data[u].part_of_cluster = {}
		end
		table.insert(data[u].part_of_cluster, v.name)
	end
end

data['_raw_tasks'] = raw_tasks

return data