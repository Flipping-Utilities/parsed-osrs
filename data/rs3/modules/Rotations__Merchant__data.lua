local p = {};

p.items = {
	["Uncharted island map (Deep Sea Fishing)"] = {
		name = "[[Uncharted island map (Deep Sea Fishing)|Uncharted island map]]",
		_name = "Uncharted island map (Deep Sea Fishing)|uncharted island map",
		cost = 800000,
		quantity = {1, 1},
		use = "Allows travel to an [[Uncharted Isles|uncharted island]] with the chance of 3–6 special resources at the cost of no supplies.<br>In addition, players may also rarely receive a [[Uncharted island map (red)|red uncharted island map]]. The red map is received first if rolled successfully.",
	},
	["Barrel of bait"] = {
		cost = 50000,
		quantity = {1, 1},
		use = "10% chance to gain an additional catch for 3 minutes.",
	},
	["Tangled fishbowl"] = {
		cost = 50000,
		quantity = {1, 1},
		use = "5% Fishing experience boost for 3 minutes.",
	},
	["Broken fishing rod"] = {
		cost = 50000,
		quantity = {1, 1},
		use = "10% bonus catch rate for 3 minutes.",
	},
	["Small goebie burial charm"] = {
		cost = 50000,
		quantity = {1, 1},
		use = "50 [[Reputation (Mazcab)|Goebie Reputation]] or 50 [[Teci]].",
	},
	["Goebie burial charm"] = {
		name = "[[Goebie burial charm|Medium goebie burial charm]]",
		_name = "Goebie burial charm|medium goebie burial charm",
		cost = 100000,
		quantity = {1, 1},
		use = "100 [[Reputation (Mazcab)|Goebie Reputation]] or 100 [[Teci]].",
	},
	["Menaphite gift offering (small)"] = {
		_name="Menaphite gift offering (small)",
		cost = 100000,
		quantity = {1, 1},
		use = "Variety of rewards, see page.",
	},
	["Menaphite gift offering (medium)"] = {
		_name="Menaphite gift offering (medium)",
		cost = 300000,
		quantity = {1, 1},
		use = "Variety of rewards, see page.",
	},
	["Unstable air rune"] = {
		cost = 250000,
		quantity = {1, 1},
		use = "5,000 [[Runespan#Rewards|Runespan points]].",
	},
	["Anima crystal"] = {
		cost = 150000,
		quantity = {1, 1},
		use = "500 [[Reputation (Heart of Gielinor)|faction reputation]].",
	},
	["Slayer VIP Coupon"] = {
		_name="Slayer VIP Coupon",
		cost = 200000,
		quantity = {1, 1},
		use = "Redeemed for 1–7 [[Slayer VIP ticket]]s.",
	},
	["Distraction & Diversion reset token (daily)"] = {
		name = "[[Distraction & Diversion reset token (daily)|D&D token (daily)]]",
		_name="Distraction & Diversion reset token (daily)|D&D token (daily)",
		cost = 250000,
		quantity = {1, 1},
		use = "One-time use to reset a daily [[Distractions and Diversions|Distraction and Diversion]].",
	},
	["Unfocused damage enhancer"] = {
		cost = 500000,
		quantity = {1, 1},
		use = "Allows choice of any damage enhancer at the cost of lower charges.",
	},
	["Sacred clay (Travelling Merchant)"] = {
		_name="Sacred clay (Travelling Merchant)|sacred clay",
		name = "[[Sacred clay (Travelling Merchant)|Sacred clay]]",
		cost = 600000,
		quantity = {1, 1},
		use = "50–100 [[Stealing Creation points]].",
	},
	["Shattered anima"] = {
		cost = 750000,
		quantity = {500000, 2000000},
		use = "See shop [[Shattered Worlds Reward Shop|here]].",
	},
	["Advanced pulse core"] = {
		cost = 800000,
		quantity = {1, 3},
		use = "50% XP boost when worn, up to a maximum based on total level.",
	},
	["Livid plant"] = {
		_name="livid plant",
		name = "[[Livid plant]]",
		cost = 1000000,
		quantity = {1, 1},
		use = "10,000 to 40,000 [[produce points]].",
	},
	["Gift for the Reaper"] = {
		_name="gift for the Reaper",
		cost = 1250000,
		quantity = {1, 1},
		use = "20 [[Reaper points]].",
	},
	["Silverhawk down"] = {
		cost = 1500000,
		quantity = {50, 100},
		use = "An untradable version of [[silverhawk feathers]]. See [[silverhawk down]] for experience calculator.",
	},
	["Large goebie burial charm"] = {
		cost = 150000,
		quantity = {1, 1},
		use = "150 [[Reputation (Mazcab)|Goebie Reputation]] or 150 [[Teci]].",
	},
	["Message in a bottle (Deep Sea Fishing)"] = {
		_name="Message in a bottle (Deep Sea Fishing)|message in a bottle",
		name  = "[[Message in a bottle (Deep Sea Fishing)|Message in a bottle]]",
		cost = 200000,
		quantity = {1, 1},
		use = "One-time choice between three [[Deep Sea Fishing]] boosts.",
	},
	["Dragonkin lamp"] = {
		cost = 250000,
		quantity = {1, 1},
		use = "Rewards a set amount of experience.",
	},
	["Dungeoneering Wildcard"] = {
		_name="Dungeoneering Wildcard",
		cost = 400000,
		quantity = {1, 3},
		use = "Consuming the card inside [[Daemonheim]] rewards 50% extra experience and [[dungeoneering token|token]]s.",
	},
	["Menaphite gift offering (large)"] = {
		_name="Menaphite gift offering (large)",
		cost = 500000,
		quantity = {1, 1},
		use = "Variety of rewards, see page.",
	},
	["Taijitu"] = {
		cost = 800000,
		quantity = {3, 5},
		use = "Secondary currency used for the [[Waiko Reward Shop]].",
	},
	["Distraction & Diversion reset token (weekly)"] = {
		name = "[[Distraction & Diversion reset token (weekly)|D&D token (weekly)]]",
		_name="Distraction & Diversion reset token (weekly)|D&D token (weekly)",
		cost = 400000,
		quantity = {1, 1},
		use = "One-time use to reset a weekly [[Distractions and Diversions|Distraction and Diversion]].",
	},
	["Distraction & Diversion reset token (monthly)"] = {
		name = "[[Distraction & Diversion reset token (monthly)|D&D token (monthly)]]",
		_name="Distraction & Diversion reset token (monthly)|D&D token (monthly)",
		cost = 1000000,
		quantity = {1, 1},
		use = "One-time use to reset a monthly [[Distractions and Diversions|Distraction and Diversion]].",
	},
	["Starved ancient effigy"] = {
		cost = 1000000,
		quantity = {1, 1},
		use = "Rewards a set amount of experience in multiple skills.",
	},
	["Harmonic dust"] = {
		cost = 2000000,
		quantity = {500, 1000},
		use = "Used for creating [[crystal tool]]s.",
	},
	["Crystal triskelion"] = {
		cost = 2000000,
		quantity = {1, 1},
		use = "Deposited in a cliff face south of [[Rellekka]] to obtain a [[clue scroll (elite)]] and variety of other rewards.",
	},
	["Deathtouched dart"] = {
		cost = 5000000,
		quantity = {1, 1},
		use = "Insta-kill majority of all [[monster]]s.",
	},
	["Unfocused reward enhancer"] = {
		cost = 10000000,
		quantity = {1, 1},
		use = "Allows choice of any reward enhancer at the cost of lower charges.",
	},
	["Horn of honour"] = {
		cost = 1000000,
		quantity = {1, 1},
		use = "Awards 200 [[Honour Points|Barbarian Assault Honour Point]]s in a role of the player's choice.",
	},
};

p.slot_map = {
	A = {
		[0] = "Gift for the Reaper",
		"Broken fishing rod",
		"Barrel of bait",
		"Anima crystal",
		"Small goebie burial charm",
		"Goebie burial charm",
		"Menaphite gift offering (small)",
		"Menaphite gift offering (medium)",
		"Shattered anima",
		"Distraction & Diversion reset token (daily)",
		"Sacred clay (Travelling Merchant)",
		"Livid plant",
		"Slayer VIP Coupon",
		"Silverhawk down",
		"Unstable air rune",
		"Advanced pulse core",
		"Tangled fishbowl",
		"Unfocused damage enhancer",
		"Horn of honour",
	},
	C = {
		[0] = "Taijitu",
		"Large goebie burial charm",
		"Menaphite gift offering (large)",
		"Distraction & Diversion reset token (weekly)",
		"Distraction & Diversion reset token (monthly)",
		"Dungeoneering Wildcard",
		"Message in a bottle (Deep Sea Fishing)",
		"Crystal triskelion",
		"Starved ancient effigy",
		"Deathtouched dart",
		"Dragonkin lamp",
		"Harmonic dust",
		"Unfocused reward enhancer",
	},
};

p.slot_map["B"] = p.slot_map["A"];

return p;