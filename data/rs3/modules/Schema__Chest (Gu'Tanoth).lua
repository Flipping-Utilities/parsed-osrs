return {
	["title"] = "Chest",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineRW",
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
			["name"] = "bones",
			["type"] = "number",
			["icon"] = "Bones.png",
			["label"] = "Bones",
			["placeholder"] = "# bones",
			["info"] = "The amount of bones you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bones"
		},
		{
			["name"] = "emerald",
			["type"] = "number",
			["icon"] = "Emerald.png",
			["label"] = "Emerald",
			["placeholder"] = "# emeralds",
			["info"] = "The amount of emeralds you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Emerald"
		},
		{
			["name"] = "rottenApple",
			["type"] = "number",
			["icon"] = "Rotten apple.png",
			["label"] = "Rotten apple",
			["placeholder"] = "# rotten apples",
			["info"] = "The amount of rotten apples you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Rotten apple"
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