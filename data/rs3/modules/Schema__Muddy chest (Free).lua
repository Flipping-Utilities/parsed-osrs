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
			["placeholder"] = "# opened",
			["info"] = "The amount of chests you have opened",
			["required"] = true
		},
		{
			["name"] = "coins",
			["type"] = "number",
			["icon"] = "Coins 10000.png",
			["label"] = "Coins",
			["info"] = "The amount of coins you earned",
			["required"] = true,
			["quantity"] = 10000,
			["page"] = "Coins",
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