return {
	["title"] = "Mushroom cluster (Goshima)",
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
			["name"] = "corpsebloom",
			["type"] = "number",
			["icon"] = "Corpsebloom.png",
			["label"] = "Corpsebloom",
			["placeholder"] = "# corpseblooms",
			["info"] = "The amount of corpseblooms you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Corpsebloom",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "snufftruffle",
			["type"] = "number",
			["icon"] = "Snufftruffle.png",
			["label"] = "Snufftruffle",
			["placeholder"] = "# snufftruffles",
			["info"] = "The amount of snufftruffles you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Snufftruffle",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "immorel",
			["type"] = "number",
			["icon"] = "Immorel.png",
			["label"] = "Immorel",
			["placeholder"] = "# immorel",
			["info"] = "The amount of immorel you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Immorel",
			["altValue"] = 1,
			["altCurrency"] = "Chimes",
			["estimatedRarity"] = "Common"
		},
		{
			["name"] = "buttercap",
			["type"] = "number",
			["icon"] = "Buttercap.png",
			["label"] = "Buttercap",
			["placeholder"] = "# buttercap",
			["info"] = "The amount of buttercap you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Buttercap",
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