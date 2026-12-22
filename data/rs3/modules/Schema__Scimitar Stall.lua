return {
	["title"] = "Scimitar Stall",
	["sample"] = "thefts",
	["dropsLine"] = "DropsLineThiev",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total thefts",
			["placeholder"] = "# thefts",
			["info"] = "The amount of thefts from the stall",
			["required"] = true
		},
		{
			["name"] = "ironScimitar",
			["type"] = "number",
			["icon"] = "Iron scimitar.png",
			["label"] = "Iron scimitar",
			["placeholder"] = "# iron scimitars",
			["info"] = "The amount of iron scimitars you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Iron scimitar"
		},
		{
			["name"] = "steelScimitar",
			["type"] = "number",
			["icon"] = "Steel scimitar.png",
			["label"] = "Steel scimitar",
			["placeholder"] = "# steel scimitars",
			["info"] = "The amount of steel scimitars you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Steel scimitar"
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