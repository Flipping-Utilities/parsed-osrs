return {
	["title"] = "Charm",
	["sample"] = "kills",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total kills",
			["placeholder"] = "# kills",
			["info"] = "The amount of monsters you have killed",
			["required"] = true
		},
		{
			["name"] = "gold",
			["type"] = "number",
			["icon"] = "Gold charm.png",
			["label"] = "Gold",
			["placeholder"] = "# gold charms",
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
			["placeholder"] = "# green charms",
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
			["placeholder"] = "# crimson charms",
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
			["placeholder"] = "# blue charms",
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