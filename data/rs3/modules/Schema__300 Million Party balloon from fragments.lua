return {
	["title"] = "300 Million Party balloon from fragments",
	["sample"] = "balloons received",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Balloons received",
			["info"] = "The number of times you have received a balloon from exchanging fragments",
			["required"] = true
		},
		{
			["name"] = "whiteBalloon",
			["type"] = "number",
			["icon"] = "White balloon.png",
			["label"] = "White balloon",
			["info"] = "The total number of white balloons you have received from exchanging fragments",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "White balloon"
		},
		{
			["name"] = "blueBalloon",
			["type"] = "number",
			["icon"] = "Blue balloon (300 Million Party).png",
			["label"] = "Blue balloon",
			["info"] = "The total number of blue balloons you have received from exchanging fragments",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Blue balloon (300 Million Party)"
		},
		{
			["name"] = "purpleBalloon",
			["type"] = "number",
			["icon"] = "Purple balloon (300 Million Party).png",
			["label"] = "Purple balloon",
			["info"] = "The total number of purple balloons you have received from exchanging fragments",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Purple balloon (300 Million Party)"
		},
		{
			["name"] = "goldBalloon",
			["type"] = "number",
			["icon"] = "Gold balloon.png",
			["label"] = "Gold balloon",
			["info"] = "The total number of gold balloons you have received from exchanging fragments",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Gold balloon"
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