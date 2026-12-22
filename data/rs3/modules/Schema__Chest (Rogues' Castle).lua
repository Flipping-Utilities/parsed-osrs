return {
	["title"] = "Chest",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineThiev",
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
			["name"] = "coinsLow",
			["type"] = "number",
			["icon"] = "Coins 25.png",
			["label"] = "Coins (3-60)",
			["info"] = "The amount of coins you earned",
			["required"] = true,
			["quantity"] = "3-60",
			["page"] = "Coins",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "coinsHigh",
			["type"] = "number",
			["icon"] = "Coins 100.png",
			["label"] = "Coins (107-243)",
			["info"] = "The amount of coins you earned",
			["required"] = true,
			["quantity"] = "107-243",
			["page"] = "Coins",
			["estimatedRarity"] = "Uncommon"
		},
		{
			["name"] = "bloodRune",
			["type"] = "number",
			["icon"] = "Blood rune.png",
			["label"] = "Blood rune",
			["info"] = "The amount of blood runes you earned",
			["required"] = true,
			["quantity"] = "2-5",
			["page"] = "Blood rune",
			["estimatedRarity"] = "Uncommon"
		},
		{
			["name"] = "goldStoneSpirit",
			["type"] = "number",
			["icon"] = "Gold stone spirit.png",
			["label"] = "Gold stone spirit",
			["info"] = "The amount of gold stone spirits you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Gold stone spirit",
			["estimatedRarity"] = "Uncommon"
		},
		{
			["name"] = "tinyPlatedSteelSalvage",
			["type"] = "number",
			["icon"] = "Tiny plated steel salvage.png",
			["label"] = "Tiny plated steel salvage",
			["info"] = "The amount of tiny plated steel salvage you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Tiny plated steel salvage",
			["estimatedRarity"] = "Uncommon"
		},
		{
			["name"] = "mediumPlatedSteelSalvage",
			["type"] = "number",
			["icon"] = "Medium plated steel salvage.png",
			["label"] = "Medium plated steel salvage",
			["info"] = "The amount of medium plated steel salvage you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Medium plated steel salvage",
			["estimatedRarity"] = "Uncommon"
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