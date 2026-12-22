return {
	["title"] = "Soulful Forgotten Belongings",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total opened",
			["info"] = "The amount of times you opened soulful forgotten belongings",
			["required"] = true,
		},
		{
			["name"] = "soulDye",
			["type"] = "number",
			["icon"] = "Soul dye.png",
			["label"] = "Soul dye",
			["info"] = "The amount of soul dyes you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Soul dye",
		},
		{
			["name"] = "soulDyeNoted",
			["type"] = "number",
			["icon"] = "Soul dye.png",
			["label"] = "Soul dye (noted)",
			["info"] = "The amount of noted soul dyes you earned",
			["required"] = true,
			["quantity"] = 2,
			["noted"] = true,
			["page"] = "Soul dye",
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