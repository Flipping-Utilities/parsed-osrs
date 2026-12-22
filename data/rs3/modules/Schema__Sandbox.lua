return {
	["title"] = "Sandbox",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total opened",
			["info"] = "The number of times you have opened an elder trove",
			["required"] = true
		},
		{
			["name"] = "freeFieldJim",
			["type"] = "text",
			["icon"] = nil,
			["label"] = "testghjghj",
			["info"] = "testtesttesttest",
			["required"] = true,
		},
		{
			["name"] = "freeFieldHam",
			["type"] = "text",
			["icon"] = nil,
			["label"] = "testghjghj2",
			["info"] = "testtesttesttest2",
			["required"] = true,
		},
		{
			["name"] = "coins50",
			["type"] = "number",
			["icon"] = "Coins 10000.png",
			["label"] = "Coins (50k)",
			["info"] = "The total amount of coins obtained from 50k drops",
			["required"] = true,
			["quantity"] = 50000,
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
}