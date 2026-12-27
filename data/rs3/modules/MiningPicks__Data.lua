local p = {}

-- Pickaxes
p.picks = {
['Bronze']		= {name = '[[File:Bronze pickaxe.png|link=]] [[Bronze pickaxe|Bronze]]',				level = 1,  min = 3,    max = 7,    avg = 5,	pen = 0,    mem = 0,    aug = 0},
['Dwarven army axe']		= {name = '[[File:Dwarven army axe.png|link=]] [[Dwarven army axe]]',				level = 1,  min = 3,    max = 7,    avg = 5,	pen = 0,    mem = 0,    aug = 0},
['Iron']		= {name = '[[File:Iron pickaxe.png|link=]] [[Iron pickaxe|Iron]]',					level = 10, min = 5,    max = 15,   avg = 10,	pen = 5,    mem = 0,    aug = 0},
['Iron + 1']		= {name = '[[File:Iron pickaxe.png|link=]] [[Iron pickaxe + 1|Iron + 1]]', 				level = 10, min = 6,    max = 16,   avg = 11,	pen = 5,    mem = 0,    aug = 0},
['Steel']		= {name = '[[File:Steel pickaxe.png|link=]] [[Steel pickaxe|Steel]]',					level = 20, min = 10,   max = 30,   avg = 20,	pen = 15,    mem = 0,   aug = 0},
['Steel + 1'] 		= {name = '[[File:Steel pickaxe.png|link=]] [[Steel pickaxe + 1|Steel + 1]]',   			level = 20, min = 11,   max = 31,   avg = 21,	pen = 15,    mem = 0,   aug = 0},
['Mithril'] 		= {name = '[[File:Mithril pickaxe.png|link=]] [[Mithril pickaxe|Mithril]]',				level = 30, min = 15,   max = 45,   avg = 30,   pen = 30,    mem = 0,   aug = 0},
['Mithril + 1']		= {name = '[[File:Mithril pickaxe.png|link=]] [[Mithril pickaxe + 1|Mithril + 1]]',   			level = 30, min = 16,   max = 46,   avg = 31,   pen = 30,    mem = 0,   aug = 0},
['Mithril + 2']		= {name = '[[File:Mithril pickaxe.png|link=]] [[Mithril pickaxe + 2|Mithril + 2]]',   			level = 30, min = 17,   max = 47,   avg = 32,   pen = 30,    mem = 0,   aug = 0},
['Adamant'] 		= {name = '[[File:Adamant pickaxe.png|link=]] [[Adamant pickaxe|Adamant]]',				level = 40, min = 20,   max = 60,   avg = 40,   pen = 50,    mem = 0,   aug = 0},
['Adamant + 1']		= {name = '[[File:Adamant pickaxe.png|link=]] [[Adamant pickaxe + 1|Adamant + 1]]',   			level = 40, min = 21,   max = 61,   avg = 41,   pen = 50,    mem = 0,   aug = 0},
['Adamant + 2']		= {name = '[[File:Adamant pickaxe.png|link=]] [[Adamant pickaxe + 2|Adamant + 2]]',   			level = 40, min = 22,   max = 62,   avg = 42,   pen = 50,    mem = 0,   aug = 0},
['Sacred clay']		= {name = '[[File:Sacred clay pickaxe.png|link=]] [[Sacred clay pickaxe|Sacred clay]]',  					level = 50, min = 25,   max = 75,   avg = 50,    mem = 1,   pen = 75,   aug = 0},
['Volatile clay']		= {name = '[[File:Volatile clay pickaxe.png|link=]] [[Volatile clay pickaxe|Volatile clay]]',  					level = 50, min = 25,   max = 75,   avg = 50,   pen = 75,    mem = 1,   aug = 0},
['Rune']		= {name = '[[File:Rune pickaxe.png|link=]] [[Rune pickaxe|Rune]]',  					level = 50, min = 25,   max = 75,   avg = 50,   pen = 75,    mem = 0,   aug = 0},
['Rune + 1']		= {name = '[[File:Rune pickaxe.png|link=]] [[Rune pickaxe + 1|Rune + 1]]', 				level = 50, min = 26,   max = 76,   avg = 51,   pen = 75,    mem = 0,   aug = 0},
['Rune + 2']		= {name = '[[File:Rune pickaxe.png|link=]] [[Rune pickaxe + 2|Rune + 2]]', 				level = 50, min = 27,   max = 77,   avg = 52,   pen = 75,    mem = 0,   aug = 0},
['Rune + 3']		= {name = '[[File:Rune pickaxe.png|link=]] [[Rune pickaxe + 3|Rune + 3]]', 				level = 50, min = 28,   max = 78,   avg = 53,   pen = 75,    mem = 0,   aug = 0},
['Inferno adze']	= {name = '[[File:Inferno adze.png|link=]] [[Inferno adze]]',						level = 50, min = 28,   max = 78,   avg = 53,   pen = 75,    mem = 1,   aug = 0}, 
['Orikalkum']		= {name = '[[File:Orikalkum pickaxe.png|link=]] [[Orikalkum pickaxe|Orikalkum]]', 			level = 60, min = 30,   max = 90,   avg = 60,   pen = 105,    mem = 1,  aug = 0},
['Orikalkum + 1'] 	= {name = '[[File:Orikalkum pickaxe.png|link=]] [[Orikalkum pickaxe + 1|Orikalkum + 1]]',   		level = 60, min = 31,   max = 91,   avg = 61,   pen = 105,    mem = 1,  aug = 0},
['Orikalkum + 2'] 	= {name = '[[File:Orikalkum pickaxe.png|link=]] [[Orikalkum pickaxe + 2|Orikalkum + 2]]',   		level = 60, min = 32,   max = 92,   avg = 62,   pen = 105,    mem = 1,  aug = 0},
['Orikalkum + 3'] 	= {name = '[[File:Orikalkum pickaxe + 3.png|link=]] [[Orikalkum pickaxe + 3|Orikalkum + 3]]',   	level = 60, min = 33,   max = 93,   avg = 63,   pen = 105,    mem = 1,  aug = 0},
['Dragon']		= {name = '[[File:Dragon pickaxe.png|link=]] [[Dragon pickaxe|Dragon]]',    				level = 60, min = 33,   max = 93,   avg = 63,   pen = 105,    mem = 1,  aug = 1},
['Necronium']		= {name = '[[File:Necronium pickaxe.png|link=]] [[Necronium pickaxe|Necronium]]', 			level = 70, min = 35,   max = 105,  avg = 70,   pen = 140,    mem = 1,  aug = 0},
['Necronium + 1'] 	= {name = '[[File:Necronium pickaxe.png|link=]] [[Necronium pickaxe + 1|Necronium + 1]]',   		level = 70, min = 36,   max = 106,  avg = 71,   pen = 140,    mem = 1,  aug = 0},
['Necronium + 2'] 	= {name = '[[File:Necronium pickaxe.png|link=]] [[Necronium pickaxe + 2|Necronium + 2]]',   		level = 70, min = 37,   max = 107,  avg = 72,   pen = 140,    mem = 1,  aug = 0},
['Necronium + 3'] 	= {name = '[[File:Necronium pickaxe.png|link=]] [[Necronium pickaxe + 3|Necronium + 3]]',   		level = 70, min = 38,   max = 108,  avg = 73,   pen = 140,    mem = 1,  aug = 0},
['Necronium + 4'] 	= {name = '[[File:Necronium pickaxe + 4.png|link=]] [[Necronium pickaxe + 4|Necronium + 4]]',   	level = 70, min = 39,   max = 109,  avg = 74,   pen = 140,    mem = 1,  aug = 0},
['Crystal'] 		= {name = '[[File:Crystal pickaxe.png|link=]] [[Crystal pickaxe|Crystal]]',				level = 70, min = 39,   max = 109,  avg = 74,   pen = 140,    mem = 1,  aug = 1},
['Bane']		= {name = '[[File:Bane pickaxe.png|link=]] [[Bane pickaxe|Bane]]',   					level = 80, min = 40,   max = 120,  avg = 80,   pen = 180,    mem = 1,  aug = 0},
['Bane + 1']		= {name = '[[File:Bane pickaxe.png|link=]] [[Bane pickaxe + 1|Bane + 1]]', 				level = 80, min = 41,   max = 121,  avg = 81,   pen = 180,    mem = 1,  aug = 0},
['Bane + 2']		= {name = '[[File:Bane pickaxe.png|link=]] [[Bane pickaxe + 2|Bane + 2]]', 				level = 80, min = 42,   max = 122,  avg = 82,   pen = 180,    mem = 1,  aug = 0},
['Bane + 3']		= {name = '[[File:Bane pickaxe.png|link=]] [[Bane pickaxe + 3|Bane + 3]]', 				level = 80, min = 43,   max = 123,  avg = 83,   pen = 180,    mem = 1,  aug = 0},
['Bane + 4']		= {name = '[[File:Bane pickaxe + 4.png|link=]] [[Bane pickaxe + 4|Bane + 4]]', 				level = 80, min = 44,   max = 124,  avg = 84,   pen = 180,    mem = 1, aug = 0},
['Imcando']		= {name = '[[File:Imcando pickaxe.png|link=]] [[Imcando pickaxe|Imcando]]',				level = 80, min = 44,   max = 124,  avg = 84,   pen = 180,    mem = 1,  aug = 1},
['Elder rune']		= {name = '[[File:Elder rune pickaxe.png|link=]] [[Elder rune pickaxe|Elder rune]]',   			level = 90, min = 45,   max = 135,  avg = 90,   pen = 225,    mem = 1,  aug = 0},
['Elder rune + 1']	= {name = '[[File:Elder rune pickaxe.png|link=]] [[Elder rune pickaxe + 1|Elder rune + 1]]', 		level = 90, min = 46,   max = 136,  avg = 91,   pen = 225,    mem = 1,  aug = 0},
['Elder rune + 2']	= {name = '[[File:Elder rune pickaxe.png|link=]] [[Elder rune pickaxe + 2|Elder rune + 2]]', 		level = 90, min = 47,   max = 137,  avg = 92,   pen = 225,    mem = 1,  aug = 0},
['Elder rune + 3']	= {name = '[[File:Elder rune pickaxe.png|link=]] [[Elder rune pickaxe + 3|Elder rune + 3]]', 		level = 90, min = 48,   max = 138,  avg = 93,   pen = 225,    mem = 1,  aug = 0},
['Elder rune + 4']	= {name = '[[File:Elder rune pickaxe.png|link=]] [[Elder rune pickaxe + 4|Elder rune + 4]]', 		level = 90, min = 49,   max = 139,  avg = 94,   pen = 225,    mem = 1,  aug = 0},
['Elder rune + 5']	= {name = '[[File:Elder rune pickaxe + 5.png|link=]] [[Elder rune pickaxe + 5|Elder rune + 5]]',	level = 90, min = 50,   max = 140,  avg = 95,   pen = 225,    mem = 1,  aug = 0},
['Earth and song']	= {name = '[[File:Pickaxe of earth and song.png|link=]] [[Pickaxe of earth and song|Earth and song]]',	level = 90, min = 50,   max = 140,  avg = 95,   pen = 225,    mem = 1,  aug = 1},
['Primal']		= {name = '[[File:Primal pickaxe.png|link=]] [[Primal pickaxe|Primal]]',   			level = 100, min = 50,   max = 150,  avg = 100,   pen = 275,    mem = 1,  aug = 0},
['Primal + 1']	= {name = '[[File:Primal pickaxe.png|link=]] [[Primal pickaxe + 1|Primal+ 1]]', 		level = 100, min = 51,   max = 151,  avg = 101,   pen = 275,    mem = 1,  aug = 0},
['Primal + 2']	= {name = '[[File:Primal pickaxe.png|link=]] [[Primal pickaxe + 2|Primal + 2]]', 		level = 100, min = 52,   max = 152,  avg = 102,   pen = 275,    mem = 1,  aug = 0},
['Primal + 3']	= {name = '[[File:Primal pickaxe.png|link=]] [[Primal pickaxe + 3|Primal + 3]]', 		level = 100, min = 53,   max = 153,  avg = 103,   pen = 275,    mem = 1,  aug = 0},
['Primal + 4']	= {name = '[[File:Primal pickaxe.png|link=]] [[Primal pickaxe + 4|Primal + 4]]', 		level = 100, min = 54,   max = 154,  avg = 104,   pen = 275,    mem = 1,  aug = 0},
['Primal + 5']	= {name = '[[File:Primal pickaxe + 5.png|link=]] [[Primal pickaxe + 5|Primal + 5]]',	level = 100, min = 55,   max = 155,  avg = 105,   pen = 275,    mem = 1,  aug = 0},
['Life and death']  = {name = '[[File:Pickaxe of life and death.png|link=]] [[Pickaxe of life and death|Life and death]]', level = 100, min = 55, max = 160, avg = 107.5, pen = 275,    mem = 1, aug = 1},
}

-- The order in which the pickaxe table will loop through
p.picks_order = {'Bronze', 'Dwarven army axe', 'Iron', 'Iron + 1', 'Steel', 'Steel + 1', 'Mithril', 'Mithril + 1', 'Mithril + 2', 'Adamant', 'Adamant + 1', 'Adamant + 2', 'Sacred clay', 'Volatile clay', 'Rune', 'Rune + 1', 'Rune + 2', 'Rune + 3', 'Inferno adze', 'Orikalkum', 'Orikalkum + 1', 'Orikalkum + 2', 'Orikalkum + 3', 'Dragon', 'Necronium', 'Necronium + 1', 'Necronium + 2', 'Necronium + 3', 'Necronium + 4', 'Crystal', 'Bane', 'Bane + 1', 'Bane + 2', 'Bane + 3', 'Bane + 4', 'Imcando', 'Elder rune', 'Elder rune + 1', 'Elder rune + 2', 'Elder rune + 3', 'Elder rune + 4', 'Elder rune + 5', 'Earth and song', 'Primal', 'Primal + 1', 'Primal + 2', 'Primal + 3', 'Primal + 4', 'Primal + 5', 'Life and death'}

-- Shortened list of pickaxes
p.short_picks_order = {'Bronze', 'Iron + 1', 'Steel + 1', 'Mithril + 2', 'Adamant + 2', 'Rune + 3', 'Orikalkum + 3', 'Dragon', 'Necronium + 4', 'Crystal', 'Bane + 4', 'Imcando', 'Elder rune + 5', 'Earth and song', 'Primal + 5', 'Life and death'}

return p