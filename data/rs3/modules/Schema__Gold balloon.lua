return {
	["title"] = "Gold balloon",
	["sample"] = "balloons popped",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Balloons popped",
			["info"] = "The number of times you have received items from popping gold balloons",
			["required"] = true
		},
		{
			["name"] = "coins",
			["type"] = "number",
			["icon"] = "Coins 10000.png",
			["label"] = "Coins",
			["info"] = "The total number of coins you have received from popping gold balloons",
			["required"] = true,
			["quantity"] = 300000000,
			["page"] = "Coins"
		},
		{
			["name"] = "platinumTorvaArmourToken",
			["type"] = "number",
			["icon"] = "Platinum Torva Armour token.png",
			["label"] = "Platinum Torva Armour token",
			["info"] = "The total number of Platinum Torva Armour tokens you have received from popping gold balloons",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Platinum Torva Armour token"
		},
		{
			["name"] = "platinumVirtusArmourToken",
			["type"] = "number",
			["icon"] = "Platinum Virtus Armour token.png",
			["label"] = "Platinum Virtus Armour token",
			["info"] = "The total number of Platinum Virtus Armour tokens you have received from popping gold balloons",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Platinum Virtus Armour token"
		},
		{
			["name"] = "platinumPernixArmourToken",
			["type"] = "number",
			["icon"] = "Platinum Pernix Armour token.png",
			["label"] = "Platinum Pernix Armour token",
			["info"] = "The total number of Platinum Pernix Armour tokens you have received from popping gold balloons",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Platinum Pernix Armour token"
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