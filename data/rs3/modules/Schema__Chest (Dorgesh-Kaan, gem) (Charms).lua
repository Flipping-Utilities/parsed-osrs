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
			["name"] = "gold",
			["type"] = "number",
			["icon"] = "Gold charm.png",
			["label"] = "Gold",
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
}