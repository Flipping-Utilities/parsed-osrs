return {
	["title"] = "Bird's nest (egg)",
	["sample"] = "opened",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total opened",
			["placeholder"] = "# opened",
			["info"] = "The amount of nests you have opened",
			["required"] = true
		},
		{
			["name"] = "red",
			["type"] = "number",
			["icon"] = "Bird's egg (red).png",
			["label"] = "Bird's egg (red)",
			["placeholder"] = "# bird's egg (red)",
			["info"] = "The amount of bird's egg (red) you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bird's egg (red)"
		},
		{
			["name"] = "blue",
			["type"] = "number",
			["icon"] = "Bird's egg (blue).png",
			["label"] = "Bird's egg (blue)",
			["placeholder"] = "# bird's egg (blue)",
			["info"] = "The amount of bird's egg (blue) you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bird's egg (blue)"
		},
		{
			["name"] = "green",
			["type"] = "number",
			["icon"] = "Bird's egg (green).png",
			["label"] = "Bird's egg (green)",
			["placeholder"] = "# bird's egg (green)",
			["info"] = "The amount of bird's egg (green) you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Bird's egg (green)"
		},
		{
			["name"] = "raven",
			["type"] = "number",
			["icon"] = "Raven egg.png",
			["label"] = "Raven egg",
			["placeholder"] = "# raven eggs",
			["info"] = "The amount of raven eggs you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Raven egg"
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