return {
	["title"] = "Stall",
	["sample"] = "stolen",
	["dropsLine"] = "DropsLineThiev",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total stolen",
			["placeholder"] = "# opened",
			["info"] = "The number of times you have stolen from a stall",
			["required"] = true
		},
		{
			["name"] = "rawPotato",
			["type"] = "number",
			["icon"] = "Raw potato.png",
			["label"] = "Raw potato",
			["placeholder"] = "# raw potatoes",
			["info"] = "The amount of raw potatoes you stole",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Raw potato"
		},
		{
			["name"] = "onion",
			["type"] = "number",
			["icon"] = "Onion.png",
			["label"] = "Onion",
			["placeholder"] = "# onions",
			["info"] = "The amount of onions you stole",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Onion"
		},
		{
			["name"] = "cabbage",
			["type"] = "number",
			["icon"] = "Cabbage.png",
			["label"] = "Cabbage",
			["placeholder"] = "# cabbages",
			["info"] = "The amount of cabbages you stole",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Cabbage"
		},	
		{
			["name"] = "tomato",
			["type"] = "number",
			["icon"] = "Tomato.png",
			["label"] = "Tomato",
			["placeholder"] = "# tomatoes",
			["info"] = "The amount of raw tomatoes you stole",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Tomato"
		},
		{
			["name"] = "garlic",
			["type"] = "number",
			["icon"] = "Garlic.png",
			["label"] = "Garlic",
			["placeholder"] = "# garlic",
			["info"] = "The amount of garlic you stole",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Garlic"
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