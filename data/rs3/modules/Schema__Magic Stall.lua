return {
	["title"] = "Magic Stall",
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
			["name"] = "airRune",
			["type"] = "number",
			["icon"] = "Air rune.png",
			["label"] = "Air rune",
			["placeholder"] = "# air runes",
			["info"] = "The amount of air runes you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Air rune"
		},
		{
			["name"] = "earthRune",
			["type"] = "number",
			["icon"] = "Earth rune.png",
			["label"] = "Earth rune",
			["placeholder"] = "# earth runes",
			["info"] = "The amount of earth runes you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Earth rune"
		},
		{
			["name"] = "fireRune",
			["type"] = "number",
			["icon"] = "Fire rune.png",
			["label"] = "Fire rune",
			["placeholder"] = "# fire runes",
			["info"] = "The amount of fire runes you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Fire rune"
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