return {
	["title"] = "Chest",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total opened",
			["info"] = "The amount of chests you have opened",
			["required"] = true
		},
		{
			["name"] = "coins",
			["type"] = "number",
			["icon"] = "Coins 10000.png",
			["label"] = "Coins",
			["info"] = "The total amount of coins you earned",
			["required"] = true,
			["quantity"] = 10000,
			["page"] = "Coins",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "battlestaff",
			["type"] = "number",
			["icon"] = "Battlestaff.png",
			["label"] = "Battlestaff",
			["info"] = "The amount of battlestaffs you earned",
			["required"] = true,
			["quantity"] = 2,
			["noted"] = true,
			["page"] = "Battlestaff",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "bloodRune",
			["type"] = "number",
			["icon"] = "Blood rune.png",
			["label"] = "Blood rune",
			["info"] = "The amount of blood runes you earned",
			["required"] = true,
			["quantity"] = 20,
			["page"] = "Blood rune",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "bloodweedSeed",
			["type"] = "number",
			["icon"] = "Bloodweed seed 5.png",
			["label"] = "Bloodweed seed",
			["info"] = "The amount of bloodweed seeds you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bloodweed seed",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "dragonLongsword",
			["type"] = "number",
			["icon"] = "Dragon longsword.png",
			["label"] = "Dragon longsword",
			["info"] = "The amount of dragon longswords you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Dragon longsword",
			["estimatedRarity"] = "Uncommon"
		},
		{
			["name"] = "crystalKey",
			["type"] = "number",
			["icon"] = "Crystal key.png",
			["label"] = "Crystal key",
			["info"] = "The amount of crystal keys you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Crystal key",
			["estimatedRarity"] = "Rare"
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