return {
	["birdsNest"] = {
		["title"] = "Bird's nest",
		["sample"] = "gathered",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total gathered",
				["placeholder"] = "# gathered",
				["info"] = "The amount of nests you have gathered",
				["required"] = true
			},
			{
				["name"] = "seed",
				["type"] = "number",
				["icon"] = "Bird's nest (seeds 1).png",
				["label"] = "Seeds",
				["placeholder"] = "# seed nests",
				["info"] = "The amount of seed nests you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bird's nest (seeds 1)"
			},
			{
				["name"] = "ring",
				["type"] = "number",
				["icon"] = "Bird's nest (ring).png",
				["label"] = "Ring",
				["placeholder"] = "# ring nests",
				["info"] = "The amount of ring nests you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bird's nest (ring)"
			},
			{
				["name"] = "egg",
				["type"] = "number",
				["icon"] = "Bird's nest (red egg).png",
				["label"] = "Egg",
				["placeholder"] = "# egg nests",
				["info"] = "The amount of egg nests you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bird's nest"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["birdsNestEgg"] = {
		["title"] = "Bird's nest (egg)",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of nests you have opened",
				["required"] = true
			},
			{
				["name"] = "red",
				["type"] = "number",
				["icon"] = "Bird's egg (red).png",
				["label"] = "Bird's egg (red)",
				["placeholder"] = "# bird's egg (red)",
				["info"] = "The amount of bird's egg (red) you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bird's egg (red)"
			},
			{
				["name"] = "blue",
				["type"] = "number",
				["icon"] = "Bird's egg (blue).png",
				["label"] = "Bird's egg (blue)",
				["placeholder"] = "# bird's egg (blue)",
				["info"] = "The amount of bird's egg (blue) you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bird's egg (blue)"
			},
			{
				["name"] = "green",
				["type"] = "number",
				["icon"] = "Bird's egg (green).png",
				["label"] = "Bird's egg (green)",
				["placeholder"] = "# bird's egg (green)",
				["info"] = "The amount of bird's egg (green) you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bird's egg (green)"
			},
			{
				["name"] = "raven",
				["type"] = "number",
				["icon"] = "Raven egg.png",
				["label"] = "Raven egg",
				["placeholder"] = "# raven eggs",
				["info"] = "The amount of raven eggs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Raven egg"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["birdsNestRing"] = {
		["title"] = "Bird's nest (ring)",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of nests you have opened",
				["required"] = true
			},
			{
				["name"] = "gold",
				["type"] = "number",
				["icon"] = "Gold ring.png",
				["label"] = "Gold ring",
				["placeholder"] = "# gold rings",
				["info"] = "The amount of gold rings you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Gold ring"
			},
			{
				["name"] = "sapphire",
				["type"] = "number",
				["icon"] = "Sapphire ring.png",
				["label"] = "Sapphire ring",
				["placeholder"] = "# sapphire rings",
				["info"] = "The amount of sapphire rings you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sapphire ring"
			},
			{
				["name"] = "emerald",
				["type"] = "number",
				["icon"] = "Emerald ring.png",
				["label"] = "Emerald ring",
				["placeholder"] = "# emerald rings",
				["info"] = "The amount of emerald rings you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Emerald ring"
			},
			{
				["name"] = "ruby",
				["type"] = "number",
				["icon"] = "Ruby ring.png",
				["label"] = "Ruby ring",
				["placeholder"] = "# ruby rings",
				["info"] = "The amount of ruby rings you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ruby ring"
			},
			{
				["name"] = "diamond",
				["type"] = "number",
				["icon"] = "Diamond ring.png",
				["label"] = "Diamond ring",
				["placeholder"] = "# diamond rings",
				["info"] = "The amount of diamond rings you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Diamond ring"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["birdsNestSeedHigher"] = {
		["title"] = "Bird's nest (seed higher)",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of nests you have opened",
				["required"] = true
			},
			{
				["name"] = "sweetcorn",
				["type"] = "number",
				["icon"] = "Sweetcorn seed 5.png",
				["label"] = "Sweetcorn",
				["placeholder"] = "# sweetcorn seeds",
				["info"] = "The amount of sweetcorn seeds you earned",
				["required"] = true,
				["quantity"] = 3,
				["page"] = "Sweetcorn seed"
			},
			{
				["name"] = "tomato",
				["type"] = "number",
				["icon"] = "Tomato seed 5.png",
				["label"] = "Tomato",
				["placeholder"] = "# tomato seeds",
				["info"] = "The amount of tomato seeds you earned",
				["required"] = true,
				["quantity"] = 6,
				["page"] = "Tomato seed"
			},
			{
				["name"] = "limpwurt",
				["type"] = "number",
				["icon"] = "Limpwurt seed 5.png",
				["label"] = "Limpwurt",
				["placeholder"] = "# limpwurt seeds",
				["info"] = "The amount of limpwurt seeds you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Limpwurt seed"
			},
			{
				["name"] = "cabbage",
				["type"] = "number",
				["icon"] = "Cabbage seed 5.png",
				["label"] = "Cabbage",
				["placeholder"] = "# cabbage seeds",
				["info"] = "The amount of cabbage seeds you earned",
				["required"] = true,
				["quantity"] = 9,
				["page"] = "Cabbage seed"
			},
			{
				["name"] = "watermelon",
				["type"] = "number",
				["icon"] = "Watermelon seed 5.png",
				["label"] = "Watermelon",
				["placeholder"] = "# watermelon seeds",
				["info"] = "The amount of watermelon seeds you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Watermelon seed"
			},
			{
				["name"] = "turnip",
				["type"] = "number",
				["icon"] = "Evil turnip seed 5.png",
				["label"] = "Evil turnip",
				["placeholder"] = "# evil turnip seeds",
				["info"] = "The amount of evil turnip seeds you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Evil turnip seed"
			},
			{
				["name"] = "strawberry",
				["type"] = "number",
				["icon"] = "Strawberry seed 5.png",
				["label"] = "Strawberry",
				["placeholder"] = "# strawberry seeds",
				["info"] = "The amount of strawberry seeds you earned",
				["required"] = true,
				["quantity"] = 3,
				["page"] = "Strawberry seed"
			},
			{
				["name"] = "ranarr",
				["type"] = "number",
				["icon"] = "Ranarr seed 5.png",
				["label"] = "Ranarr",
				["placeholder"] = "# ranarr seeds",
				["info"] = "The amount of ranarr seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ranarr seed"
			},
			{
				["name"] = "mushroom",
				["type"] = "number",
				["icon"] = "Morchella mushroom spore 5.png",
				["label"] = "Morchella mushroom",
				["placeholder"] = "# morchella mushroom spores",
				["info"] = "The amount of morchella mushroom spores you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Morchella mushroom spore"
			},
			{
				["name"] = "acorn",
				["type"] = "number",
				["icon"] = "Acorn 5.png",
				["label"] = "Acorn",
				["placeholder"] = "# acorns",
				["info"] = "The amount of acorns you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Acorn"
			},
			{
				["name"] = "willow",
				["type"] = "number",
				["icon"] = "Willow seed 5.png",
				["label"] = "Willow",
				["placeholder"] = "# willow seeds",
				["info"] = "The amount of willow seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Willow seed"
			},
			{
				["name"] = "maple",
				["type"] = "number",
				["icon"] = "Maple seed 5.png",
				["label"] = "Maple",
				["placeholder"] = "# maple seeds",
				["info"] = "The amount of maple seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Maple seed"
			},
			{
				["name"] = "yew",
				["type"] = "number",
				["icon"] = "Yew seed 5.png",
				["label"] = "Yew",
				["placeholder"] = "# yew seeds",
				["info"] = "The amount of yew seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Yew seed"
			},
			{
				["name"] = "magic",
				["type"] = "number",
				["icon"] = "Magic seed 5.png",
				["label"] = "Magic",
				["placeholder"] = "# magic seeds",
				["info"] = "The amount of magic seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Magic seed"
			},
			{
				["name"] = "spirit",
				["type"] = "number",
				["icon"] = "Spirit seed 5.png",
				["label"] = "Spirit",
				["placeholder"] = "# spirit seeds",
				["info"] = "The amount of spirit seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["birdsNestSeedLower"] = {
		["title"] = "Bird's nest (seed lower)",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of nests you have opened",
				["required"] = true
			},
			{
				["name"] = "acorn",
				["type"] = "number",
				["icon"] = "Acorn 5.png",
				["label"] = "Acorn",
				["placeholder"] = "# acorns",
				["info"] = "The amount of acorns you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Acorn"
			},
			{
				["name"] = "willow",
				["type"] = "number",
				["icon"] = "Willow seed 5.png",
				["label"] = "Willow",
				["placeholder"] = "# willow seeds",
				["info"] = "The amount of willow seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Willow seed"
			},
			{
				["name"] = "maple",
				["type"] = "number",
				["icon"] = "Maple seed 5.png",
				["label"] = "Maple",
				["placeholder"] = "# maple seeds",
				["info"] = "The amount of maple seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Maple seed"
			},
			{
				["name"] = "yew",
				["type"] = "number",
				["icon"] = "Yew seed 5.png",
				["label"] = "Yew",
				["placeholder"] = "# yew seeds",
				["info"] = "The amount of yew seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Yew seed"
			},
			{
				["name"] = "magic",
				["type"] = "number",
				["icon"] = "Magic seed 5.png",
				["label"] = "Magic",
				["placeholder"] = "# magic seeds",
				["info"] = "The amount of magic seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Magic seed"
			},
			{
				["name"] = "apple",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "banana",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "orange",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "curry",
				["type"] = "number",
				["icon"] = "Curry tree seed 5.png",
				["label"] = "Curry",
				["placeholder"] = "# curry tree seeds",
				["info"] = "The amount of curry tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Curry tree seed"
			},
			{
				["name"] = "pineapple",
				["type"] = "number",
				["icon"] = "Pineapple seed 5.png",
				["label"] = "Pineapple",
				["placeholder"] = "# pineapple seeds",
				["info"] = "The amount of pineapple seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Pineapple seed"
			},
			{
				["name"] = "papaya",
				["type"] = "number",
				["icon"] = "Papaya tree seed 5.png",
				["label"] = "Papaya",
				["placeholder"] = "# papaya tree seeds",
				["info"] = "The amount of papaya tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Papaya tree seed"
			},
			{
				["name"] = "palm",
				["type"] = "number",
				["icon"] = "Palm tree seed 5.png",
				["label"] = "Palm",
				["placeholder"] = "# palm tree seeds",
				["info"] = "The amount of palm tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Palm tree seed"
			},
			{
				["name"] = "calquat",
				["type"] = "number",
				["icon"] = "Calquat tree seed 5.png",
				["label"] = "Calquat",
				["placeholder"] = "# calquat tree seeds",
				["info"] = "The amount of calquat tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Calquat tree seed"
			},
			{
				["name"] = "spirit",
				["type"] = "number",
				["icon"] = "Spirit seed 5.png",
				["label"] = "Spirit",
				["placeholder"] = "# spirit seeds",
				["info"] = "The amount of spirit seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit seed"
			},
			{
				["name"] = "money",
				["type"] = "number",
				["icon"] = "Money tree seed 5.png",
				["label"] = "Money",
				["placeholder"] = "# money tree seeds",
				["info"] = "The amount of money tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Money tree seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["casketMahogany"] = {
		["title"] = "Casket",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of caskets you have opened",
				["required"] = true
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 10000.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = "40000-60000",
				["page"] = "Coins"
			},
			{
				["name"] = "uncutSapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Uncut sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 5,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutEmerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Uncut emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 4,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "uncutRuby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Uncut ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 3,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutDiamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Uncut diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "uncutDragonstone",
				["type"] = "number",
				["icon"] = "Uncut dragonstone.png",
				["label"] = "Uncut dragonstone",
				["placeholder"] = "# uncut dragonstones",
				["info"] = "The amount of uncut dragonstones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut dragonstone"
			},
			{
				["name"] = "uncutOnyx",
				["type"] = "number",
				["icon"] = "Uncut onyx.png",
				["label"] = "Uncut onyx",
				["placeholder"] = "# uncut onyx",
				["info"] = "The amount of uncut onyx you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut onyx"
			},
			{
				["name"] = "loopKey",
				["type"] = "number",
				["icon"] = "Loop half of a key.png",
				["label"] = "Loop half of a key",
				["placeholder"] = "# loop half of a key",
				["info"] = "The amount of loop half of a key you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Loop half of a key"
			},
			{
				["name"] = "toothKey",
				["type"] = "number",
				["icon"] = "Tooth half of a key.png",
				["label"] = "Tooth half of a key",
				["placeholder"] = "# tooth half of a key",
				["info"] = "The amount of tooth half of a key you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tooth half of a key"
			},
			{
				["name"] = "diamondNecklace",
				["type"] = "number",
				["icon"] = "Diamond necklace.png",
				["label"] = "Diamond necklace",
				["placeholder"] = "# diamond necklaces",
				["info"] = "The amount of diamond necklaces you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Diamond necklace"
			},
			{
				["name"] = "incandescentEnergy",
				["type"] = "number",
				["icon"] = "Incandescent energy.png",
				["label"] = "Incandescent energy",
				["placeholder"] = "# incandescent energies",
				["info"] = "The amount of incandescent energies you earned",
				["required"] = true,
				["quantity"] = 80,
				["page"] = "Incandescent energy"
			},
			{
				["name"] = "cavefishBubble",
				["type"] = "number",
				["icon"] = "Divine cavefish bubble.png",
				["label"] = "Divine cavefish bubble",
				["placeholder"] = "# divine cavefish bubbles",
				["info"] = "The amount of divine cavefish bubbles you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Divine cavefish bubble"
			},
			{
				["name"] = "rocktailBubble",
				["type"] = "number",
				["icon"] = "Divine rocktail bubble.png",
				["label"] = "Divine rocktail bubble",
				["placeholder"] = "# divine rocktail bubbles",
				["info"] = "The amount of divine rocktail bubbles you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Divine rocktail bubble"
			},
			{
				["name"] = "triskelionFragment",
				["type"] = "number",
				["icon"] = "Crystal triskelion fragment 1.png",
				["label"] = "Crystal trikelion fragment",
				["placeholder"] = "# crystal trikelion fragments",
				["info"] = "The amount of crystal trikelion fragment you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crystal triskelion"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["casketOak"] = {
		["title"] = "Casket",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of caskets you have opened",
				["required"] = true
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 10000.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = "10000-15000",
				["page"] = "Coins"
			},
			{
				["name"] = "uncutSapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Uncut sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 5,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutEmerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Uncut emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 4,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "uncutRuby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Uncut ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 3,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutDiamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Uncut diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "uncutDragonstone",
				["type"] = "number",
				["icon"] = "Uncut dragonstone.png",
				["label"] = "Uncut dragonstone",
				["placeholder"] = "# uncut dragonstones",
				["info"] = "The amount of uncut dragonstones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut dragonstone"
			},
			{
				["name"] = "loopKey",
				["type"] = "number",
				["icon"] = "Loop half of a key.png",
				["label"] = "Loop half of a key",
				["placeholder"] = "# loop half of a key",
				["info"] = "The amount of loop half of a key you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Loop half of a key"
			},
			{
				["name"] = "toothKey",
				["type"] = "number",
				["icon"] = "Tooth half of a key.png",
				["label"] = "Tooth half of a key",
				["placeholder"] = "# tooth half of a key",
				["info"] = "The amount of tooth half of a key you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tooth half of a key"
			},
			{
				["name"] = "emeraldNecklace",
				["type"] = "number",
				["icon"] = "Emerald necklace.png",
				["label"] = "Emerald necklace",
				["placeholder"] = "# emerald necklaces",
				["info"] = "The amount of emerald necklaces you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Emerald necklace"
			},
			{
				["name"] = "vibrantEnergy",
				["type"] = "number",
				["icon"] = "Vibrant energy.png",
				["label"] = "Vibrant energy",
				["placeholder"] = "# vibrant energies",
				["info"] = "The amount of vibrant energies you earned",
				["required"] = true,
				["quantity"] = 45,
				["page"] = "Vibrant energy"
			},
			{
				["name"] = "salmonBubble",
				["type"] = "number",
				["icon"] = "Divine salmon bubble.png",
				["label"] = "Divine salmon bubble",
				["placeholder"] = "# divine salmon bubbles",
				["info"] = "The amount of divine salmon bubbles you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Divine salmon bubble"
			},
			{
				["name"] = "lobsterBubble",
				["type"] = "number",
				["icon"] = "Divine lobster bubble.png",
				["label"] = "Divine lobster bubble",
				["placeholder"] = "# divine lobster bubbles",
				["info"] = "The amount of divine lobster bubbles you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Divine lobster bubble"
			},
			{
				["name"] = "triskelionFragment",
				["type"] = "number",
				["icon"] = "Crystal triskelion fragment 1.png",
				["label"] = "Crystal trikelion fragment",
				["placeholder"] = "# crystal trikelion fragments",
				["info"] = "The amount of crystal trikelion fragment you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crystal triskelion"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["casketTeak"] = {
		["title"] = "Casket",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of caskets you have opened",
				["required"] = true
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 10000.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = "20000-30000",
				["page"] = "Coins"
			},
			{
				["name"] = "uncutSapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Uncut sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 5,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutEmerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Uncut emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 4,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "uncutRuby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Uncut ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 3,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutDiamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Uncut diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 2,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "uncutDragonstone",
				["type"] = "number",
				["icon"] = "Uncut dragonstone.png",
				["label"] = "Uncut dragonstone",
				["placeholder"] = "# uncut dragonstones",
				["info"] = "The amount of uncut dragonstones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut dragonstone"
			},
			{
				["name"] = "loopKey",
				["type"] = "number",
				["icon"] = "Loop half of a key.png",
				["label"] = "Loop half of a key",
				["placeholder"] = "# loop half of a key",
				["info"] = "The amount of loop half of a key you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Loop half of a key"
			},
			{
				["name"] = "toothKey",
				["type"] = "number",
				["icon"] = "Tooth half of a key.png",
				["label"] = "Tooth half of a key",
				["placeholder"] = "# tooth half of a key",
				["info"] = "The amount of tooth half of a key you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tooth half of a key"
			},
			{
				["name"] = "rubyNecklace",
				["type"] = "number",
				["icon"] = "Ruby necklace.png",
				["label"] = "Ruby necklace",
				["placeholder"] = "# ruby necklaces",
				["info"] = "The amount of ruby necklaces you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ruby necklace"
			},
			{
				["name"] = "radiantEnergy",
				["type"] = "number",
				["icon"] = "Radiant energy.png",
				["label"] = "Radiant energy",
				["placeholder"] = "# radiant energies",
				["info"] = "The amount of radiant energies you earned",
				["required"] = true,
				["quantity"] = 60,
				["page"] = "Radiant energy"
			},
			{
				["name"] = "swordfishBubble",
				["type"] = "number",
				["icon"] = "Divine swordfish bubble.png",
				["label"] = "Divine swordfish bubble",
				["placeholder"] = "# divine swordfish bubbles",
				["info"] = "The amount of divine swordfish bubbles you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Divine swordfish bubble"
			},
			{
				["name"] = "sharkBubble",
				["type"] = "number",
				["icon"] = "Divine shark bubble.png",
				["label"] = "Divine shark bubble",
				["placeholder"] = "# divine shark bubbles",
				["info"] = "The amount of divine shark bubbles you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Divine shark bubble"
			},
			{
				["name"] = "triskelionFragment",
				["type"] = "number",
				["icon"] = "Crystal triskelion fragment 1.png",
				["label"] = "Crystal trikelion fragment",
				["placeholder"] = "# crystal trikelion fragments",
				["info"] = "The amount of crystal trikelion fragment you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crystal triskelion"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["charms"] = {
		["title"] = "Charm",
		["sample"] = "kills",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total kills",
				["placeholder"] = "# kills",
				["info"] = "The amount of monsters you have killed",
				["required"] = true
			},
			{
				["name"] = "gold",
				["type"] = "number",
				["icon"] = "Gold charm.png",
				["label"] = "Gold",
				["placeholder"] = "# gold charms",
				["info"] = "The amount of gold charms you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Gold charm"
			},
			{
				["name"] = "green",
				["type"] = "number",
				["icon"] = "Green charm.png",
				["label"] = "Green",
				["placeholder"] = "# green charms",
				["info"] = "The amount of green charms you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green charm"
			},
			{
				["name"] = "crimson",
				["type"] = "number",
				["icon"] = "Crimson charm.png",
				["label"] = "Crimson",
				["placeholder"] = "# crimson charms",
				["info"] = "The amount of crimson charms you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crimson charm"
			},
			{
				["name"] = "blue",
				["type"] = "number",
				["icon"] = "Blue charm.png",
				["label"] = "Blue",
				["placeholder"] = "# blue charms",
				["info"] = "The amount of blue charms you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue charm"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["chestDorgeshKaanAverage"] = {
		["title"] = "Chest",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of chests you have opened",
				["required"] = true
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 100.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = "33-216",
				["page"] = "Coins"
			},
			{
				["name"] = "oilLantern",
				["type"] = "number",
				["icon"] = "Oil lantern (oil).png",
				["label"] = "Oil lantern",
				["placeholder"] = "# oil lanterns",
				["info"] = "The amount of oil lanterns you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Oil lantern (oil)"
			},
			{
				["name"] = "bullseyeLantern",
				["type"] = "number",
				["icon"] = "Bullseye lantern (oil).png",
				["label"] = "Bullseye lantern",
				["placeholder"] = "# bullseye lanterns",
				["info"] = "The amount of bullseye lanterns you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bullseye lantern (oil)"
			},
			{
				["name"] = "miningHelmet",
				["type"] = "number",
				["icon"] = "Mining helmet.png",
				["label"] = "Mining helmet",
				["placeholder"] = "# mining helmets",
				["info"] = "The amount of mining helmets you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Mining helmet"
			},
			{
				["name"] = "frogLeatherChaps",
				["type"] = "number",
				["icon"] = "Frog-leather chaps.png",
				["label"] = "Frog-leather chaps",
				["placeholder"] = "# frog-leather chaps",
				["info"] = "The amount of frog-leather chaps you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Frog-leather chaps"
			},
			{
				["name"] = "frogLeatherBody",
				["type"] = "number",
				["icon"] = "Frog-leather body.png",
				["label"] = "Frog-leather body",
				["placeholder"] = "# frog-leather bodies",
				["info"] = "The amount of frog-leather bodies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Frog-leather body"
			},
			{
				["name"] = "hamRobe",
				["type"] = "number",
				["icon"] = "H.a.m. robe.png",
				["label"] = "H.a.m. robe",
				["placeholder"] = "# h.a.m. robes",
				["info"] = "The amount of h.a.m. robes you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. robe"
			},
			{
				["name"] = "boneDagger",
				["type"] = "number",
				["icon"] = "Bone dagger.png",
				["label"] = "Bone dagger",
				["placeholder"] = "# bone daggers",
				["info"] = "The amount of bone daggers you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bone dagger"
			},
			{
				["name"] = "caveGoblinWire",
				["type"] = "number",
				["icon"] = "Cave goblin wire.png",
				["label"] = "Cave goblin wire",
				["placeholder"] = "# cave goblin wires",
				["info"] = "The amount of cave goblin wires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Cave goblin wire"
			},
			{
				["name"] = "earthTalisman",
				["type"] = "number",
				["icon"] = "Earth talisman.png",
				["label"] = "Earth talisman",
				["placeholder"] = "# earth talismans",
				["info"] = "The amount of earth talismans you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Earth talisman"
			},			
			{
				["name"] = "fireTalisman",
				["type"] = "number",
				["icon"] = "Fire talisman.png",
				["label"] = "Fire talisman",
				["placeholder"] = "# fire talismans",
				["info"] = "The amount of fire talismans you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fire talisman"
			},
			{
				["name"] = "dorgeshKaanSphere",
				["type"] = "number",
				["icon"] = "Dorgesh-kaan sphere.png",
				["label"] = "Dorgesh-kaan sphere",
				["placeholder"] = "# dorgesh-kaan spheres",
				["info"] = "The amount of dorgesh-kaan spheres you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Dorgesh-kaan sphere"
			},
			{
				["name"] = "sealedClueScrollEasy",
				["type"] = "number",
				["icon"] = "Sealed clue scroll (easy).png",
				["label"] = "Sealed clue scroll (easy)",
				["placeholder"] = "# sealed clue scroll (easy)",
				["info"] = "The amount of sealed clue scroll (easy) you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sealed clue scroll (easy)"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["chestDorgeshKaanAverageOldak"] = {
		["title"] = "Chest",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of chests you have opened",
				["required"] = true
			},
			{
				["name"] = "lightOrb",
				["type"] = "number",
				["icon"] = "Light orb.png",
				["label"] = "Light orb",
				["placeholder"] = "# light orbs",
				["info"] = "The amount of light orbs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Light orb"
			},
			{
				["name"] = "emptyLightOrb",
				["type"] = "number",
				["icon"] = "Empty light orb.png",
				["label"] = "Empty light orb",
				["placeholder"] = "# empty light orbs",
				["info"] = "The amount of empty light orbs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Empty light orb"
			},
			{
				["name"] = "unpoweredOrb",
				["type"] = "number",
				["icon"] = "Unpowered orb.png",
				["label"] = "Unpowered orb",
				["placeholder"] = "# unpowered orbs",
				["info"] = "The amount of unpowered orbs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Unpowered orb"
			},
			{
				["name"] = "earthTalisman",
				["type"] = "number",
				["icon"] = "Earth talisman.png",
				["label"] = "Earth talisman",
				["placeholder"] = "# earth talismans",
				["info"] = "The amount of earth talismans you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Earth talisman"
			},	
			{
				["name"] = "waterTalisman",
				["type"] = "number",
				["icon"] = "Water talisman.png",
				["label"] = "Water talisman",
				["placeholder"] = "# water talismans",
				["info"] = "The amount of water talismans you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Water talisman"
			},	
			{
				["name"] = "airTalisman",
				["type"] = "number",
				["icon"] = "Air talisman.png",
				["label"] = "Air talisman",
				["placeholder"] = "# air talismans",
				["info"] = "The amount of air talismans you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Air talisman"
			},				
			{
				["name"] = "fireTalisman",
				["type"] = "number",
				["icon"] = "Fire talisman.png",
				["label"] = "Fire talisman",
				["placeholder"] = "# fire talismans",
				["info"] = "The amount of fire talismans you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fire talisman"
			},
			{
				["name"] = "cosmicRune",
				["type"] = "number",
				["icon"] = "Cosmic rune.png",
				["label"] = "Cosmic rune",
				["placeholder"] = "# cosmic runes",
				["info"] = "The amount of cosmic runes you earned",
				["required"] = true,
				["quantity"] = 9,
				["page"] = "Cosmic rune"
			},
			{
				["name"] = "chaosRune",
				["type"] = "number",
				["icon"] = "Chaos rune.png",
				["label"] = "Chaos rune",
				["placeholder"] = "# chaos runes",
				["info"] = "The amount of chaos runes you earned",
				["required"] = true,
				["quantity"] = "7-9",
				["page"] = "Chaos rune"
			},
			{
				["name"] = "airRune",
				["type"] = "number",
				["icon"] = "Air rune.png",
				["label"] = "Air rune",
				["placeholder"] = "# air runes",
				["info"] = "The amount of air runes you earned",
				["required"] = true,
				["quantity"] = "15-19",
				["page"] = "Air rune"
			},
			{
				["name"] = "earthRune",
				["type"] = "number",
				["icon"] = "Earth rune.png",
				["label"] = "Earth rune",
				["placeholder"] = "# earth runes",
				["info"] = "The amount of earth runes you earned",
				["required"] = true,
				["quantity"] = "15-19",
				["page"] = "Earth rune"
			},
			{
				["name"] = "fireRune",
				["type"] = "number",
				["icon"] = "Fire rune.png",
				["label"] = "Fire rune",
				["placeholder"] = "# fire runes",
				["info"] = "The amount of fire runes you earned",
				["required"] = true,
				["quantity"] = "15-19",
				["page"] = "Fire rune"
			},
			{
				["name"] = "deathRune",
				["type"] = "number",
				["icon"] = "Death rune.png",
				["label"] = "Death rune",
				["placeholder"] = "# death runes",
				["info"] = "The amount of death runes you earned",
				["required"] = true,
				["quantity"] = "2-3",
				["page"] = "Death rune"
			},
			{
				["name"] = "natureRune",
				["type"] = "number",
				["icon"] = "Nature rune.png",
				["label"] = "Nature rune",
				["placeholder"] = "# nature runes",
				["info"] = "The amount of nature runes you earned",
				["required"] = true,
				["quantity"] = "2-3",
				["page"] = "Nature rune"
			},
			{
				["name"] = "mindRune",
				["type"] = "number",
				["icon"] = "Mind rune.png",
				["label"] = "Mind rune",
				["placeholder"] = "# mind runes",
				["info"] = "The amount of mind runes you earned",
				["required"] = true,
				["quantity"] = "14-19",
				["page"] = "Mind rune"
			},
			{
				["name"] = "lawRune",
				["type"] = "number",
				["icon"] = "Law rune.png",
				["label"] = "Law rune",
				["placeholder"] = "# law runes",
				["info"] = "The amount of law runes you earned",
				["required"] = true,
				["quantity"] = 7,
				["page"] = "Law rune"
			},
			{
				["name"] = "dorgeshKaanSphere",
				["type"] = "number",
				["icon"] = "Dorgesh-kaan sphere.png",
				["label"] = "Dorgesh-kaan sphere",
				["placeholder"] = "# dorgesh-kaan spheres",
				["info"] = "The amount of dorgesh-kaan spheres you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Dorgesh-kaan sphere"
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 100.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = "33-216",
				["page"] = "Coins"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["chestDorgeshKaanAverageZanik"] = {
		["title"] = "Chest",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of chests you have opened",
				["required"] = true
			},
						{
				["name"] = "frogLeatherChaps",
				["type"] = "number",
				["icon"] = "Frog-leather chaps.png",
				["label"] = "Frog-leather chaps",
				["placeholder"] = "# frog-leather chaps",
				["info"] = "The amount of frog-leather chaps you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Frog-leather chaps"
			},
			{
				["name"] = "frogLeatherBody",
				["type"] = "number",
				["icon"] = "Frog-leather body.png",
				["label"] = "Frog-leather body",
				["placeholder"] = "# frog-leather bodies",
				["info"] = "The amount of frog-leather bodies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Frog-leather body"
			},
			{
				["name"] = "hamHood",
				["type"] = "number",
				["icon"] = "H.a.m. hood.png",
				["label"] = "H.a.m. hood",
				["placeholder"] = "# h.a.m. hoods",
				["info"] = "The amount of h.a.m. hoods you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. hood"
			},
			{
				["name"] = "hamShirt",
				["type"] = "number",
				["icon"] = "H.a.m. shirt.png",
				["label"] = "H.a.m. shirt",
				["placeholder"] = "# h.a.m. shirts",
				["info"] = "The amount of h.a.m. shirts you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. shirt"
			},
			{
				["name"] = "hamRobe",
				["type"] = "number",
				["icon"] = "H.a.m. robe.png",
				["label"] = "H.a.m. robe",
				["placeholder"] = "# h.a.m. robes",
				["info"] = "The amount of h.a.m. robes you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. robe"
			},
			{
				["name"] = "hamGloves",
				["type"] = "number",
				["icon"] = "H.a.m. gloves.png",
				["label"] = "H.a.m. gloves",
				["placeholder"] = "# h.a.m. gloves",
				["info"] = "The amount of h.a.m. gloves you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. gloves"
			},
			{
				["name"] = "hamBoots",
				["type"] = "number",
				["icon"] = "H.a.m. boots.png",
				["label"] = "H.a.m. boots",
				["placeholder"] = "# h.a.m. boots",
				["info"] = "The amount of h.a.m. boots you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. boots"
			},
			{
				["name"] = "hamCloak",
				["type"] = "number",
				["icon"] = "H.a.m. cloak.png",
				["label"] = "H.a.m. cloak",
				["placeholder"] = "# h.a.m. cloaks",
				["info"] = "The amount of h.a.m. cloaks you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. cloak"
			},
			{
				["name"] = "hamLogo",
				["type"] = "number",
				["icon"] = "H.a.m. logo.png",
				["label"] = "H.a.m. logo",
				["placeholder"] = "# h.a.m. logos",
				["info"] = "The amount of h.a.m. logos you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "H.a.m. logo"
			},
			{
				["name"] = "oilLantern",
				["type"] = "number",
				["icon"] = "Oil lantern (oil).png",
				["label"] = "Oil lantern",
				["placeholder"] = "# oil lanterns",
				["info"] = "The amount of oil lanterns you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Oil lantern (oil)"
			},
			{
				["name"] = "dorgeshuunCrossbow",
				["type"] = "number",
				["icon"] = "Dorgeshuun crossbow.png",
				["label"] = "Dorgeshuun crossbow",
				["placeholder"] = "# dorgeshuun crossbows",
				["info"] = "The amount of dorgeshuun crossbows you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Dorgeshuun crossbow"
			},
			{
				["name"] = "boneBolts",
				["type"] = "number",
				["icon"] = "Bone bolts 5.png",
				["label"] = "Bone bolts",
				["placeholder"] = "# bone bolts",
				["info"] = "The amount of bone bolts you earned",
				["required"] = true,
				["quantity"] = 34,
				["page"] = "Bone bolts"
			},
			{
				["name"] = "boneDagger",
				["type"] = "number",
				["icon"] = "Bone dagger.png",
				["label"] = "Bone dagger",
				["placeholder"] = "# bone daggers",
				["info"] = "The amount of bone daggers you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bone dagger"
			},
			{
				["name"] = "rope",
				["type"] = "number",
				["icon"] = "Rope.png",
				["label"] = "Rope",
				["placeholder"] = "# ropes",
				["info"] = "The amount of ropes you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Rope"
			},
			{
				["name"] = "sealedClueScrollEasy",
				["type"] = "number",
				["icon"] = "Sealed clue scroll (easy).png",
				["label"] = "Sealed clue scroll (easy)",
				["placeholder"] = "# sealed clue scroll (easy)",
				["info"] = "The amount of sealed clue scroll (easy) you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sealed clue scroll (easy)"
			},
			{
				["name"] = "spade",
				["type"] = "number",
				["icon"] = "Spade.png",
				["label"] = "Spade",
				["placeholder"] = "# spades",
				["info"] = "The amount of spades you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spade"
			},
			{
				["name"] = "bucket",
				["type"] = "number",
				["icon"] = "Bucket.png",
				["label"] = "Bucket",
				["placeholder"] = "# buckets",
				["info"] = "The amount of buckets you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bucket"
			},
			{
				["name"] = "miningHelmet",
				["type"] = "number",
				["icon"] = "Mining helmet.png",
				["label"] = "Mining helmet",
				["placeholder"] = "# mining helmets",
				["info"] = "The amount of mining helmets you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Mining helmet"
			},
			{
				["name"] = "hammer",
				["type"] = "number",
				["icon"] = "Hammer.png",
				["label"] = "Hammer",
				["placeholder"] = "# hammers",
				["info"] = "The amount of hammers you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Hammer"
			},	
			{
				["name"] = "newcomerMap",
				["type"] = "number",
				["icon"] = "Newcomer map.png",
				["label"] = "Newcomer map",
				["placeholder"] = "# newcomer maps",
				["info"] = "The amount of newcomer maps you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Newcomer map"
			},
			{
				["name"] = "bigBones",
				["type"] = "number",
				["icon"] = "Big bones.png",
				["label"] = "Big bones",
				["placeholder"] = "# big bones",
				["info"] = "The amount of big bones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Big bones"
			},
			{
				["name"] = "bones",
				["type"] = "number",
				["icon"] = "Bones.png",
				["label"] = "Bones",
				["placeholder"] = "# bones",
				["info"] = "The amount of bones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bones"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["chestDorgeshKaanRich"] = {
		["title"] = "Chest",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of chests you have opened",
				["required"] = true
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 1000.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = "1571-2125",
				["page"] = "Coins"
			},
			{
				["name"] = "uncutSapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Uncut sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutEmerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Uncut emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "uncutRuby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Uncut ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut ruby"
			},
			{
				["name"] = "uncutDiamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Uncut diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "uncutOpal",
				["type"] = "number",
				["icon"] = "Uncut opal.png",
				["label"] = "Uncut opal",
				["placeholder"] = "# uncut opals",
				["info"] = "The amount of uncut opals you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut opal"
			},
			{
				["name"] = "uncutJade",
				["type"] = "number",
				["icon"] = "Uncut jade.png",
				["label"] = "Uncut jade",
				["placeholder"] = "# uncut jades",
				["info"] = "The amount of uncut jades you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut jade"
			},
			{
				["name"] = "uncutRedTopaz",
				["type"] = "number",
				["icon"] = "Uncut red topaz.png",
				["label"] = "Uncut red topaz",
				["placeholder"] = "# uncut red topaz",
				["info"] = "The amount of uncut red topaz you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut red topaz"
			},
			{
				["name"] = "bullseyeLantern",
				["type"] = "number",
				["icon"] = "Bullseye lantern (oil).png",
				["label"] = "Bullseye lantern",
				["placeholder"] = "# bullseye lanterns",
				["info"] = "The amount of bullseye lanterns you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bullseye lantern (oil)"
			},			
			{
				["name"] = "miningHelmet",
				["type"] = "number",
				["icon"] = "Mining helmet.png",
				["label"] = "Mining helmet",
				["placeholder"] = "# mining helmets",
				["info"] = "The amount of mining helmets you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Mining helmet"
			},
			{
				["name"] = "frogLeatherChaps",
				["type"] = "number",
				["icon"] = "Frog-leather chaps.png",
				["label"] = "Frog-leather chaps",
				["placeholder"] = "# frog-leather chaps",
				["info"] = "The amount of frog-leather chaps you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Frog-leather chaps"
			},
			{
				["name"] = "frogLeatherBody",
				["type"] = "number",
				["icon"] = "Frog-leather body.png",
				["label"] = "Frog-leather body",
				["placeholder"] = "# frog-leather bodies",
				["info"] = "The amount of frog-leather bodies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Frog-leather body"
			},
			{
				["name"] = "ironStoneSpirit",
				["type"] = "number",
				["icon"] = "Iron stone spirit.png",
				["label"] = "Iron stone spirit",
				["placeholder"] = "# iron stone spirits",
				["info"] = "The amount of iron stone spirits you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Iron stone spirit"
			},			
			{
				["name"] = "lightOrb",
				["type"] = "number",
				["icon"] = "Light orb.png",
				["label"] = "Light orb",
				["placeholder"] = "# light orbs",
				["info"] = "The amount of light orbs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Light orb"
			},
			{
				["name"] = "emptyLightOrb",
				["type"] = "number",
				["icon"] = "Empty light orb.png",
				["label"] = "Empty light orb",
				["placeholder"] = "# empty light orbs",
				["info"] = "The amount of empty light orbs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Empty light orb"
			},			
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["chestGuTanoth"] = {
		["title"] = "Chest",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of chests you have opened",
				["required"] = true
			},
			{
				["name"] = "bones",
				["type"] = "number",
				["icon"] = "Bones.png",
				["label"] = "Bones",
				["placeholder"] = "# bones",
				["info"] = "The amount of bones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Bones"
			},
			{
				["name"] = "emerald",
				["type"] = "number",
				["icon"] = "Emerald.png",
				["label"] = "Emerald",
				["placeholder"] = "# emeralds",
				["info"] = "The amount of emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Emerald"
			},
			{
				["name"] = "rottenApple",
				["type"] = "number",
				["icon"] = "Rotten apple.png",
				["label"] = "Rotten apple",
				["placeholder"] = "# rotten apples",
				["info"] = "The amount of rotten apples you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Rotten apple"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["chestMagicAxeHut"] = {
		["title"] = "Chest",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of chests you have opened",
				["required"] = true
			},
			{
				["name"] = "anchovyPizza",
				["type"] = "number",
				["icon"] = "Anchovy pizza.png",
				["label"] = "Anchovy pizza",
				["placeholder"] = "# anchovy pizzas",
				["info"] = "The amount of anchovy pizza you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Anchovy pizza"
			},
			{
				["name"] = "coins",
				["type"] = "number",
				["icon"] = "Coins 100.png",
				["label"] = "Coins",
				["placeholder"] = "# coins",
				["info"] = "The amount of coins you earned",
				["required"] = true,
				["quantity"] = 200,
				["page"] = "Coins"
			},
			{
				["name"] = "mediumSteel",
				["type"] = "number",
				["icon"] = "Medium bladed steel salvage.png",
				["label"] = "Medium bladed steel salvage",
				["placeholder"] = "# medium bladed steel salvage",
				["info"] = "The amount of medium bladed steel salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Medium bladed steel salvage"
			},
			{
				["name"] = "tinySteel",
				["type"] = "number",
				["icon"] = "Tiny bladed steel salvage.png",
				["label"] = "Tiny bladed steel salvage",
				["placeholder"] = "# tiny bladed steel salvage",
				["info"] = "The amount of tiny bladed steel salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tiny bladed steel salvage"
			},
			{
				["name"] = "mediumMithril",
				["type"] = "number",
				["icon"] = "Medium bladed mithril salvage.png",
				["label"] = "Medium bladed mithril salvage",
				["placeholder"] = "# medium bladed mithril salvage",
				["info"] = "The amount of medium bladed mithril salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Medium bladed mithril salvage"
			},
			{
				["name"] = "tinyMithril",
				["type"] = "number",
				["icon"] = "Tiny bladed mithril salvage.png",
				["label"] = "Tiny bladed mithril salvage",
				["placeholder"] = "# tiny bladed mithril salvage",
				["info"] = "The amount of tiny bladed mithril salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tiny bladed mithril salvage"
			},
			{
				["name"] = "muddyKey",
				["type"] = "number",
				["icon"] = "Muddy key.png",
				["label"] = "Muddy key",
				["placeholder"] = "# muddy keys",
				["info"] = "The amount of muddy keys you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Muddy key"
			},
			{
				["name"] = "mediumAdamant",
				["type"] = "number",
				["icon"] = "Medium bladed adamant salvage.png",
				["label"] = "Medium bladed adamant salvage",
				["placeholder"] = "# medium bladed adamant salvage",
				["info"] = "The amount of medium bladed adamant salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Medium bladed adamant salvage"
			},
			{
				["name"] = "tinyAdamant",
				["type"] = "number",
				["icon"] = "Tiny bladed adamant salvage.png",
				["label"] = "Tiny bladed adamant salvage",
				["placeholder"] = "# tiny bladed adamant salvage",
				["info"] = "The amount of tiny bladed adamant salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tiny bladed adamant salvage"
			},
			{
				["name"] = "largeRune",
				["type"] = "number",
				["icon"] = "Large bladed rune salvage.png",
				["label"] = "Large bladed rune salvage",
				["placeholder"] = "# large bladed rune salvage",
				["info"] = "The amount of large bladed rune salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Large bladed rune salvage",
				["estimatedRarity"] = "Very rare"
			},
			{
				["name"] = "mediumRune",
				["type"] = "number",
				["icon"] = "Medium bladed rune salvage.png",
				["label"] = "Medium bladed rune salvage",
				["placeholder"] = "# medium bladed rune salvage",
				["info"] = "The amount of medium bladed rune salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Medium bladed rune salvage"
			},
			{
				["name"] = "tinyRune",
				["type"] = "number",
				["icon"] = "Tiny bladed rune salvage.png",
				["label"] = "Tiny bladed rune salvage",
				["placeholder"] = "# tiny bladed rune salvage",
				["info"] = "The amount of tiny bladed rune salvage you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tiny bladed rune salvage"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["geodeCrystal"] = {
		["title"] = "Crystal geode",
		["sample"] = "shattered",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total shattered",
				["placeholder"] = "# shattered",
				["info"] = "The amount of geodes you have shattereed",
				["required"] = true
			},
			{
				["name"] = "sapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "emerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "ruby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut ruby"
			},
			{
				["name"] = "diamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "dragonstone",
				["type"] = "number",
				["icon"] = "Uncut dragonstone.png",
				["label"] = "Dragonstone",
				["placeholder"] = "# uncut dragonstones",
				["info"] = "The amount of uncut dragonstones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut dragonstone"
			},
			{
				["name"] = "triskelionFragment",
				["type"] = "number",
				["icon"] = "Crystal triskelion fragment 1.png",
				["label"] = "Crystal trikelion fragment",
				["placeholder"] = "# crystal trikelion fragments",
				["info"] = "The amount of crystal trikelion fragment you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crystal triskelion"
			},
			{
				["name"] = "weaponSeed",
				["type"] = "number",
				["icon"] = "Crystal weapon seed.png",
				["label"] = "Crystal weapon seed",
				["placeholder"] = "# crystal weapon seeds",
				["info"] = "The amount of crystal weapon seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crystal weapon seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["geodeIgneous"] = {
		["title"] = "Igneous geode",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of geodes you have opened",
				["required"] = true
			},
			{
				["name"] = "spiritShard",
				["type"] = "number",
				["icon"] = "Spirit shards.png",
				["label"] = "Spirit shards",
				["placeholder"] = "# spirit shards",
				["info"] = "The amount of spirit shards you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit shards"
			},
			{
				["name"] = "opal",
				["type"] = "number",
				["icon"] = "Uncut opal.png",
				["label"] = "Opal",
				["placeholder"] = "# uncut opal",
				["info"] = "The amount of uncut opals you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut opal"
			},
			{
				["name"] = "jade",
				["type"] = "number",
				["icon"] = "Uncut jade.png",
				["label"] = "Jade",
				["placeholder"] = "# uncut jade",
				["info"] = "The amount of uncut jade you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut jade"
			},
			{
				["name"] = "redTopaz",
				["type"] = "number",
				["icon"] = "Uncut red topaz.png",
				["label"] = "Red topaz",
				["placeholder"] = "# uncut red topaz",
				["info"] = "The amount of uncut red topaz you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut red topaz"
			},
			{
				["name"] = "sapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "emerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "ruby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut ruby"
			},
			{
				["name"] = "diamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "dragonstone",
				["type"] = "number",
				["icon"] = "Uncut dragonstone.png",
				["label"] = "Dragonstone",
				["placeholder"] = "# uncut dragonstones",
				["info"] = "The amount of uncut dragonstones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut dragonstone"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["geodeMetamorphic"] = {
		["title"] = "Metamorphic geode",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of geodes you have opened",
				["required"] = true
			},
			{
				["name"] = "effigy",
				["type"] = "number",
				["icon"] = "Starved ancient effigy.png",
				["label"] = "Effigy",
				["placeholder"] = "# starved ancient effigies",
				["info"] = "The amount of starved ancient effigies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Starved ancient effigy"
			},
			{
				["name"] = "firstAgeCoin",
				["type"] = "number",
				["icon"] = "First Age coin.png",
				["label"] = "First Age coin",
				["placeholder"] = "# first age coins",
				["info"] = "The amount of first age coins you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "First Age coin"
			},
			{
				["name"] = "animaCrystal",
				["type"] = "number",
				["icon"] = "Anima crystal.png",
				["label"] = "Anima crystal",
				["placeholder"] = "# anima crystals",
				["info"] = "The amount of anima crystals you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Anima crystal"
			},
			{
				["name"] = "clue",
				["type"] = "number",
				["icon"] = "Sealed clue scroll (elite).png",
				["label"] = "Sealed clue scroll (elite)",
				["placeholder"] = "# sealed clue scrolls",
				["info"] = "The amount of sealed clue scrolls you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sealed clue scroll (elite)"
			},
			{
				["name"] = "triskelionFragment",
				["type"] = "number",
				["icon"] = "Crystal triskelion fragment 1.png",
				["label"] = "Crystal trikelion fragment",
				["placeholder"] = "# crystal trikelion fragments",
				["info"] = "The amount of crystal trikelion fragments you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Crystal triskelion"
			},
			{
				["name"] = "baniteStoneSpirit",
				["type"] = "number",
				["icon"] = "Banite stone spirit.png",
				["label"] = "Banite stone spirit",
				["placeholder"] = "# banite stone spirits",
				["info"] = "The amount of banite stone spirits you earned",
				["required"] = true,
				["quantity"] = "25-75",
				["page"] = "Banite stone spirit"
			},
			{
				["name"] = "lightAnimicaStoneSpirit",
				["type"] = "number",
				["icon"] = "Light animica stone spirit.png",
				["label"] = "Light animica stone spirit",
				["placeholder"] = "# light animica stone spirits",
				["info"] = "The amount of light animica stone spirits you earned",
				["required"] = true,
				["quantity"] = "10-30",
				["page"] = "Light animica stone spirit"
			},
			{
				["name"] = "darkAnimicaStoneSpirit",
				["type"] = "number",
				["icon"] = "Dark animica stone spirit.png",
				["label"] = "Dark animica stone spirit",
				["placeholder"] = "# dark animica stone spirits",
				["info"] = "The amount of dark animica stone spirits you earned",
				["required"] = true,
				["quantity"] = "10-30",
				["page"] = "Dark animica stone spirit"
			},
			{
				["name"] = "corruptedOre",
				["type"] = "number",
				["icon"] = "Corrupted ore.png",
				["label"] = "Corrupted ore",
				["placeholder"] = "# corrupted ores",
				["info"] = "The amount of corrupted ores you earned",
				["required"] = true,
				["quantity"] = "100-300",
				["page"] = "Corrupted ore"
			},
			{
				["name"] = "concentratedAlloyBar",
				["type"] = "number",
				["icon"] = "Concentrated alloy bar.png",
				["label"] = "Concentrated alloy bar",
				["placeholder"] = "# concentrated alloy bars",
				["info"] = "The amount of concentrated alloy bars you earned",
				["required"] = true,
				["quantity"] = "1-10",
				["page"] = "Concentrated alloy bar"
			},
			{
				["name"] = "enrichedAlloyBar",
				["type"] = "number",
				["icon"] = "Enriched alloy bar.png",
				["label"] = "Enriched alloy bar",
				["placeholder"] = "# enriched alloy bars",
				["info"] = "The amount of enriched alloy bars you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Enriched alloy bar"
			},
			{
				["name"] = "hydrixBoltTips",
				["type"] = "number",
				["icon"] = "Hydrix bolt tips 5.png",
				["label"] = "Hydrix bolt tips",
				["placeholder"] = "# hydrix bolt tips",
				["info"] = "The amount of hydrix bolt tips you earned",
				["required"] = true,
				["quantity"] = "25-50",
				["page"] = "Hydrix bolt tips"
			},
			{
				["name"] = "onyxDust",
				["type"] = "number",
				["icon"] = "Onyx dust.png",
				["label"] = "Onyx dust",
				["placeholder"] = "# onyx dust",
				["info"] = "The amount of onyx dust you earned",
				["required"] = true,
				["quantity"] = "1-15",
				["page"] = "Onyx dust"
			},
			{
				["name"] = "uncutOnyx",
				["type"] = "number",
				["icon"] = "Uncut onyx.png",
				["label"] = "Uncut onyx",
				["placeholder"] = "# uncut onyx",
				["info"] = "The amount of uncut onyx you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut onyx"
			},
			{
				["name"] = "dragonEquipment",
				["type"] = "number",
				["icon"] = "Dragon battleaxe.png",
				["label"] = "Dragon piece",
				["placeholder"] = "# dragon pieces",
				["info"] = "The amount of dragon pieces you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Dragon equipment"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["geodeSedimentary"] = {
		["title"] = "Sedimentary geode",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of geodes you have opened",
				["required"] = true
			},
			{
				["name"] = "spiritShard",
				["type"] = "number",
				["icon"] = "Spirit shards.png",
				["label"] = "Spirit shards",
				["placeholder"] = "# spirit shards",
				["info"] = "The amount of spirit shards you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit shards"
			},
			{
				["name"] = "opal",
				["type"] = "number",
				["icon"] = "Uncut opal.png",
				["label"] = "Opal",
				["placeholder"] = "# uncut opal",
				["info"] = "The amount of uncut opals you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut opal"
			},
			{
				["name"] = "jade",
				["type"] = "number",
				["icon"] = "Uncut jade.png",
				["label"] = "Jade",
				["placeholder"] = "# uncut jade",
				["info"] = "The amount of uncut jade you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut jade"
			},
			{
				["name"] = "redTopaz",
				["type"] = "number",
				["icon"] = "Uncut red topaz.png",
				["label"] = "Red topaz",
				["placeholder"] = "# uncut red topaz",
				["info"] = "The amount of uncut red topaz you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut red topaz"
			},
			{
				["name"] = "sapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "emerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "ruby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut ruby"
			},
			{
				["name"] = "diamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoAquatic"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoAmphibious"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoCamouflaged"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoCannibal"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoCarrion"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoCommon"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoDiseased"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoDraconic"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoGuthix"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoIgneous"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoSaradomin"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoShadow"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["jadinkoZamorak"] = {
		["title"] = "Jadinko",
		["sample"] = "drops",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total caught",
				["placeholder"] = "# caught",
				["info"] = "The amount of jadinkos you have caught",
				["required"] = true
			},
			{
				["name"] = "redBlossom",
				["type"] = "number",
				["icon"] = "Red blossom seed 5.png",
				["label"] = "Red blossom",
				["placeholder"] = "# red blossom seeds",
				["info"] = "The amount of red blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Red blossom seed"
			},
			{
				["name"] = "greenBlossom",
				["type"] = "number",
				["icon"] = "Green blossom seed 5.png",
				["label"] = "Green blossom",
				["placeholder"] = "# green blossom seeds",
				["info"] = "The amount of green blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Green blossom seed"
			},
			{
				["name"] = "blueBlossom",
				["type"] = "number",
				["icon"] = "Blue blossom seed 5.png",
				["label"] = "Blue blossom",
				["placeholder"] = "# blue blossom seeds",
				["info"] = "The amount of blue blossom seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blue blossom seed"
			},
			{
				["name"] = "erzille",
				["type"] = "number",
				["icon"] = "Erzille seed 5.png",
				["label"] = "Erzille",
				["placeholder"] = "# erzille seeds",
				["info"] = "The amount of erzille seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Erzille seed"
			},
			{
				["name"] = "argway",
				["type"] = "number",
				["icon"] = "Argway seed 5.png",
				["label"] = "Argway",
				["placeholder"] = "# argway seeds",
				["info"] = "The amount of argway seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Argway seed"
			},
			{
				["name"] = "ugune",
				["type"] = "number",
				["icon"] = "Ugune seed 5.png",
				["label"] = "Ugune",
				["placeholder"] = "# ugune seeds",
				["info"] = "The amount of ugune seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ugune seed"
			},
			{
				["name"] = "shengo",
				["type"] = "number",
				["icon"] = "Shengo seed 5.png",
				["label"] = "Shengo",
				["placeholder"] = "# shengo seeds",
				["info"] = "The amount of shengo seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shengo seed"
			},
			{
				["name"] = "samaden",
				["type"] = "number",
				["icon"] = "Samaden seed 5.png",
				["label"] = "Samaden",
				["placeholder"] = "# samaden seeds",
				["info"] = "The amount of samaden seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samaden seed"
			},
			{
				["name"] = "lergberry",
				["type"] = "number",
				["icon"] = "Lergberry seed 5.png",
				["label"] = "Lergberry",
				["placeholder"] = "# lergberry seeds",
				["info"] = "The amount of lergberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Lergberry seed"
			},
			{
				["name"] = "kalferberry",
				["type"] = "number",
				["icon"] = "Kalferberry seed 5.png",
				["label"] = "Kalferberry",
				["placeholder"] = "# kalferberry seeds",
				["info"] = "The amount of kalferberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kalferberry seed"
			},
			{
				["name"] = "appleTree",
				["type"] = "number",
				["icon"] = "Apple tree seed 5.png",
				["label"] = "Apple",
				["placeholder"] = "# apple tree seeds",
				["info"] = "The amount of apple tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Apple tree seed"
			},
			{
				["name"] = "orangeTree",
				["type"] = "number",
				["icon"] = "Orange tree seed 5.png",
				["label"] = "Orange",
				["placeholder"] = "# orange tree seeds",
				["info"] = "The amount of orange tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Orange tree seed"
			},
			{
				["name"] = "bananaTree",
				["type"] = "number",
				["icon"] = "Banana tree seed 5.png",
				["label"] = "Banana",
				["placeholder"] = "# banana tree seeds",
				["info"] = "The amount of banana tree seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Banana tree seed"
			},
			{
				["name"] = "barberry",
				["type"] = "number",
				["icon"] = "Barberry seed 5.png",
				["label"] = "Barberry",
				["placeholder"] = "# barberry seeds",
				["info"] = "The amount of barberry seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Barberry seed"
			},
			{
				["name"] = "butterflyFlower",
				["type"] = "number",
				["icon"] = "Butterfly flower seed 5.png",
				["label"] = "Butterfly flower",
				["placeholder"] = "# butterfly flower seeds",
				["info"] = "The amount of butterfly flower seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Butterfly flower seed"
			},
			{
				["name"] = "flyTrap",
				["type"] = "number",
				["icon"] = "Fly trap seed 5.png",
				["label"] = "Fly trap",
				["placeholder"] = "# fly trap seeds",
				["info"] = "The amount of fly trap seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fly trap seed"
			},
			{
				["name"] = "grapevine",
				["type"] = "number",
				["icon"] = "Grapevine seed 5.png",
				["label"] = "Grapevine",
				["placeholder"] = "# grapevine seeds",
				["info"] = "The amount of grapevine seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Grapevine seed"
			},
			{
				["name"] = "potatoCactus",
				["type"] = "number",
				["icon"] = "Potato cactus seed 5.png",
				["label"] = "Potato cactus",
				["placeholder"] = "# potato cactus seeds",
				["info"] = "The amount of potato cactus seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Potato cactus seed"
			},
			{
				["name"] = "pricklyPear",
				["type"] = "number",
				["icon"] = "Prickly pear seed 5.png",
				["label"] = "Pricly pear",
				["placeholder"] = "# pricly pear seeds",
				["info"] = "The amount of prickly pear seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prickly pear seed"
			},
			{
				["name"] = "reed",
				["type"] = "number",
				["icon"] = "Reed seed 5.png",
				["label"] = "Reed",
				["placeholder"] = "# reed seeds",
				["info"] = "The amount of reed seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Reed seed"
			},
			{
				["name"] = "snapeGrass",
				["type"] = "number",
				["icon"] = "Snape grass seed 5.png",
				["label"] = "Snape grass",
				["placeholder"] = "# snape grass seeds",
				["info"] = "The amount of snape grass seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Snape grass seed"
			},
			{
				["name"] = "sunchoke",
				["type"] = "number",
				["icon"] = "Sunchoke seed 5.png",
				["label"] = "Sunchoke",
				["placeholder"] = "# sunchoke seeds",
				["info"] = "The amount of sunchoke seeds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sunchoke seed"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["oysterAquarium"] = {
		["title"] = "Oyster (Aquarium)",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of oysters you have opened",
				["required"] = true
			},
			{
				["name"] = "uncutSapphire",
				["type"] = "number",
				["icon"] = "Uncut sapphire.png",
				["label"] = "Sapphire",
				["placeholder"] = "# uncut sapphires",
				["info"] = "The amount of uncut sapphires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut sapphire"
			},
			{
				["name"] = "uncutEmerald",
				["type"] = "number",
				["icon"] = "Uncut emerald.png",
				["label"] = "Emerald",
				["placeholder"] = "# uncut emeralds",
				["info"] = "The amount of uncut emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut emerald"
			},
			{
				["name"] = "uncutRuby",
				["type"] = "number",
				["icon"] = "Uncut ruby.png",
				["label"] = "Ruby",
				["placeholder"] = "# uncut rubies",
				["info"] = "The amount of uncut rubies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut ruby"
			},
			{
				["name"] = "uncutDiamond",
				["type"] = "number",
				["icon"] = "Uncut diamond.png",
				["label"] = "Diamond",
				["placeholder"] = "# uncut diamonds",
				["info"] = "The amount of uncut diamonds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut diamond"
			},
			{
				["name"] = "uncutOnyx",
				["type"] = "number",
				["icon"] = "Uncut onyx.png",
				["label"] = "Onyx",
				["placeholder"] = "# uncut onyxes",
				["info"] = "The amount of uncut onyxes you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Uncut onyx"
			},
		{
				["name"] = "spiritSapphire",
				["type"] = "number",
				["icon"] = "Spirit sapphire.png",
				["label"] = "Sapphire",
				["placeholder"] = "# spirit sapphires",
				["info"] = "The amount of spirit sapphires you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit sapphire"
			},
			{
				["name"] = "spiritEmerald",
				["type"] = "number",
				["icon"] = "Spirit emerald.png",
				["label"] = "Emerald",
				["placeholder"] = "# spirit emeralds",
				["info"] = "The amount of spirit emeralds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit emerald"
			},
			{
				["name"] = "spiritRuby",
				["type"] = "number",
				["icon"] = "Spirit ruby.png",
				["label"] = "Ruby",
				["placeholder"] = "# spirit rubies",
				["info"] = "The amount of spirit rubies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit ruby"
			},
			{
				["name"] = "spiritDiamond",
				["type"] = "number",
				["icon"] = "Spirit diamond.png",
				["label"] = "Diamond",
				["placeholder"] = "# spirit diamonds",
				["info"] = "The amount of spirit diamonds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit diamond"
			},
			{
				["name"] = "spiritDragonstone",
				["type"] = "number",
				["icon"] = "Spirit dragonstone.png",
				["label"] = "Dragonstone",
				["placeholder"] = "# spirit dragonstones",
				["info"] = "The amount of spirit dragonstones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Spirit dragonstone"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["prawnBall"] = {
		["title"] = "Prawn ball",
		["sample"] = "opened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total opened",
				["placeholder"] = "# opened",
				["info"] = "The amount of prawn balls you have opened",
				["required"] = true
			},
			{
				["name"] = "penny",
				["type"] = "number",
				["icon"] = "Prawn penny.png",
				["label"] = "Prawn penny",
				["placeholder"] = "# prawn pennies",
				["info"] = "The amount of prawn pennies you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prawn penny"
			},
			{
				["name"] = "shark",
				["type"] = "number",
				["icon"] = "Baron shark.png",
				["label"] = "Baron shark",
				["placeholder"] = "# baron sharks",
				["info"] = "The amount of barok sharks you earned",
				["required"] = true,
				["quantity"] = "1-5",
				["page"] = "Baron shark"
			},
			{
				["name"] = "kelp",
				["type"] = "number",
				["icon"] = "Kelp decoration.png",
				["label"] = "Kelp decoration",
				["placeholder"] = "# kelp decorations",
				["info"] = "The amount of kelp decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Kelp decoration"
			},
			{
				["name"] = "lenses",
				["type"] = "number",
				["icon"] = "Telescope lenses.png",
				["label"] = "Telescope lenses",
				["placeholder"] = "# telescope lenses",
				["info"] = "The amount of telescope lenses you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Telescope lenses"
			},
			{
				["name"] = "mermaidsPurse",
				["type"] = "number",
				["icon"] = "Mermaid's purse decoration.png",
				["label"] = "Mermaid's purse decoration",
				["placeholder"] = "# mermaid's purse decoration",
				["info"] = "The amount of mermaid's purse decoration you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Mermaid's purse decoration"
			},
			{
				["name"] = "porthole",
				["type"] = "number",
				["icon"] = "Porthole.png",
				["label"] = "Porthole",
				["placeholder"] = "# portholes",
				["info"] = "The amount of portholes you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Porthole"
			},
			{
				["name"] = "messageBottle",
				["type"] = "number",
				["icon"] = "Message in a bottle.png",
				["label"] = "Message in a bottle",
				["placeholder"] = "# message in a bottle",
				["info"] = "The amount of message in a bottle you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Message in a bottle"
			},
			{
				["name"] = "jawbone",
				["type"] = "number",
				["icon"] = "Shark jawbone.png",
				["label"] = "Shark jawbone",
				["placeholder"] = "# shark jawbones",
				["info"] = "The amount of shark jawbones you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Shark jawbone"
			},
			{
				["name"] = "figurehead",
				["type"] = "number",
				["icon"] = "Ship figurehead.png",
				["label"] = "Ship figurehead",
				["placeholder"] = "# ship figureheads",
				["info"] = "The amount of ship figureheads you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ship figurehead"
			},
			{
				["name"] = "anchor",
				["type"] = "number",
				["icon"] = "Anchor decoration.png",
				["label"] = "Anchor decoration",
				["placeholder"] = "# anchor decorations",
				["info"] = "The amount of anchor decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Anchor decoration"
			},
			{
				["name"] = "prawnPound",
				["type"] = "number",
				["icon"] = "Prawn pound.png",
				["label"] = "Prawn pound",
				["placeholder"] = "# prawn pounds",
				["info"] = "The amount of prawn pounds you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Prawn pound"
			},
			{
				["name"] = "treasure",
				["type"] = "number",
				["icon"] = "Treasure chest decoration.png",
				["label"] = "Treasure chest decoration",
				["placeholder"] = "# treasure chest decorations",
				["info"] = "The amount of treasure chest decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Treasure chest decoration"
			},
			{
				["name"] = "cannon",
				["type"] = "number",
				["icon"] = "Cannon decoration.png",
				["label"] = "Cannon decoration",
				["placeholder"] = "# cannon decorations",
				["info"] = "The amount of cannon decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Cannon decoration"
			},
			{
				["name"] = "mountain",
				["type"] = "number",
				["icon"] = "White wolf mountain decoration.png",
				["label"] = "White wolf mountain decoration",
				["placeholder"] = "# white wolf mountain decorations",
				["info"] = "The amount of white wolf mountain decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "White wolf mountain decoration"
			},
			{
				["name"] = "vorago",
				["type"] = "number",
				["icon"] = "Vorago decoration.png",
				["label"] = "Vorago decoration",
				["placeholder"] = "# vorago decorations",
				["info"] = "The amount of vorago decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Vorago decoration"
			},
			{
				["name"] = "seaTroll",
				["type"] = "number",
				["icon"] = "Sea troll egg decoration.png",
				["label"] = "Sea troll egg decoration",
				["placeholder"] = "# sea troll egg decorations",
				["info"] = "The amount of sea troll egg decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Sea troll egg decoration"
			},
			{
				["name"] = "guild",
				["type"] = "number",
				["icon"] = "Fishing guild decoration.png",
				["label"] = "Fishing guild decoration",
				["placeholder"] = "# fishing guild decorations",
				["info"] = "The amount of fishing guild decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fishing guild decoration"
			},
			{
				["name"] = "mask",
				["type"] = "number",
				["icon"] = "Tribal mask decoration.png",
				["label"] = "Tribal mask decoration",
				["placeholder"] = "# tribal mask decorations",
				["info"] = "The amount of tribal mask decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tribal mask decoration"
			},
			{
				["name"] = "longboat",
				["type"] = "number",
				["icon"] = "Fremennik longboat decoration.png",
				["label"] = "Fremennik longboat decoration",
				["placeholder"] = "# fremennik longboat decorations",
				["info"] = "The amount of fremennik longboat decorations you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Fremennik longboat decoration"
			},
			{
				["name"] = "egg",
				["type"] = "number",
				["icon"] = "Golden mystery egg.png",
				["label"] = "Golden mystery egg",
				["placeholder"] = "# golden mystery eggs",
				["info"] = "The amount of golden mystery eggs you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Golden mystery egg"
			},
			{
				["name"] = "cracker",
				["type"] = "number",
				["icon"] = "Golden prawn cracker.png",
				["label"] = "Golden prawn cracker",
				["placeholder"] = "# golden prawn crackers",
				["info"] = "The amount of golden prawn crackers you earned",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Golden prawn cracker"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	},
	["soilAncientGravel"] = {
		["title"] = "Ancient gravel",
		["sample"] = "screened",
		["fields"] = {
			{
				["name"] = "total",
				["type"] = "number",
				["icon"] = nil,
				["label"] = "Total screened",
				["info"] = "The amount of soil you have screened",
				["required"] = true
			},
			{
				["name"] = "level",
				["type"] = "number",
				["icon"] = "Archaeology-icon.png",
				["label"] = "Level",
				["info"] = "Your level in Archaeology",
				["required"] = true
			},
			{
				["name"] = "thirdAgeIron",
				["type"] = "number",
				["icon"] = "Third Age iron.png",
				["label"] = "Third Age iron",
				["info"] = "The amount of third age iron you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Third Age iron"
			},
			{
				["name"] = "zarosianInsignia",
				["type"] = "number",
				["icon"] = "Zarosian insignia.png",
				["label"] = "Zarosian insignia",
				["info"] = "The amount of zarosian insignias you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Zarosian insignia"
			},
			{
				["name"] = "imperialSteel",
				["type"] = "number",
				["icon"] = "Imperial steel.png",
				["label"] = "Imperial steel",
				["info"] = "The amount of imperial steel you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Imperial steel"
			},
			{
				["name"] = "samiteSilk",
				["type"] = "number",
				["icon"] = "Samite silk.png",
				["label"] = "Samite silk",
				["info"] = "The amount of samite silk you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Samite silk"
			},
			{
				["name"] = "White oak",
				["type"] = "number",
				["icon"] = "White oak.png",
				["label"] = "White oak",
				["info"] = "The amount of white oak you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "White oak"
			},
			{
				["name"] = "goldrune",
				["type"] = "number",
				["icon"] = "Goldrune.png",
				["label"] = "Goldrune",
				["info"] = "The amount of goldrune you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Goldrune"
			},
			{
				["name"] = "vellum",
				["type"] = "number",
				["icon"] = "Vellum.png",
				["label"] = "Vellum",
				["info"] = "The amount of vellum you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Vellum"
			},
			{
				["name"] = "ancientVis",
				["type"] = "number",
				["icon"] = "Ancient vis.png",
				["label"] = "Ancient vis",
				["info"] = "The amount of ancient vis you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "ancient vis"
			},
			{
				["name"] = "tyrianPurple",
				["type"] = "number",
				["icon"] = "Tyrian purple.png",
				["label"] = "Tyrian purple",
				["info"] = "The amount of tyrian purple you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Tyrian purple"
			},
			{
				["name"] = "bloodOfOrcus",
				["type"] = "number",
				["icon"] = "Blood of Orcus.png",
				["label"] = "Blood of Orcus",
				["info"] = "The amount of blood of orcus you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Blood of Orcus"
			},
			{
				["name"] = "venatorDagger",
				["type"] = "number",
				["icon"] = "Venator dagger (damaged).png",
				["label"] = "Venator dagger",
				["info"] = "The amount of venator daggers you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Venator dagger (damaged)"
			},
			{
				["name"] = "venatorLightCrossbow",
				["type"] = "number",
				["icon"] = "Venator light crossbow (damaged).png",
				["label"] = "Venator dagger",
				["info"] = "The amount of venator light crossbows you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Venator light crossbow (damaged)"
			},
			{
				["name"] = "legionaryGladius",
				["type"] = "number",
				["icon"] = "Legionary gladius (damaged).png",
				["label"] = "Legionary gladius",
				["info"] = "The amount of legionary gladius you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Legionary gladius (damaged)"
			},
			{
				["name"] = "legionarySquareShield",
				["type"] = "number",
				["icon"] = "Legionary square shield (damaged).png",
				["label"] = "Legionary square shield",
				["info"] = "The amount of legionary square shields you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Legionary square shield (damaged)"
			},
			{
				["name"] = "primisElementisStandard",
				["type"] = "number",
				["icon"] = "Primis Elementis standard (damaged).png",
				["label"] = "Primis Elementis standard",
				["info"] = "The amount of primis elementis standards you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Primis Elementis standard (damaged)"
			},
			{
				["name"] = "zarosianTrainingDummy",
				["type"] = "number",
				["icon"] = "Zarosian training dummy (damaged).png",
				["label"] = "Zarosian training dummy",
				["info"] = "The amount of zarosian training dummies you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Zarosian training dummy (damaged)"
			},
			{
				["name"] = "zarosEffigy",
				["type"] = "number",
				["icon"] = "Zaros effigy (damaged).png",
				["label"] = "Zaros effigy",
				["info"] = "The amount of zaros effigies you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Zaros effigy (damaged)"
			},
			{
				["name"] = "legatusMaximusFigurine",
				["type"] = "number",
				["icon"] = "Legatus Maximus figurine (damaged).png",
				["label"] = "Legatus Maximus figurine",
				["info"] = "The amount of legatus maximus figurines you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Legatus Maximus figurine (damaged)"
			},
			{
				["name"] = "solemInUmbraPainting",
				["type"] = "number",
				["icon"] = "'Solem in Umbra' painting (damaged).png",
				["label"] = "'Solem in Umbra' painting",
				["info"] = "The amount of 'solem in umbra' paintings you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Solem in Umbra' painting (damaged)"
			},
			{
				["name"] = "ancientTimepiece",
				["type"] = "number",
				["icon"] = "Ancient timepiece (damaged).png",
				["label"] = "Ancient timepiece",
				["info"] = "The amount of ancient timepieces you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ancient timepiece (damaged)"
			},
			{
				["name"] = "legatusPendant",
				["type"] = "number",
				["icon"] = "Legatus pendant (damaged).png",
				["label"] = "Legatus pendant",
				["info"] = "The amount of legatus pendants you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Legatus pendant (damaged)"
			},
			{
				["name"] = "pontifexSignetRing",
				["type"] = "number",
				["icon"] = "Pontifex signet ring (damaged).png",
				["label"] = "Pontifex signet ring",
				["info"] = "The amount of pontifex signet rings you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Pontifex signet ring (damaged)"
			},
			{
				["name"] = "inciteFearSpellScroll",
				["type"] = "number",
				["icon"] = "'Incite Fear' spell scroll (damaged).png",
				["label"] = "'Incite Fear' spell scroll",
				["info"] = "The amount of 'incite fear' spell scrolls you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Incite Fear' spell scroll (damaged)"
			},
			{
				["name"] = "ceremonialMace",
				["type"] = "number",
				["icon"] = "Ceremonial mace (damaged).png",
				["label"] = "Ceremonial mace",
				["info"] = "The amount of Ceremonial maces you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ceremonial mace (damaged)"
			},
			{
				["name"] = "concensusAdIdemPainting",
				["type"] = "number",
				["icon"] = "'Consensus ad Idem' painting (damaged).png",
				["label"] = "'Consensus ad Idem' painting",
				["info"] = "The amount of 'consensus ad idem' paintings you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Consensus ad Idem' painting (damaged)"
			},
			{
				["name"] = "pontifexMaximusFigurine",
				["type"] = "number",
				["icon"] = "Pontifex Maximus figurine (damaged).png",
				["label"] = "Pontifex Maximus figurine",
				["info"] = "The amount of pontifex maximus figurines you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Pontifex Maximus figurine (damaged)"
			},
			{
				["name"] = "pontifexCenser",
				["type"] = "number",
				["icon"] = "Pontifex censer (damaged).png",
				["label"] = "Pontifex censer",
				["info"] = "The amount of pontifex censers you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Pontifex censer (damaged)"
			},
			{
				["name"] = "pontifexCrozier",
				["type"] = "number",
				["icon"] = "Pontifex crozier (damaged).png",
				["label"] = "Pontifex crozier",
				["info"] = "The amount of pontifex croziers you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Pontifex crozier (damaged)"
			},
			{
				["name"] = "pontifexMitre",
				["type"] = "number",
				["icon"] = "Pontifex mitre (damaged).png",
				["label"] = "Pontifex mitre",
				["info"] = "The amount of pontifex mitres you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Pontifex mitre (damaged)"
			},
			{
				["name"] = "exsanguinateSpellScroll",
				["type"] = "number",
				["icon"] = "'Exsanguinate' spell scroll (damaged).png",
				["label"] = "'Exsanguinate' spell scroll",
				["info"] = "The amount of 'exsanguinate' spell scrolls you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Exsanguinate' spell scroll (damaged)"
			},
			{
				["name"] = "necromanticFocus",
				["type"] = "number",
				["icon"] = "Necromantic focus (damaged).png",
				["label"] = "Necromantic focus",
				["info"] = "The amount of Necromantic foci you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Necromantic focus (damaged)"
			},
			{
				["name"] = "zarosianEwer",
				["type"] = "number",
				["icon"] = "Zarosian ewer (damaged).png",
				["label"] = "Zarosian ewer",
				["info"] = "The amount of zarosian ewers you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Zarosian ewer (damaged)"
			},
			{
				["name"] = "zarosianStein",
				["type"] = "number",
				["icon"] = "Zarosian stein (damaged).png",
				["label"] = "Zarosian stein",
				["info"] = "The amount of zarosian steins you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Zarosian stein (damaged)"
			},
			{
				["name"] = "smokeCloudSpellScroll",
				["type"] = "number",
				["icon"] = "'Smoke Cloud' spell scroll (damaged).png",
				["label"] = "'Smoke Cloud' spell scroll",
				["info"] = "The amount of 'smoke cloud' spell scrolls you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Smoke Cloud' spell scroll (damaged)"
			},
			{
				["name"] = "vigoremVial",
				["type"] = "number",
				["icon"] = "Vigorem vial (damaged).png",
				["label"] = "Vigorem vial",
				["info"] = "The amount of vigorem vials you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Vigorem vial (damaged)"
			},
			{
				["name"] = "ancientMagicTablet",
				["type"] = "number",
				["icon"] = "Ancient magic tablet (damaged).png",
				["label"] = "Ancient magic tablet",
				["info"] = "The amount of ancient magic tablets you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ancient magic tablet (damaged)"
			},
			{
				["name"] = "portablePhylactery",
				["type"] = "number",
				["icon"] = "Portable phylactery (damaged).png",
				["label"] = "Portable phylactery",
				["info"] = "The amount of portable phylacteries you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Portable phylactery (damaged)"
			},
			{
				["name"] = "animateDeadSpellScroll",
				["type"] = "number",
				["icon"] = "'Animate Dead' spell scroll (damaged).png",
				["label"] = "'Animate Dead' spell scroll",
				["info"] = "The amount of 'animate dead' spell scrolls you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Animate Dead' spell scroll"
			},
			{
				["name"] = "praetorianHood",
				["type"] = "number",
				["icon"] = "Praetorian hood (damaged).png",
				["label"] = "Praetorian hood",
				["info"] = "The amount of praetorian hoods you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Praetorian hood (damaged)"
			},
			{
				["name"] = "praetorianRobes",
				["type"] = "number",
				["icon"] = "Praetorian robes (damaged).png",
				["label"] = "Praetorian robes",
				["info"] = "The amount of praetorian robes you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Praetorian robes (damaged)"
			},
			{
				["name"] = "praetorianStaff",
				["type"] = "number",
				["icon"] = "Praetorian staff (damaged).png",
				["label"] = "Praetorian staff",
				["info"] = "The amount of praetorian staffs you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Praetorian staff (damaged)"
			},
			{
				["name"] = "ancientGlobe",
				["type"] = "number",
				["icon"] = "Ancient globe (damaged).png",
				["label"] = "Ancient globe",
				["info"] = "The amount of ancient globes you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Ancient globe (damaged)"
			},
			{
				["name"] = "primaLegioPainting",
				["type"] = "number",
				["icon"] = "'Prima Legio' painting (damaged).png",
				["label"] = "'Prima Legio' painting",
				["info"] = "The amount of 'prima legio' paintings you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "'Prima Legio' painting (damaged)"
			},
			{
				["name"] = "battlePlans",
				["type"] = "number",
				["icon"] = "Battle plans (damaged).png",
				["label"] = "Battle plans",
				["info"] = "The amount of battle plans you obtained",
				["required"] = true,
				["quantity"] = 1,
				["page"] = "Battle plans (damaged)"
			},
			{
				["name"] = "evidence",
				["type"] = "text",
				["icon"] = nil,
				["label"] = "Evidence",
				["placeholder"] = "Optional",
				["info"] = "Any notes or a link to an image",
				["required"] = false
			}
		}
	}
}