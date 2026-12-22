return {
	["title"] = "Mushroom cluster (The Islands That Once Were Turtles)",
	["sample"] = "foraged",
	["dropsLine"] = "DropsLineFarm",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total foraged",
			["placeholder"] = "# foraged",
			["info"] = "The amount of mushrooms you have foraged",
			["required"] = true
		},
		{
			["name"] = "wushroom",
			["type"] = "number",
			["icon"] = "Wushroom.png",
			["label"] = "Wushroom",
			["placeholder"] = "# wushrooms",
			["info"] = "The amount of wushrooms you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Wushroom",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "lactarius",
			["type"] = "number",
			["icon"] = "Lactarius.png",
			["label"] = "Lactarius",
			["placeholder"] = "# lactarius",
			["info"] = "The amount of lactarius you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Lactarius",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "paraspore",
			["type"] = "number",
			["icon"] = "Paraspore.png",
			["label"] = "Paraspore",
			["placeholder"] = "# paraspores",
			["info"] = "The amount of paraspores you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Paraspore",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "purpleBellow",
			["type"] = "number",
			["icon"] = "Purple bellow.png",
			["label"] = "Purple bellow",
			["placeholder"] = "# purple bellows",
			["info"] = "The amount of purple bellows you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Purple bellow",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "toastool",
			["type"] = "number",
			["icon"] = "Toastool.png",
			["label"] = "Toastool",
			["placeholder"] = "# toastools",
			["info"] = "The amount of toastools you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Toastool",
			["altValue"] = 2,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Rare"
		},
		{
			["name"] = "gloomshroomZygomite",
			["type"] = "number",
			["icon"] = "Gloomshroom zygomite (unchecked).png",
			["label"] = "Gloomshroom zygomite",
			["placeholder"] = "# gloomshroom zygomites",
			["info"] = "The amount of gloomshroom zygomites you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Gloomshroom zygomite (unchecked)",
			["altValue"] = 850,
			["altCurrency"] = "Beans",
			["overrideRarity"] = "1/4000"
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