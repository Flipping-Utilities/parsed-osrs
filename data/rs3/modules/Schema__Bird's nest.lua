return {
	["title"] = "Bird's nest",
	["sample"] = "gathered",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total gathered",
			["placeholder"] = "# gathered",
			["info"] = "The amount of nests you have gathered",
			["required"] = true
		},
		{
			["name"] = "seed",
			["type"] = "number",
			["icon"] = "Bird's nest (seeds).png",
			["label"] = "Seeds",
			["placeholder"] = "# seed nests",
			["info"] = "The amount of seed nests you obtained",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bird's nest (seeds)"
		},
		{
			["name"] = "ring",
			["type"] = "number",
			["icon"] = "Bird's nest (ring).png",
			["label"] = "Ring",
			["placeholder"] = "# ring nests",
			["info"] = "The amount of ring nests you obtained",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bird's nest (ring)"
		},
		{
			["name"] = "egg",
			["type"] = "number",
			["icon"] = "Bird's nest (red egg).png",
			["label"] = "Egg",
			["placeholder"] = "# egg nests",
			["info"] = "The amount of egg nests you obtained",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bird's nest"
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