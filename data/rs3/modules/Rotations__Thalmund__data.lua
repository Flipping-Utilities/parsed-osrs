return {
	-- enum 5233
	{
		title = "Slot 1: Ensouled material",
		{ "Ensouled bar",				qty = 1,	price =   10000, desc = "An ensouled bar, used to upgrade necromancer's equipment." },
		{ "Ensouled cloth",				qty = 1,	price =    5000, desc = "An ensouled cloth, used to upgrade necromancer's equipment." },
		{ "Ensouled thread",			qty = 1,	price =    1000, desc = "An ensouled thread, used to upgrade necromancer's equipment." },
		{ "Greater ensouled bar",		qty = 1,	price =   10000, desc = "A greater ensouled bar, used to upgrade necromancer's equipment." },
		{ "Greater ensouled cloth",		qty = 1,	price = 1000000, desc = "A greater ensouled cloth, used to upgrade necromancer's equipment." },
		{ "Greater ensouled thread",	qty = 1,	price =  300000, desc = "A greater ensouled thread, used to upgrade necromancer's equipment." },
		offset = 1,
		storetable_opts = { hidebuy = "yes", hidege = "yes", hideresale = "yes", descriptions = "yes" },
	},

	-- enum 17318
	{
		title = "Slot 2: Necrotic runes",
		{ "Impure essence",	qty = 100,	price = 100, desc = "An uncharged rune stone imbued with necrotic energy. Used in Runecrafting for training and production." },
		{ "Spirit rune",	qty = 100,	price = 100, desc = "A necrotic rune used in incantations." },
		{ "Bone rune",		qty = 100,	price = 200, desc = "A necrotic rune used in incantations." },
		{ "Flesh rune",		qty = 100,	price = 400, desc = "A necrotic rune used in incantations." },
		{ "Miasma rune",	qty = 100,	price = 800, desc = "A necrotic rune used in incantations." },
		offset = 0,
		storetable_opts = { hidebuy = "yes", descriptions = "yes" },
	},

	-- enum 17319
	{
		title = "Slot 3: Ritual items",
		{ "Greater necroplasm",		qty = 50,	price = 100, desc = "A greater necroplasm, used in creation of ritual reagents." },
		{ "Powerful necroplasm",	qty = 50,	price = 200, desc = "A powerful necroplasm, used in creation of ritual reagents." },
		{ "Spirit memento",			qty =  5,	price = 100, desc = "A spirit memento, used as a focus object in communion rituals." },
		{ "Robust memento",			qty =  5,	price = 200, desc = "A robust memento, used as a focus object in communion rituals." },
		{ "Powerful memento",		qty =  5,	price = 300, desc = "A powerful memento, used as a focus object in communion rituals." },
		{ "Greater ghostly ink",	qty =  5,	price = 200, desc = "A greater ghostly ink, used to draw glyphs in rituals." },
		{ "Powerful ghostly ink",	qty =  5,	price = 400, desc = "A powerful ghostly ink, used to draw glyphs in rituals." },
		{ "Greater ritual candle",	qty =  5,	price =  20, desc = "A light source used in rituals, with 18 durability." },
		offset = 1,
		storetable_opts = { hidebuy = "yes", descriptions = "yes" },
	},

	-- enum 17320
	{
		title = "Slot 4: Rare finds",
		[48508] = { "Greater flaming skull",		qty = 5,	price =  800, desc = "A powerful light source used in rituals, with 36 durability." },
		[48779] = { "Uncut moonstone",				qty = 1,	price = 4000, desc = "A gemstone used in crafting necromantic jewellery." },
		[48780] = { "Ghost impling jar",			qty = 1,	price = 1000, desc = "A ghost impling in a jar. Can be opened for a reward." },
		[48781] = { "Extreme necromancy flask (6)",	qty = 1,	price = 3000, desc = "Six doses of a powerful necromancy-boosting potion.", altvalue = "calcvalue" },
		offset = -3,
		seq = { 48508, 48780, 48781, 48779, 48781, 48780, 48508 },
		storetable_opts = { hidebuy = "yes", descriptions = "yes" },
	},
}